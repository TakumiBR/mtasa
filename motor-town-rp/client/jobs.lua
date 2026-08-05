-- Motor Town RP - Sistema de Empregos
-- Gerencia trabalhos e mecânicas específicas

local PlayerJobs = {}
local CurrentJob = 'civilian'
local OnDuty = false

-- Tipos de empregos disponíveis
local JobTypes = {
    ['trucker'] = {
        label = 'Caminhoneiro',
        category = 'civilian',
        spawnPoint = Config.JobZones['Trucker_Depot'].Pos,
        vehicles = {'hauler', 'phantom', 'packer'}
    },
    ['taxi'] = {
        label = 'Taxista',
        category = 'civilian',
        spawnPoint = vector3(-1034.5, -2735.6, 12.8),
        vehicles = {'taxi', 'cabbie'}
    },
    ['pizza'] = {
        label = 'Entregador de Pizza',
        category = 'civilian',
        spawnPoint = vector3(-1034.5, -2735.6, 12.8),
        vehicles = {'faggio', 'sanchez'}
    },
    ['garbage'] = {
        label = 'Coletor de Lixo',
        category = 'civilian',
        spawnPoint = Config.JobZones['Garbage_Depot'].Pos,
        vehicles = {'trashmaster', 'trash'}
    },
    ['mechanic'] = {
        label = 'Mecânico',
        category = 'service',
        spawnPoint = Config.JobZones['Mechanic_Shop'].Pos,
        vehicles = {'towtruck', 'towtruck2'}
    },
    ['police'] = {
        label = 'Policial',
        category = 'emergency',
        spawnPoint = Config.JobZones['Police_Station'].Pos,
        vehicles = {'police', 'police2', 'police3'}
    },
    ['fire'] = {
        label = 'Bombeiro',
        category = 'emergency',
        spawnPoint = Config.JobZones['Fire_Station'].Pos,
        vehicles = {'firetruck', 'fbi', 'fbi2'}
    },
    ['ems'] = {
        label = 'EMS',
        category = 'emergency',
        spawnPoint = Config.JobZones['EMS_Station'].Pos,
        vehicles = {'ambulance'}
    }
}

-- Muda de emprego
RegisterNetEvent('motor-town:client:setJob', function(jobName)
    if not JobTypes[jobName] then
        Notify('Emprego inválido', 'error')
        return
    end
    
    CurrentJob = jobName
    TriggerServerEvent('motor-town:server:updateJob', jobName)
    
    -- Teleporta para ponto do emprego se for primeiro acesso
    if not PlayerJobs[jobName] then
        local coords = JobTypes[jobName].spawnPoint
        SetPedCoordsKeepVehicle(PlayerPedId(), coords.x, coords.y, coords.z)
        Notify(string.format('📍 Teletransportado para %s', JobTypes[jobName].label), 'info')
    end
    
    PlayerJobs[jobName] = PlayerJobs[jobName] or { level = 1, xp = 0 }
    
    Notify(string.format('💼 Agora você trabalha como %s', JobTypes[jobName].label), 'success')
    
    -- Envia evento de XP
    TriggerEvent('motor-town:client:initXP', jobName, PlayerJobs[jobName])
end)

-- Alterna serviço (on/off duty)
RegisterCommand('onduty', function(source, args, rawCommand)
    local job = GetPlayerJob()
    
    if job == 'civilian' then
        Notify('Você precisa de um emprego para entrar em serviço', 'error')
        return
    end
    
    OnDuty = not OnDuty
    
    if OnDuty then
        Notify(string.format('✅ Você está em serviço como %s', JobTypes[job].label), 'success')
    else
        Notify(string.format('❌ Você está fora de serviço', JobTypes[job].label), 'info')
    end
    
    TriggerServerEvent('motor-town:server:updateDutyStatus', OnDuty)
end, false)

-- Funções específicas por emprego
function StartTruckerMission()
    if CurrentJob ~= 'trucker' then return end
    
    Notify('🚛 Missão de entrega iniciada!', 'success')
    TriggerServerEvent('motor-town:server:startMission', 'trucker_delivery')
end

function StartTaxiMission()
    if CurrentJob ~= 'taxi' then return end
    
    Notify('🚕 Procurando passageiros...', 'success')
    TriggerServerEvent('motor-town:server:startMission', 'taxi_passenger')
end

function StartPizzaDelivery()
    if CurrentJob ~= 'pizza' then return end
    
    Notify('🍕 Entregas de pizza disponíveis!', 'success')
    TriggerServerEvent('motor-town:server:startMission', 'pizza_delivery')
end

function StartGarbageCollection()
    if CurrentJob ~= 'garbage' then return end
    
    Notify('♻️ Rotas de coleta disponíveis!', 'success')
    TriggerServerEvent('motor-town:server:startMission', 'garbage_collection')
end

-- Comandos para iniciar missões
RegisterCommand('missao', function(source, args, rawCommand)
    local missionType = args[1]
    
    if missionType == 'trucker' then
        StartTruckerMission()
    elseif missionType == 'taxi' then
        StartTaxiMission()
    elseif missionType == 'pizza' then
        StartPizzaDelivery()
    elseif missionType == 'lixo' then
        StartGarbageCollection()
    else
        Notify('Use: /missao [trucker|taxi|pizza|lixo]', 'info')
    end
end, false)

exports('GetCurrentJob', function() return CurrentJob end)
exports('IsOnDuty', function() return OnDuty end)
exports('GetJobTypes', function() return JobTypes end)

print('^2[Motor Town RP]^7 - Sistema de Empregos inicializado!')
