MidnightMoney = MidnightMoney or {}

MidnightMoney.BANKING = 'midnight_banking'

function MidnightMoney.bankingStarted()
    return GetResourceState(MidnightMoney.BANKING) == 'started'
end

function MidnightMoney.callerIsBanking()
    invoking = GetInvokingResource()
    return invoking == MidnightMoney.BANKING
end

function MidnightMoney.resolveCitizenId(framework, src)
    if MidnightVirtual.IsVirtualSource(src) then
        data = MidnightVirtual.GetPlayerData(src)
        return data and data.citizenid or nil
    end
    if framework and framework.GetIdentifier then
        return framework.GetIdentifier(src)
    end
    return nil
end

function MidnightMoney.bankingCall(method, ...)
    args = { ... }
    ok, result, err = pcall(function()
        return exports[MidnightMoney.BANKING][method](exports[MidnightMoney.BANKING], table.unpack(args))
    end)
    if not ok then
        return nil, result
    end
    return result, err
end

function MidnightMoney.isBankAccount(account)
    return account == 'bank'
end

function MidnightMoney.Wrap(framework)
    framework._nativeGetMoney = framework.GetMoney
    framework._nativeAddMoney = framework.AddMoney
    framework._nativeRemoveMoney = framework.RemoveMoney

    function framework.GetMoney(src, account, reason)
        account = account or 'cash'
        if MidnightMoney.isBankAccount(account) and MidnightMoney.bankingStarted() and not MidnightMoney.callerIsBanking() then
            citizenid = MidnightMoney.resolveCitizenId(framework, src)
            if citizenid then
                balance = MidnightMoney.bankingCall('GetBalanceByCharacterId', citizenid)
                if type(balance) == 'number' then
                    return math.floor(balance)
                end
            end
        end

        if MidnightVirtual.IsVirtualSource(src) then
            if MidnightMoney.isBankAccount(account) then
                return 0
            end
            return 0
        end

        return framework._nativeGetMoney(src, account, reason) or 0
    end

    function framework.AddMoney(src, account, amount, reason)
        account = account or 'cash'
        amount = math.floor(tonumber(amount) or 0)
        if amount <= 0 then
            return false
        end

        if MidnightMoney.isBankAccount(account) and MidnightMoney.bankingStarted() and not MidnightMoney.callerIsBanking() then
            citizenid = MidnightMoney.resolveCitizenId(framework, src)
            if citizenid then
                ok = MidnightMoney.bankingCall('DepositByCharacterId', citizenid, amount, reason or 'Bridge deposit')
                if ok == true then
                    return true
                end
            end
        end

        if MidnightVirtual.IsVirtualSource(src) then
            return false
        end

        return framework._nativeAddMoney(src, account, amount, reason) and true or false
    end

    function framework.RemoveMoney(src, account, amount, reason)
        account = account or 'cash'
        amount = math.floor(tonumber(amount) or 0)
        if amount <= 0 then
            return false
        end

        if MidnightMoney.isBankAccount(account) and MidnightMoney.bankingStarted() and not MidnightMoney.callerIsBanking() then
            citizenid = MidnightMoney.resolveCitizenId(framework, src)
            if citizenid then
                ok = MidnightMoney.bankingCall('WithdrawByCharacterId', citizenid, amount, reason or 'Bridge withdrawal')
                if ok == true then
                    return true
                end
            end
        end

        if MidnightVirtual.IsVirtualSource(src) then
            return false
        end

        return framework._nativeRemoveMoney(src, account, amount, reason) and true or false
    end

    return framework
end
