local function isVec(t)
    return type(t) == 'table' and tonumber(t.x) and tonumber(t.y) and tonumber(t.z)
end

local function toVecTable(t, round)
    round = round or 3
    return { x = Utils.Round(tonumber(t.x), round), y = Utils.Round(tonumber(t.y), round), z = Utils.Round(tonumber(t.z), round) }
end

local function jobExists(name)
    for _, job in ipairs(Bridge.GetJobs()) do
        if job.name == name then return true end
    end
    return false
end

local function adminView(business)
    local data = BusinessService.Public(business)
    data.balance = business.balance
    data.preset = business.preset
    return data
end

local function staticData()
    local recipes = {}
    for id, r in pairs(Config.Recipes) do
        recipes[#recipes + 1] = {
            id = id,
            label = Utils.ItemLabel(r.output.item),
            item = r.output.item,
            category = r.category,
            station = r.station,
        }
    end
    table.sort(recipes, function(a, b) return a.label < b.label end)

    local stationTypes = {}
    for id, s in pairs(Config.StationTypes) do
        stationTypes[#stationTypes + 1] = { id = id, label = s.label, kind = s.kind, icon = s.uiIcon, size = { x = s.size.x, y = s.size.y, z = s.size.z } }
    end
    table.sort(stationTypes, function(a, b) return a.label < b.label end)

    local presets = {}
    for id, p in pairs(Config.Presets) do
        presets[#presets + 1] = { id = id, label = p.label, recipes = p.recipes, blip = p.blip }
    end
    table.sort(presets, function(a, b) return a.label < b.label end)

    local categories = {}
    for id, c in pairs(Config.Categories) do
        categories[#categories + 1] = { id = id, label = c.label, icon = c.icon, order = c.order or 99 }
    end
    table.sort(categories, function(a, b) return a.order < b.order end)

    return {
        jobs = Bridge.GetJobs(),
        recipes = recipes,
        stationTypes = stationTypes,
        presets = presets,
        categories = categories,
    }
end

local function getData()
    local list = {}
    for _, business in pairs(Businesses) do
        list[#list + 1] = adminView(business)
    end
    table.sort(list, function(a, b) return a.id < b.id end)
    local data = staticData()
    data.businesses = list
    return data
end

local Actions = {}

function Actions.getData()
    return getData()
end

function Actions.saveBusiness(src, p)
    if type(p) ~= 'table' then return false end
    local name = tostring(p.name or ''):lower()
    local label = tostring(p.label or '')
    if not name:match('^[%w_%-]+$') or #name > 50 then return false, locale('admin_invalid_name') end
    if #label < 2 or #label > 100 then return false, locale('admin_invalid_label') end
    if not jobExists(p.job) then return false, locale('admin_invalid_job') end

    local preset = Config.Presets[p.preset] and p.preset or 'custom'

    local menu = {}
    if type(p.menu) == 'table' then
        for _, recipeId in ipairs(p.menu) do
            if Config.Recipes[recipeId] then menu[#menu + 1] = recipeId end
        end
    end

    local blip = { enabled = false }
    if type(p.blip) == 'table' then
        blip = {
            enabled = p.blip.enabled == true,
            sprite = Utils.ToInt(p.blip.sprite) or Config.DefaultBlip.sprite,
            color = Utils.ToInt(p.blip.color) or Config.DefaultBlip.color,
            scale = Utils.Clamp(tonumber(p.blip.scale) or Config.DefaultBlip.scale, 0.3, 2.0),
            coords = isVec(p.blip.coords) and toVecTable(p.blip.coords) or nil,
        }
    end

    for _, b in pairs(Businesses) do
        if b.name == name and b.id ~= tonumber(p.id) then return false, locale('admin_name_taken') end
    end

    local data = { name = name, label = label, job = p.job, preset = preset, menu = menu, blip = blip }
    local business = p.id and Server.GetBusiness(p.id)

    if business then
        DB.UpdateBusiness(business.id, data)
        local jobChanged = business.job ~= data.job
        for k, v in pairs(data) do business[k] = v end
        if jobChanged then BusinessService.RegisterStashes(business) end
    else
        data.settings = { salaries = {}, commission = Config.Register.defaultCommission }
        local id = DB.CreateBusiness(data)
        if not id then return false end
        business = {
            id = id, name = name, label = label, job = data.job, preset = preset, menu = menu, blip = blip,
            settings = data.settings, balance = 0, stations = {}, prices = {}, upgrades = {},
        }
        Businesses[id] = business
        BusinessService.RegisterStashes(business)
    end

    BusinessService.Sync(business)
    Logs.Send('İşletme kaydedildi', ('%s\n**%s** (%s) - job: %s'):format(Logs.Player(src), label, name, data.job), 'info')
    return true, business.id
end

function Actions.deleteBusiness(src, p)
    local business = Server.GetBusiness(p and p.id)
    if not business then return false end
    DB.DeleteBusiness(business.id)
    Businesses[business.id] = nil
    BusinessService.SyncRemoved(business.id)
    Logs.Send('İşletme silindi', ('%s\n**%s** (#%d)'):format(Logs.Player(src), business.label, business.id), 'danger')
    return true
end

local function validateStationPayload(p)
    if type(p) ~= 'table' or not isVec(p.coords) then return nil end
    local size = isVec(p.size) and p.size or { x = 1, y = 1, z = 1 }
    return {
        coords = toVecTable(p.coords),
        heading = Utils.Round((tonumber(p.heading) or 0) % 360, 2),
        size = {
            x = Utils.Clamp(Utils.Round(tonumber(size.x), 2), 0.3, 6.0),
            y = Utils.Clamp(Utils.Round(tonumber(size.y), 2), 0.3, 6.0),
            z = Utils.Clamp(Utils.Round(tonumber(size.z), 2), 0.3, 6.0),
        },
    }
end

function Actions.addStation(src, p)
    local business = Server.GetBusiness(p and p.businessId)
    if not business or not Config.StationTypes[p.type] then return false end
    local v = validateStationPayload(p)
    if not v then return false end
    if not Server.IsNear(src, v.coords, 30.0) then return false, locale('admin_too_far') end

    local id = DB.AddStation(business.id, p.type, v.coords, v.heading, v.size, {})
    if not id then return false end
    local station = { id = id, businessId = business.id, type = p.type, coords = v.coords, heading = v.heading, size = v.size, data = {} }
    business.stations[id] = station
    if p.type == 'tray' then
        exports.ox_inventory:RegisterStash(BusinessService.TrayId(station), locale('tray_label', business.label), Config.Tray.slots, Config.Tray.weight)
    end
    BusinessService.Sync(business)
    return true, id
end

function Actions.updateStation(src, p)
    local business = Server.GetBusiness(p and p.businessId)
    local station = Server.GetStation(business, p and p.stationId)
    if not station then return false end
    local v = validateStationPayload(p)
    if not v then return false end
    if not Server.IsNear(src, v.coords, 30.0) then return false, locale('admin_too_far') end

    DB.UpdateStation(station.id, v.coords, v.heading, v.size)
    station.coords, station.heading, station.size = v.coords, v.heading, v.size
    BusinessService.Sync(business)
    return true
end

function Actions.deleteStation(_, p)
    local business = Server.GetBusiness(p and p.businessId)
    local station = Server.GetStation(business, p and p.stationId)
    if not station then return false end
    DB.DeleteStation(station.id)
    business.stations[station.id] = nil
    BusinessService.Sync(business)
    return true
end

function Actions.setBalance(src, p)
    local business = Server.GetBusiness(p and p.id)
    local amount = Utils.ToInt(p and p.balance)
    if not business or not amount or amount < 0 then return false end
    local diff = amount - business.balance
    business.balance = amount
    DB.SetBalance(business.id, amount)
    DB.AddTransaction(business.id, 'admin', diff, Bridge.GetName(src), 'admin')
    Logs.Send('Admin bakiye değişikliği', ('%s\n**%s** bakiyesi: $%d'):format(Logs.Player(src), business.label, amount), 'warning')
    return true
end

lib.callback.register(EV('admin:action'), function(src, action, payload)
    if not Bridge.IsAdmin(src) then return { ok = false, error = locale('no_permission') } end
    local handler = Actions[action]
    if not handler then return { ok = false } end

    local ok, result, extra = pcall(handler, src, payload)
    if not ok then
        print(('^1[food-business] admin:%s hata: %s^7'):format(action, result))
        return { ok = false, error = locale('error_generic') }
    end
    if action == 'getData' then
        return { ok = true, data = result }
    end
    if result == false then
        return { ok = false, error = extra or locale('error_generic') }
    end
    return { ok = true, id = extra, data = getData() }
end)

lib.addCommand(Config.Admin.command, { help = locale('admin_command_help') }, function(src)
    if src == 0 then return end
    if not Bridge.IsAdmin(src) then
        Server.Notify(src, locale('no_permission'), 'error')
        return
    end
    TriggerClientEvent(EV('client:openCreator'), src)
end)
