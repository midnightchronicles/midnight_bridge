MidnightJobCount = MidnightJobCount or {}

MidnightJobCount.members = {} ---@type table<number, { job: string, duty: boolean }>

function MidnightJobCount.publish()
    snapshot = {}
    for src, entry in pairs(MidnightJobCount.members) do
        jobName = entry.job
        if jobName then
            snapshot[jobName] = snapshot[jobName] or { count = 0, onDuty = 0 }
            snapshot[jobName].count = snapshot[jobName].count + 1
            if entry.duty then
                snapshot[jobName].onDuty = snapshot[jobName].onDuty + 1
            end
        end
        src = src
    end
    GlobalState.midnightBridgeJobCounts = snapshot
end

function MidnightJobCount.Add(src, jobName, onDuty)
    src = tonumber(src)
    if not src or type(jobName) ~= 'string' or jobName == '' then
        return
    end
    MidnightJobCount.members[src] = {
        job = jobName,
        duty = onDuty == true,
    }
    MidnightJobCount.publish()
end

function MidnightJobCount.Remove(src, jobName)
    src = tonumber(src)
    if not src then
        return
    end
    current = MidnightJobCount.members[src]
    if not current then
        return
    end
    if jobName and current.job ~= jobName then
        return
    end
    MidnightJobCount.members[src] = nil
    MidnightJobCount.publish()
end

function MidnightJobCount.Get(jobName)
    if type(jobName) ~= 'string' then
        return 0, 0
    end
    count, onDuty = 0, 0
    for _, entry in pairs(MidnightJobCount.members) do
        if entry.job == jobName then
            count = count + 1
            if entry.duty then
                onDuty = onDuty + 1
            end
        end
    end
    return count, onDuty
end

function MidnightJobCount.Sources(jobName, dutyOnly)
    sources = {}
    for src, entry in pairs(MidnightJobCount.members) do
        if entry.job == jobName and (not dutyOnly or entry.duty) then
            sources[#sources + 1] = src
        end
    end
    table.sort(sources)
    return sources
end

function MidnightJobCount.Clear()
    MidnightJobCount.members = {}
    MidnightJobCount.publish()
end
