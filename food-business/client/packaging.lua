Packaging = {}

local current = nil

local function freshCounts(names)
    if #names == 0 then return {} end
    local result = exports.ox_inventory:Search('slots', names) or {}
    if names[1] and result[1] then result = { [names[1]] = result } end
    local counts = {}
    for name, slots in pairs(result) do
        local total = 0
        for _, slot in pairs(slots) do
            if not (slot.metadata and slot.metadata.bites) then total = total + slot.count end
        end
        counts[name] = total
    end
    return counts
end

function Packaging.Open(businessId, stationId)
    local business = ClientBusinesses[businessId]
    if not business then return end
    current = { businessId = businessId, stationId = stationId }

    local names = {}
    for item in pairs(Utils.Sellables(business)) do names[#names + 1] = item end
    local counts = freshCounts(names)

    local items = {}
    for _, item in ipairs(names) do
        items[#items + 1] = { item = item, label = Utils.ItemLabel(item), have = counts[item] or 0 }
    end
    table.sort(items, function(a, b) return a.label < b.label end)

    NUI.Open('package', {
        business = { id = business.id, label = business.label },
        items = items,
        maxItems = Config.Packaging.maxItems,
    })
end

RegisterNUICallback('package:create', function(body, cb)
    cb(true)
    if not current or type(body.items) ~= 'table' then return end
    NUI.Close()

    local stype = Config.StationTypes.packaging
    local done = lib.progressCircle({
        duration = Config.Packaging.time,
        label = locale('packaging_progress'),
        position = 'bottom',
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = stype.anim and { dict = stype.anim.dict, clip = stype.anim.clip, flag = stype.anim.flag } or nil,
    })
    if not done then return end

    lib.callback.await(EV('package:create'), false, current.businessId, current.stationId, body.items)
end)

--- ox_inventory item tanımında: client = { export = 'food-business.openBag' }
exports('openBag', function(_, slot)
    lib.callback.await(EV('package:open'), false, slot.slot)
end)
