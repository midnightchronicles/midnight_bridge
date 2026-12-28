dispatch = {}

function dispatch.SendAlert(src, jobs, coords, data, blip, flash)
    if GetResourceState('wasabi_mdt') ~= 'started' then
        return false
    end
    data = data or {}
    mark = MidnightDispatch.blip(blip, data)
    exports.wasabi_mdt:CreateDispatch({
        type = data.type or data.code or 'call',
        title = data.title or MidnightDispatch.text(data),
        description = MidnightDispatch.text(data),
        location = mark.text or '',
        coords = { x = coords.x, y = coords.y, z = coords.z },
        priority = flash and 4 or 2,
        status = 'open',
        created_by = tostring(src or 'midnight_bridge'),
        created_by_name = type(src) == 'number' and GetPlayerName(src) or 'midnight_bridge',
        departments = jobs,
    })
    return true
end

return dispatch
