Utils = {}

lib.locale(Config.Locale)

local RESOURCE = GetCurrentResourceName()

--- Tüm event / callback adları kaynak adıyla öneklenir: "<resource>:<ad>"
--- Örn: EV('cook:start') -> "food-business:cook:start"
function EV(name)
    return ('%s:%s'):format(RESOURCE, name)
end

function Utils.Debug(...)
    if Config.Debug then
        print(('^3[food-business]^7 %s'):format(table.concat({ ... }, ' ')))
    end
end

function Utils.Round(value, decimals)
    local m = 10 ^ (decimals or 0)
    return math.floor(value * m + 0.5) / m
end

function Utils.Clamp(value, min, max)
    if value < min then return min end
    if value > max then return max end
    return value
end

---@param value any
---@return integer?
function Utils.ToInt(value)
    value = tonumber(value)
    if not value or value ~= value or value == math.huge or value == -math.huge then return nil end
    return math.floor(value)
end

local itemCache = {}

--- Item etiketini ox_inventory'den, yoksa config'ten döndürür
function Utils.ItemLabel(name)
    if itemCache[name] then return itemCache[name] end
    local label
    local ok, data = pcall(function() return exports.ox_inventory:Items(name) end)
    if ok and data and data.label then
        label = data.label
    elseif Config.Items[name] then
        label = Config.Items[name].label
    elseif Config.Ingredients[name] then
        label = Config.Ingredients[name].label
    else
        label = name
    end
    itemCache[name] = label
    return label
end

--- Bir upgrade'in işletmedeki mevcut değerini döndürür (effect bazlı)
---@param business table
---@param effect string
---@param default number
function Utils.UpgradeValue(business, effect, default)
    local result = default
    for id, upgrade in pairs(Config.Upgrades) do
        if upgrade.effect == effect then
            local level = business.upgrades and business.upgrades[id] or 0
            if level > 0 and upgrade.levels[level] then
                result = upgrade.levels[level].value
            end
        end
    end
    return result
end

--- İşletmenin satabileceği ürünler (menüdeki tariflerin çıktıları)
---@return table<string, boolean>
function Utils.Sellables(business)
    local list = {}
    for _, recipeId in ipairs(business.menu or {}) do
        local recipe = Config.Recipes[recipeId]
        if recipe then
            local item = recipe.output.item
            local cfg = Config.Items[item]
            if cfg and cfg.sellable ~= false and cfg.price then
                list[item] = true
            end
        end
    end
    return list
end

--- Ürünün işletmedeki fiyatı (patron belirlemediyse varsayılan)
function Utils.ItemPrice(business, item)
    local cfg = Config.Items[item]
    if not cfg or not cfg.price then return 0 end
    local price = business.prices and business.prices[item]
    if not price then return cfg.price.default end
    return Utils.Clamp(price, cfg.price.min, cfg.price.max)
end

--- Bir istasyonda yapılabilecek tarifler
function Utils.StationRecipes(business, stationType)
    local list = {}
    for _, recipeId in ipairs(business.menu or {}) do
        local recipe = Config.Recipes[recipeId]
        if recipe and recipe.station == stationType then
            list[#list + 1] = recipeId
        end
    end
    return list
end

function Utils.ToVec3(t)
    if not t then return nil end
    return vec3(t.x + 0.0, t.y + 0.0, t.z + 0.0)
end
