local zones = {}  -- [businessId] = { zoneIds }
local blips = {}  -- [businessId] = blip

local function stationOptions(business, station)
    local stype = Config.StationTypes[station.type]
    if not stype then return nil end

    local employeeGroups = { [business.job] = 0 }
    local function dutyCheck() return IsOnDutyAt(business) end
    local label = stype.label

    if stype.kind == 'cook' then
        return { {
            name = 'fb_cook', icon = stype.icon, label = locale('target_cook', label), groups = employeeGroups,
            canInteract = dutyCheck,
            onSelect = function() Cooking.Open(business.id, station.id) end,
        } }
    elseif stype.kind == 'packaging' then
        return { {
            name = 'fb_package', icon = stype.icon, label = locale('target_package'), groups = employeeGroups,
            canInteract = dutyCheck,
            onSelect = function() Packaging.Open(business.id, station.id) end,
        } }
    elseif stype.kind == 'register' then
        return { {
            name = 'fb_register', icon = stype.icon, label = locale('target_register'), groups = employeeGroups,
            canInteract = dutyCheck,
            onSelect = function() Register.Open(business.id, station.id) end,
        } }
    elseif stype.kind == 'stock' then
        return { {
            name = 'fb_stock', icon = stype.icon, label = locale('target_stock'), groups = employeeGroups,
            onSelect = function()
                exports.ox_inventory:openInventory('stash', ('food_stock_%d'):format(business.id))
            end,
        } }
    elseif stype.kind == 'boss' then
        return { {
            name = 'fb_boss', icon = stype.icon, label = locale('target_boss'), groups = employeeGroups,
            canInteract = function() return IsBossOf(business) end,
            onSelect = function() Boss.Open(business.id, station.id) end,
        } }
    elseif stype.kind == 'duty' then
        return { {
            name = 'fb_duty', icon = stype.icon, groups = employeeGroups,
            label = locale('target_duty'),
            onSelect = function()
                lib.callback.await(EV('duty:toggle'), false, business.id, station.id)
            end,
        } }
    elseif stype.kind == 'tray' then
        return { {
            name = 'fb_tray', icon = stype.icon, label = locale('target_tray'),
            onSelect = function()
                exports.ox_inventory:openInventory('stash', ('food_tray_%d'):format(station.id))
            end,
        } }
    end
end

local function removeBusiness(id)
    if zones[id] then
        for _, zoneId in ipairs(zones[id]) do
            exports.ox_target:removeZone(zoneId)
        end
        zones[id] = nil
    end
    if blips[id] then
        RemoveBlip(blips[id])
        blips[id] = nil
    end
end

local function blipCoords(business)
    if business.blip.coords then return Utils.ToVec3(business.blip.coords) end
    local first = business.stations[1]
    return first and Utils.ToVec3(first.coords)
end

local function buildBusiness(business)
    removeBusiness(business.id)
    zones[business.id] = {}

    for _, station in ipairs(business.stations) do
        local options = stationOptions(business, station)
        if options then
            for _, opt in ipairs(options) do opt.distance = Config.InteractDistance end
            local zoneId = exports.ox_target:addBoxZone({
                coords = Utils.ToVec3(station.coords),
                size = Utils.ToVec3(station.size),
                rotation = station.heading,
                debug = Config.Debug,
                options = options,
            })
            table.insert(zones[business.id], zoneId)
        end
    end

    local blip = business.blip
    if blip and blip.enabled then
        local coords = blipCoords(business)
        if coords then
            local handle = AddBlipForCoord(coords.x, coords.y, coords.z)
            SetBlipSprite(handle, blip.sprite or Config.DefaultBlip.sprite)
            SetBlipColour(handle, blip.color or Config.DefaultBlip.color)
            SetBlipScale(handle, blip.scale or Config.DefaultBlip.scale)
            SetBlipAsShortRange(handle, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentSubstringPlayerName(business.label)
            EndTextCommandSetBlipName(handle)
            blips[business.id] = handle
        end
    end
end

OnBusinessesChanged(function(changedId)
    if changedId then
        local business = ClientBusinesses[changedId]
        if business then buildBusiness(business) else removeBusiness(changedId) end
        return
    end
    for id in pairs(zones) do removeBusiness(id) end
    for id in pairs(blips) do removeBusiness(id) end
    for _, business in pairs(ClientBusinesses) do buildBusiness(business) end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for id in pairs(blips) do RemoveBlip(blips[id]) end
end)
