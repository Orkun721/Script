local pending = {} -- [src] = { token, businessId, stationId, recipeId, started, duration }
local COOK_KINDS = { cook = true }

local function hasIngredients(src, recipe)
    for item, count in pairs(recipe.ingredients) do
        local have = exports.ox_inventory:Search(src, 'count', item) or 0
        if have < count then return false, item end
    end
    return true
end

local function recipeAllowed(business, station, recipeId)
    local recipe = Config.Recipes[recipeId]
    if not recipe or recipe.station ~= station.type then return nil end
    for _, id in ipairs(business.menu) do
        if id == recipeId then return recipe end
    end
    return nil
end

lib.callback.register(EV('cook:start'), function(src, businessId, stationId, recipeId)
    if not Server.RateLimit(src, 'cookStart', 500) then return nil end
    local business, station = Server.ValidateStation(src, businessId, stationId, COOK_KINDS)
    if not business then return nil end

    local recipe = recipeAllowed(business, station, recipeId)
    if not recipe then return nil end
    if not Hooks.CanCook(src, business, recipeId) then return nil end

    local ok, missing = hasIngredients(src, recipe)
    if not ok then
        Server.Notify(src, locale('cook_missing', Utils.ItemLabel(missing)), 'error')
        return nil
    end

    local duration = math.floor(recipe.time * Utils.UpgradeValue(business, 'cookSpeed', 1.0))
    local token = ('%d-%d-%d'):format(src, GetGameTimer(), math.random(100000, 999999))

    pending[src] = {
        token = token,
        businessId = business.id,
        stationId = station.id,
        recipeId = recipeId,
        started = GetGameTimer(),
        duration = duration,
    }

    local skillCheck = recipe.skillCheck
    if Config.Cooking.disableSkillCheck then skillCheck = false end

    return { token = token, duration = duration, skillCheck = skillCheck }
end)

lib.callback.register(EV('cook:cancel'), function(src)
    pending[src] = nil
    return true
end)

lib.callback.register(EV('cook:finish'), function(src, token, success)
    local p = pending[src]
    if not p or p.token ~= token then return false end
    pending[src] = nil

    -- İstemci süreyi kısaltmaya çalıştıysa reddet (küçük gecikme payı bırak)
    if GetGameTimer() - p.started < p.duration * 0.85 then
        Logs.Send('Şüpheli pişirme', ('%s\nSüre atlatma denemesi (%s)'):format(Logs.Player(src), p.recipeId), 'danger')
        return false
    end

    local business, station = Server.ValidateStation(src, p.businessId, p.stationId, COOK_KINDS)
    if not business then return false end
    local recipe = recipeAllowed(business, station, p.recipeId)
    if not recipe then return false end

    local ok, missing = hasIngredients(src, recipe)
    if not ok then
        Server.Notify(src, locale('cook_missing', Utils.ItemLabel(missing)), 'error')
        return false
    end

    local item, count
    if success or not recipe.skillCheck or Config.Cooking.disableSkillCheck then
        item, count = recipe.output.item, recipe.output.count
        local bonus = Utils.UpgradeValue(business, 'bonusChance', 0)
        if bonus > 0 and math.random(100) <= bonus then
            count = count + 1
        end
    elseif Config.Cooking.giveBurntOnFail and recipe.burnt then
        item, count = recipe.burnt, 1
    end

    if item and not exports.ox_inventory:CanCarryItem(src, item, count) then
        Server.Notify(src, locale('inventory_full'), 'error')
        return false
    end

    for ingredient, amount in pairs(recipe.ingredients) do
        exports.ox_inventory:RemoveItem(src, ingredient, amount)
    end

    if item then
        exports.ox_inventory:AddItem(src, item, count)
    end

    local cooked = item == recipe.output.item
    if cooked then
        Server.Notify(src, locale('cook_success', count, Utils.ItemLabel(item)), 'success')
    else
        Server.Notify(src, locale('cook_failed'), 'error')
    end

    Hooks.OnCooked(src, business, p.recipeId, item, count, cooked)
    return cooked
end)

AddEventHandler('playerDropped', function()
    pending[source] = nil
end)
