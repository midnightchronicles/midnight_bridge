local textui = {}
local open = false

function textui.Show(text)
    if not text then
        return
    end
    exports['jg-textui']:DrawText(text)
    open = true
end

function textui.Hide()
    exports['jg-textui']:HideText()
    open = false
end

function textui.IsOpen()
    return open
end

return textui
