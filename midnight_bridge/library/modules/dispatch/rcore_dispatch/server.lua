dispatch = {}

function dispatch.SendAlert(_, jobs, coords, data, blip, flash)
    data = data or {}
    mark = MidnightDispatch.blip(blip, data)
    TriggerEvent('rcore_dispatch:server:sendAlert', {
        code = data.code or 'CALL',
        default_priority = flash and 'high' or (data.priority or 'medium'),
        coords = coords,
        job = jobs,
        text = MidnightDispatch.text(data),
        type = data.alertType or 'alerts',
        blip_time = MidnightDispatch.seconds(data, blip, 180),
        blip = {
            sprite = mark.sprite,
            colour = mark.colour,
            scale = mark.scale,
            text = mark.text,
            flashes = mark.flash or flash,
            radius = mark.radius,
        },
    })
    return true
end

return dispatch
