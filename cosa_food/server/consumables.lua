local lastBite = {} -- [src] = GetGameTimer()

local function share(total, bites)
    if not total or total == 0 then return 0 end
    return total / bites
end

lib.callback.register(EV('consume:bite'), function(src, slotId, itemName)
    local cfg = Config.Items[itemName]
    if not cfg then return nil end

    local now = GetGameTimer()
    if lastBite[src] and now - lastBite[src] < (cfg.biteTime or 2000) * 0.8 then return nil end
    lastBite[src] = now

    local slot = exports.ox_inventory:GetSlot(src, slotId)
    if not slot or slot.name ~= itemName then return nil end

    local metadata = slot.metadata or {}
    local bites = tonumber(metadata.bites) or cfg.bites
    if bites <= 0 then return nil end

    Bridge.AddNeeds(src, share(cfg.hunger, cfg.bites), share(cfg.thirst, cfg.bites), share(cfg.stress, cfg.bites))

    local left = bites - 1
    Hooks.OnConsume(src, itemName, left)

    if left <= 0 then
        exports.ox_inventory:RemoveItem(src, itemName, 1, nil, slotId)
        return { left = 0 }
    end

    local newMeta = {}
    for k, v in pairs(metadata) do newMeta[k] = v end
    newMeta.bites = left
    newMeta.description = locale(cfg.type == 'drink' and 'sips_left' or 'bites_left', left, cfg.bites)

    if slot.count > 1 then
        -- Yığından bir tanesini ayır, yarım yenmiş olarak ayrı slota koy
        exports.ox_inventory:RemoveItem(src, itemName, 1, nil, slotId)
        exports.ox_inventory:AddItem(src, itemName, 1, newMeta)
        local newSlot = exports.ox_inventory:GetSlotIdWithItem(src, itemName, { bites = left }, false)
        return { left = left, slot = newSlot }
    end

    exports.ox_inventory:SetMetadata(src, slotId, newMeta)
    return { left = left, slot = slotId }
end)

AddEventHandler('playerDropped', function()
    lastBite[source] = nil
end)
