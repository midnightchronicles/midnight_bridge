banking = {}
banking.qb = exports['qb-banking']

function banking.GetAccountMoney(account)
    return tonumber(banking.qb:GetAccountBalance(account)) or 0
end

function banking.AddAccountMoney(account, amount, reason)
    return banking.qb:AddMoney(account, amount, reason) and true or false
end

function banking.RemoveAccountMoney(account, amount, reason)
    return banking.qb:RemoveMoney(account, amount, reason) and true or false
end

return banking
