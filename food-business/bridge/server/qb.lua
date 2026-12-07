if Bridge.name ~= 'qb' then return end

local QBCore = exports['qb-core']:GetCoreObject()

local function getPlayer(src)
    return QBCore.Functions.GetPlayer(src)
end

function Bridge.GetIdentifier(src)
    local p = getPlayer(src)
    return p and p.PlayerData.citizenid
end

function Bridge.GetName(src)
    local p = getPlayer(src)
    if not p then return GetPlayerName(src) end
    local c = p.PlayerData.charinfo
    return ('%s %s'):format(c.firstname, c.lastname)
end

function Bridge.GetJob(src)
    local p = getPlayer(src)
    if not p then return nil end
    local job = p.PlayerData.job
    return {
        name = job.name,
        grade = tonumber(job.grade.level) or 0,
        gradeLabel = job.grade.name,
        isBoss = job.isboss == true,
    }
end

function Bridge.GetMoney(src, account)
    local p = getPlayer(src)
    return p and p.PlayerData.money[account] or 0
end

function Bridge.AddMoney(src, account, amount, reason)
    local p = getPlayer(src)
    if not p then return false end
    return p.Functions.AddMoney(account, amount, reason) ~= false
end

function Bridge.RemoveMoney(src, account, amount, reason)
    local p = getPlayer(src)
    if not p then return false end
    if (p.PlayerData.money[account] or 0) < amount then return false end
    return p.Functions.RemoveMoney(account, amount, reason) ~= false
end

function Bridge.IsAdmin(src)
    if IsPlayerAceAllowed(src, Config.Admin.ace) then return true end
    for _, g in ipairs(Config.Admin.groups) do
        if QBCore.Functions.HasPermission(src, g) then return true end
    end
    return false
end

function Bridge.GetJobs()
    local list = {}
    for name, job in pairs(QBCore.Shared.Jobs) do
        list[#list + 1] = { name = name, label = job.label }
    end
    table.sort(list, function(a, b) return a.label < b.label end)
    return list
end

function Bridge.GetJobGrades(jobName)
    local job = QBCore.Shared.Jobs[jobName]
    if not job then return {} end
    local list = {}
    for level, g in pairs(job.grades) do
        list[#list + 1] = { grade = tonumber(level), label = g.name, isBoss = g.isboss == true }
    end
    table.sort(list, function(a, b) return a.grade < b.grade end)
    return list
end

function Bridge.SetJob(src, job, grade)
    local p = getPlayer(src)
    if not p then return false end
    return p.Functions.SetJob(job, grade)
end

local function buildOfflineJob(jobName, grade)
    local job = QBCore.Shared.Jobs[jobName]
    if not job then return nil end
    local g = job.grades[tostring(grade)] or job.grades[grade]
    if not g then return nil end
    return {
        name = jobName,
        label = job.label,
        payment = g.payment or 0,
        onduty = false,
        isboss = g.isboss == true,
        type = job.type,
        grade = { name = g.name, level = grade },
    }
end

function Bridge.GetEmployees(jobName)
    local rows = MySQL.query.await('SELECT citizenid, charinfo, job FROM players WHERE job LIKE ?', { ('%%"name":"%s"%%'):format(jobName) }) or {}
    local list = {}
    for _, row in ipairs(rows) do
        local job = json.decode(row.job or '{}') or {}
        if job.name == jobName then
            local charinfo = json.decode(row.charinfo or '{}') or {}
            local online = QBCore.Functions.GetPlayerByCitizenId(row.citizenid)
            list[#list + 1] = {
                identifier = row.citizenid,
                name = ('%s %s'):format(charinfo.firstname or '', charinfo.lastname or ''),
                grade = tonumber(job.grade and job.grade.level) or 0,
                source = online and online.PlayerData.source or nil,
            }
        end
    end
    return list
end

function Bridge.SetEmployeeGrade(identifier, jobName, grade)
    local online = QBCore.Functions.GetPlayerByCitizenId(identifier)
    if online then
        return online.Functions.SetJob(jobName, grade)
    end
    local job = buildOfflineJob(jobName, grade)
    if not job then return false end
    return MySQL.update.await('UPDATE players SET job = ? WHERE citizenid = ?', { json.encode(job), identifier }) > 0
end

function Bridge.FireEmployee(identifier, jobName)
    local online = QBCore.Functions.GetPlayerByCitizenId(identifier)
    if online then
        if online.PlayerData.job.name ~= jobName then return false end
        return online.Functions.SetJob('unemployed', 0)
    end
    local job = buildOfflineJob('unemployed', 0)
    if not job then return false end
    return MySQL.update.await('UPDATE players SET job = ? WHERE citizenid = ? AND job LIKE ?',
        { json.encode(job), identifier, ('%%"name":"%s"%%'):format(jobName) }) > 0
end

function Bridge.AddNeeds(src, hunger, thirst, stress)
    local p = getPlayer(src)
    if not p then return end
    local meta = p.PlayerData.metadata
    local newHunger = Utils.Clamp((meta.hunger or 100) + (hunger or 0), 0, 100)
    local newThirst = Utils.Clamp((meta.thirst or 100) + (thirst or 0), 0, 100)
    p.Functions.SetMetaData('hunger', newHunger)
    p.Functions.SetMetaData('thirst', newThirst)
    TriggerClientEvent('hud:client:UpdateNeeds', src, newHunger, newThirst)
    if stress and stress ~= 0 then
        local newStress = Utils.Clamp((meta.stress or 0) - stress, 0, 100)
        p.Functions.SetMetaData('stress', newStress)
        TriggerClientEvent('hud:client:UpdateStress', src, newStress)
    end
end

function Bridge.SetDuty(src, state)
    if not Config.SyncFrameworkDuty then return end
    local p = getPlayer(src)
    if p then p.Functions.SetJobDuty(state) end
end

function Bridge.GetPlayers()
    return QBCore.Functions.GetPlayers()
end
