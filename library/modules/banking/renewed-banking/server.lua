banking = {}
banking.renewed = exports['Renewed-Banking']

function banking.GetAccountMoney(account)
    return tonumber(banking.renewed:getAccountMoney(account)) or 0
end

function banking.AddAccountMoney(account, amount)
    return banking.renewed:addAccountMoney(account, amount) and true or false
end

function banking.RemoveAccountMoney(account, amount)
    return banking.renewed:removeAccountMoney(account, amount) and true or false
end

return banking
