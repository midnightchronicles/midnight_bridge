banking = {}
banking.okok = exports['okokBanking']

function banking.GetAccountMoney(account)
    return tonumber(banking.okok:GetAccount(account)) or 0
end

function banking.AddAccountMoney(account, amount)
    return banking.okok:AddMoney(account, amount) and true or false
end

function banking.RemoveAccountMoney(account, amount)
    return banking.okok:RemoveMoney(account, amount) and true or false
end

return banking
