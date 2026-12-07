local KINDS = { register = true }
local bills = {}         -- [billId] = bill
local billByTarget = {}  -- [targetSrc] = billId
local nextBillId = 0

local function methodAllowed(method)
    for _, m in ipairs(Config.Register.methods) do
        if m == method then return true end
    end
    return false
end

local function nearbyCustomers(src, station)
    local center = Utils.ToVec3(station.coords)
    local list = {}
    for _, id in ipairs(GetPlayers()) do
        id = tonumber(id)
        if id ~= src or Config.Debug then
            local ped = GetPlayerPed(id)
            if ped ~= 0 and #(GetEntityCoords(ped) - center) <= Config.Register.customerDistance then
                list[#list + 1] = { id = id, name = Bridge.GetName(id) or GetPlayerName(id) }
            end
        end
    end
    return list
end

local function removeBill(bill)
    bills[bill.id] = nil
    if billByTarget[bill.target] == bill.id then billByTarget[bill.target] = nil end
end

lib.callback.register(EV('register:nearby'), function(src, businessId, stationId)
    local _, station = Server.ValidateStation(src, businessId, stationId, KINDS)
    if not station then return {} end
    return nearbyCustomers(src, station)
end)

lib.callback.register(EV('register:createBill'), function(src, businessId, stationId, targetId, cart)
    if not Server.RateLimit(src, 'bill', 2000) then return { ok = false, error = locale('slow_down') } end
    local business, station = Server.ValidateStation(src, businessId, stationId, KINDS)
    if not business or type(cart) ~= 'table' then return { ok = false } end

    targetId = tonumber(targetId)
    if not targetId or (targetId == src and not Config.Debug) or not GetPlayerName(targetId) then
        return { ok = false, error = locale('bill_no_customer') }
    end
    if not Server.IsNear(targetId, station.coords, Config.Register.customerDistance) then
        return { ok = false, error = locale('bill_customer_far') }
    end
    if billByTarget[targetId] then
        return { ok = false, error = locale('bill_customer_busy') }
    end

    local sellables = Utils.Sellables(business)
    local items, total = {}, 0
    for item, count in pairs(cart) do
        count = Utils.ToInt(count)
        if not sellables[item] or not count or count < 1 or count > 50 then return { ok = false } end
        if Config.Register.giveItems and Server.CountFresh(src, item) < count then
            return { ok = false, error = locale('bill_missing_item', Utils.ItemLabel(item)) }
        end
        local price = Utils.ItemPrice(business, item)
        items[#items + 1] = { item = item, label = Utils.ItemLabel(item), count = count, price = price }
        total = total + price * count
    end
    if #items == 0 or total <= 0 then return { ok = false } end

    local feePct = Utils.UpgradeValue(business, 'commission', 0)
    local fee = math.floor(total * feePct / 100)

    nextBillId = nextBillId + 1
    local bill = {
        id = nextBillId,
        businessId = business.id,
        stationId = station.id,
        employee = src,
        target = targetId,
        items = items,
        total = total,
        fee = fee,
        expires = os.time() + Config.Register.billTimeout,
    }
    bills[bill.id] = bill
    billByTarget[targetId] = bill.id

    TriggerClientEvent(EV('client:bill'), targetId, {
        id = bill.id,
        business = business.label,
        employee = Bridge.GetName(src),
        items = items,
        total = total,
        fee = fee,
        timeout = Config.Register.billTimeout,
        methods = Config.Register.methods,
    })

    SetTimeout(Config.Register.billTimeout * 1000 + 2000, function()
        if bills[bill.id] then
            removeBill(bill)
            Server.Notify(bill.employee, locale('bill_expired'), 'error')
        end
    end)

    return { ok = true }
end)

lib.callback.register(EV('register:respond'), function(src, billId, method)
    local bill = bills[tonumber(billId) or -1]
    if not bill or bill.target ~= src then return false end
    removeBill(bill)

    local employee = bill.employee
    if not method then
        Server.Notify(employee, locale('bill_declined', Bridge.GetName(src)), 'error')
        return true
    end

    if os.time() > bill.expires or not methodAllowed(method) then
        Server.Notify(src, locale('bill_expired'), 'error')
        return false
    end

    local business = Server.GetBusiness(bill.businessId)
    local station = Server.GetStation(business, bill.stationId)
    if not business or not station or not GetPlayerName(employee) or not Server.IsNear(employee, station.coords) then
        Server.Notify(src, locale('bill_invalid'), 'error')
        return false
    end

    local amount = bill.total + bill.fee

    if Config.Register.giveItems then
        for _, i in ipairs(bill.items) do
            if Server.CountFresh(employee, i.item) < i.count then
                Server.Notify(src, locale('bill_invalid'), 'error')
                Server.Notify(employee, locale('bill_missing_item', i.label), 'error')
                return false
            end
            if not exports.ox_inventory:CanCarryItem(src, i.item, i.count) then
                Server.Notify(src, locale('inventory_full'), 'error')
                Server.Notify(employee, locale('bill_customer_full'), 'error')
                return false
            end
        end
    end

    if not Bridge.RemoveMoney(src, method, amount, 'food-business-bill') then
        Server.Notify(src, locale('not_enough_money'), 'error')
        Server.Notify(employee, locale('bill_customer_no_money'), 'error')
        return false
    end

    if Config.Register.giveItems then
        for _, i in ipairs(bill.items) do
            Server.RemoveFresh(employee, i.item, i.count)
            exports.ox_inventory:AddItem(src, i.item, i.count)
        end
    end

    local employeeName = Bridge.GetName(employee)
    local commission = math.floor(bill.total * (business.settings.commission or 0) / 100)
    local customerName = Bridge.GetName(src)

    Server.AddBalance(business, amount, 'sale', employeeName, customerName)
    if commission > 0 then
        Server.RemoveBalance(business, commission, 'commission', employeeName, nil)
        Bridge.AddMoney(employee, 'bank', commission, 'food-business-commission')
    end

    Server.Notify(src, locale('bill_paid_customer', amount), 'success')
    Server.Notify(employee, locale('bill_paid_employee', amount, commission), 'success')

    Hooks.OnSale({ business = business, employee = employee, customer = src, total = amount, items = bill.items, method = method })
    Logs.Send('Satış', ('%s\nMüşteri: %s\nİşletme: %s\nTutar: $%d (komisyon $%d)'):format(
        Logs.Player(employee), Logs.Player(src), business.label, amount, commission), 'success')
    return true
end)

AddEventHandler('playerDropped', function()
    local src = source
    local id = billByTarget[src]
    if id and bills[id] then removeBill(bills[id]) end
end)
