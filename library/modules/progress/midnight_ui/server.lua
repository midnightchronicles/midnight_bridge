progress = {}

function progress.SkillCheck(src, difficulty, inputs)
    src = tonumber(src)
    if not src then
        return false
    end
    return exports.midnight_ui:skillCheck(src, difficulty, inputs) == true
end

return progress
