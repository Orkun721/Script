if Bridge.name ~= 'esx' then return end

local ESX = exports.es_extended:getSharedObject()

local accounts = { cash = 'money', bank = 'bank' }

function Bridge.GetIdentifier(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    return xPlayer and xPlayer.identifier
end

function Bridge.GetName(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    return xPlayer and xPlayer.getName() or GetPlayerName(src)
end

---@return { name: string, grade: number, gradeLabel: string, isBoss: boolean }?
function Bridge.GetJob(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return nil end
    local job = xPlayer.job
    return {
        name = job.name,
        grade = tonumber(job.grade) or 0,
        gradeLabel = job.grade_label,
        isBoss = job.grade_name == 'boss',
    }
end

function Bridge.GetMoney(src, account)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return 0 end
    local acc = xPlayer.getAccount(accounts[account] or account)
    return acc and acc.money or 0
end

function Bridge.AddMoney(src, account, amount, reason)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return false end
    xPlayer.addAccountMoney(accounts[account] or account, amount, reason)
    return true
end

function Bridge.RemoveMoney(src, account, amount, reason)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return false end
    if Bridge.GetMoney(src, account) < amount then return false end
    xPlayer.removeAccountMoney(accounts[account] or account, amount, reason)
    return true
end

function Bridge.IsAdmin(src)
    if IsPlayerAceAllowed(src, Config.Admin.ace) then return true end
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return false end
    local group = xPlayer.getGroup()
    for _, g in ipairs(Config.Admin.groups) do
        if g == group then return true end
    end
    return false
end

--- Tüm joblar: { { name, label } }
function Bridge.GetJobs()
    local list = {}
    for name, job in pairs(ESX.GetJobs()) do
        list[#list + 1] = { name = name, label = job.label }
    end
    table.sort(list, function(a, b) return a.label < b.label end)
    return list
end

--- Bir job'ın rütbeleri: { { grade, label, isBoss } } (artan)
function Bridge.GetJobGrades(jobName)
    local job = ESX.GetJobs()[jobName]
    if not job then return {} end
    local list = {}
    for _, g in pairs(job.grades) do
        list[#list + 1] = { grade = tonumber(g.grade), label = g.label, isBoss = g.name == 'boss' }
    end
    table.sort(list, function(a, b) return a.grade < b.grade end)
    return list
end

function Bridge.SetJob(src, job, grade)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return false end
    xPlayer.setJob(job, grade)
    return true
end

--- Çalışan listesi: { { identifier, name, grade, source? } }
function Bridge.GetEmployees(jobName)
    local rows = MySQL.query.await('SELECT identifier, firstname, lastname, job_grade FROM users WHERE job = ?', { jobName }) or {}
    local list = {}
    for _, row in ipairs(rows) do
        local xTarget = ESX.GetPlayerFromIdentifier(row.identifier)
        list[#list + 1] = {
            identifier = row.identifier,
            name = ('%s %s'):format(row.firstname or '', row.lastname or ''),
            grade = tonumber(row.job_grade) or 0,
            source = xTarget and xTarget.source or nil,
        }
    end
    return list
end

function Bridge.SetEmployeeGrade(identifier, jobName, grade)
    local xTarget = ESX.GetPlayerFromIdentifier(identifier)
    if xTarget then
        xTarget.setJob(jobName, grade)
        return true
    end
    return MySQL.update.await('UPDATE users SET job = ?, job_grade = ? WHERE identifier = ?', { jobName, grade, identifier }) > 0
end

function Bridge.FireEmployee(identifier, jobName)
    local xTarget = ESX.GetPlayerFromIdentifier(identifier)
    if xTarget then
        if xTarget.job.name ~= jobName then return false end
        xTarget.setJob('unemployed', 0)
        return true
    end
    return MySQL.update.await('UPDATE users SET job = ?, job_grade = 0 WHERE identifier = ? AND job = ?', { 'unemployed', identifier, jobName }) > 0
end

--- Açlık / susuzluk / stres (0-100 ölçeği)
function Bridge.AddNeeds(src, hunger, thirst, stress)
    local factor = 10000 -- esx_status 0-1000000
    if hunger and hunger ~= 0 then
        TriggerClientEvent(hunger > 0 and 'esx_status:add' or 'esx_status:remove', src, 'hunger', math.abs(hunger) * factor)
    end
    if thirst and thirst ~= 0 then
        TriggerClientEvent(thirst > 0 and 'esx_status:add' or 'esx_status:remove', src, 'thirst', math.abs(thirst) * factor)
    end
    if stress and stress ~= 0 and GetResourceState('esx_status') == 'started' then
        TriggerClientEvent(stress > 0 and 'esx_status:remove' or 'esx_status:add', src, 'stress', math.abs(stress) * factor)
    end
end

function Bridge.SetDuty(_, _) end

function Bridge.GetPlayers()
    local list = {}
    for _, xPlayer in pairs(ESX.GetExtendedPlayers()) do
        list[#list + 1] = xPlayer.source
    end
    return list
end
