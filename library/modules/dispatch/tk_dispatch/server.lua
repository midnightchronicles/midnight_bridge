dispatch = {}

function dispatch.SendAlert(_, jobs, coords, data, blip, flash)
    data = data or {}
    mark = MidnightDispatch.blip(blip, data)
    call = {
        title = data.title or MidnightDispatch.text(data),
        code = data.code,
        message = data.description,
        coords = coords,
        jobs = jobs,
        flash = flash == true,
        playSound = data.playSound ~= false,
        location = mark.text,
    }
    if mark.sprite or mark.color or mark.scale then
        call.blip = {
            sprite = mark.sprite,
            scale = mark.scale,
            color = mark.color,
            flash = mark.flash or flash,
            radius = mark.radius,
        }
    end
    exports.tk_dispatch:addCall(call)
    return true
end

return dispatch
