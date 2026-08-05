-- Motor Town RP - MDT System (Mobile Data Terminal)
-- Standalone Version

local isMDTOpen = false
local currentMDTTab = 'dashboard'

-- Open MDT
RegisterCommand(Config.Commands.OpenMDT, function(source, args)
    if not isOnDuty then
        lib.notify({
            title = 'Erro',
            description = 'Você precisa estar de serviço para usar o MDT.',
            type = 'error'
        })
        return
    end
    
    ToggleMDT()
end, false)

-- Keybind for MDT
CreateThread(function()
    while true do
        Wait(0)
        
        if IsControlJustPressed(0, 168) then -- F6 key
            if not isMDTOpen and isOnDuty then
                ToggleMDT()
            elseif isMDTOpen then
                ToggleMDT()
            end
        end
    end
end)

-- Toggle MDT visibility
function ToggleMDT()
    isMDTOpen = not isMDTOpen
    
    SetNuiFocus(isMDTOpen, isMDTOpen)
    
    SendNUIMessage({
        action = 'toggleMDT',
        open = isMDTOpen,
        tab = currentMDTTab,
        theme = Config.UI.Theme,
        primaryColor = Config.UI.PrimaryColor,
        secondaryColor = Config.UI.SecondaryColor
    })
    
    if isMDTOpen then
        -- Load MDT data
        LoadMDTData()
    end
end

-- Load MDT data based on job
function LoadMDTData()
    local playerData = exports.motor-town-rp:GetPlayerData()
    local currentJob = exports.motor-town-rp:GetCurrentJob()
    
    local mdtData = {
        player = {
            name = GetPlayerName(PlayerId()),
            job = currentJob,
            callsign = callsign,
            radioChannel = currentChannel
        },
        incidents = {},
        vehicles = {},
        players = {}
    }
    
    -- Request incidents from server
    TriggerServerEvent('motortown:server:requestIncidents')
    
    -- Request active players
    TriggerServerEvent('motortown:server:requestPlayers')
    
    SendNUIMessage({
        action = 'loadMDTData',
        data = mdtData
    })
end

-- Handle NUI callbacks
RegisterNUICallback('closeMDT', function(data, cb)
    ToggleMDT()
    cb('ok')
end)

RegisterNUICallback('getIncidents', function(data, cb)
    TriggerServerEvent('motortown:server:getIncidents', data.filters or {})
    cb('ok')
end)

RegisterNUICallback('acceptIncident', function(data, cb)
    TriggerServerEvent('motortown:server:acceptIncident', data.incidentId)
    cb('ok')
end)

RegisterNUICallback('completeIncident', function(data, cb)
    TriggerServerEvent('motortown:server:completeIncident', data.incidentId)
    cb('ok')
end)

RegisterNUICallback('searchVehicle', function(data, cb)
    TriggerServerEvent('motortown:server:searchVehicle', data.plate)
    cb('ok')
end)

RegisterNUICallback('searchPlayer', function(data, cb)
    TriggerServerEvent('motortown:server:searchPlayer', data.identifier or data.name)
    cb('ok')
end)

RegisterNUICallback('createReport', function(data, cb)
    TriggerServerEvent('motortown:server:createReport', data)
    cb('ok')
end)

RegisterNUICallback('issueFine', function(data, cb)
    TriggerServerEvent('motortown:server:issueFine', data)
    cb('ok')
end)

RegisterNUICallback('changeTab', function(data, cb)
    currentMDTTab = data.tab
    cb('ok')
end)

-- Receive incidents from server
RegisterNetEvent('motortown:client:incidentsList', function(incidents)
    SendNUIMessage({
        action = 'updateIncidents',
        incidents = incidents
    })
end)

-- Receive vehicle info
RegisterNetEvent('motortown:client:vehicleInfo', function(vehicleData)
    SendNUIMessage({
        action = 'showVehicleInfo',
        vehicle = vehicleData
    })
end)

-- Receive player info
RegisterNetEvent('motortown:client:playerInfo', function(playerData)
    SendNUIMessage({
        action = 'showPlayerInfo',
        player = playerData
    })
end)

-- New incident notification
RegisterNetEvent('motortown:client:newIncident', function(incident)
    if isMDTOpen then
        SendNUIMessage({
            action = 'newIncident',
            incident = incident
        })
    else
        lib.notify({
            title = '🚨 Nova Ocorrência',
            description = incident.type .. ' - ' .. incident.location,
            type = 'warning'
        })
    end
end)

exports('ToggleMDT', ToggleMDT)
exports('IsMDTOpen', function()
    return isMDTOpen
end)
exports('LoadMDTData', LoadMDTData)
