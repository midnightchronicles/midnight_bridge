dispatch = {}

function dispatch.SendAlert(_, jobs, coords, data, blip, flash)
    data = data or {}
    mark = MidnightDispatch.blip(blip, data)
    exports.core_dispatch:sendAlert({
        code = data.code or 'CALL',
        message = MidnightDispatch.text(data),
        extraInfo = data.extraInfo or {},
        coords = coords,
        priority = flash == true,
        job = jobs,
        time = MidnightDispatch.seconds(data, blip, 180) * 1000,
        blip = mark.sprite,
        color = mark.color,
    })
    return true
end

return dispatch
