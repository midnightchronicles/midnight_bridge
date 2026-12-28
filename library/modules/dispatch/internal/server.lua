dispatch = {}

function dispatch.SendAlert(_, jobs, coords, data, blip, flash)
    data = data or {}
    payload = {
        coords = coords,
        title = data.title or data.code or 'Dispatch',
        description = data.description or '',
        code = data.code or '10-11',
        jobs = jobs,
        blip = blip or {},
        length = data.length or (blip and blip.length) or 8,
        flash = flash == true,
        icon = data.icon or 'bell',
    }

    framework = MidnightHostGetModule('framework')
    targets = {}
    seen = {}
    for i = 1, #jobs do
        players = framework.GetPlayersByJob(jobs[i], true)
        if #players == 0 then
            players = framework.GetPlayersByJob(jobs[i], false)
        end
        for p = 1, #players do
            targetSrc = tonumber(players[p])
            if targetSrc and targetSrc < 60001 and not seen[targetSrc] then
                seen[targetSrc] = true
                targets[#targets + 1] = targetSrc
            end
        end
    end

    for i = 1, #targets do
        TriggerClientEvent('midnight_bridge:client:internalDispatch', targets[i], payload)
    end
    return #targets > 0
end

return dispatch
