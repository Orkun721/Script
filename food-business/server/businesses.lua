BusinessService = {}

local function stockId(business) return ('food_stock_%d'):format(business.id) end
local function trayId(station) return ('food_tray_%d'):format(station.id) end

BusinessService.StockId = stockId
BusinessService.TrayId = trayId

--- Client'a gönderilecek (hassas veri içermeyen) işletme verisi
function BusinessService.Public(business)
    local stations = {}
    for id, s in pairs(business.stations) do
        stations[#stations + 1] = {
            id = id,
            type = s.type,
            coords = s.coords,
            heading = s.heading,
            size = s.size,
        }
    end
    return {
        id = business.id,
        name = business.name,
        label = business.label,
        job = business.job,
        blip = business.blip,
        menu = business.menu,
        prices = business.prices,
        upgrades = business.upgrades,
        stations = stations,
        bossGrade = business.settings.bossGrade,
    }
end

function BusinessService.RegisterStashes(business)
    local multiplier = Utils.UpgradeValue(business, 'storage', 1.0)
    exports.ox_inventory:RegisterStash(
        stockId(business),
        locale('stash_label', business.label),
        math.floor(Config.Stash.slots * multiplier),
        math.floor(Config.Stash.weight * multiplier),
        false,
        { [business.job] = 0 }
    )
    for _, station in pairs(business.stations) do
        if station.type == 'tray' then
            exports.ox_inventory:RegisterStash(trayId(station), locale('tray_label', business.label), Config.Tray.slots, Config.Tray.weight)
        end
    end
end

--- İşletme değişikliğini tüm oyunculara gönder
function BusinessService.Sync(business)
    TriggerClientEvent(EV('client:businessUpdated'), -1, BusinessService.Public(business))
end

function BusinessService.SyncRemoved(id)
    TriggerClientEvent(EV('client:businessRemoved'), -1, id)
end

lib.callback.register(EV('businesses:get'), function()
    local list = {}
    for _, business in pairs(Businesses) do
        list[#list + 1] = BusinessService.Public(business)
    end
    return list
end)

MySQL.ready(function()
    DB.EnsureTables()
    Businesses = DB.LoadAll()

    local count = 0
    for _, business in pairs(Businesses) do
        business.settings.salaries = business.settings.salaries or {}
        business.settings.commission = business.settings.commission or Config.Register.defaultCommission
        BusinessService.RegisterStashes(business)
        count = count + 1
    end

    print(('^2[food-business]^7 %d işletme yüklendi (framework: %s)'):format(count, Bridge.name or 'yok'))
    TriggerClientEvent(EV('client:businessesReloaded'), -1)
end)
