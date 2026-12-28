local ui = {}

function ui.AddRadialItem(items)
    exports.midnight_ui:addRadialItem(items)
end

function ui.RegisterRadial(data)
    exports.midnight_ui:registerRadial(data)
end

function ui.RemoveRadialItem(id)
    exports.midnight_ui:removeRadialItem(id)
end

function ui.ClearRadialItems()
    exports.midnight_ui:clearRadialItems()
end

function ui.ShowRadial(id)
    exports.midnight_ui:showRadialMenu(id)
end

function ui.HideRadial()
    exports.midnight_ui:hideRadial()
end

function ui.DisableRadial(state)
    exports.midnight_ui:disableRadial(state)
end

function ui.GetRadialId()
    return exports.midnight_ui:getCurrentRadialId()
end

function ui.AddOption(data, id)
    local ok, result = pcall(function()
        return exports.midnight_ui:AddOption(data, id)
    end)
    if ok then
        return result
    end
    ui.AddRadialItem(data)
    return data and data.id
end

function ui.RemoveOption(id)
    local ok = pcall(function()
        exports.midnight_ui:RemoveOption(id)
    end)
    if not ok then
        ui.RemoveRadialItem(id)
    end
end

function ui.ShowTimeline(data)
    exports.midnight_ui:showTimeline(data)
end

function ui.UpdateTimeline(id, data)
    exports.midnight_ui:updateTimeline(id, data)
end

function ui.HideTimeline()
    exports.midnight_ui:hideTimeline()
end

function ui.IsTimelineOpen()
    return exports.midnight_ui:isTimelineOpen() == true
end

function ui.OpenDrawer(view, handler)
    return exports.midnight_ui:openDrawer(view, handler)
end

function ui.SetDrawer(view)
    return exports.midnight_ui:setDrawer(view)
end

function ui.PatchDrawer(blockId, block)
    return exports.midnight_ui:patchDrawer(blockId, block)
end

function ui.UpdateDrawer(blockId, props)
    return exports.midnight_ui:updateDrawer(blockId, props)
end

function ui.AppendDrawer(blockId, items, opts)
    return exports.midnight_ui:appendDrawer(blockId, items, opts)
end

function ui.CloseDrawer()
    return exports.midnight_ui:closeDrawer()
end

function ui.IsDrawerOpen()
    return exports.midnight_ui:isDrawerOpen() == true
end

function ui.OpenPanel(view, handler)
    return exports.midnight_ui:openPanel(view, handler)
end

function ui.SetPanel(view)
    return exports.midnight_ui:setPanel(view)
end

function ui.PatchPanel(blockId, block)
    return exports.midnight_ui:patchPanel(blockId, block)
end

function ui.UpdatePanel(blockId, props)
    return exports.midnight_ui:updatePanel(blockId, props)
end

function ui.AppendPanel(blockId, items, opts)
    return exports.midnight_ui:appendPanel(blockId, items, opts)
end

function ui.ClosePanel()
    return exports.midnight_ui:closePanel()
end

function ui.HidePanel()
    return exports.midnight_ui:hidePanel()
end

function ui.ShowPanel()
    return exports.midnight_ui:showPanel()
end

function ui.IsPanelOpen()
    return exports.midnight_ui:isPanelOpen() == true
end

function ui.IsPanelVisible()
    return exports.midnight_ui:isPanelVisible() == true
end

function ui.Alert(data)
    return exports.midnight_ui:alert(data or {})
end

function ui.CloseAlert()
    exports.midnight_ui:closeAlert()
end

function ui.OpenInput(data)
    return exports.midnight_ui:input(data)
end

function ui.CloseInput()
    exports.midnight_ui:closeInput()
end

function ui.SkillCheck(difficulty, inputs)
    return exports.midnight_ui:skillCheck(difficulty, inputs) == true
end

function ui.SkillCheckActive()
    return exports.midnight_ui:skillCheckActive() == true
end

function ui.CancelSkillCheck()
    exports.midnight_ui:cancelSkillCheck()
end

function ui.RunMinigame(spec)
    return exports.midnight_ui:runMinigame(spec) == true
end

function ui.OpenMinigame(spec, handler)
    return exports.midnight_ui:openMinigame(spec, handler)
end

function ui.SetMinigame(spec)
    return exports.midnight_ui:setMinigame(spec)
end

function ui.CloseMinigame()
    return exports.midnight_ui:closeMinigame()
end

function ui.MinigameActive()
    return exports.midnight_ui:minigameActive() == true
end

function ui.PlayMinigame(id, opts)
    return exports.midnight_ui:play(id, opts) == true
end

function ui.RegisterMinigame(def)
    return exports.midnight_ui:registerMinigame(def)
end

function ui.UnregisterMinigame(id)
    return exports.midnight_ui:unregisterMinigame(id)
end

function ui.GetMinigames()
    return exports.midnight_ui:getMinigames()
end

function ui.GetMinigame(id)
    return exports.midnight_ui:getMinigame(id)
end

function ui.GetMinigameComponents()
    return exports.midnight_ui:getMinigameComponents()
end

function ui.GetMinigameComponent(id)
    return exports.midnight_ui:getMinigameComponent(id)
end

function ui.GetMinigameSettings(id)
    return exports.midnight_ui:getMinigameSettings(id)
end

function ui.BuildMinigameFiles(def)
    return exports.midnight_ui:buildMinigameFiles(def)
end

function ui.OpenMinigameBuilder(view, handler)
    return exports.midnight_ui:openMinigameBuilder(view, handler)
end

function ui.SetMinigameBuilder(view)
    return exports.midnight_ui:setMinigameBuilder(view)
end

function ui.CloseMinigameBuilder()
    return exports.midnight_ui:closeMinigameBuilder()
end

function ui.IsMinigameBuilderOpen()
    return exports.midnight_ui:isMinigameBuilderOpen() == true
end

function ui.OpenComponentBuilder(view, handler)
    return exports.midnight_ui:openComponentBuilder(view, handler)
end

function ui.SetComponentBuilder(view)
    return exports.midnight_ui:setComponentBuilder(view)
end

function ui.CloseComponentBuilder()
    return exports.midnight_ui:closeComponentBuilder()
end

function ui.IsComponentBuilderOpen()
    return exports.midnight_ui:isComponentBuilderOpen() == true
end

function ui.RegisterNotifyType(def)
    return exports.midnight_ui:registerNotifyType(def)
end

function ui.UnregisterNotifyType(id)
    return exports.midnight_ui:unregisterNotifyType(id)
end

function ui.ShowSpare(id, data)
    return exports.midnight_ui:showSpare(id, data)
end

function ui.HideSpare(id)
    return exports.midnight_ui:hideSpare(id)
end

return ui
