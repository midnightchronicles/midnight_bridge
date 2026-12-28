ui = {}

function ui.Alert(src, data)
    src = tonumber(src)
    if not src then
        return nil
    end
    return exports.midnight_ui:alert(src, data or {})
end

function ui.OpenInput(src, data)
    src = tonumber(src)
    if not src then
        return nil
    end
    return exports.midnight_ui:input(src, data or {})
end

function ui.SkillCheck(src, difficulty, inputs)
    src = tonumber(src)
    if not src then
        return false
    end
    return exports.midnight_ui:skillCheck(src, difficulty, inputs) == true
end

function ui.GetTheme()
    return exports.midnight_ui:getTheme()
end

function ui.GetThemeDefaults()
    return exports.midnight_ui:getThemeDefaults()
end

function ui.GetThemeLocks()
    return exports.midnight_ui:getThemeLocks()
end

function ui.SetTheme(patch)
    return exports.midnight_ui:setTheme(patch)
end

function ui.ResetTheme()
    return exports.midnight_ui:resetTheme()
end

function ui.IsAdmin(src)
    return exports.midnight_ui:isAdmin(src) == true
end

function ui.GetMinigameSettings(id)
    return exports.midnight_ui:getMinigameSettings(id)
end

return ui
