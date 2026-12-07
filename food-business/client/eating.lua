Eating = {}

local eating = false
local KEY_BITE = 38  -- E
local KEY_STOP = 73  -- X

local function attachProp(cfg)
    if not cfg.prop then return nil end
    local model = lib.requestModel(cfg.prop.model, 5000)
    if not model then return nil end
    local ped = cache.ped
    local coords = GetEntityCoords(ped)
    local obj = CreateObject(model, coords.x, coords.y, coords.z + 0.2, false, false, false)
    local p, r = cfg.prop.pos, cfg.prop.rot
    AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, cfg.prop.bone), p.x, p.y, p.z, r.x, r.y, r.z, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(model)
    return obj
end

local function bite(cfg)
    local dict = lib.requestAnimDict(cfg.anim.dict, 5000)
    if dict then
        TaskPlayAnim(cache.ped, cfg.anim.dict, cfg.anim.clip, 8.0, -8.0, cfg.biteTime, cfg.anim.flag or 49, 0, false, false, false)
    end
    Wait(cfg.biteTime)
    StopAnimTask(cache.ped, cfg.anim.dict, cfg.anim.clip, 1.0)
    RemoveAnimDict(cfg.anim.dict)
end

---@param itemName string
---@param slotId number
---@param bitesLeft number
function Eating.Start(itemName, slotId, bitesLeft)
    if eating then return end
    local cfg = Config.Items[itemName]
    if not cfg then return end

    eating = true
    LocalPlayer.state.invBusy = true

    local prop = attachProp(cfg)
    local left = bitesLeft or cfg.bites
    local helpKey = cfg.type == 'drink' and 'drink_help' or 'eat_help'
    local idleSince = GetGameTimer()

    lib.showTextUI(locale(helpKey, left, cfg.bites), { position = 'left-center' })

    while eating do
        Wait(0)
        DisableControlAction(0, 24, true)
        DisableControlAction(0, 25, true)

        if IsEntityDead(cache.ped) or GetGameTimer() - idleSince > 90000 then break end

        if IsControlJustPressed(0, KEY_STOP) then break end

        if IsControlJustPressed(0, KEY_BITE) then
            bite(cfg)
            local res = lib.callback.await(EV('consume:bite'), false, slotId, itemName)
            if not res or res.left <= 0 then break end
            left = res.left
            slotId = res.slot or slotId
            idleSince = GetGameTimer()
            lib.showTextUI(locale(helpKey, left, cfg.bites), { position = 'left-center' })
        end
    end

    lib.hideTextUI()
    if prop and DoesEntityExist(prop) then DeleteEntity(prop) end
    ClearPedSecondaryTask(cache.ped)
    LocalPlayer.state.invBusy = false
    eating = false
end

--- ox_inventory item tanımında: client = { export = 'food-business.consume' }
exports('consume', function(data, slot)
    local bitesLeft = slot and slot.metadata and tonumber(slot.metadata.bites)
    CreateThread(function()
        Eating.Start(data.name, slot.slot, bitesLeft)
    end)
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() and eating then
        LocalPlayer.state.invBusy = false
        lib.hideTextUI()
    end
end)
