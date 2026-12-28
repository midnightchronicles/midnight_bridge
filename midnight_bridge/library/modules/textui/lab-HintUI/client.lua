local textui = {}
local open = false

function textui.Show(text, options)
    if not text then
        return
    end
    exports['lab-HintUI']:Show(text, options and options.title or 'Hint')
    open = true
end

function textui.Hide()
    if exports['lab-HintUI'].Hide then
        exports['lab-HintUI']:Hide()
    end
    open = false
end

function textui.IsOpen()
    return open
end

return textui
