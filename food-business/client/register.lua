Register = {}

local current = nil

function Register.Open(businessId, stationId)
    local business = ClientBusinesses[businessId]
    if not business then return end
    current = { businessId = businessId, stationId = stationId }

    local itemCategory = {}
    for _, recipeId in ipairs(business.menu) do
        local r = Config.Recipes[recipeId]
        if r then itemCategory[r.output.item] = r.category end
    end

    local items, usedCategories = {}, {}
    for item in pairs(Utils.Sellables(business)) do
        local category = itemCategory[item] or 'other'
        items[#items + 1] = {
            item = item,
            label = Utils.ItemLabel(item),
            price = Utils.ItemPrice(business, item),
            category = category,
        }
        usedCategories[category] = true
    end
    table.sort(items, function(a, b) return a.label < b.label end)

    local categories = {}
    for id in pairs(usedCategories) do
        local c = Config.Categories[id] or { label = id, icon = 'utensils', order = 99 }
        categories[#categories + 1] = { id = id, label = c.label, icon = c.icon, order = c.order or 99 }
    end
    table.sort(categories, function(a, b) return a.order < b.order end)

    NUI.Open('register', {
        business = { id = business.id, label = business.label },
        items = items,
        categories = categories,
        customers = lib.callback.await(EV('register:nearby'), false, businessId, stationId) or {},
        feePercent = Utils.UpgradeValue(business, 'commission', 0),
    })
end

RegisterNUICallback('register:nearby', function(_, cb)
    if not current then return cb({}) end
    cb(lib.callback.await(EV('register:nearby'), false, current.businessId, current.stationId) or {})
end)

RegisterNUICallback('register:bill', function(body, cb)
    if not current then return cb({ ok = false }) end
    local res = lib.callback.await(EV('register:createBill'), false, current.businessId, current.stationId, body.target, body.cart)
    if res and res.ok then
        Notify(locale('bill_sent'), 'success')
    elseif res and res.error then
        Notify(res.error, 'error')
    end
    cb(res or { ok = false })
end)

---------------------------------------------------------------------
-- Müşteri tarafı
---------------------------------------------------------------------

RegisterNetEvent(EV('client:bill'), function(bill)
    NUI.Open('bill', bill)
end)

RegisterNUICallback('bill:respond', function(body, cb)
    NUI.Close()
    local ok = lib.callback.await(EV('register:respond'), false, body.id, body.method or false)
    cb(ok)
end)
