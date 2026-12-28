banking = {}
banking.tg = exports['tgiann-bank']

function banking.GetAccountMoney(account)
    return tonumber(banking.tg:GetJobAccountBalance(account)) or 0
end

function banking.AddAccountMoney(account, amount)
    return banking.tg:AddJobMoney(account, amount) and true or false
end

function banking.RemoveAccountMoney(account, amount)
    return banking.tg:RemoveJobMoney(account, amount) and true or false
end

return banking
