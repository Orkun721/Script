---@type table<number, table>
ClientBusinesses = {}
PlayerJob = nil
DutyBusiness = nil

local loadedListeners = {}

--- Diğer client dosyalarının "işletmeler yüklendi/değişti" anına bağlanması için
function OnBusinessesChanged(fn)
    loadedListeners[#loadedListeners + 1] = fn
end

local function emitChanged(id)
    for _, fn in ipairs(loadedListeners) do
        local ok, err = pcall(fn, id)
        if not ok then print(('^1[food-business] %s^7'):format(err)) end
    end
end

local function loadBusinesses()
    local list = lib.callback.await(EV('businesses:get'), false) or {}
    ClientBusinesses = {}
    for _, b in ipairs(list) do
        ClientBusinesses[b.id] = b
    end
    emitChanged(nil)
end

---------------------------------------------------------------------
-- Bridge -> client
---------------------------------------------------------------------

function Bridge.TriggerLoaded(job)
    PlayerJob = job
    loadBusinesses()
end

function Bridge.TriggerJobUpdate(job)
    PlayerJob = job
    if DutyBusiness then
        local b = ClientBusinesses[DutyBusiness]
        if not b or not job or b.job ~= job.name then DutyBusiness = nil end
    end
end

---------------------------------------------------------------------
-- Yardımcılar
---------------------------------------------------------------------

function IsEmployeeOf(business)
    return PlayerJob ~= nil and business ~= nil and PlayerJob.name == business.job
end

function IsBossOf(business)
    if not IsEmployeeOf(business) then return false end
    if PlayerJob.isBoss then return true end
    return business.bossGrade ~= nil and PlayerJob.grade >= business.bossGrade
end

function IsOnDutyAt(business)
    if not Config.RequireDuty then return true end
    return DutyBusiness == business.id
end

function Notify(description, nType)
    lib.notify({ title = locale('notify_title'), description = description, type = nType or 'inform' })
end

function GetStation(business, stationId)
    for _, s in ipairs(business.stations) do
        if s.id == stationId then return s end
    end
end

---------------------------------------------------------------------
-- Sunucu event'leri
---------------------------------------------------------------------

RegisterNetEvent(EV('client:businessUpdated'), function(business)
    ClientBusinesses[business.id] = business
    emitChanged(business.id)
end)

RegisterNetEvent(EV('client:businessRemoved'), function(id)
    ClientBusinesses[id] = nil
    if DutyBusiness == id then DutyBusiness = nil end
    emitChanged(id)
end)

RegisterNetEvent(EV('client:businessesReloaded'), function()
    if Bridge.IsLoaded() then loadBusinesses() end
end)

RegisterNetEvent(EV('client:duty'), function(businessId)
    DutyBusiness = businessId
end)

---------------------------------------------------------------------
-- Başlangıç (resource restart)
---------------------------------------------------------------------

CreateThread(function()
    while not Bridge.IsLoaded() do Wait(500) end
    PlayerJob = Bridge.GetJob()
    loadBusinesses()
end)
