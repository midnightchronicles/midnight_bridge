dispatch = {}

function dispatch.SendAlert(_, _, coords, data, blip)
    if GetResourceState('redutzu-mdt') ~= 'started' then
        return false
    end
    data = data or {}
    mark = MidnightDispatch.blip(blip, data)
    TriggerEvent('redutzu-mdt:server:addDispatchToMDT', {
        code = data.code or 'CALL',
        title = data.title or MidnightDispatch.text(data),
        street = mark.text or '',
        duration = MidnightDispatch.seconds(data, blip, 60) * 1000,
        coords = { x = coords.x, y = coords.y, z = coords.z },
    })
    return true
end

return dispatch
