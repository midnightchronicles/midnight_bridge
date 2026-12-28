local textui = {}
local open = false

function textui.Show(text)
    if not text then
        return
    end
    TriggerEvent('cd_drawtextui:ShowUI', 'show', text)
    open = true
end

function textui.Hide()
    TriggerEvent('cd_drawtextui:HideUI')
    open = false
end

function textui.IsOpen()
    return open
end

return textui
