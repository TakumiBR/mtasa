-- Motor Town RP - Incidents System (NPC & Player Occurrences)
-- Standalone Version

local activeIncidents = {}
local incidentGenerationEnabled = true

-- Generate NPC incidents periodically
CreateThread(function()
    while true do
        Wait(Config.Incidents.NPCGeneration.Interval * 1000)
        
        if Config.Incidents.Enable and Config.Incidents.NPCGeneration.Enabled then
            GenerateRandomIncident()
        end
    end
end)

-- Generate random incident
function GenerateRandomIncident()
    -- Check max active incidents
    if #activeIncidents >= Config.Incidents.MaxActive then
        return
    end
    
    -- Select random type
    local incidentTypes = {'accident', 'fire', 'crime', 'breakdown', 'medical'}
    local randomType = incidentTypes[math.random(#incidentTypes)]
    
    -- Select random location from interest points
    local locations = Config.InterestPoints
    local randomLocation = locations[math.random(#locations)]
    
    -- Create incident data
    local incidentData = {
        type = randomType,
        priority = GetRandomPriority(),
        location = GetStreetName(randomLocation),
        coordinates = randomLocation,
        description = GetIncidentDescription(randomType),
        service_type = GetServiceTypeForIncident(randomType),
        status = 'pending',
        created_at = os.time(),
        reward = math.random(
            Config.Incidents.Types[randomType].reward.min,
            Config.Incidents.Types[randomType].reward.max
        ),
        xp_reward = math.random(
            Config.Incidents.Types[randomType].xp.min,
            Config.Incidents.Types[randomType].xp.max
        )
    }
    
    -- Save to server
    TriggerServerEvent('motortown:server:createIncident', incidentData)
end

-- Get random priority
function GetRandomPriority()
    local priorities = {'low', 'medium', 'high', 'critical'}
    local weights = {40, 35, 20, 5} -- Percentage weights
    
    local rand = math.random(1, 100)
    local cumulative = 0
    
    for i, weight in ipairs(weights) do
        cumulative = cumulative + weight
        if rand <= cumulative then
            return priorities[i]
        end
    end
    
    return 'medium'
end

-- Get street name from coords (simplified)
function GetStreetName(coords)
    -- In a real implementation, you'd use GetStreetNameAtCoord
    local streets = {
        'Main Street', 'Ocean Avenue', 'Vinewood Boulevard', 
        'Route 68', 'Sandy Shores', 'Paleto Bay',
        'Downtown', 'Industrial District', 'Port Area'
    }
    return streets[math.random(#streets)]
end

-- Get incident description
function GetIncidentDescription(type)
    local descriptions = {
        ['accident'] = {
            'Colisão múltipla de veículos',
            'Acidente com feridos',
            'Batida em poste',
            'Capotamento de veículo'
        },
        ['fire'] = {
            'Veículo em chamas',
            'Incêndio em edifício',
            'Fogo em mata',
            'Explosão relatada'
        },
        ['crime'] = {
            'Assalto em andamento',
            'Suspeito armado',
            'Perseguição policial',
            'Sequestro relatado'
        },
        ['breakdown'] = {
            'Veículo quebrado na pista',
            'Motorista preso no carro',
            'Pneu furado bloqueando tráfego',
            'Problemas mecânicos'
        },
        ['medical'] = {
            'Pessoa inconsciente',
            'Ataque cardíaco',
            'Acidente com feridos graves',
            'Emergência médica'
        }
    }
    
    local typeDescs = descriptions[type] or descriptions['breakdown']
    return typeDescs[math.random(#typeDescs)]
end

-- Get service type for incident
function GetServiceTypeForIncident(type)
    return Config.Incidents.Types[type].services[math.random(#Config.Incidents.Types[type].services)]
end

-- Player emergency call command
RegisterCommand(Config.Commands.CallEmergency, function(source, args)
    local serviceType = args[1]
    local reason = table.concat(args, ' ', 2)
    
    if not serviceType then
        lib.notify({
            title = 'Emergência',
            description = 'Uso: /chamar [police/fire/ems/mechanic] [motivo]',
            type = 'info'
        })
        return
    end
    
    if not reason or #reason < 5 then
        lib.notify({
            title = 'Erro',
            description = 'Descreva o motivo da chamada.',
            type = 'error'
        })
        return
    end
    
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    
    local incidentData = {
        type = 'other',
        priority = 'high',
        location = GetStreetName(coords),
        coordinates = {x = coords.x, y = coords.y, z = coords.z},
        description = reason,
        reported_by = GetPlayerName(PlayerId()),
        service_type = serviceType,
        status = 'pending',
        created_at = os.time(),
        reward = 500,
        xp_reward = 100
    }
    
    TriggerServerEvent('motortown:server:createIncident', incidentData)
    
    lib.notify({
        title = '🚨 Emergência',
        description = 'Serviços de emergência notificados!',
        type = 'success'
    })
end, false)

-- Accept incident from MDT
RegisterNetEvent('motortown:client:acceptIncident', function(incidentId)
    local incident = GetIncidentById(incidentId)
    if not incident then return end
    
    -- Set waypoint
    if incident.coordinates then
        SetNewWaypoint(incident.coordinates.x, incident.coordinates.y)
    end
    
    lib.notify({
        title = 'Ocorrência',
        description = 'Você aceitou a ocorrência!',
        type = 'success'
    })
end)

-- Complete incident
RegisterNetEvent('motortown:client:completeIncident', function(incidentId, reward, xpReward)
    local incident = GetIncidentById(incidentId)
    
    lib.notify({
        title = '✅ Ocorrência Resolvida',
        description = string.format('Recompensa: $%s + %d XP', reward, xpReward),
        type = 'success',
        duration = 5000
    })
    
    -- Add XP to current job
    local currentJob = exports.motor-town-rp:GetCurrentJob()
    if currentJob then
        exports.motor-town-rp:AddXP(currentJob, xpReward, false)
    end
end)

-- Get incident by ID
function GetIncidentById(id)
    for _, incident in ipairs(activeIncidents) do
        if incident.id == id then
            return incident
        end
    end
    return nil
end

-- Update incidents list from server
RegisterNetEvent('motortown:client:incidentsUpdate', function(incidents)
    activeIncidents = incidents
end)

-- New incident notification
RegisterNetEvent('motortown:client:newIncidentAlert', function(incident)
    local priorityColors = {
        ['low'] = 'green',
        ['medium'] = 'yellow',
        ['high'] = 'orange',
        ['critical'] = 'red'
    }
    
    lib.notify({
        title = '🚨 Nova Ocorrência',
        description = string.format('%s - %s (%s)', 
            Config.Incidents.Types[incident.type].name,
            incident.location,
            incident.priority
        ),
        type = priorityColors[incident.priority] or 'warning',
        duration = 7000
    })
end)

exports('GetActiveIncidents', function()
    return activeIncidents
end)

exports('GenerateRandomIncident', GenerateRandomIncident)
exports('AcceptIncident', function(incidentId)
    TriggerServerEvent('motortown:server:acceptIncident', incidentId)
end)
exports('CompleteIncident', function(incidentId)
    TriggerServerEvent('motortown:server:completeIncident', incidentId)
end)
