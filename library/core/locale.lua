local localeCache = {}

local function localeCode()
    return GetConvar('ox:locale', 'en')
end

local function flatten(tree, prefix, out)
    if type(tree) ~= 'table' then
        return
    end
    for key, value in pairs(tree) do
        local path = prefix and (prefix .. '.' .. key) or key
        if type(value) == 'table' then
            flatten(value, path, out)
        elseif type(value) == 'string' then
            out[path] = value
        end
    end
end

local function loadTree(resourceName, code)
    local raw = LoadResourceFile(resourceName, ('locales/%s.json'):format(code))
    if not raw or raw == '' then
        return nil
    end
    local ok, decoded = pcall(json.decode, raw)
    if not ok or type(decoded) ~= 'table' then
        return nil
    end
    local flat = {}
    flatten(decoded, nil, flat)
    return flat
end

function MidnightLoadLocale(resourceName)
    resourceName = resourceName or GetCurrentResourceName()
    local cacheKey = resourceName
    if localeCache[cacheKey] then
        return localeCache[cacheKey]
    end

    local code = localeCode()
    local tree = loadTree(resourceName, code)
    if not tree and code ~= 'en' then
        tree = loadTree(resourceName, 'en')
    end

    localeCache[cacheKey] = tree or {}
    return localeCache[cacheKey]
end

function MidnightLocale(resourceName, key, ...)
    if type(key) ~= 'string' or key == '' then
        return ''
    end

    local tree = MidnightLoadLocale(resourceName)
    local value = tree[key] or key
    local argc = select('#', ...)
    if argc == 0 then
        return value
    end

    local args = { ... }
    if argc == 1 and type(args[1]) == 'table' then
        return (value:gsub('%%{([%w_]+)}', function(name)
            local replacement = args[1][name]
            if replacement == nil then
                return '%{' .. name .. '}'
            end
            return tostring(replacement)
        end):gsub('%%s', function()
            return tostring(args[1][1] or args[1].value or '')
        end))
    end

    local ok, formatted = pcall(string.format, value, ...)
    if ok then
        return formatted
    end
    return value
end
