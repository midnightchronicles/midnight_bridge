banking = {}
banking.wasabi = exports['wasabi_banking']

function banking.GetAccountMoney(account)
    return tonumber(banking.wasabi:GetAccountBalance(account, 'society')) or 0
end

function banking.AddAccountMoney(account, amount)
    return banking.wasabi:AddMoney('society', account, amount) and true or false
end

function banking.RemoveAccountMoney(account, amount)
    return banking.wasabi:RemoveMoney('society', account, amount) and true or false
end

return banking
