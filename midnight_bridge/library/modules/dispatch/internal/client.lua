RegisterNetEvent('midnight_bridge:client:internalDispatch', function(payload)
    if GetInvokingResource() then
        return
    end
    if type(payload) ~= 'table' or not payload.coords then
        return
    end

    local coords = payload.coords
    local blipData = payload.blip or {}
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, blipData.sprite or 161)
    SetBlipColour(blip, blipData.colour or blipData.color or 1)
    SetBlipScale(blip, blipData.scale or 1.0)
    SetBlipAsShortRange(blip, true)
    SetBlipFlashes(blip, blipData.flash or payload.flash or false)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(blipData.text or payload.title or 'Dispatch')
    EndTextCommandSetBlipName(blip)

    local length = tonumber(blipData.length or payload.length) or 8
    CreateThread(function()
        Wait(math.min(math.max(length, 1), 90) * 1000)
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end)

    local notify = MidnightHostGetModule('notify')
    if notify and notify.Send then
        notify.Send({
            title = payload.title or 'Dispatch',
            description = payload.description or '',
            type = 'warning',
            duration = 8000,
        })
    end
end)

return {}
