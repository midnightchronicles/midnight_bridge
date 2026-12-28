local framework = {}
local loaded = false
local cachedJob = nil

local function playerData()
    return exports.qbx_core:GetPlayerData()
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    loaded = true
    local data = playerData()
    cachedJob = data and data.job or nil
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    loaded = false
    cachedJob = nil
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(job)
    cachedJob = job
end)

RegisterNetEvent('QBCore:Client:SetDuty', function(onDuty)
    local data = playerData()
    cachedJob = data and data.job or cachedJob
    if cachedJob then
        cachedJob.onduty = onDuty
    end
end)

CreateThread(function()
    local data = playerData()
    if data and data.citizenid then
        loaded = true
        cachedJob = data.job
    end
end)

function framework.GetFrameworkName()
    return 'qbx_core'
end

function framework.GetIdentifier()
    local data = playerData()
    return data and data.citizenid or nil
end

function framework.GetCitizenId()
    return framework.GetIdentifier()
end

function framework.GetJob()
    local data = framework.GetJobData()
    return data and data.name or nil
end

function framework.GetJobData()
    local job = cachedJob or (playerData() and playerData().job)
    if type(job) ~= 'table' then
        return nil
    end
    local grade = job.grade or {}
    return {
        name = job.name,
        label = job.label or job.name,
        grade = tonumber(grade.level or grade) or 0,
        gradeName = grade.name or tostring(grade.level or 0),
        onDuty = job.onduty == true,
        isBoss = job.isboss == true,
    }
end

function framework.HasJob(job, grade, duty)
    local data = framework.GetJobData()
    if not data or data.name ~= job then
        return false
    end
    if grade and data.grade < grade then
        return false
    end
    if duty and data.onDuty ~= true then
        return false
    end
    return true
end

function framework.GetPlayerName()
    local data = playerData()
    local charinfo = data and data.charinfo
    if not charinfo then
        return nil
    end
    return charinfo.firstname, charinfo.lastname
end

function framework.IsDead()
    local data = playerData()
    local metadata = data and data.metadata or {}
    if metadata.isdead or metadata.inlaststand then
        return true
    end
    return IsEntityDead(PlayerPedId())
end

function framework.IsLoaded()
    if loaded then
        return true
    end
    local data = playerData()
    return data ~= nil and data.citizenid ~= nil
end

return framework
