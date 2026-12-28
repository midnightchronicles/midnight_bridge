local progress = {}

function progress.Open(data)
    if not data then
        return false
    end
    return lib.progressBar(data) == true
end

function progress.Circle(data)
    if not data then
        return false
    end
    return lib.progressCircle(data) == true
end

function progress.Active()
    return lib.progressActive() == true
end

function progress.Cancel()
    lib.cancelProgress()
end

function progress.SkillCheck(difficulty, inputs)
    return lib.skillCheck(difficulty, inputs) == true
end

function progress.SkillCheckActive()
    return lib.skillCheckActive and lib.skillCheckActive() == true or false
end

function progress.CancelSkillCheck()
    if lib.cancelSkillCheck then
        lib.cancelSkillCheck()
    end
end

return progress
