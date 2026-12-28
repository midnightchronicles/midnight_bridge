local ESX = exports.es_extended:getSharedObject()
local framework = {}
local loaded = false

RegisterNetEvent('esx:playerLoaded', function()
    loaded = true
end)

RegisterNetEvent('esx:onPlayerLogout', function()
    loaded = false
end)

local function playerData()
    return ESX.GetPlayerData()
end

function framework.GetFrameworkName()
    return 'es_extended'
end

function framework.GetIdentifier()
    local data = playerData()
    return data and data.identifier or nil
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
    return {
        name = job.name,
        label = job.label or job.name,
        grade = tonumber(job.grade) or 0,
        gradeName = job.grade_name or job.grade_label or tostring(job.grade or 0),
        onDuty = job.onduty ~= false,
        isBoss = job.grade_name == 'boss',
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
    if not data then
        return nil
    end
    local first = data.firstName or data.firstname
    local last = data.lastName or data.lastname
    if first then
        return first, last
    end
    return data.name
end

function framework.IsDead()
    if ESX.PlayerData and ESX.PlayerData.dead then
        return true
    end
    return IsEntityDead(PlayerPedId())
end

function framework.IsLoaded()
    if loaded then
        return true
    end
    if ESX.IsPlayerLoaded then
        return ESX.IsPlayerLoaded()
    end
    local data = playerData()
    return data ~= nil and data.identifier ~= nil
end

return framework
