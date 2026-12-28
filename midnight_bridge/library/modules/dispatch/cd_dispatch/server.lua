dispatch = {}

function dispatch.SendAlert(_, jobs, coords, data, blip, flash)
    data = data or {}
    mark = MidnightDispatch.blip(blip, data)
    TriggerEvent('cd_dispatch:AddNotification', {
        job_table = jobs,
        coords = coords,
        title = data.title or data.code or MidnightDispatch.text(data),
        message = MidnightDispatch.text(data),
        flash = flash and 1 or 0,
        unique_id = ('mb-%s-%s'):format(os.time(), math.random(1000, 9999)),
        sound = data.sound or 1,
        blip = {
            sprite = mark.sprite,
            scale = mark.scale,
            colour = mark.colour,
            flashes = mark.flash or flash,
            text = mark.text,
            time = mark.length,
            radius = mark.radius or 0,
        },
    })
    return true
end

return dispatch
