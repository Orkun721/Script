Cooking = {}

local busy = false
local current = nil -- { businessId, stationId }

local function countItems(names)
    if #names == 0 then return {} end
    local result = exports.ox_inventory:Search('count', names)
    if type(result) == 'number' then return { [names[1]] = result } end
    return result or {}
end

local function buildData(business, station)
    local stype = Config.StationTypes[station.type]
    local recipeIds = Utils.StationRecipes(business, station.type)
    local speed = Utils.UpgradeValue(business, 'cookSpeed', 1.0)

    local names, seen = {}, {}
    for _, id in ipairs(recipeIds) do
        for item in pairs(Config.Recipes[id].ingredients) do
            if not seen[item] then
                seen[item] = true
                names[#names + 1] = item
            end
        end
    end
    local counts = countItems(names)

    local recipes, usedCategories = {}, {}
    for _, id in ipairs(recipeIds) do
        local r = Config.Recipes[id]
        local ingredients = {}
        for item, count in pairs(r.ingredients) do
            ingredients[#ingredients + 1] = { item = item, label = Utils.ItemLabel(item), count = count, have = counts[item] or 0 }
        end
        table.sort(ingredients, function(a, b) return a.label < b.label end)
        recipes[#recipes + 1] = {
            id = id,
            item = r.output.item,
            label = Utils.ItemLabel(r.output.item),
            outputCount = r.output.count,
            category = r.category,
            time = math.floor(r.time * speed),
            skillCheck = r.skillCheck ~= false and not Config.Cooking.disableSkillCheck,
            ingredients = ingredients,
        }
        usedCategories[r.category] = true
    end
    table.sort(recipes, function(a, b) return a.label < b.label end)

    local categories = {}
    for id in pairs(usedCategories) do
        local c = Config.Categories[id] or { label = id, icon = 'utensils', order = 99 }
        categories[#categories + 1] = { id = id, label = c.label, icon = c.icon, order = c.order or 99 }
    end
    table.sort(categories, function(a, b) return a.order < b.order end)

    return {
        business = { id = business.id, label = business.label },
        station = { id = station.id, type = station.type, label = stype.label },
        categories = categories,
        recipes = recipes,
        maxAmount = Config.Cooking.maxAmount,
    }
end

function Cooking.Open(businessId, stationId)
    if busy then return end
    local business = ClientBusinesses[businessId]
    local station = business and GetStation(business, stationId)
    if not station then return end
    current = { businessId = businessId, stationId = stationId }
    NUI.Open('cook', buildData(business, station))
end

local function cookOne(business, station, recipeId)
    local stype = Config.StationTypes[station.type]
    local res = lib.callback.await(EV('cook:start'), false, business.id, station.id, recipeId)
    if not res then return false end

    local completed = lib.progressCircle({
        duration = res.duration,
        label = locale('cooking_progress', Utils.ItemLabel(Config.Recipes[recipeId].output.item)),
        position = 'bottom',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = stype.anim and { dict = stype.anim.dict, clip = stype.anim.clip, flag = stype.anim.flag } or nil,
        prop = stype.prop and { model = stype.prop.model, bone = stype.prop.bone, pos = stype.prop.pos, rot = stype.prop.rot } or nil,
    })

    if not completed then
        lib.callback.await(EV('cook:cancel'), false)
        return false
    end

    local success = true
    if res.skillCheck then
        success = lib.skillCheck(res.skillCheck, { 'e' })
    end

    lib.callback.await(EV('cook:finish'), false, res.token, success)
    return true
end

RegisterNUICallback('cook:start', function(body, cb)
    cb(true)
    if busy or not current then return end
    local business = ClientBusinesses[current.businessId]
    local station = business and GetStation(business, current.stationId)
    if not station then return end

    local amount = Utils.Clamp(Utils.ToInt(body.amount) or 1, 1, Config.Cooking.maxAmount)
    NUI.Close()

    busy = true
    for _ = 1, amount do
        if not cookOne(business, station, body.recipeId) then break end
        Wait(250)
    end
    busy = false
end)
