local HIRE_DISTANCE = 5.0

local function nearKind(src, business, kind)
    for _, station in pairs(business.stations) do
        local stype = Config.StationTypes[station.type]
        if stype and stype.kind == kind and Server.IsNear(src, station.coords) then
            return true
        end
    end
    return false
end

local function maxGrade(grades)
    local top = 0
    for _, g in ipairs(grades) do
        if g.grade > top then top = g.grade end
    end
    return top
end

local function gradeExists(grades, grade)
    for _, g in ipairs(grades) do
        if g.grade == grade then return g end
    end
end

--- Patron, bu rütbeyi atayabilir/değiştirebilir mi?
local function canManageGrade(myGrade, targetGrade, grades)
    if targetGrade < myGrade then return true end
    return myGrade == maxGrade(grades) and targetGrade <= myGrade
end

local function findEmployee(business, identifier)
    for _, e in ipairs(Bridge.GetEmployees(business.job)) do
        if e.identifier == identifier then return e end
    end
end

local function supplyList(business)
    local seen, list = {}, {}
    for _, recipeId in ipairs(business.menu) do
        local r = Config.Recipes[recipeId]
        if r then
            for item in pairs(r.ingredients) do
                local cfg = Config.Ingredients[item]
                if cfg and not seen[item] then
                    seen[item] = true
                    list[#list + 1] = { item = item, label = Utils.ItemLabel(item), price = cfg.price }
                end
            end
        end
    end
    table.sort(list, function(a, b) return a.label < b.label end)
    return list
end

local function buildData(src, business)
    local job = Bridge.GetJob(src)
    local grades = Bridge.GetJobGrades(business.job)
    local gradeLabels = {}
    for _, g in ipairs(grades) do
        gradeLabels[g.grade] = g.label
        g.salary = business.settings.salaries[tostring(g.grade)] or 0
    end

    local employees = {}
    for _, e in ipairs(Bridge.GetEmployees(business.job)) do
        employees[#employees + 1] = {
            identifier = e.identifier,
            name = e.name,
            grade = e.grade,
            gradeLabel = gradeLabels[e.grade] or tostring(e.grade),
            online = e.source ~= nil,
            onDuty = e.source ~= nil and Server.GetDutyBusiness(e.source) == business.id,
            isMe = e.source == src,
        }
    end
    table.sort(employees, function(a, b)
        if a.grade ~= b.grade then return a.grade > b.grade end
        return a.name < b.name
    end)

    local prices = {}
    for item in pairs(Utils.Sellables(business)) do
        local cfg = Config.Items[item]
        prices[#prices + 1] = {
            item = item,
            label = Utils.ItemLabel(item),
            price = Utils.ItemPrice(business, item),
            min = cfg.price.min,
            max = cfg.price.max,
            default = cfg.price.default,
        }
    end
    table.sort(prices, function(a, b) return a.label < b.label end)

    local upgrades = {}
    for id, u in pairs(Config.Upgrades) do
        local level = business.upgrades[id] or 0
        local nextLevel = u.levels[level + 1]
        upgrades[#upgrades + 1] = {
            id = id,
            label = u.label,
            description = u.description,
            icon = u.icon,
            format = u.format,
            level = level,
            maxLevel = #u.levels,
            current = level > 0 and u.levels[level].value or nil,
            nextValue = nextLevel and nextLevel.value or nil,
            nextPrice = nextLevel and nextLevel.price or nil,
        }
    end
    table.sort(upgrades, function(a, b) return a.label < b.label end)

    -- İşe alınabilecek yakındaki oyuncular
    local nearby = {}
    local myPos = GetEntityCoords(GetPlayerPed(src))
    for _, id in ipairs(GetPlayers()) do
        id = tonumber(id)
        if id ~= src then
            local ped = GetPlayerPed(id)
            if ped ~= 0 and #(GetEntityCoords(ped) - myPos) <= HIRE_DISTANCE then
                local tJob = Bridge.GetJob(id)
                if tJob and tJob.name ~= business.job then
                    nearby[#nearby + 1] = { id = id, name = Bridge.GetName(id) }
                end
            end
        end
    end

    local transactions = DB.GetTransactions(business.id, 50)

    return {
        business = {
            id = business.id,
            label = business.label,
            balance = business.balance,
            commission = business.settings.commission or 0,
            maxCommission = Config.Register.maxCommission,
        },
        me = { grade = job.grade, maxGrade = maxGrade(grades) },
        stats = DB.GetStats(business.id),
        daily = DB.GetDailySales(business.id),
        transactions = transactions,
        employees = employees,
        grades = grades,
        salary = { enabled = Config.Salary.enabled, interval = Config.Salary.interval, max = Config.Salary.max },
        prices = prices,
        supplies = supplyList(business),
        upgrades = upgrades,
        nearby = nearby,
    }
end

---------------------------------------------------------------------
-- İşlemler
---------------------------------------------------------------------

local Actions = {}

function Actions.hire(src, business, p)
    local target = tonumber(p.target)
    local grade = Utils.ToInt(p.grade)
    if not target or not grade or target == src or not GetPlayerName(target) then return false end

    local grades = Bridge.GetJobGrades(business.job)
    local me = Bridge.GetJob(src)
    if not gradeExists(grades, grade) or not canManageGrade(me.grade, grade, grades) then return false, locale('boss_grade_denied') end

    local myPos = GetEntityCoords(GetPlayerPed(src))
    if #(GetEntityCoords(GetPlayerPed(target)) - myPos) > HIRE_DISTANCE then return false, locale('player_too_far') end

    local tJob = Bridge.GetJob(target)
    if tJob and tJob.name == business.job then return false end

    Bridge.SetJob(target, business.job, grade)
    Server.Notify(target, locale('boss_hired_target', business.label), 'success')
    return true, locale('boss_hired', Bridge.GetName(target))
end

function Actions.fire(src, business, p)
    local employee = findEmployee(business, p.identifier)
    if not employee or employee.source == src then return false end
    local me = Bridge.GetJob(src)
    if employee.grade >= me.grade then
        return false, locale('boss_grade_denied')
    end
    if not Bridge.FireEmployee(employee.identifier, business.job) then return false end
    if employee.source then
        Server.SetDuty(employee.source, nil)
        Server.Notify(employee.source, locale('boss_fired_target', business.label), 'error')
    end
    return true, locale('boss_fired', employee.name)
end

function Actions.setGrade(src, business, p)
    local grade = Utils.ToInt(p.grade)
    local employee = findEmployee(business, p.identifier)
    if not employee or not grade or employee.source == src then return false end

    local me = Bridge.GetJob(src)
    local grades = Bridge.GetJobGrades(business.job)
    if not gradeExists(grades, grade) then return false end
    if employee.grade >= me.grade or not canManageGrade(me.grade, grade, grades) then
        return false, locale('boss_grade_denied')
    end
    if not Bridge.SetEmployeeGrade(employee.identifier, business.job, grade) then return false end
    return true, locale('boss_grade_changed', employee.name)
end

function Actions.setSalary(_, business, p)
    local grade = Utils.ToInt(p.grade)
    local amount = Utils.ToInt(p.amount)
    if not grade or not amount then return false end
    if not gradeExists(Bridge.GetJobGrades(business.job), grade) then return false end
    business.settings.salaries[tostring(grade)] = Utils.Clamp(amount, 0, Config.Salary.max)
    DB.SetSettings(business.id, business.settings)
    return true, locale('saved')
end

function Actions.setCommission(_, business, p)
    local value = Utils.ToInt(p.value)
    if not value then return false end
    business.settings.commission = Utils.Clamp(value, 0, Config.Register.maxCommission)
    DB.SetSettings(business.id, business.settings)
    return true, locale('saved')
end

function Actions.setPrice(_, business, p)
    local item = p.item
    local price = Utils.ToInt(p.price)
    local cfg = Config.Items[item]
    if not price or not cfg or not Utils.Sellables(business)[item] then return false end
    price = Utils.Clamp(price, cfg.price.min, cfg.price.max)
    business.prices[item] = price
    DB.SetPrice(business.id, item, price)
    BusinessService.Sync(business)
    return true, locale('saved')
end

function Actions.buySupply(src, business, p)
    local item = p.item
    local count = Utils.ToInt(p.count)
    local cfg = Config.Ingredients[item]
    if not cfg or not count or count < 1 or count > 500 then return false end

    local allowed = false
    for _, s in ipairs(supplyList(business)) do
        if s.item == item then allowed = true break end
    end
    if not allowed then return false end

    local stash = BusinessService.StockId(business)
    if not exports.ox_inventory:CanCarryItem(stash, item, count) then return false, locale('stock_full') end

    local cost = cfg.price * count
    if not Server.RemoveBalance(business, cost, 'supply', Bridge.GetName(src), ('%dx %s'):format(count, Utils.ItemLabel(item))) then
        return false, locale('business_no_money')
    end
    exports.ox_inventory:AddItem(stash, item, count)
    return true, locale('supply_bought', count, Utils.ItemLabel(item))
end

function Actions.buyUpgrade(src, business, p)
    local upgrade = Config.Upgrades[p.id]
    if not upgrade then return false end
    local level = business.upgrades[p.id] or 0
    local nextLevel = upgrade.levels[level + 1]
    if not nextLevel then return false, locale('upgrade_maxed') end

    if not Server.RemoveBalance(business, nextLevel.price, 'upgrade', Bridge.GetName(src), ('%s Lv.%d'):format(upgrade.label, level + 1)) then
        return false, locale('business_no_money')
    end
    business.upgrades[p.id] = level + 1
    DB.SetUpgrade(business.id, p.id, level + 1)
    if upgrade.effect == 'storage' then BusinessService.RegisterStashes(business) end
    BusinessService.Sync(business)
    Logs.Send('Geliştirme', ('%s\n%s -> %s Lv.%d'):format(Logs.Player(src), business.label, upgrade.label, level + 1), 'info')
    return true, locale('upgrade_bought', upgrade.label)
end

function Actions.deposit(src, business, p)
    local amount = Utils.ToInt(p.amount)
    local account = p.account == 'bank' and 'bank' or 'cash'
    if not amount or amount < 1 then return false end
    if not Bridge.RemoveMoney(src, account, amount, 'food-business-deposit') then return false, locale('not_enough_money') end
    Server.AddBalance(business, amount, 'deposit', Bridge.GetName(src), nil)
    Logs.Send('Para yatırma', ('%s\n%s: +$%d'):format(Logs.Player(src), business.label, amount), 'info')
    return true, locale('deposit_done', amount)
end

function Actions.withdraw(src, business, p)
    local amount = Utils.ToInt(p.amount)
    local account = p.account == 'bank' and 'bank' or 'cash'
    if not amount or amount < 1 then return false end
    if not Server.RemoveBalance(business, amount, 'withdraw', Bridge.GetName(src), nil) then return false, locale('business_no_money') end
    Bridge.AddMoney(src, account, amount, 'food-business-withdraw')
    Logs.Send('Para çekme', ('%s\n%s: -$%d'):format(Logs.Player(src), business.label, amount), 'warning')
    return true, locale('withdraw_done', amount)
end

lib.callback.register(EV('boss:action'), function(src, businessId, action, payload)
    local business = Server.GetBusiness(businessId)
    if not business or not Server.IsBoss(src, business) or not nearKind(src, business, 'boss') then
        return { ok = false, error = locale('no_permission') }
    end

    if action == 'getData' then
        return { ok = true, data = buildData(src, business) }
    end

    local handler = Actions[action]
    if not handler or type(payload) ~= 'table' then return { ok = false } end
    if not Server.RateLimit(src, 'boss', 400) then return { ok = false, error = locale('slow_down') } end

    local ok, result, message = pcall(handler, src, business, payload)
    if not ok then
        print(('^1[food-business] boss:%s hata: %s^7'):format(action, result))
        return { ok = false, error = locale('error_generic') }
    end

    Hooks.OnBossAction(src, business, action, payload)
    if result == false then
        return { ok = false, error = message, data = buildData(src, business) }
    end
    return { ok = true, message = message, data = buildData(src, business) }
end)
