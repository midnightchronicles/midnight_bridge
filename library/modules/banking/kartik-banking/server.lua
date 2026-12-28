banking = {}
banking.kartik = exports['kartik-banking']

function banking.GetAccountMoney(account)
    return tonumber(banking.kartik:GetAccountMoney(account)) or 0
end

function banking.AddAccountMoney(account, amount, reason)
    return banking.kartik:AddAccountMoney(account, amount, reason) and true or false
end

function banking.RemoveAccountMoney(account, amount, reason)
    return banking.kartik:RemoveAccountMoney(account, amount, reason) and true or false
end

return banking
