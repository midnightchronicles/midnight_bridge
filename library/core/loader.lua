MidnightLoader = MidnightLoader or {}

local HOST = 'midnight_bridge'

function MidnightLoader.HostName()
    return HOST
end

function MidnightLoader.Runtime()
    return IsDuplicityVersion() and 'server' or 'client'
end

local function appendSource(sources, path)
    local code = LoadResourceFile(HOST, path)
    if not code then
        return false
    end
    sources[#sources + 1] = code
    return true
end

function MidnightLoader.LoadModule(moduleName, provider)
    local runtime = MidnightLoader.Runtime()
    local sources = {}

    appendSource(sources, ('library/modules/%s/shared.lua'):format(moduleName))

    local loadedProvider = false
    if provider then
        loadedProvider = appendSource(sources, ('library/modules/%s/%s/%s.lua'):format(moduleName, provider, runtime))
        if not loadedProvider then
            loadedProvider = appendSource(sources, ('library/modules/%s/%s.lua'):format(moduleName, provider))
        end
    end

    if not loadedProvider then
        appendSource(sources, ('library/modules/%s/%s.lua'):format(moduleName, runtime))
    end

    if #sources == 0 then
        return nil, ('no %s implementation for %s'):format(runtime, moduleName)
    end

    local chunkName = ('@@%s/library/modules/%s'):format(HOST, moduleName)
    local factory, parseError = load(table.concat(sources, '\n'), chunkName, 't', _G)
    if not factory then
        return nil, parseError
    end

    local ok, api = pcall(factory)
    if not ok then
        return nil, api
    end

    if type(api) ~= 'table' then
        api = {}
    end

    if api.GetResourceName == nil then
        function api.GetResourceName()
            return provider or moduleName
        end
    end

    return api
end
