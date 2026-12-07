local KINDS = { packaging = true }

lib.callback.register(EV('package:create'), function(src, businessId, stationId, items)
    if not Server.RateLimit(src, 'package', Config.Packaging.time * 0.8) then return false end
    local business = Server.ValidateStation(src, businessId, stationId, KINDS)
    if not business or type(items) ~= 'table' then return false end

    local sellables = Utils.Sellables(business)
    local total, contents = 0, {}

    for item, count in pairs(items) do
        count = Utils.ToInt(count)
        if not sellables[item] or not count or count < 1 then return false end
        if Server.CountFresh(src, item) < count then
            Server.Notify(src, locale('package_missing', Utils.ItemLabel(item)), 'error')
            return false
        end
        total = total + count
        contents[#contents + 1] = { name = item, count = count, label = Utils.ItemLabel(item) }
    end

    if total < 1 or total > Config.Packaging.maxItems then return false end

    local lines = {}
    for _, c in ipairs(contents) do lines[#lines + 1] = ('%dx %s'):format(c.count, c.label) end

    local metadata = {
        label = locale('bag_label', business.label),
        description = table.concat(lines, ', '),
        contents = contents,
        business = business.id,
    }

    for _, c in ipairs(contents) do
        Server.RemoveFresh(src, c.name, c.count)
    end

    if not exports.ox_inventory:AddItem(src, Config.Packaging.item, 1, metadata) then
        -- Geri ver
        for _, c in ipairs(contents) do exports.ox_inventory:AddItem(src, c.name, c.count) end
        Server.Notify(src, locale('inventory_full'), 'error')
        return false
    end

    Server.Notify(src, locale('package_success'), 'success')
    return true
end)

lib.callback.register(EV('package:open'), function(src, slotId)
    if not Server.RateLimit(src, 'packageOpen', 1000) then return false end
    local slot = exports.ox_inventory:GetSlot(src, slotId)
    if not slot or slot.name ~= Config.Packaging.item then return false end

    local contents = slot.metadata and slot.metadata.contents
    if type(contents) ~= 'table' or #contents == 0 then
        exports.ox_inventory:RemoveItem(src, slot.name, 1, nil, slotId)
        return true
    end

    for _, c in ipairs(contents) do
        if not exports.ox_inventory:CanCarryItem(src, c.name, c.count) then
            Server.Notify(src, locale('inventory_full'), 'error')
            return false
        end
    end

    if not exports.ox_inventory:RemoveItem(src, slot.name, 1, nil, slotId) then return false end
    for _, c in ipairs(contents) do
        exports.ox_inventory:AddItem(src, c.name, c.count)
    end
    Server.Notify(src, locale('bag_opened'), 'success')
    return true
end)
