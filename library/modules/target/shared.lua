local TargetUtil = {}

function TargetUtil.optionNames(optionNames)
    if type(optionNames) == 'string' then
        return { optionNames }
    end
    return optionNames
end

function TargetUtil.asList(value)
    if type(value) == 'table' then
        return value
    end
    return { value }
end

function TargetUtil.qbOptions(options, zone)
    local converted = {}
    options = options or {}
    zone = zone or {}

    for i = 1, #options do
        local option = options[i]
        local entry = {
            type = option.event and 'client' or option.serverEvent and 'server' or 'client',
            event = option.event or option.serverEvent,
            icon = option.icon,
            item = option.items or option.item,
            label = option.label or option.name,
            job = option.groups or option.job,
            canInteract = option.canInteract,
        }

        if option.onSelect then
            entry.action = function(entity)
                local coords = zone.coords
                if entity and DoesEntityExist(entity) then
                    coords = GetEntityCoords(entity)
                end
                coords = coords or GetEntityCoords(PlayerPedId())
                option.onSelect({
                    entity = entity,
                    coords = coords,
                    distance = #(GetEntityCoords(PlayerPedId()) - coords),
                    zone = zone.name,
                })
            end
        end

        converted[#converted + 1] = entry
    end

    return converted
end

function TargetUtil.focusOptions(options)
    local converted = {}
    for i = 1, #(options or {}) do
        local option = options[i]
        local entry = {}
        for key, value in pairs(option) do
            entry[key] = value
        end
        if entry.onSelect and not entry.action then
            entry.action = entry.onSelect
        end
        if entry.groups and not entry.job then
            entry.job = entry.groups
        end
        if not entry.label and entry.name then
            entry.label = entry.name
        end
        converted[i] = entry
    end
    return converted
end

function TargetUtil.distance(options, fallback)
    return options and options[1] and options[1].distance or fallback or 2.0
end

function TargetUtil.netEntities(netIds)
    local entities = {}
    local list = TargetUtil.asList(netIds)
    for i = 1, #list do
        entities[i] = NetworkGetEntityFromNetworkId(list[i])
    end
    return entities
end
