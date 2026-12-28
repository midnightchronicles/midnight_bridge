local QBCore = exports['qb-core']:GetCoreObject()
local framework = {}
local loaded = false

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    loaded = true
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    loaded = false
end)

local function playerData()
    return QBCore.Functions.GetPlayerData()
end

function framework.GetFrameworkName()
    return 'qb-core'
end

function framework.GetIdentifier()
    local data = playerData()
    return data and data.citizenid or nil
end

function framework.GetCitizenId()
    return framework.GetIdentifier()
end

function framework.GetJobData()
    local data = playerData()
    local job = data and data.job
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

function framework.GetJob()
    local data = framework.GetJobData()
    return data and data.name or nil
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
