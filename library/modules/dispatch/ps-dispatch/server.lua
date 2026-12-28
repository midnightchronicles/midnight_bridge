dispatch = {}

function dispatch.SendAlert(_, jobs, coords, data, blip, flash)
    data = data or {}
    mark = MidnightDispatch.blip(blip, data)
    payload = {
        message = data.title or MidnightDispatch.text(data),
        code = data.code,
        codeName = data.codeName or data.code or 'midnight_alert',
        coords = coords,
        jobs = jobs,
        icon = data.icon,
        information = data.description,
        priority = flash and 1 or 2,
        alertTime = data.alertTime,
        sprite = mark.sprite,
        color = mark.color,
        scale = mark.scale,
        length = mark.length,
        flash = mark.flash or flash,
        sound = data.sound,
        sound2 = data.sound2,
    }
    TriggerEvent('ps-dispatch:server:notify', payload)
    return true
end

return dispatch
