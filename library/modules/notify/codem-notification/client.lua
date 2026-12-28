local notify = {}

function notify.Show(data)
    TriggerEvent('codem-notification:Create', data.description or '', data.type or 'inform', nil, data.duration or 5000)
end

return notify
