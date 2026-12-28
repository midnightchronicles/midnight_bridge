local progress = {}

function progress.Open(data)
    if not data or not lib or not lib.progressBar then
        return false
    end
    return lib.progressBar(data) == true
end

function progress.Circle(data)
    if not data or not lib or not lib.progressCircle then
        return progress.Open(data)
    end
    return lib.progressCircle(data) == true
end

function progress.Active()
    return lib and lib.progressActive and lib.progressActive() == true or false
end

function progress.Cancel()
    if lib and lib.cancelProgress then
        lib.cancelProgress()
    end
end

function progress.SkillCheck(difficulty, inputs)
    if lib and lib.skillCheck then
        return lib.skillCheck(difficulty, inputs) == true
    end
    return false
end

function progress.SkillCheckActive()
    return lib and lib.skillCheckActive and lib.skillCheckActive() == true or false
end

function progress.CancelSkillCheck()
    if lib and lib.cancelSkillCheck then
        lib.cancelSkillCheck()
    end
end

return progress
