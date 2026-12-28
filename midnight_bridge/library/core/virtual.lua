MidnightVirtual = MidnightVirtual or {}

MidnightVirtual.SPAWNER = 'midnight_dev_spawner'
MidnightVirtual.VIRTUAL_MIN = 60001
MidnightVirtual.VIRTUAL_MAX = 60032

function MidnightVirtual.spawnerStarted()
    return GetResourceState(MidnightVirtual.SPAWNER) == 'started'
end

function MidnightVirtual.callSpawner(method, ...)
    if not MidnightVirtual.spawnerStarted() then
        return nil
    end
    args = { ... }
    ok, result = pcall(function()
        return exports[MidnightVirtual.SPAWNER][method](exports[MidnightVirtual.SPAWNER], table.unpack(args))
    end)
    if not ok then
        return nil
    end
    return result
end

function MidnightVirtual.IsVirtualSource(src)
    src = tonumber(src)
    if not src or src < MidnightVirtual.VIRTUAL_MIN or src > MidnightVirtual.VIRTUAL_MAX then
        return false
    end
    if not MidnightVirtual.spawnerStarted() then
        return false
    end
    ok, isDev = pcall(function()
        return exports[MidnightVirtual.SPAWNER]:IsDevSpawnerSource(src)
    end)
    if ok then
        return isDev == true
    end
    return MidnightVirtual.callSpawner('GetDevPlayerData', src) ~= nil
end

function MidnightVirtual.GetPlayerData(src)
    if not MidnightVirtual.IsVirtualSource(src) then
        return nil
    end
    return MidnightVirtual.callSpawner('GetDevPlayerData', src)
end

function MidnightVirtual.GetSessionByCitizenId(citizenid)
    if type(citizenid) ~= 'string' or citizenid == '' then
        return nil
    end
    return MidnightVirtual.callSpawner('GetDevSessionByCitizenId', citizenid)
end

function MidnightVirtual.GetVirtualSource(citizenid)
    if type(citizenid) ~= 'string' or citizenid == '' then
        return nil
    end
    return MidnightVirtual.callSpawner('GetVirtualSource', citizenid)
end

function MidnightVirtual.GetOnlineSources()
    sessions = MidnightVirtual.callSpawner('GetOnlineDevSessions')
    sources = {}
    if type(sessions) ~= 'table' then
        return sources
    end
    for i = 1, #sessions do
        src = tonumber(sessions[i] and sessions[i].virtualSrc)
        if src then
            sources[#sources + 1] = src
        end
    end
    return sources
end

function MidnightVirtual.GetOnlineSessions()
    sessions = MidnightVirtual.callSpawner('GetOnlineDevSessions')
    if type(sessions) ~= 'table' then
        return {}
    end
    return sessions
end

function MidnightVirtual.HandleInventory(methodName, src, ...)
    if not MidnightVirtual.IsVirtualSource(src) then
        return nil, false
    end
    args = { ... }
    ok, result = pcall(function()
        return exports[MidnightVirtual.SPAWNER]:HandleDevInventory(methodName, src, table.unpack(args))
    end)
    if not ok then
        return nil, true
    end
    return result, true
end

function MidnightVirtual.Snapshot(src)
    data = MidnightVirtual.GetPlayerData(src)
    if not data then
        return nil
    end

    first = data.firstname or 'Dev'
    last = data.lastname or 'Ped'
    citizenid = data.citizenid
    job = {
        name = data.jobName,
        label = data.jobLabel or data.jobName,
        grade = tonumber(data.gradeRank) or 0,
        gradeName = data.gradeName or 'Grade',
        onDuty = data.onDuty == true,
        isBoss = data.isBoss == true,
    }
    charinfo = {
        firstname = first,
        lastname = last,
        birthdate = data.birthdate or '01/01/1990',
    }
    return {
        source = tonumber(src),
        identifier = citizenid,
        citizenid = citizenid,
        name = ('%s %s'):format(first, last),
        firstname = first,
        lastname = last,
        charinfo = charinfo,
        job = job,
        metadata = data.metadata or {},
        PlayerData = {
            source = tonumber(src),
            citizenid = citizenid,
            charinfo = charinfo,
            job = job,
            metadata = data.metadata or {},
        },
    }
end

function MidnightVirtual.JobData(src)
    snapshot = MidnightVirtual.Snapshot(src)
    return snapshot and snapshot.job or nil
end

if not IsDuplicityVersion() then
    function MidnightVirtual.FindClosestPed(origin, maxDistance, includeSelf)
        selfPed = PlayerPedId()
        closestPed, closestDistance, closestSrc = nil, nil, nil
        pool = GetGamePool('CPed')
        for i = 1, #pool do
            ped = pool[i]
            if DoesEntityExist(ped) and (includeSelf or ped ~= selfPed) then
                virtualSrc = Entity(ped).state.devSpawnerVirtualSrc
                if virtualSrc then
                    dist = #(origin - GetEntityCoords(ped))
                    if dist <= maxDistance and (not closestDistance or dist < closestDistance) then
                        closestPed = ped
                        closestDistance = dist
                        closestSrc = virtualSrc
                    end
                end
            end
        end
        return closestSrc, closestDistance, closestPed
    end
end
