framework = {}

function framework.getPlayer(src)
    src = tonumber(src)
    if not src then
        return nil
    end
    return exports.qbx_core:GetPlayer(src)
end

function framework.jobSnapshot(job)
    if type(job) ~= 'table' then
        return nil
    end
    grade = job.grade or {}
    return {
        name = job.name,
        label = job.label or job.name,
        grade = tonumber(grade.level or grade) or 0,
        gradeName = grade.name or tostring(grade.level or 0),
        onDuty = job.onduty == true,
        isBoss = job.isboss == true,
        payment = tonumber(grade.payment or job.payment) or 0,
    }
end

function framework.syncJobCount(src, job)
    if not src or not job or not job.name then
        MidnightJobCount.Remove(src)
        return
    end
    MidnightJobCount.Add(src, job.name, job.onduty == true)
end

function framework.decodeCharinfo(raw)
    if type(raw) == 'table' then
        return raw
    end
    if type(raw) == 'string' then
        ok, decoded = pcall(json.decode, raw)
        if ok then
            return decoded
        end
    end
    return nil
end

function framework.GetFrameworkName()
    return 'qbx_core'
end

function framework.GetIdentifier(src)
    player = framework.getPlayer(src)
    return player and player.PlayerData and player.PlayerData.citizenid or nil
end

function framework.GetCitizenId(src)
    return framework.GetIdentifier(src)
end

function framework.GetSourceFromIdentifier(identifier)
    if type(identifier) ~= 'string' then
        return nil
    end
    player = exports.qbx_core:GetPlayerByCitizenId(identifier)
    return player and player.PlayerData and player.PlayerData.source or nil
end

function framework.GetCharacterName(identifier)
    player = type(identifier) == 'string' and exports.qbx_core:GetPlayerByCitizenId(identifier) or nil
    charinfo = player and player.PlayerData and player.PlayerData.charinfo
    if not charinfo and MySQL and type(identifier) == 'string' then
        row = MySQL.single.await('SELECT charinfo FROM players WHERE citizenid = ? LIMIT 1', { identifier })
        charinfo = row and framework.decodeCharinfo(row.charinfo)
    end
    if not charinfo or not charinfo.firstname then
        return nil
    end
    first = charinfo.firstname
    last = charinfo.lastname or ''
    return (('%s %s'):format(first, last)):gsub('%s+$', ''), first, last
end

function framework.GetPlayerName(src)
    player = framework.getPlayer(src)
    charinfo = player and player.PlayerData and player.PlayerData.charinfo
    if not charinfo then
        return nil
    end
    return charinfo.firstname, charinfo.lastname
end

function framework.GetPlayer(src)
    player = framework.getPlayer(src)
    if not player or not player.PlayerData then
        return nil
    end
    data = player.PlayerData
    charinfo = data.charinfo or {}
    first = charinfo.firstname or ''
    last = charinfo.lastname or ''
    return {
        source = data.source or tonumber(src),
        identifier = data.citizenid,
        citizenid = data.citizenid,
        name = (('%s %s'):format(first, last)):gsub('%s+$', ''),
        firstname = first,
        lastname = last,
        job = framework.jobSnapshot(data.job) or {},
        metadata = data.metadata or {},
    }
end

function framework.GetJobs()
    return exports.qbx_core:GetJobs() or {}
end

function framework.SetJob(src, name, grade)
    player = framework.getPlayer(src)
    if not player or not player.Functions then
        return false
    end
    return player.Functions.SetJob(name, grade or 0) ~= nil
end

function framework.GetJob(src)
    data = framework.GetJobData(src)
    return data and data.name or nil
end

function framework.GetJobData(src)
    player = framework.getPlayer(src)
    return player and framework.jobSnapshot(player.PlayerData and player.PlayerData.job) or nil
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
        src = players[i]
        if framework.HasJob(src, jobName, nil, duty) then
            sources[#sources + 1] = src
        end
    end
    return sources
end

function framework.IsAdmin(src)
    return MidnightUtil.isAdmin(src)
end

function framework.RegisterCommand(name, help, params, restricted, cb)
    lib.addCommand(name, {
        help = help,
        params = params,
        restricted = restricted,
    }, cb)
end

function framework.RegisterUsableItem(item, cb)
    exports.qbx_core:CreateUseableItem(item, function(src, itemData)
        cb(src, itemData)
    end)
end

function framework.GetMoney(src, account)
    player = framework.getPlayer(src)
    if not player then
        return 0
    end
    if account == 'money' then
        account = 'cash'
    end
    if exports.qbx_core.GetMoney then
        return exports.qbx_core:GetMoney(src, account) or 0
    end
    return player.Functions.GetMoney(account) or 0
end

function framework.AddMoney(src, account, amount, reason)
    if account == 'money' then
        account = 'cash'
    end
    if exports.qbx_core.AddMoney then
        return exports.qbx_core:AddMoney(src, account, amount, reason)
    end
    player = framework.getPlayer(src)
    return player and player.Functions.AddMoney(account, amount, reason) or false
end

function framework.RemoveMoney(src, account, amount, reason)
    if account == 'money' then
        account = 'cash'
    end
    if exports.qbx_core.RemoveMoney then
        return exports.qbx_core:RemoveMoney(src, account, amount, reason)
    end
    player = framework.getPlayer(src)
    return player and player.Functions.RemoveMoney(account, amount, reason) or false
end

function framework.IsDead(src)
    player = framework.getPlayer(src)
    metadata = player and player.PlayerData and player.PlayerData.metadata or {}
    return metadata.isdead == true or metadata.inlaststand == true
end

function framework.IsLoaded(src)
    return framework.getPlayer(src) ~= nil
end

function framework.GetPlayers()
    list = {}
    players = exports.qbx_core:GetQBPlayers() or {}
    for src in pairs(players) do
        list[#list + 1] = tonumber(src) or src
    end
    return list
end

CreateThread(function()
    Wait(0)
    players = framework.GetPlayers()
    for i = 1, #players do
        src = players[i]
        player = framework.getPlayer(src)
        framework.syncJobCount(src, player and player.PlayerData and player.PlayerData.job)
    end
end)

AddEventHandler('QBCore:Server:PlayerLoaded', function(player)
    src = player and player.PlayerData and tonumber(player.PlayerData.source)
    if not src then
        return
    end
    framework.syncJobCount(src, player.PlayerData.job)
    TriggerEvent('midnight_bridge:server:playerLoaded', src)
end)

AddEventHandler('QBCore:Server:OnJobUpdate', function(src, job)
    framework.syncJobCount(tonumber(src) or src, job)
end)

AddEventHandler('QBCore:Server:SetDuty', function(src)
    src = tonumber(src) or src
    player = framework.getPlayer(src)
    framework.syncJobCount(src, player and player.PlayerData and player.PlayerData.job)
end)

AddEventHandler('QBCore:Server:OnPlayerUnload', function(src)
    MidnightJobCount.Remove(tonumber(src) or src)
end)

AddEventHandler('playerDropped', function()
    MidnightJobCount.Remove(source)
end)

return framework
