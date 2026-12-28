local notify = {}

function notify.Show(data)
    exports['ZSX_UIV2']:Notification(data.title, data.description or '', data.icon, data.duration or 3000)
end

return notify
