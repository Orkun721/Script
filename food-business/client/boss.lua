Boss = {}

local currentBusiness = nil

local function action(name, payload)
    return lib.callback.await(EV('boss:action'), false, currentBusiness, name, payload) or { ok = false }
end

function Boss.Open(businessId)
    currentBusiness = businessId
    local res = action('getData')
    if not res.ok then
        if res.error then Notify(res.error, 'error') end
        return
    end
    NUI.Open('boss', res.data)
end

RegisterNUICallback('boss:action', function(body, cb)
    if not currentBusiness then return cb({ ok = false }) end
    local res = action(body.action, body.payload)
    if res.message then Notify(res.message, 'success') end
    if not res.ok and res.error then Notify(res.error, 'error') end
    cb(res)
end)

RegisterNUICallback('boss:openStock', function(_, cb)
    cb(true)
    if not currentBusiness then return end
    NUI.Close()
    exports.ox_inventory:openInventory('stash', ('food_stock_%d'):format(currentBusiness))
end)
