MidnightUtil = MidnightUtil or {}

function MidnightUtil.toBool(value)
    return value and true or false
end

function MidnightUtil.toNumber(value, fallback)
    local n = tonumber(value)
    if n == nil then
        return fallback
    end
    return n
end

function MidnightUtil.trim(value)
    if type(value) ~= 'string' then
        return ''
    end
    return (value:gsub('^%s+', ''):gsub('%s+$', ''))
end

function MidnightUtil.normalizeNotify(data, notifyType, duration)
    if type(data) == 'string' or type(data) == 'number' then
        mappedType = notifyType or 'inform'
        if mappedType == 'info' then
            mappedType = 'inform'
        end
        return {
            title = 'Notification',
            description = tostring(data),
            type = mappedType,
            duration = tonumber(duration) or 3000,
        }
    end

    if type(data) ~= 'table' then
        return nil
    end

    local notifyType = data.type or data.status or 'inform'
    if notifyType == 'info' then
        notifyType = 'inform'
    end

    return {
        title = data.title or 'Notification',
        description = data.description or data.message or data.msg or '',
        type = notifyType,
        duration = tonumber(data.duration or data.time) or 3000,
        position = data.position,
        icon = data.icon,
    }
end

function MidnightUtil.normalizeJobs(jobs)
    if type(jobs) == 'string' and jobs ~= '' then
        return { jobs }
    end

    local list = {}
    local seen = {}

    if type(jobs) ~= 'table' then
        return { 'police' }
    end

    for key, value in pairs(jobs) do
        local name
        if type(key) == 'string' and value == true then
            name = key
        elseif type(value) == 'string' then
            name = value
        elseif type(key) == 'number' and type(value) == 'string' then
            name = value
        end
        if name and name ~= '' and not seen[name] then
            seen[name] = true
            list[#list + 1] = name
        end
    end

    if #list == 0 then
        return { 'police' }
    end

    return list
end

function MidnightUtil.jobSet(jobs)
    local list = MidnightUtil.normalizeJobs(jobs)
    local set = {}
    for i = 1, #list do
        set[list[i]] = true
    end
    return set
end

function MidnightUtil.itemAmount(entry)
    if type(entry) ~= 'table' then
        return 0
    end
    return tonumber(entry.count or entry.amount or entry.quantity) or 0
end

function MidnightUtil.itemMetadata(entry)
    if type(entry) ~= 'table' then
        return {}
    end
    return entry.metadata or entry.info or {}
end

function MidnightUtil.normalizeSlot(entry, fallbackSlot)
    if type(entry) ~= 'table' then
        return nil
    end

    local name = entry.name or entry.item
    if not name then
        return nil
    end

    return {
        name = name,
        slot = entry.slot or entry.id or fallbackSlot,
        count = MidnightUtil.itemAmount(entry),
        metadata = MidnightUtil.itemMetadata(entry),
        label = entry.label,
        weight = entry.weight,
        stack = entry.stack,
    }
end

function MidnightUtil.normalizeItems(items)
    local out = {}
    if type(items) ~= 'table' then
        return out
    end

    if items.items and type(items.items) == 'table' then
        items = items.items
    end

    for key, entry in pairs(items) do
        local slot = MidnightUtil.normalizeSlot(entry, tonumber(key))
        if slot then
            out[#out + 1] = slot
        end
    end

    return out
end

function MidnightUtil.metadataMatches(actual, expected)
    if expected == nil then
        return true
    end
    if type(expected) ~= 'table' then
        return actual == expected
    end
    if type(actual) ~= 'table' then
        return false
    end
    for key, value in pairs(expected) do
        if not MidnightUtil.metadataMatches(actual[key], value) then
            return false
        end
    end
    return true
end

function MidnightUtil.aceAllowed(src, object)
    local ok, allowed = pcall(IsPlayerAceAllowed, src, object)
    if not ok then
        return false
    end
    return allowed == true or allowed == 1
end

function MidnightUtil.isAdmin(src)
    if src == nil then
        return false
    end

    return MidnightUtil.toBool(
        MidnightUtil.aceAllowed(src, 'admin')
            or MidnightUtil.aceAllowed(src, 'group.admin')
            or MidnightUtil.aceAllowed(src, 'god')
            or MidnightUtil.aceAllowed(src, 'group.god')
            or MidnightUtil.aceAllowed(src, 'command')
    )
end
