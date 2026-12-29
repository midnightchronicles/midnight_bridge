-- Resolves Config "auto" pins and publishes Config.Providers.
-- Prefer started resources, then names another resource provides, then installed-but-not-started, then fallback.
-- qb-framework and esx-framework stay manual-only inventory fallbacks.

local modules = {
    framework = { 
        configKey = 'Framework', 
        'qbx_core', 
        'qb-core', 
        'es_extended' 
    },
    inventory = {
        configKey = 'Inventory',
        'ox_inventory',
        'm-Inventory',
        'one_inventory',
        'jaksam_inventory',
        'tgiann-inventory',
        'codem-inventory',
        'core_inventory',
        'origen_inventory',
        'qs-inventory',
        'qb-inventory',
        'ps-inventory',
        'jpr-inventory',
    },
    target = { configKey = 'Target', 'ox_target', 'tgiann-target', 'core_focus', 'qb-target', 'sleepless_interact' },
    notify = {
        configKey = 'Notify',
        fallback = 'internal',
        'midnight_ui',
        'ox_lib',
        'vms_notifyv2',
        'codem-notification',
        'brutal_notify',
        'fl-notify',
        'mythic_notify',
        'okokNotify',
        'pnotify',
        'solaire_notify',
        't-notify',
        'lation_ui',
        'wasabi_notify',
        'zsx_uiv2',
        'r_notify',
    },
    inputs = { configKey = 'Inputs', 'midnight_ui', 'ox_lib', 'lation_ui', 'qb-input' },
    textui = {
        configKey = 'TextUI',
        'midnight_ui',
        'ox_lib',
        'lation_ui',
        'okokTextUI',
        'cd_drawtextui',
        'jg-textui',
        'lab-TextUI',
        'lab-HintUI',
        'zsx_uiv2',
    },
    dispatch = {
        configKey = 'Dispatch',
        fallback = 'internal',
        'kartik-mdt',
        'ps-dispatch',
        'cd_dispatch',
        'tk_dispatch',
        'rcore_dispatch',
        'lb-tablet',
        'origen_police',
        'core_dispatch',
        'codem-dispatch',
        'wasabi_mdt',
        'redutzu-mdt',
        'qs_dispatch',
        'qs-dispatch',
        'piotreq_gpt',
        'linden_outlawalert',
        'fd_dispatch',
        'emergencydispatch',
        'bub-mdt',
    },
    menu = { configKey = 'Menu', 'midnight_ui', 'ox_lib', 'lation_ui', 'qb-menu' },
    progress = {
        configKey = 'Progress',
        'midnight_ui',
        'ox_lib',
        'lation_ui',
        'wasabi_uikit',
        'progressbar',
        'zsx_uiv2',
    },
    ui = { configKey = 'UI', 'midnight_ui' },
    banking = {
        configKey = 'Banking',
        fallback = 'internal',
        'midnight_banking',
        'qb-banking',
        'okokBanking',
        'renewed-banking',
        'Renewed-Banking',
        'wasabi_banking',
        'kartik-banking',
        'fd_banking',
        'dhs-banking',
        'DHS-BankingSim',
        'tgg-banking',
        'tgiann-bank',
    },
}

-- GetResourceState also says 'started' for a name that another resource `provide`s. one_inventory
-- provides ox_inventory, for example, so real resource names have to be checked first.
local installed = {}
for i = 0, GetNumResources() - 1 do
    local name = GetResourceByFindIndex(i)
    if name then
        installed[name] = true
    end
end

local function isStarted(name)
    return installed[name] and GetResourceState(name) == 'started'
end

local function provides(resource, name)
    for i = 0, (GetNumResourceMetadata(resource, 'provide') or 0) - 1 do
        if GetResourceMetadata(resource, 'provide', i) == name then
            return true
        end
    end

    return false
end

-- A stopped resource also reads as 'started' while another one provides its name, so the provider wins.
local function isReplaced(entry, name)
    for i = 1, #entry do
        local other = entry[i]
        if other ~= name and isStarted(other) and provides(other, name) then
            return true
        end
    end

    return false
end

local function resolveAuto(entry, value)
    if value ~= nil and value ~= 'auto' then
        return value
    end

    for i = 1, #entry do
        if isStarted(entry[i]) and not isReplaced(entry, entry[i]) then
            return entry[i]
        end
    end

    for i = 1, #entry do
        if GetResourceState(entry[i]) == 'started' then
            return entry[i]
        end
    end

    for i = 1, #entry do
        if GetResourceState(entry[i]) ~= 'missing' then
            return entry[i]
        end
    end

    return entry.fallback
end

Config.Providers = {}

local summary = {}

for moduleName, entry in pairs(modules) do
    local configured = Config[entry.configKey]
    local resolved = resolveAuto(entry, configured)
    local aliases = {
        ['Renewed-Banking'] = 'renewed-banking',
        ['DHS-BankingSim'] = 'dhs-banking',
        ['qs-dispatch'] = 'qs_dispatch',
    }
    resolved = aliases[resolved] or resolved
    if moduleName == 'ui' and (resolved == 'none' or resolved == 'internal' or resolved == nil) then
        resolved = nil
    end

    Config[entry.configKey] = resolved
    Config.Providers[moduleName] = resolved

    summary[#summary + 1] = {
        module = moduleName,
        provider = resolved,
        manual = configured ~= nil and configured ~= 'auto',
        fallback = resolved ~= nil and resolved == entry.fallback,
    }
end

if IsDuplicityVersion() then
    table.sort(summary, function(a, b)
        return a.module < b.module
    end)

    print('^5[midnight_bridge]^7 detected providers:')
    for i = 1, #summary do
        local row = summary[i]
        local provider = row.provider or '^1none^7'
        local source = row.manual and 'manual' or 'auto'
        if row.fallback then
            source = source .. ', fallback'
        end
        print(('  ^7%-12s^0 -> %s ^8(%s)^0'):format(row.module, provider, source))
    end
end
