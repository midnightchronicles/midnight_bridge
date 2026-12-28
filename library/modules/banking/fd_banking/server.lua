banking = {}
banking.fd = exports['fd_banking']

function banking.GetAccountMoney(account)
    return tonumber(banking.fd:GetAccount(account)) or 0
end

function banking.AddAccountMoney(account, amount, reason)
    return banking.fd:AddMoney(account, amount, reason) and true or false
end

function banking.RemoveAccountMoney(account, amount, reason)
    return banking.fd:RemoveMoney(account, amount, reason) and true or false
end

return banking
