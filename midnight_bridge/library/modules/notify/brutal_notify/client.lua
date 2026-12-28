local notify = {}

function notify.Show(data)
    exports['brutal_notify']:SendAlert(data.title, data.description or '', data.duration or 3000, data.type or 'inform', false)
end

return notify
