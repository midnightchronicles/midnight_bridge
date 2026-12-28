dispatch = {}

function dispatch.SendAlert(src, jobs, coords, data, blip)
    data = data or {}
    mark = MidnightDispatch.blip(blip, data)
    exports.fd_dispatch:addAlert({
        source = src,
        title = data.title or MidnightDispatch.text(data),
        description = MidnightDispatch.text(data),
        groups = jobs,
        code = data.code or 'CALL',
        priority = data.priority or 2,
        location = coords,
        blip = {
            title = mark.text or data.title,
            coords = coords,
            sprite = mark.sprite,
            color = mark.color,
            scale = mark.scale,
            flashes = mark.flash == true,
            time = MidnightDispatch.seconds(data, blip, 180) * 1000,
        },
    })
    return true
end

return dispatch
