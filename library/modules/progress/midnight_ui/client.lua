local progress = {}

function progress.Open(data)
    if not data then
        return false
    end
    return exports.midnight_ui:progressBar(data) == true
end

function progress.Circle(data)
    if not data then
        return false
    end
    return exports.midnight_ui:progressCircle(data) == true
end

function progress.Active()
    return exports.midnight_ui:progressActive() == true
end

function progress.Cancel()
    exports.midnight_ui:cancelProgress()
end

function progress.SkillCheck(difficulty, inputs)
    return exports.midnight_ui:skillCheck(difficulty, inputs) == true
end

function progress.SkillCheckActive()
    return exports.midnight_ui:skillCheckActive() == true
end

function progress.CancelSkillCheck()
    exports.midnight_ui:cancelSkillCheck()
end

return progress
