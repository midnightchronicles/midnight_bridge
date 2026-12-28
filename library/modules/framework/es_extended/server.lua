framework = {}
framework.ESX = exports.es_extended:getSharedObject()

function framework.getPlayer(src)
    src = tonumber(src)
    if not src then
        return nil
    end
    return framework.ESX.GetPlayerFromId(src)
end

function framework.mapAccount(account)
    if account == 'cash' or account == 'money' then
        return 'money'
    end
    return account or 'money'
end

function framework.jobSnapshot(job)
    if type(job) ~= 'table' then
        return nil
    end
    return {
        name = job.name,
        label = job.label or job.name,
        grade = tonumber(job.grade) or 0,
        gradeName = job.grade_name or job.grade_label or tostring(job.grade or 0),
        onDuty = job.onduty ~= false,
        isBoss = job.grade_name == 'boss',
        payment = tonumber(job.grade_salary) or 0,
    }
end

function framework.namesFromPlayer(player)
    first = player.get and (player.get('firstName') or player.get('firstname'))
    last = player.get and (player.get('lastName') or player.get('lastname'))
    if (not first or first == '') and player.variables then
        first = player.variables.firstName or player.variables.firstname
        last = player.variables.lastName or player.variables.lastname
    end
    if first and first ~= '' then
        return first, last or ''
    end
    name = player.getName and player.getName() or player.name
    if type(name) == 'string' then
        splitFirst, splitLast = name:match('^(%S+)%s+(.+)$')
        return splitFirst or name, splitLast or ''
    end
    return 'Unknown', ''
end

function framework.syncJobCount(src, job)
    if not src or not job or not job.name then
        MidnightJobCount.Remove(src)
        return
    end
    MidnightJobCount.Add(src, job.name, job.onduty ~= false)
end

function framework.GetFrameworkName()
    return 'es_extended'
end

function framework.GetIdentifier(src)
    player = framework.getPlayer(src)
    if not player then
        return nil
    end
    if player.getIdentifier then
        return player.getIdentifier()
    end
    return player.identifier
end

function framework.GetCitizenId(src)
    return framework.GetIdentifier(src)
end

function framework.GetSourceFromIdentifier(identifier)
    player = framework.ESX.GetPlayerFromIdentifier(identifier)
    return player and player.source or nil
end

function framework.GetCharacterName(identifier)
    player = framework.ESX.GetPlayerFromIdentifier(identifier)
    if player then
        first, last = framework.namesFromPlayer(player)
        return (('%s %s'):format(first, last)):gsub('%s+$', ''), first, last
    end
    if MySQL and type(identifier) == 'string' then
        row = MySQL.single.await('SELECT firstname, lastname FROM users WHERE identifier = ? LIMIT 1', { identifier })
        if row and row.firstname then
            return (('%s %s'):format(row.firstname, row.lastname or '')):gsub('%s+$', ''), row.firstname, row.lastname
        end
    end
    return nil
end

function framework.GetPlayerName(src)
    player = framework.getPlayer(src)
    if not player then
        return nil
    end
    return framework.namesFromPlayer(player)
end

function framework.GetPlayer(src)
    player = framework.getPlayer(src)
    if not player then
        return nil
    end
    first, last = framework.namesFromPlayer(player)
    identifier = framework.GetIdentifier(src)
    return {
        source = player.source or tonumber(src),
        identifier = identifier,
        citizenid = identifier,
        name = (('%s %s'):format(first, last)):gsub('%s+$', ''),
        firstname = first,
        lastname = last,
        job = framework.jobSnapshot(player.getJob and player.getJob() or player.job) or {},
        metadata = player.metadata or {},
    }
end

function framework.GetJobs()
    return framework.ESX.GetJobs() or {}
end

function framework.SetJob(src, name, grade)
    player = framework.getPlayer(src)
    if not player then
        return false
    end
    player.setJob(name, grade or 0)
    return true
end

function framework.GetJob(src)
    data = framework.GetJobData(src)
    return data and data.name or nil
end

function framework.GetJobData(src)
    player = framework.getPlayer(src)
    if not player then
        return nil
    end
    return framework.jobSnapshot(player.getJob and player.getJob() or player.job)
end

function framework.HasJob(src, job, grade, duty)
    data = framework.GetJobData(src)
    if not data or data.name ~= job then
        return false
    end
    if grade and data.grade < grade then
        return false
    end
    if duty and data.onDuty ~= true then
        return false
    end
    return true
end

function framework.GetPlayersByJob(jobName, duty)
    sources = {}
    players = framework.GetPlayers()
    for i = 1, #players do
        if framework.HasJob(players[i], jobName, nil, duty) then
            sources[#sources + 1] = players[i]
        end
    end
    return sources
end

function framework.IsAdmin(src)
    if MidnightUtil.isAdmin(src) then
        return true
    end
    player = framework.getPlayer(src)
    if player and player.getGroup then
        group = player.getGroup()
        return group == 'admin' or group == 'superadmin' or group == 'god'
    end
    return false
end

function framework.RegisterCommand(name, help, params, restricted, cb)
    lib.addCommand(name, {
        help = help,
        params = params,
        restricted = restricted,
    }, cb)
end

function framework.RegisterUsableItem(item, cb)
    framework.ESX.RegisterUsableItem(item, function(src)
        cb(src)
    end)
end

function framework.GetMoney(src, account)
    player = framework.getPlayer(src)
    if not player then
        return 0
    end
    account = framework.mapAccount(account)
    if account == 'money' and player.getMoney then
        return player.getMoney() or 0
    end
    if player.getAccount then
        data = player.getAccount(account)
        return data and data.money or 0
    end
    return 0
end

function framework.AddMoney(src, account, amount, reason)
    player = framework.getPlayer(src)
    if not player then
        return false
    end
    account = framework.mapAccount(account)
    if account == 'money' and player.addMoney then
        player.addMoney(amount, reason)
        return true
    end
    player.addAccountMoney(account, amount, reason)
    return true
end

function framework.RemoveMoney(src, account, amount, reason)
    player = framework.getPlayer(src)
    if not player then
        return false
    end
    account = framework.mapAccount(account)
    if framework.GetMoney(src, account == 'money' and 'cash' or account) < amount then
        return false
    end
    if account == 'money' and player.removeMoney then
        player.removeMoney(amount, reason)
        return true
    end
    player.removeAccountMoney(account, amount, reason)
    return true
end

function framework.IsDead(src)
    player = framework.getPlayer(src)
    if player and player.get then
        dead = player.get('isDead')
        if dead ~= nil then
            return dead == true
        end
    end
    ped = GetPlayerPed(src)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end

function framework.IsLoaded(src)
    return framework.getPlayer(src) ~= nil
end

function framework.GetPlayers()
    list = {}
    if framework.ESX.GetExtendedPlayers then
        players = framework.ESX.GetExtendedPlayers()
        for i = 1, #players do
            list[#list + 1] = players[i].source
        end
        return list
    end
    ids = GetPlayers()
    for i = 1, #ids do
        list[#list + 1] = tonumber(ids[i])
    end
    return list
end

CreateThread(function()
    Wait(0)
    players = framework.GetPlayers()
    for i = 1, #players do
        framework.syncJobCount(players[i], framework.GetJobData(players[i]))
    end
end)

AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
    src = tonumber(playerId) or (xPlayer and xPlayer.source) or source
    job = xPlayer and (xPlayer.getJob and xPlayer.getJob() or xPlayer.job) or framework.GetJobData(src)
    framework.syncJobCount(src, job)
    TriggerEvent('midnight_bridge:server:playerLoaded', src)
end)

AddEventHandler('esx:setJob', function(playerId, job)
    framework.syncJobCount(tonumber(playerId) or playerId, job)
end)

AddEventHandler('esx:playerDropped', function(playerId)
    MidnightJobCount.Remove(tonumber(playerId) or playerId)
end)

AddEventHandler('playerDropped', function()
    MidnightJobCount.Remove(source)
end)

return framework
