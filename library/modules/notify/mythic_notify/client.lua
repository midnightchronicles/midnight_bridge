local notify = {}

function notify.Show(data)
    exports['mythic_notify']:SendAlert(data.type or 'inform', data.description or '', data.duration or 3000, data.title)
end

return notify
