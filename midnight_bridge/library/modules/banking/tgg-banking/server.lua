banking = {}
banking.tgg = exports['tgg-banking']

function banking.GetAccountMoney(account)
    return tonumber(banking.tgg:GetSocietyAccountMoney(account)) or 0
end

function banking.AddAccountMoney(account, amount)
    return banking.tgg:AddSocietyMoney(account, amount) and true or false
end

function banking.RemoveAccountMoney(account, amount)
    return banking.tgg:RemoveSocietyMoney(account, amount) and true or false
end

return banking
