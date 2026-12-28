local notify = {}

function notify.Show(data)
    exports.vms_notifyv2:Notification({
        title = data.title,
        description = data.description,
        type = data.type or 'inform',
        time = data.duration or 3000,
    })
end

return notify
