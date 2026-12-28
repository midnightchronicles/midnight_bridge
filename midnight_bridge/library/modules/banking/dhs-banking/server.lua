banking = {}
banking.dhs = exports['DHS-BankingSim']

function banking.resolveBusinessId(account)
    if not MySQL then
        return nil
    end
    row = MySQL.single.await(
        'SELECT id FROM business_accounts WHERE job_name = ? AND status = ? LIMIT 1',
        { account, 'active' }
    )
    return row and row.id or nil
end

function banking.GetAccountMoney(account)
    businessId = banking.resolveBusinessId(account)
    if not businessId then
        return 0
    end
    return tonumber(banking.dhs:GetBusinessBalance(businessId)) or 0
end

function banking.AddAccountMoney(account, amount, reason)
    businessId = banking.resolveBusinessId(account)
    if not businessId then
        return false
    end
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then
        return false
    end
    MySQL.update.await('UPDATE business_accounts SET balance = balance + ? WHERE id = ?', { amount, businessId })
    return true
end

function banking.RemoveAccountMoney(account, amount, reason)
    businessId = banking.resolveBusinessId(account)
    if not businessId then
        return false
    end
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then
        return false
    end
    row = MySQL.single.await('SELECT balance FROM business_accounts WHERE id = ? LIMIT 1', { businessId })
    if not row or (tonumber(row.balance) or 0) < amount then
        return false
    end
    MySQL.update.await('UPDATE business_accounts SET balance = balance - ? WHERE id = ?', { amount, businessId })
    return true
end

return banking
