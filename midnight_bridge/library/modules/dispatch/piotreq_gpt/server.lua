dispatch = {}

function dispatch.SendAlert(src, _, coords, data, blip)
    data = data or {}
    mark = MidnightDispatch.blip(blip, data)
    exports['piotreq_gpt']:SendAlert(src, {
        title = MidnightDispatch.text(data),
        code = data.code or 'CALL',
        icon = data.icon or 'fa-solid fa-bell',
        info = {
            { icon = 'fa-solid fa-road', isStreet = true },
            { icon = data.icon or 'fa-solid fa-bell', data = MidnightDispatch.text(data) },
        },
        blip = {
            scale = mark.scale,
            sprite = mark.sprite,
            category = 1,
            color = mark.color,
            hidden = false,
            priority = 3,
            short = true,
            alpha = 180,
            name = data.title or 'Dispatch',
        },
        type = 'normal',
        canAnswer = true,
        maxOfficers = 4,
        time = mark.length or 8,
        notifyTime = 7000,
        coords = coords,
    })
    return true
end

return dispatch
