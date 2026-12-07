if Bridge.name ~= 'esx' then return end

local ESX = exports.es_extended:getSharedObject()

local function normalize(job)
    if not job then return nil end
    return {
        name = job.name,
        grade = tonumber(job.grade) or 0,
        isBoss = job.grade_name == 'boss',
    }
end

function Bridge.GetJob()
    local data = ESX.GetPlayerData()
    return normalize(data and data.job)
end

function Bridge.IsLoaded()
    return ESX.IsPlayerLoaded()
end

RegisterNetEvent('esx:playerLoaded', function(xPlayer)
    Bridge.TriggerLoaded(normalize(xPlayer.job))
end)

RegisterNetEvent('esx:setJob', function(job)
    Bridge.TriggerJobUpdate(normalize(job))
end)
