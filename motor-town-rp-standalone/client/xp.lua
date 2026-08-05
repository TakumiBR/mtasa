-- Motor Town RP - XP System
-- Standalone Version

local PlayerJobs = {}
local distanceTraveled = 0
local lastPosition = nil
local isManualDriving = true
local currentVehicle = nil

-- Calculate level from XP
function CalculateLevel(xp)
    return math.floor(math.sqrt(xp / 10)) + 1
end

-- Get XP needed for next level
function GetXPForLevel(level)
    return (level * level) * 10
end

-- Add XP to job
function AddXP(jobName, amount, shareWithGroup)
    if not jobName or not amount then return false end
    
    TriggerServerEvent('motortown:server:addXP', jobName, amount, shareWithGroup)
    return true
end

-- Remove XP from job
function RemoveXP(jobName, amount)
    -- Not recommended, but can be used for penalties
    local jobData = exports.motor-town-rp:GetPlayerJob(jobName)
    if not jobData then return false end
    
    local newXp = math.max(0, jobData.xp - amount)
    local newLevel = CalculateLevel(newXp)
    
    TriggerServerEvent('motortown:server:updateJobXP', jobName, newXp, newLevel)
    return true
end

-- Vehicle distance tracking for XP
CreateThread(function()
    while true do
        Wait(1000)
        
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)
        
        if vehicle and vehicle ~= 0 then
            local speed = GetEntitySpeed(vehicle)
            local kmh = speed * 3.6
            
            if kmh > 5 then -- Only count if moving
                distanceTraveled = distanceTraveled + (kmh / 3600) -- km per second
                
                -- Check if using autopilot (simple check - could be enhanced)
                isManualDriving = not IsVehicleOnAllWheels(vehicle) or GetPedInVehicleSeat(vehicle, -1) ~= ped
                
                -- Award XP for driving
                local xpMultiplier = isManualDriving and Config.XP.ManualMultiplier or Config.XP.AutoPilotMultiplier
                local xpToGive = (Config.XP.XPPerKM * (kmh / 3600)) * xpMultiplier
                
                -- Get current job
                local currentJob = exports.motor-town-rp:GetCurrentJob()
                if currentJob and Config.AllJobs[currentJob] then
                    AddXP(currentJob, xpToGive, true)
                end
            end
            
            lastPosition = GetEntityCoords(vehicle)
        else
            distanceTraveled = 0
            lastPosition = nil
        end
        
        currentVehicle = vehicle
    end
end)

-- Group XP sharing
CreateThread(function()
    while true do
        Wait(5000)
        
        local ped = PlayerPedId()
        local pedCoords = GetEntityCoords(ped)
        
        -- Find nearby players in group
        local nearbyPlayers = {}
        for _, player in ipairs(GetActivePlayers()) do
            if player ~= PlayerId() then
                local targetPed = GetPlayerPed(player)
                local targetCoords = GetEntityCoords(targetPed)
                local distance = #(pedCoords - targetCoords)
                
                if distance <= Config.XP.GroupShareRange then
                    table.insert(nearbyPlayers, player)
                end
            end
        end
        
        -- Store group members for XP sharing
        if #nearbyPlayers > 0 then
            TriggerEvent('motortown:client:groupMembers', nearbyPlayers)
        end
    end
end)

-- Level up notification
RegisterNetEvent('motortown:client:levelUp', function(jobName, newLevel)
    lib.notify({
        title = '🎉 Subiu de Nível!',
        description = string.format('Você alcançou o nível %d em %s!', newLevel, jobName),
        type = 'success',
        duration = 7000
    })
    
    -- Play sound
    SendNUIMessage({
        action = 'playSound',
        sound = 'levelup'
    })
    
    -- Check unlocks
    if newLevel >= Config.Vehicles.TuningUnlockLevel then
        lib.notify({
            title = '🔓 Novo Desbloqueio',
            description = 'Tuning de veículos disponível!',
            type = 'info'
        })
    end
    
    if newLevel >= Config.Companies.MinLevel then
        lib.notify({
            title = '🏢 Novo Desbloqueio',
            description = 'Agora você pode comprar uma empresa!',
            type = 'info'
        })
    end
end)

exports('AddXP', AddXP)
exports('RemoveXP', RemoveXP)
exports('CalculateLevel', CalculateLevel)
exports('GetXPForLevel', GetXPForLevel)
