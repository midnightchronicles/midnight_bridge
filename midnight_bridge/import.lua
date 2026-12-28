-- midnight_bridge import loader. GPL-3.0-only, see LICENSE and the credits in README.md.
-- Lazy-loading pattern based on ox_lib init.lua <https://github.com/overextended/ox_lib>
-- Copyright (C) 2021 Linden <https://github.com/thelindat>
-- LGPL-3.0-or-later <https://www.gnu.org/licenses/lgpl-3.0.en.html>
-- Modified by Midnight Studios, December 2026.

local HOST = 'midnight_bridge'
local thisResource = GetCurrentResourceName()
local isHost = thisResource == HOST
local runtime = IsDuplicityVersion() and 'server' or 'client'

local function waitForHost()
    local waited = 0
    while GetResourceState(HOST) ~= 'started' do
        Wait(50)
        waited = waited + 50
        if waited >= 15000 then
            error(('^1%s imports %s, which is not started. Start midnight_bridge before this resource.^0'):format(thisResource, HOST), 0)
        end
    end
end

local function wrapMethod(method)
    return function(...)
        return method(...)
    end
end

local function wrapModule(hostApi)
    if type(hostApi) ~= 'table' then
        return hostApi
    end

    local wrapped = {}
    for name, value in pairs(hostApi) do
        local valueType = type(value)
        if valueType == 'function' or valueType == 'table' then
            wrapped[name] = wrapMethod(value)
        else
            wrapped[name] = value
        end
    end

    return setmetatable(wrapped, {
        __index = function(self, key)
            local value = hostApi[key]
            if value == nil then
                return nil
            end
            local valueType = type(value)
            if valueType == 'function' or valueType == 'table' then
                local method = wrapMethod(value)
                self[key] = method
                return method
            end
            self[key] = value
            return value
        end,
    })
end

local MODULE_EXPORT = {
    Framework = 'framework',
    Inventory = 'inventory',
    Notify = 'notify',
    TextUI = 'textui',
    Inputs = 'inputs',
    Input = 'inputs',
    Target = 'target',
    Dispatch = 'dispatch',
    Banking = 'banking',
    Menu = 'menu',
    Progress = 'progress',
    UI = 'ui',
    Callback = 'callback',
}

-- midnight_ui scopes prompts, panels, menus, and dialogs to GetInvokingResource.
-- Load those adapters in the consumer so ownership stays on the calling script.
local LOCAL_MIDNIGHT_UI = {
    client = {
        notify = true,
        textui = true,
        inputs = true,
        menu = true,
        progress = true,
        ui = true,
    },
    server = {
        inputs = true,
        progress = true,
        ui = true,
    },
}

local localModules = {}
local cachedProviders

local function hostProviders()
    if cachedProviders then
        return cachedProviders
    end
    local ok, providers = pcall(function()
        return exports[HOST]:GetProviders()
    end)
    if ok and type(providers) == 'table' then
        cachedProviders = providers
        return providers
    end
    return {}
end

local function appendSource(sources, path)
    local code = LoadResourceFile(HOST, path)
    if not code then
        return false
    end
    sources[#sources + 1] = code
    return true
end

local function applyNotifyCompat(api)
    if type(api) ~= 'table' then
        return api
    end
    local originalSend = api.Send or api.Show
    function api.Send(data, notifyType, duration)
        if type(data) == 'string' or type(data) == 'number' then
            data = {
                description = tostring(data),
                type = notifyType or 'inform',
                duration = duration,
            }
        end
        if type(data) ~= 'table' then
            return
        end
        if data.type == 'info' then
            data.type = 'inform'
        end
        if originalSend then
            return originalSend(data)
        end
        if api.Show then
            return api.Show(data)
        end
    end
    function api.SendNotify(message, notifyType, duration)
        return api.Send(message, notifyType, duration)
    end
    function api.SendNotification(title, message, notifyType, duration)
        if type(title) == 'table' then
            return api.Send(title)
        end
        return api.Send({
            title = title,
            description = message,
            type = notifyType,
            duration = duration,
        })
    end
    return api
end

local function loadLocalModule(moduleName)
    if localModules[moduleName] then
        return localModules[moduleName]
    end

    local provider = hostProviders()[moduleName]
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
        return nil
    end

    local factory, parseError = load(table.concat(sources, '\n'), ('@@%s/library/modules/%s'):format(HOST, moduleName), 't', _G)
    if not factory then
        print(('^1[midnight_bridge] Failed to parse local %s: %s^0'):format(moduleName, tostring(parseError)))
        return nil
    end

    local ok, api = pcall(factory)
    if not ok or type(api) ~= 'table' then
        print(('^1[midnight_bridge] Failed to load local %s: %s^0'):format(moduleName, tostring(api)))
        return nil
    end

    if api.GetResourceName == nil then
        function api.GetResourceName()
            return provider or moduleName
        end
    end

    if moduleName == 'notify' then
        applyNotifyCompat(api)
    end

    localModules[moduleName] = api
    return api
end

local function shouldLoadLocal(moduleName)
    if isHost then
        return false
    end
    local allowed = LOCAL_MIDNIGHT_UI[runtime]
    if not allowed or not allowed[moduleName] then
        return false
    end
    return hostProviders()[moduleName] == 'midnight_ui'
end

if not isHost then
    waitForHost()
end

Bridge = setmetatable({
    name = HOST,
    context = runtime,
    resource = thisResource,
    isHost = isHost,
}, {
    __index = function(self, key)
        if key == 'Locale' then
            local localeFn = function(localeKey, ...)
                return MidnightLocale(thisResource, localeKey, ...)
            end
            if not isHost then
                localeFn = function(localeKey, ...)
                    return exports[HOST]:Locale(thisResource, localeKey, ...)
                end
            end
            rawset(self, 'Locale', localeFn)
            return localeFn
        end

        if key == 'Language' then
            local language = { Locale = self.Locale }
            rawset(self, 'Language', language)
            return language
        end

        if key == 'getPlayerFromId' then
            local method = function(src)
                return self.Framework.GetPlayer(src)
            end
            rawset(self, 'getPlayerFromId', method)
            return method
        end

        if key == 'getJob' then
            local method = function(player)
                return self.Framework.GetJob(player)
            end
            rawset(self, 'getJob', method)
            return method
        end

        local moduleName = MODULE_EXPORT[key]
        if not moduleName then
            return nil
        end

        local api
        if isHost then
            api = MidnightHostGetModule(moduleName)
        elseif shouldLoadLocal(moduleName) then
            api = loadLocalModule(moduleName) or wrapModule(exports[HOST]:GetModule(moduleName))
        else
            api = wrapModule(exports[HOST]:GetModule(moduleName))
        end

        rawset(self, key, api)
        return api
    end,
})

_ENV.Bridge = Bridge

if isHost then
    -- Host boot continues in library/core/host.lua after this file.
end
