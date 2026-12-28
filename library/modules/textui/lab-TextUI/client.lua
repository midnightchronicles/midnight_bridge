local textui = {}
local open = false

function textui.Show(text)
    if not text then
        return
    end
    exports['lab-TextUI']:Show(text)
    open = true
end

function textui.Hide()
    exports['lab-TextUI']:Hide()
    open = false
end

function textui.IsOpen()
    return open
end

return textui
