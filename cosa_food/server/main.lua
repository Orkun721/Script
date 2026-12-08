---@type table<number, table>
Businesses = {}

Server = {}

local onDuty = {}      -- [src] = businessId
local rateLimits = {}  -- [src][key] = lastTime

---------------------------------------------------------------------
-- Yardımcılar
---------------------------------------------------------------------

function Server.Notify(src, description, nType)
    TriggerClientEvent('ox_lib:notify', src, {
        title = locale('notify_title'),
        description = description,
        type = nType or 'inform',
    })
end

--- Basit istek sınırlama
---@return boolean allowed
function Server.RateLimit(src, key, ms)
    local now = GetGameTimer()
    rateLimits[src] = rateLimits[src] or {}
    local last = rateLimits[src][key]
    if last and now - last < ms then return false end
    rateLimits[src][key] = now
    return true
end

function Server.GetBusiness(id)
    return Businesses[tonumber(id) or -1]
end

function Server.GetStation(business, stationId)
    return business and business.stations[tonumber(stationId) or -1]
end

--- Oyuncu istasyona yeterince yakın mı?
function Server.IsNear(src, coords, maxDist)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return false end
    local pos = GetEntityCoords(ped)
    local target = Utils.ToVec3(coords)
    return #(pos - target) <= (maxDist or Config.MaxStationDistance)
end

function Server.IsEmployee(src, business)
    local job = Bridge.GetJob(src)
    return job ~= nil and job.name == business.job, job
end

function Server.IsBoss(src, business)
    local isEmployee, job = Server.IsEmployee(src, business)
    if not isEmployee then return false end
    if job.isBoss then return true end
    local bossGrade = business.settings.bossGrade
    return bossGrade ~= nil and job.grade >= bossGrade
end

function Server.IsOnDuty(src, business)
    if not Config.RequireDuty then return true end
    return onDuty[src] == business.id
end

function Server.SetDuty(src, businessId)
    onDuty[src] = businessId
    Bridge.SetDuty(src, businessId ~= nil)
    TriggerClientEvent(EV('client:duty'), src, businessId)
end

function Server.GetDutyBusiness(src)
    return onDuty[src]
end

--- Çalışan + mesai + istasyon mesafesi kontrolü. Başarısızsa nil döner.
---@return table? business, table? station
function Server.ValidateStation(src, businessId, stationId, kinds)
    local business = Server.GetBusiness(businessId)
    if not business then return nil end
    local station = Server.GetStation(business, stationId)
    if not station then return nil end

    if kinds then
        local stype = Config.StationTypes[station.type]
        if not stype or not kinds[stype.kind] then return nil end
    end

    if not Server.IsEmployee(src, business) then
        Server.Notify(src, locale('not_employee'), 'error')
        return nil
    end
    if not Server.IsOnDuty(src, business) then
        Server.Notify(src, locale('not_on_duty'), 'error')
        return nil
    end
    if not Server.IsNear(src, station.coords) then
        return nil
    end
    return business, station
end

--- Isırılmamış (metadata.bites olmayan) ürün slotları
local function freshSlots(inv, item)
    local slots = exports.ox_inventory:Search(inv, 'slots', item) or {}
    local list = {}
    for _, slot in pairs(slots) do
        if not (slot.metadata and slot.metadata.bites) then
            list[#list + 1] = slot
        end
    end
    return list
end

function Server.CountFresh(inv, item)
    local total = 0
    for _, slot in ipairs(freshSlots(inv, item)) do total = total + slot.count end
    return total
end

--- Sadece ısırılmamış ürünlerden siler. Yeterli yoksa hiçbir şey silmez.
function Server.RemoveFresh(inv, item, count)
    local slots = freshSlots(inv, item)
    local total = 0
    for _, slot in ipairs(slots) do total = total + slot.count end
    if total < count then return false end

    local remaining = count
    for _, slot in ipairs(slots) do
        if remaining <= 0 then break end
        local take = math.min(remaining, slot.count)
        exports.ox_inventory:RemoveItem(inv, item, take, nil, slot.slot)
        remaining = remaining - take
    end
    return true
end

--- İşletme kasasına para ekle / çıkar
function Server.AddBalance(business, amount, txType, actor, note)
    business.balance = business.balance + amount
    DB.SetBalance(business.id, business.balance)
    DB.AddTransaction(business.id, txType, amount, actor, note)
end

function Server.RemoveBalance(business, amount, txType, actor, note)
    if business.balance < amount then return false end
    business.balance = business.balance - amount
    DB.SetBalance(business.id, business.balance)
    DB.AddTransaction(business.id, txType, -amount, actor, note)
    return true
end

---------------------------------------------------------------------
-- Mesai
---------------------------------------------------------------------

lib.callback.register(EV('duty:toggle'), function(src, businessId, stationId)
    if not Server.RateLimit(src, 'duty', 1500) then return false end
    local business = Server.GetBusiness(businessId)
    local station = Server.GetStation(business, stationId)
    if not business or not station or station.type ~= 'duty' then return false end
    if not Server.IsEmployee(src, business) then
        Server.Notify(src, locale('not_employee'), 'error')
        return false
    end
    if not Server.IsNear(src, station.coords) then return false end

    if onDuty[src] == business.id then
        Server.SetDuty(src, nil)
        Server.Notify(src, locale('duty_off'), 'inform')
    else
        Server.SetDuty(src, business.id)
        Server.Notify(src, locale('duty_on', business.label), 'success')
    end
    return true
end)

---------------------------------------------------------------------
-- Temizlik
---------------------------------------------------------------------

AddEventHandler('playerDropped', function()
    local src = source
    onDuty[src] = nil
    rateLimits[src] = nil
end)

-- İş değişince mesaiyi düşür (her framework kendi event'ini tetikler; periyodik kontrol yeterli)
CreateThread(function()
    while true do
        Wait(30000)
        for src, businessId in pairs(onDuty) do
            local business = Businesses[businessId]
            local job = Bridge.GetJob(src)
            if not business or not job or job.name ~= business.job then
                Server.SetDuty(src, nil)
            end
        end
    end
end)
