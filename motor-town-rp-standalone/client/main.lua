-- Motor Town RP - Client Main
-- Standalone Version

local PlayerData = {
    identifier = nil,
    jobs = {},
    currentJob = nil,
    onDuty = false,
    callsign = nil,
    radioChannel = nil,
    company = nil,
    vehicles = {},
    properties = {}
}

local isLoaded = false

-- Events
RegisterNetEvent('motortown:client:init', function(data)
    PlayerData.identifier = data.identifier
    PlayerData.jobs = data.jobs or {}
    PlayerData.currentJob = data.currentJob
    PlayerData.onDuty = data.onDuty or false
    PlayerData.callsign = data.callsign
    PlayerData.radioChannel = data.radioChannel
    PlayerData.company = data.company
    PlayerData.vehicles = data.vehicles or {}
    PlayerData.properties = data.properties or {}
    
    isLoaded = true
    lib.notify({
        title = 'Motor Town RP',
        description = 'Bem-vindo ao servidor!',
        type = 'success',
        duration = 5000
    })
    
    -- Show tutorial if first time
    if Config.Tutorial.Enable and data.firstJoin then
        ShowTutorial()
    end
end)

RegisterNetEvent('motortown:client:updateJob', function(jobName, jobData)
    PlayerData.jobs[jobName] = jobData
    TriggerEvent('motortown:client:jobUpdated', jobName, jobData)
end)

RegisterNetEvent('motortown:client:setDuty', function(jobName, status)
    PlayerData.onDuty = status
    lib.notify({
        title = 'Serviço',
        description = status and 'Você está de serviço agora.' or 'Você saiu de serviço.',
        type = status and 'success' or 'error'
    })
    TriggerEvent('motortown:client:dutyChanged', jobName, status)
end)

-- Functions
function GetPlayerData()
    return PlayerData
end

function GetPlayerIdentifier()
    return PlayerData.identifier
end

function GetPlayerJobs()
    return PlayerData.jobs
end

function GetPlayerJob(jobName)
    return PlayerData.jobs[jobName]
end

function GetPlayerLevel(jobName)
    local job = PlayerData.jobs[jobName]
    return job and job.level or 1
end

function GetPlayerXP(jobName)
    local job = PlayerData.jobs[jobName]
    return job and job.xp or 0
end

function IsOnDuty()
    return PlayerData.onDuty
end

function HasJob(jobName)
    return PlayerData.jobs[jobName] ~= nil
end

function GetCurrentJob()
    return PlayerData.currentJob
end

-- Request player data from server
function RequestPlayerData()
    TriggerServerEvent('motortown:server:requestData')
end

-- Initialize
CreateThread(function()
    Wait(1000)
    RequestPlayerData()
end)

-- Export functions
exports('GetPlayerData', GetPlayerData)
exports('GetPlayerIdentifier', GetPlayerIdentifier)
exports('GetPlayerJobs', GetPlayerJobs)
exports('GetPlayerJob', GetPlayerJob)
exports('GetPlayerLevel', GetPlayerLevel)
exports('GetPlayerXP', GetPlayerXP)
exports('IsOnDuty', IsOnDuty)
exports('HasJob', HasJob)
exports('GetCurrentJob', GetCurrentJob)
