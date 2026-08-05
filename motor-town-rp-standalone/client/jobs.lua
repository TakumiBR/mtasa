-- Motor Town RP - Jobs System
-- Standalone Version

local currentJob = nil
local isOnDuty = false
local availableJobs = Config.AllJobs

-- Toggle duty status
RegisterCommand(Config.Commands.Duty, function(source, args)
    if not currentJob then
        lib.notify({
            title = 'Erro',
            description = 'Você não tem um emprego selecionado.',
            type = 'error'
        })
        return
    end
    
    isOnDuty = not isOnDuty
    
    TriggerServerEvent('motortown:server:setDuty', currentJob, isOnDuty)
    
    lib.notify({
        title = 'Serviço',
        description = isOnDuty and 'Você está de serviço agora.' or 'Você saiu de serviço.',
        type = isOnDuty and 'success' or 'error'
    })
end, false)

-- Join a job
RegisterNetEvent('motortown:client:joinJob', function(jobName)
    if not jobName then return end
    
    TriggerServerEvent('motortown:server:joinJob', jobName)
end)

-- Leave a job
RegisterNetEvent('motortown:client:leaveJob', function(jobName)
    if not jobName then return end
    
    TriggerServerEvent('motortown:server:leaveJob', jobName)
end)

-- Set as current job
function SetCurrentJob(jobName)
    currentJob = jobName
    TriggerEvent('motortown:client:currentJobChanged', jobName)
end

-- Get current job
function GetCurrentJob()
    return currentJob
end

-- Check if player has job
function HasJob(jobName)
    local jobs = exports.motor-town-rp:GetPlayerJobs()
    return jobs[jobName] ~= nil
end

-- Get job level
function GetJobLevel(jobName)
    return exports.motor-town-rp:GetPlayerLevel(jobName)
end

-- Get job XP
function GetJobXP(jobName)
    local jobs = exports.motor-town-rp:GetPlayerJobs()
    return jobs[jobName] and jobs[jobName].xp or 0
end

-- Job zones interaction
for zoneName, zoneData in pairs(Config.JobZones) do
    lib.points.new({
        coords = zoneData.Pos,
        distance = 3.0,
        job = zoneData.Job,
        label = zoneData.Label,
        onEnter = function(self)
            lib.showTextUI(string.format('[E] - %s', self.label))
        end,
        onExit = function(self)
            lib.hideTextUI()
        end,
        nearby = function(self)
            DrawMarker(2, self.coords.x, self.coords.y, self.coords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 255, 100, 0, 150, false, true, 2, false, nil, nil, false)
            
            if IsControlJustPressed(0, 38) then -- E key
                if HasJob(self.job) or self.job == 'civilian' then
                    SetCurrentJob(self.job)
                    lib.notify({
                        title = 'Emprego',
                        description = string.format('Você está trabalhando como %s.', self.job),
                        type = 'success'
                    })
                else
                    lib.notify({
                        title = 'Erro',
                        description = 'Você precisa ter este emprego para trabalhar aqui.',
                        type = 'error'
                    })
                end
            end
        end
    })
end

exports('SetCurrentJob', SetCurrentJob)
exports('GetCurrentJob', GetCurrentJob)
exports('HasJob', HasJob)
exports('GetJobLevel', GetJobLevel)
exports('GetJobXP', GetJobXP)
