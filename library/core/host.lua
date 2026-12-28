MidnightHost = MidnightHost or {}

MidnightHost.mounted = {}
MidnightHost.mounting = {}

function MidnightHost.isCallable(value)
    valueType = type(value)
    return valueType == 'function' or valueType == 'table'
end

function MidnightHost.missing()
    return nil
end

function MidnightHost.normalizeItemArgs(metadata, slot)
    -- Community Bridge order is (..., slot, metadata). Midnight order is (..., metadata, slot).
    if type(metadata) == 'number' and (slot == nil or type(slot) == 'table') then
        return slot, metadata
    end
    return metadata, slot
end

function MidnightHost.wrapInventory(api)
    if IsDuplicityVersion() then
        api._nativeAdd = api.AddItem or function() return false end
        api._nativeRemove = api.RemoveItem or function() return false end
        api._nativeCount = api.GetItemCount or function() return 0 end
        api._nativeHas = api.HasItem
        api._nativeCarry = api.CanCarryItem
        api._nativeItems = api.GetInventoryItems or function() return {} end
        api._nativeSlot = api.GetSlot
        api._nativeMeta = api.SetMetadata
        api._nativeOpenPlayer = api.OpenPlayerInventory

        function api.AddItem(inv, item, count, metadata, slot)
            metadata, slot = MidnightHost.normalizeItemArgs(metadata, slot)
            if MidnightVirtual.IsVirtualSource(inv) then
                -- The spawner export takes slot before metadata.
                result = MidnightVirtual.HandleInventory('AddItem', inv, item, count or 1, slot, metadata)
                return result and true or false
            end
            return api._nativeAdd(inv, item, count, metadata, slot)
        end

        function api.RemoveItem(inv, item, count, metadata, slot)
            metadata, slot = MidnightHost.normalizeItemArgs(metadata, slot)
            if MidnightVirtual.IsVirtualSource(inv) then
                result = MidnightVirtual.HandleInventory('RemoveItem', inv, item, count or 1, slot, metadata)
                return result and true or false
            end
            return api._nativeRemove(inv, item, count, metadata, slot)
        end

        function api.GetItemCount(inv, item, metadata)
            if MidnightVirtual.IsVirtualSource(inv) then
                return tonumber(MidnightVirtual.HandleInventory('GetItemCount', inv, item, metadata)) or 0
            end
            return api._nativeCount(inv, item, metadata) or 0
        end

        function api.HasItem(inv, item, count, metadata)
            if MidnightVirtual.IsVirtualSource(inv) then
                return MidnightVirtual.HandleInventory('HasItem', inv, item, count or 1) == true
            end
            if api._nativeHas then
                return api._nativeHas(inv, item, count, metadata)
            end
            return (api.GetItemCount(inv, item, metadata) or 0) >= (count or 1)
        end

        function api.CanCarryItem(inv, item, count, metadata)
            if MidnightVirtual.IsVirtualSource(inv) then
                return MidnightVirtual.HandleInventory('CanCarryItem', inv, item, count, metadata) ~= false
            end
            if api._nativeCarry then
                return api._nativeCarry(inv, item, count, metadata)
            end
            return true
        end

        function api.GetInventoryItems(inv)
            if MidnightVirtual.IsVirtualSource(inv) then
                return MidnightUtil.normalizeItems(MidnightVirtual.HandleInventory('GetPlayerInventory', inv) or {})
            end
            return MidnightUtil.normalizeItems(api._nativeItems(inv) or {})
        end

        function api.GetSlot(inv, slot)
            if MidnightVirtual.IsVirtualSource(inv) then
                items = api.GetInventoryItems(inv)
                for i = 1, #items do
                    if items[i].slot == slot then
                        return items[i]
                    end
                end
                return nil
            end
            return MidnightUtil.normalizeSlot(api._nativeSlot and api._nativeSlot(inv, slot), slot)
        end

        function api.SetMetadata(inv, slot, metadata, extra)
            -- Community Bridge order is (inv, itemName, slot, metadata).
            if type(slot) == 'string' and type(metadata) == 'number' then
                slot, metadata = metadata, extra
            end
            if MidnightVirtual.IsVirtualSource(inv) then
                return false
            end
            if api._nativeMeta then
                return api._nativeMeta(inv, slot, metadata)
            end
            return false
        end

        api.GetItemBySlot = api.GetSlot

        function api.OpenPlayerInventory(src, target)
            if MidnightVirtual.IsVirtualSource(target) then
                return MidnightVirtual.HandleInventory('OpenPlayerInventory', target) ~= false
            end
            if api._nativeOpenPlayer then
                return api._nativeOpenPlayer(src, target)
            end
            return false
        end
    end

    return api
end

function MidnightHost.wrapFramework(api)
    if IsDuplicityVersion() then
        api._nativeGetIdentifier = api.GetIdentifier or MidnightHost.missing
        api._nativeGetSource = api.GetSourceFromIdentifier or MidnightHost.missing
        api._nativeGetName = api.GetCharacterName
        api._nativeGetPlayer = api.GetPlayer or MidnightHost.missing
        api._nativeGetPlayerName = api.GetPlayerName or MidnightHost.missing
        api._nativeGetPlayers = api.GetPlayers or function() return {} end
        api._nativeGetJob = api.GetJob
        api._nativeGetJobData = api.GetJobData or MidnightHost.missing
        api._nativeHasJob = api.HasJob or function() return false end
        api._nativeIsDead = api.IsDead or function() return false end
        api._nativeIsLoaded = api.IsLoaded or function() return false end
        api._nativeGetPlayersByJob = api.GetPlayersByJob
        api._nativeSetJob = api.SetJob or function() return false end

        function api.GetIdentifier(src)
            if src == nil then
                return nil
            end
            if MidnightVirtual.IsVirtualSource(src) then
                data = MidnightVirtual.GetPlayerData(src)
                return data and data.citizenid or nil
            end
            return api._nativeGetIdentifier(src)
        end

        api.GetCitizenId = api.GetIdentifier

        function api.GetSourceFromIdentifier(identifier)
            src = api._nativeGetSource(identifier)
            if src then
                return src
            end
            return MidnightVirtual.GetVirtualSource(identifier)
        end

        function api.GetCharacterName(identifier)
            if api._nativeGetName then
                full, first, last = api._nativeGetName(identifier)
                if full then
                    return full, first, last
                end
            end
            session = MidnightVirtual.GetSessionByCitizenId(identifier)
            if session then
                data = MidnightVirtual.GetPlayerData(session.virtualSrc)
                if data then
                    first = data.firstname or 'Dev'
                    last = data.lastname or 'Ped'
                    return ('%s %s'):format(first, last), first, last
                end
            end
            return nil
        end

        function api.GetPlayer(src)
            snapshot = nil
            if MidnightVirtual.IsVirtualSource(src) then
                snapshot = MidnightVirtual.Snapshot(src)
            else
                snapshot = api._nativeGetPlayer(src)
            end
            return MidnightHost.enrichSnapshot(snapshot)
        end

        function api.GetPlayerName(src)
            if MidnightVirtual.IsVirtualSource(src) then
                snapshot = MidnightVirtual.Snapshot(src)
                if not snapshot then
                    return nil
                end
                return snapshot.firstname, snapshot.lastname
            end
            return api._nativeGetPlayerName(src)
        end

        function api.GetPlayers()
            players = api._nativeGetPlayers() or {}
            seen = {}
            out = {}
            for i = 1, #players do
                src = tonumber(players[i]) or players[i]
                if src and not seen[src] then
                    seen[src] = true
                    out[#out + 1] = src
                end
            end
            virtual = MidnightVirtual.GetOnlineSources()
            for i = 1, #virtual do
                src = virtual[i]
                if not seen[src] then
                    seen[src] = true
                    out[#out + 1] = src
                end
            end
            return out
        end

        function api.GetJob(src)
            if type(src) == 'table' then
                if type(src.job) == 'table' then
                    return src.job
                end
                src = src.source or (src.PlayerData and src.PlayerData.source)
            end
            data = api.GetJobData(src)
            return data and data.name or nil
        end

        function api.GetJobData(src)
            if MidnightVirtual.IsVirtualSource(src) then
                return MidnightVirtual.JobData(src)
            end
            return api._nativeGetJobData(src)
        end

        function api.HasJob(src, job, grade, duty)
            if MidnightVirtual.IsVirtualSource(src) then
                data = MidnightVirtual.JobData(src)
                if not data or data.name ~= job then
                    return false
                end
                if grade and (tonumber(data.grade) or 0) < grade then
                    return false
                end
                if duty and data.onDuty ~= true then
                    return false
                end
                return true
            end
            return api._nativeHasJob(src, job, grade, duty)
        end

        function api.IsDead(src)
            if MidnightVirtual.IsVirtualSource(src) then
                return false
            end
            return api._nativeIsDead(src)
        end

        function api.IsLoaded(src)
            if MidnightVirtual.IsVirtualSource(src) then
                return MidnightVirtual.GetPlayerData(src) ~= nil
            end
            return api._nativeIsLoaded(src)
        end

        function api.GetPlayersByJob(jobName, duty)
            sources = {}
            seen = {}
            real = api._nativeGetPlayersByJob and api._nativeGetPlayersByJob(jobName, duty) or {}
            for i = 1, #real do
                src = real[i]
                if src and not seen[src] then
                    seen[src] = true
                    sources[#sources + 1] = src
                end
            end
            sessions = MidnightVirtual.GetOnlineSessions()
            for i = 1, #sessions do
                session = sessions[i]
                if session.job == jobName and (not duty or session.onDuty == true) then
                    src = session.virtualSrc
                    if src and not seen[src] then
                        seen[src] = true
                        sources[#sources + 1] = src
                    end
                end
            end
            return sources
        end

        function api.SetJob(src, name, grade)
            if MidnightVirtual.IsVirtualSource(src) then
                return false
            end
            return api._nativeSetJob(src, name, grade)
        end

        function api.AddJobCount(src, jobName, onDuty)
            MidnightJobCount.Add(src, jobName, onDuty)
        end

        function api.RemoveJobCount(src, jobName)
            MidnightJobCount.Remove(src, jobName)
        end

        function api.GetJobCount(jobName)
            count, onDuty = 0, 0
            players = api.GetPlayers()
            for i = 1, #players do
                data = api.GetJobData(players[i])
                if data and data.name == jobName then
                    count = count + 1
                    if data.onDuty then
                        onDuty = onDuty + 1
                    end
                end
            end
            return count, onDuty
        end

        api.GetMoney = api.GetMoney or function() return 0 end
        api.AddMoney = api.AddMoney or function() return false end
        api.RemoveMoney = api.RemoveMoney or function() return false end
        MidnightMoney.Wrap(api)

        function api.AddItem(src, item, count, metadata, slot)
            return MidnightHostGetModule('inventory').AddItem(src, item, count, metadata, slot)
        end

        function api.RemoveItem(src, item, count, metadata, slot)
            return MidnightHostGetModule('inventory').RemoveItem(src, item, count, metadata, slot)
        end

        api.GetPlayerIdentifier = api.GetIdentifier
        api.GetIsFrameworkAdmin = api.IsAdmin
        api.GetIsPlayerDead = api.IsDead
        api.GetIsPlayerLoaded = api.IsLoaded
        api.GetPlayerJobData = api.GetJobData
        api.GetPlayerSourcesByJob = api.GetPlayersByJob
        api.AddAccountBalance = api.AddMoney
        api.RemoveAccountBalance = api.RemoveMoney
        api.GetAccountBalance = api.GetMoney
        api.getPlayerFromId = api.GetPlayer

        if api._nativeGetJob then
            -- keep adapter GetJob available through GetJobData wrap above
        end
    else
        api.GetIsPlayerDead = api.IsDead
        api.GetIsPlayerLoaded = api.IsLoaded
        api.GetIdentifier = api.GetIdentifier
        api.GetPlayerIdentifier = function()
            return api.GetIdentifier and api.GetIdentifier() or nil
        end

        function api.GetClosestPlayer(coords, maxDistance, includeSelf)
            maxDistance = tonumber(maxDistance) or 5.0
            selfPed = PlayerPedId()
            origin = coords or GetEntityCoords(selfPed)
            closestSrc, closestDistance = nil, nil

            players = GetActivePlayers()
            for i = 1, #players do
                player = players[i]
                ped = GetPlayerPed(player)
                if includeSelf or ped ~= selfPed then
                    dist = #(origin - GetEntityCoords(ped))
                    if dist <= maxDistance and (not closestDistance or dist < closestDistance) then
                        closestDistance = dist
                        closestSrc = GetPlayerServerId(player)
                    end
                end
            end

            virtualSrc, virtualDist = MidnightVirtual.FindClosestPed(origin, maxDistance, includeSelf)
            if virtualSrc and (not closestDistance or virtualDist < closestDistance) then
                closestSrc = virtualSrc
                closestDistance = virtualDist
            end

            return closestSrc, closestDistance
        end
    end

    return api
end

function MidnightHost.enrichSnapshot(snapshot)
    if type(snapshot) ~= 'table' then
        return snapshot
    end
    snapshot.charinfo = snapshot.charinfo or {
        firstname = snapshot.firstname,
        lastname = snapshot.lastname,
    }
    snapshot.PlayerData = snapshot.PlayerData or {
        source = snapshot.source,
        citizenid = snapshot.citizenid or snapshot.identifier,
        charinfo = snapshot.charinfo,
        job = snapshot.job,
        metadata = snapshot.metadata,
    }
    return snapshot
end

function MidnightHost.wrapNotify(api)
    if IsDuplicityVersion() then
        function api.Send(src, data, notifyType, duration)
            src = tonumber(src)
            if not src then
                return
            end
            payload = MidnightUtil.normalizeNotify(data, notifyType, duration)
            if not payload then
                return
            end
            TriggerClientEvent('midnight_bridge:client:notify', src, payload)
        end

        function api.SendNotify(src, message, notifyType, duration)
            return api.Send(src, message, notifyType, duration)
        end

        function api.SendNotification(src, title, message, notifyType, duration)
            if type(title) == 'table' then
                return api.Send(src, title)
            end
            return api.Send(src, {
                title = title,
                description = message,
                type = notifyType,
                duration = duration,
            })
        end
    else
        api._show = api.Show or api.Send or function(payload)
            lib.notify(payload)
        end
        function api.Send(data, notifyType, duration)
            payload = MidnightUtil.normalizeNotify(data, notifyType, duration)
            if not payload then
                return
            end
            return api._show(payload)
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

        RegisterNetEvent('midnight_bridge:client:notify', function(data)
            api.Send(data)
        end)
    end
    return api
end

function MidnightHost.wrapTarget(api)
    if IsDuplicityVersion() or type(api) ~= 'table' then
        return api
    end
    aliases = {
        removeZone = 'RemoveZone',
        addBoxZone = 'AddBoxZone',
        addSphereZone = 'AddSphereZone',
        addLocalEntity = 'AddLocalEntity',
        removeLocalEntity = 'RemoveLocalEntity',
        addEntity = 'AddEntity',
        removeEntity = 'RemoveEntity',
        addGlobalPed = 'AddGlobalPed',
        removeGlobalPed = 'RemoveGlobalPed',
        addGlobalPlayer = 'AddGlobalPlayer',
        removeGlobalPlayer = 'RemoveGlobalPlayer',
        addGlobalVehicle = 'AddGlobalVehicle',
        removeGlobalVehicle = 'RemoveGlobalVehicle',
        addModel = 'AddModel',
        removeModel = 'RemoveModel',
        disableTargeting = 'DisableTargeting',
    }
    for camel, pascal in pairs(aliases) do
        if api[pascal] and api[camel] == nil then
            api[camel] = api[pascal]
        end
    end
    return api
end

function MidnightHost.wrapDispatch(api)
    if not IsDuplicityVersion() then
        return api
    end

    api._nativeSend = api.SendAlert or function() return false end
    function api.SendAlert(src, jobs, coords, data, blip, flash)
        data = data or {}
        blip = blip or {}
        jobs = MidnightUtil.normalizeJobs(jobs)
        if not coords and src then
            ped = GetPlayerPed(src)
            if ped and ped ~= 0 then
                coords = GetEntityCoords(ped)
            end
        end
        coords = coords or vector3(0.0, 0.0, 0.0)
        return api._nativeSend(src, jobs, coords, data, blip, flash)
    end
    return api
end

function MidnightHostGetModule(moduleName)
    if MidnightHost.mounted[moduleName] then
        return MidnightHost.mounted[moduleName]
    end

    while MidnightHost.mounting[moduleName] do
        Wait(0)
    end
    if MidnightHost.mounted[moduleName] then
        return MidnightHost.mounted[moduleName]
    end

    MidnightHost.mounting[moduleName] = true

    provider = Config.Providers and Config.Providers[moduleName] or nil
    api, err = MidnightLoader.LoadModule(moduleName, provider)
    if not api then
        if not (moduleName == 'ui' and not provider) then
            print(('^1[midnight_bridge] Failed to mount %s (%s): %s^0'):format(moduleName, tostring(provider), tostring(err)))
        end
        api = {}
    end

    if moduleName == 'framework' then
        api = MidnightHost.wrapFramework(api)
    elseif moduleName == 'inventory' then
        api = MidnightHost.wrapInventory(api)
    elseif moduleName == 'notify' then
        api = MidnightHost.wrapNotify(api)
    elseif moduleName == 'dispatch' then
        api = MidnightHost.wrapDispatch(api)
    elseif moduleName == 'target' then
        api = MidnightHost.wrapTarget(api)
    elseif moduleName == 'textui' then
        api.SetHold = api.SetHold or function() end
        api.IsOpen = api.IsOpen or function() return false end
    elseif moduleName == 'inputs' then
        api.Alert = api.Alert or function() return 'cancel' end
        api.Close = api.Close or function() end
    elseif moduleName == 'progress' then
        api.Open = api.Open or function() return false end
        api.Circle = api.Circle or api.Open
        api.Active = api.Active or function() return false end
        api.Cancel = api.Cancel or function() end
        api.SkillCheck = api.SkillCheck or function() return false end
        api.SkillCheckActive = api.SkillCheckActive or function() return false end
        api.CancelSkillCheck = api.CancelSkillCheck or function() end
    elseif moduleName == 'menu' then
        api.Open = api.Open or function() return nil end
        api.Close = api.Close or function() end
        api.Register = api.Register or function() end
        api.Show = api.Show or function() end
        api.Hide = api.Hide or api.Close
        api.GetOpen = api.GetOpen or function() return nil end
        api.RegisterList = api.RegisterList or function() end
        api.ShowList = api.ShowList or function() end
        api.HideList = api.HideList or function() end
        api.GetOpenList = api.GetOpenList or function() return nil end
        api.SetListOptions = api.SetListOptions or function() return false end
    elseif moduleName == 'ui' then
        stubs = {
            'AddRadialItem', 'RegisterRadial', 'RemoveRadialItem', 'ClearRadialItems', 'ShowRadial', 'HideRadial',
            'DisableRadial', 'GetRadialId', 'AddOption', 'RemoveOption', 'ShowTimeline', 'UpdateTimeline',
            'HideTimeline', 'IsTimelineOpen', 'OpenDrawer', 'SetDrawer', 'PatchDrawer', 'UpdateDrawer',
            'AppendDrawer', 'CloseDrawer', 'IsDrawerOpen', 'OpenPanel', 'SetPanel', 'PatchPanel', 'UpdatePanel',
            'AppendPanel', 'ClosePanel', 'HidePanel', 'ShowPanel', 'IsPanelOpen', 'IsPanelVisible', 'Alert',
            'CloseAlert', 'OpenInput', 'CloseInput', 'SkillCheck', 'SkillCheckActive', 'CancelSkillCheck',
            'RunMinigame', 'OpenMinigame', 'SetMinigame', 'CloseMinigame', 'MinigameActive', 'PlayMinigame',
            'RegisterMinigame', 'UnregisterMinigame', 'GetMinigames', 'GetMinigame', 'GetMinigameComponents',
            'GetMinigameComponent', 'GetMinigameSettings', 'BuildMinigameFiles', 'OpenMinigameBuilder',
            'SetMinigameBuilder', 'CloseMinigameBuilder', 'IsMinigameBuilderOpen', 'OpenComponentBuilder',
            'SetComponentBuilder', 'CloseComponentBuilder', 'IsComponentBuilderOpen', 'RegisterNotifyType',
            'UnregisterNotifyType', 'ShowSpare', 'HideSpare', 'GetTheme', 'GetThemeDefaults', 'GetThemeLocks',
            'SetTheme', 'ResetTheme', 'IsAdmin',
        }
        for i = 1, #stubs do
            api[stubs[i]] = api[stubs[i]] or function()
                return false
            end
        end
        api.GetResourceName = api.GetResourceName or function()
            return provider or 'none'
        end
    end

    MidnightHost.mounted[moduleName] = api
    MidnightHost.mounting[moduleName] = nil
    return api
end

exports('GetModule', function(moduleName)
    return MidnightHostGetModule(moduleName)
end)

function MidnightHost.wrapExportModule(hostApi)
    if type(hostApi) ~= 'table' then
        return hostApi
    end
    wrapped = {}
    for name, value in pairs(hostApi) do
        valueType = type(value)
        if valueType == 'function' or valueType == 'table' then
            wrapped[name] = function(...)
                return value(...)
            end
        else
            wrapped[name] = value
        end
    end
    return setmetatable(wrapped, {
        __index = function(self, key)
            value = hostApi[key]
            if value == nil then
                return nil
            end
            valueType = type(value)
            if valueType == 'function' or valueType == 'table' then
                method = function(...)
                    return value(...)
                end
                self[key] = method
                return method
            end
            self[key] = value
            return value
        end,
    })
end

exports('GetBridge', function()
    return setmetatable({
        name = 'midnight_bridge',
        context = IsDuplicityVersion() and 'server' or 'client',
        resource = GetInvokingResource() or 'midnight_bridge',
        isHost = false,
        Locale = function(key, ...)
            resourceName = GetInvokingResource() or GetCurrentResourceName()
            return MidnightLocale(resourceName, key, ...)
        end,
    }, {
        __index = function(self, key)
            if key == 'Language' then
                language = { Locale = self.Locale }
                rawset(self, 'Language', language)
                return language
            end
            if key == 'getPlayerFromId' then
                method = function(src)
                    return self.Framework.GetPlayer(src)
                end
                rawset(self, 'getPlayerFromId', method)
                return method
            end
            if key == 'getJob' then
                method = function(player)
                    return self.Framework.GetJob(player)
                end
                rawset(self, 'getJob', method)
                return method
            end
            moduleName = ({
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
            })[key]
            if not moduleName then
                return nil
            end
            api = MidnightHost.wrapExportModule(MidnightHostGetModule(moduleName))
            rawset(self, key, api)
            return api
        end,
    })
end)

exports('GetProviders', function()
    return Config.Providers
end)

exports('Locale', function(resourceName, key, ...)
    return MidnightLocale(resourceName, key, ...)
end)

CreateThread(function()
    modules = { 'framework', 'inventory', 'notify', 'textui', 'inputs', 'target', 'dispatch', 'banking', 'menu', 'progress', 'ui', 'callback' }
    for i = 1, #modules do
        name = modules[i]
        sideOk = true
        if not IsDuplicityVersion() and name == 'banking' then
            sideOk = false
        end
        if IsDuplicityVersion() and (name == 'textui' or name == 'inputs' or name == 'target' or name == 'menu') then
            -- server still mounts a small stub if present; skip eager load
            sideOk = false
        end
        if sideOk then
            MidnightHostGetModule(name)
        end
    end
end)

if not IsDuplicityVersion() then
    -- Client TextUI/Inputs/Target are available immediately after first index.
end
