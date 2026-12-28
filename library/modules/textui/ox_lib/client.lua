local textui = {}
local open = false

function textui.Show(text, options)
    if not text then
        return
    end
    lib.showTextUI(text, options)
    open = true
end

function textui.Hide()
    lib.hideTextUI()
    open = false
end

function textui.IsOpen()
    if lib.isTextUIOpen then
        return lib.isTextUIOpen()
    end
    return open
end

return textui
