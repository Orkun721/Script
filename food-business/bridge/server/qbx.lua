if Bridge.name ~= 'qbx' then return end

local qbx = exports.qbx_core

local function getPlayer(src)
    return qbx:GetPlayer(src)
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
        if IsPlayerAceAllowed(src, ('group.%s'):format(g)) then return true end
    end
    return false
end

function Bridge.GetJobs()
    local list = {}
    for name, job in pairs(qbx:GetJobs()) do
        list[#list + 1] = { name = name, label = job.label }
    end
    table.sort(list, function(a, b) return a.label < b.label end)
    return list
end

function Bridge.GetJobGrades(jobName)
    local job = qbx:GetJob(jobName)
    if not job then return {} end
    local list = {}
    for level, g in pairs(job.grades) do
        list[#list + 1] = { grade = tonumber(level), label = g.name, isBoss = g.isboss == true }
    end
    table.sort(list, function(a, b) return a.grade < b.grade end)
    return list
end

function Bridge.SetJob(src, job, grade)
    local cid = Bridge.GetIdentifier(src)
    if not cid then return false end
    qbx:AddPlayerToJob(cid, job, grade)
    qbx:SetPlayerPrimaryJob(cid, job)
    return true
end

function Bridge.GetEmployees(jobName)
    local members = qbx:GetGroupMembers(jobName, 'job') or {}
    if #members == 0 then return {} end

    local ids = {}
    for i, m in ipairs(members) do ids[i] = m.citizenid end
    local rows = MySQL.query.await('SELECT citizenid, charinfo FROM players WHERE citizenid IN (?)', { ids }) or {}
    local names = {}
    for _, row in ipairs(rows) do
        local c = json.decode(row.charinfo or '{}') or {}
        names[row.citizenid] = ('%s %s'):format(c.firstname or '', c.lastname or '')
    end

    local list = {}
    for _, m in ipairs(members) do
        local online = qbx:GetPlayerByCitizenId(m.citizenid)
        list[#list + 1] = {
            identifier = m.citizenid,
            name = names[m.citizenid] or m.citizenid,
            grade = tonumber(m.grade) or 0,
            source = online and online.PlayerData.source or nil,
        }
    end
    return list
end

function Bridge.SetEmployeeGrade(identifier, jobName, grade)
    local ok = pcall(function() qbx:AddPlayerToJob(identifier, jobName, grade) end)
    return ok
end

function Bridge.FireEmployee(identifier, jobName)
    local ok = pcall(function() qbx:RemovePlayerFromJob(identifier, jobName) end)
    return ok
end

function Bridge.AddNeeds(src, hunger, thirst, stress)
    local p = getPlayer(src)
    if not p then return end
    local meta = p.PlayerData.metadata
    local newHunger = Utils.Clamp((meta.hunger or 100) + (hunger or 0), 0, 100)
    local newThirst = Utils.Clamp((meta.thirst or 100) + (thirst or 0), 0, 100)
    p.Functions.SetMetaData('hunger', newHunger)
    p.Functions.SetMetaData('thirst', newThirst)
    if stress and stress ~= 0 then
        p.Functions.SetMetaData('stress', Utils.Clamp((meta.stress or 0) - stress, 0, 100))
    end
end

function Bridge.SetDuty(src, state)
    if not Config.SyncFrameworkDuty then return end
    local p = getPlayer(src)
    if p then p.Functions.SetJobDuty(state) end
end

function Bridge.GetPlayers()
    local list = {}
    for src in pairs(qbx:GetQBPlayers()) do
        list[#list + 1] = src
    end
    return list
end
