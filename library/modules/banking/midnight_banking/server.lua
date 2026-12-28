banking = {}
-- Job accounts go through midnight_banking exports documented on that resource.
banking.BANK = 'midnight_banking'

function banking.started()
    return GetResourceState(banking.BANK) == 'started'
end

function banking.jobKey(account)
    return MidnightUtil.trim(tostring(account or '')):lower()
end

function banking.balanceOf(job)
    if not banking.started() then
        return nil
    end
    ok, amount = pcall(function()
        return exports[banking.BANK]:GetJobBalance(job)
    end)
    if not ok or amount == nil then
        return nil
    end
    return math.floor(tonumber(amount) or 0)
end

function banking.ensureJob(job)
    if banking.balanceOf(job) ~= nil then
        return true
    end
    ok, created = pcall(function()
        return exports[banking.BANK]:CreateJobAccount(job, job, 0)
    end)
    return ok and created == true
end

function banking.note(reason, fallback)
    if type(reason) == 'string' then
        text = MidnightUtil.trim(reason)
        if text ~= '' then
            return text
        end
    end
    return fallback
end

function banking.amountOf(amount)
    n = math.floor(tonumber(amount) or 0)
    if n <= 0 then
        return nil
    end
    return n
end

function banking.GetAccountMoney(account)
    job = banking.jobKey(account)
    if job == '' then
        return 0
    end
    return banking.balanceOf(job) or 0
end

function banking.AddAccountMoney(account, amount, reason)
    job = banking.jobKey(account)
    n = banking.amountOf(amount)
    if job == '' or not n or not banking.ensureJob(job) then
        return false
    end
    ok, success = pcall(function()
        return exports[banking.BANK]:DepositJob(job, n, banking.note(reason, 'midnight_bridge job credit'), nil)
    end)
    return ok and success == true
end

function banking.RemoveAccountMoney(account, amount, reason)
    job = banking.jobKey(account)
    n = banking.amountOf(amount)
    if job == '' or not n or banking.balanceOf(job) == nil then
        return false
    end
    ok, success = pcall(function()
        return exports[banking.BANK]:RemoveSocietyFunds(job, n, banking.note(reason, 'midnight_bridge job debit'), nil)
    end)
    return ok and success == true
end

return banking
