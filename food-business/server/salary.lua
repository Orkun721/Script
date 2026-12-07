if not Config.Salary.enabled then return end

CreateThread(function()
    while true do
        Wait(Config.Salary.interval * 60000)

        for _, src in ipairs(Bridge.GetPlayers()) do
            local job = Bridge.GetJob(src)
            if job then
                for _, business in pairs(Businesses) do
                    if business.job == job.name then
                        local onDuty = Server.GetDutyBusiness(src) == business.id
                        if onDuty or not Config.Salary.onlyOnDuty then
                            local amount = business.settings.salaries[tostring(job.grade)] or 0
                            if amount > 0 then
                                if Server.RemoveBalance(business, amount, 'salary', Bridge.GetName(src), nil) then
                                    Bridge.AddMoney(src, 'bank', amount, 'food-business-salary')
                                    Server.Notify(src, locale('salary_paid', amount, business.label), 'success')
                                    Hooks.OnSalaryPaid(src, business, amount)
                                else
                                    Server.Notify(src, locale('salary_no_funds', business.label), 'error')
                                end
                            end
                        end
                        break
                    end
                end
            end
        end
    end
end)
