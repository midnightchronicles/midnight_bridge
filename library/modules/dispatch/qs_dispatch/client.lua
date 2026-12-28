RegisterNetEvent('midnight_bridge:client:qsDispatch', function(payload)
    if GetInvokingResource() then
        return
    end
    payload = payload or {}
    local data = payload.data or {}
    local mark = MidnightDispatch and MidnightDispatch.blip(payload.blip, data) or (payload.blip or {})
    TriggerServerEvent('qs-dispatch:server:CreateDispatchCall', {
        job = payload.jobs or { 'police' },
        callLocation = payload.coords or vector3(0.0, 0.0, 0.0),
        callCode = {
            code = data.code or 'CALL',
            snippet = data.title or 'Dispatch',
        },
        message = data.description or data.title,
        flashes = false,
        image = data.image,
        blip = {
            sprite = mark.sprite,
            scale = mark.scale,
            colour = mark.colour or mark.color,
            flashes = mark.flash == true,
            text = mark.text or data.title,
            time = ((mark.length or 3) * 60 * 1000),
        },
    })
end)

return {}
