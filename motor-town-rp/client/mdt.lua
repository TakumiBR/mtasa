-- Motor Town RP - Sistema MDT (Mobile Data Terminal)
-- Interface para diferentes departamentos

local isMDTOpen = false
local currentMDTType = nil

-- Abre o MDT
RegisterNetEvent('motor-town:client:openMDT', function(jobType)
    if isMDTOpen then
        ToggleMDT(false)
        return
    end
    
    jobType = jobType or GetPlayerJob()
    currentMDTType = jobType
    
    -- Verifica se o jogador tem permissão
    local allowedJobs = {}
    for _, jobs in pairs(Config.Jobs) do
        for _, job in ipairs(jobs) do
            table.insert(allowedJobs, job)
        end
    end
    
    if not IsAllowedToUseMDT(jobType) then
        Notify('Você não tem acesso ao MDT', 'error')
        return
    end
    
    ToggleMDT(true)
end)

-- Verifica se pode usar MDT
function IsAllowedToUseMDT(job)
    for _, jobs in pairs(Config.Jobs) do
        for _, j in ipairs(jobs) do
            if j == job then
                return true
            end
        end
    end
    -- Civis podem usar MDT básico
    return true
end

-- Alterna visibilidade do MDT
function ToggleMDT(show)
    isMDTOpen = show
    SetNuiFocus(show, show)
    
    if show then
        -- Envia dados para UI
        SendNUIMessage({
            action = 'openMDT',
            type = currentMDTType,
            theme = Config.UI.Theme,
            primaryColor = Config.UI.PrimaryColor,
            radioStatus = GetRadioStatus and GetRadioStatus() or nil
        })
    else
        SendNUIMessage({
            action = 'closeMDT'
        })
        currentMDTType = nil
    end
end

-- Fecha MDT com ESC
CreateThread(function()
    while true do
        Wait(0)
        if isMDTOpen and IsControlJustPressed(0, 177) then -- ESC
            ToggleMDT(false)
        end
    end
end)

-- Callbacks da NUI
RegisterNUICallback('closeMDT', function(data, cb)
    ToggleMDT(false)
    cb('ok')
end)

RegisterNUICallback('getMDTData', function(data, cb)
    -- Retorna dados do MDT baseado no tipo
    local mdtData = {
        type = currentMDTType,
        player = {
            name = GetPlayerName(PlayerId()),
            job = GetPlayerJob(),
            grade = GetPlayerGrade()
        },
        radio = GetRadioStatus and GetRadioStatus() or nil
    }
    cb(mdtData)
end)

RegisterNUICallback('takeIncident', function(data, cb)
    -- Jogador pegou uma ocorrência
    TriggerServerEvent('motor-town:server:takeIncident', data.incidentId)
    cb('ok')
end)

RegisterNUICallback('updateIncidentStatus', function(data, cb)
    -- Atualiza status de ocorrência
    TriggerServerEvent('motor-town:server:updateIncidentStatus', data.incidentId, data.status)
    cb('ok')
end)

RegisterNUICallback('searchPlate', function(data, cb)
    -- Consulta placa de veículo
    TriggerServerEvent('motor-town:server:searchPlate', data.plate)
    cb('ok')
end)

RegisterNUICallback('createReport', function(data, cb)
    -- Cria relatório policial
    TriggerServerEvent('motor-town:server:createReport', data)
    cb('ok')
end)

-- Evento para receber ocorrências atualizadas
RegisterNetEvent('motor-town:client:updateIncidents', function(incidents)
    if isMDTOpen then
        SendNUIMessage({
            action = 'updateIncidents',
            incidents = incidents
        })
    end
end)

-- Evento para receber consulta de placa
RegisterNetEvent('motor-town:client:plateSearchResult', function(result)
    if isMDTOpen then
        SendNUIMessage({
            action = 'plateSearchResult',
            result = result
        })
    end
end)

print('^2[Motor Town RP]^7 - Sistema MDT inicializado!')
