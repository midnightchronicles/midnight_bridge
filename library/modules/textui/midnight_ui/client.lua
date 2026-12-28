local textui = {}

function textui.Show(text, options)
    if not text then
        return
    end
    exports.midnight_ui:showTextUI(text, options)
end

function textui.Hide()
    exports.midnight_ui:hideTextUI()
end

function textui.IsOpen()
    local open = exports.midnight_ui:isTextUIOpen()
    return open == true
end

function textui.SetHold(progress)
    exports.midnight_ui:setTextUIHold(progress)
end

return textui
