if Bridge.name ~= 'qb' and Bridge.name ~= 'qbx' then return end

-- Qbox, QBCore event'lerini ve PlayerData yapısını korur; tek dosya ikisine de yeter.

local function getPlayerData()
    if Bridge.name == 'qbx' then
        return exports.qbx_core:GetPlayerData()
    end
    return exports['qb-core']:GetCoreObject().Functions.GetPlayerData()
end

local function normalize(job)
    if not job or not job.grade then return nil end
    return {
        name = job.name,
        grade = tonumber(job.grade.level) or 0,
        isBoss = job.isboss == true,
    }
end

function Bridge.GetJob()
    local data = getPlayerData()
    return normalize(data and data.job)
end

function Bridge.IsLoaded()
    return LocalPlayer.state.isLoggedIn == true
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    Bridge.TriggerLoaded(Bridge.GetJob())
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(job)
    Bridge.TriggerJobUpdate(normalize(job))
end)
