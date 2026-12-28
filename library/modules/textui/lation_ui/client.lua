local ui = exports.lation_ui
local textui = {}
local showing = false

function textui.Show(text, options)
    if type(text) ~= 'string' or text == '' then
        return
    end
    options = options or {}
    ui:showText({
        title = options.title,
        description = text,
        keybind = options.keybind or options.key,
        icon = options.icon,
        iconColor = options.iconColor,
        iconAnimation = options.iconAnimation,
        alignIcon = options.alignIcon,
        position = options.position or 'right-center',
        options = options.options or options.keys,
        bgColor = options.bgColor,
        txtColor = options.txtColor,
    })
    showing = true
end

function textui.Hide()
    ui:hideText()
    showing = false
end

function textui.IsOpen()
    if ui.isOpen then
        return ui:isOpen() == true
    end
    return showing
end

return textui
