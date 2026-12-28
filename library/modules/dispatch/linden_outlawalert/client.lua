RegisterNetEvent('midnight_bridge:client:lindenDispatch', function(payload)
    if GetInvokingResource() then
        return
    end
    payload = payload or {}
    local data = payload.data or {}
    TriggerServerEvent('wf-alerts:svNotify', {
        dispatchData = {
            displayCode = data.code or '211',
            description = data.description or data.title or 'Alert',
            isImportant = 0,
            recipientList = payload.jobs or { 'police' },
            length = data.length or '10000',
            infoM = data.icon or 'fas fa-question',
            info = data.description or data.title or 'Alert',
        },
        caller = 'Anonymous',
        coords = payload.coords or GetEntityCoords(PlayerPedId()),
    })
end)

return {}
