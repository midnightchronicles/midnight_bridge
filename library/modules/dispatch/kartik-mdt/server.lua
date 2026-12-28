dispatch = {}

function dispatch.SendAlert(_, jobs, coords, data, blip, flash)
    if GetResourceState('kartik-mdt') ~= 'started' then
        return false
    end
    data = data or {}
    mark = MidnightDispatch.blip(blip, data)
    TriggerEvent('kartik-mdt:server:sendDispatchNotification', {
        title = data.title or MidnightDispatch.text(data),
        code = data.code or 'CALL',
        description = MidnightDispatch.text(data),
        location = mark.text or '',
        sound = data.sound or 'dispatch',
        type = data.type or 'Alert',
        x = coords.x,
        y = coords.y,
        z = coords.z,
        flash = flash == true,
        blip = {
            radius = mark.radius or 0.0,
            sprite = mark.sprite,
            color = mark.color,
            scale = mark.scale,
            length = mark.length,
        },
        jobs = MidnightUtil.jobSet(jobs),
    })
    return true
end

return dispatch
