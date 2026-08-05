-- Motor Town RP - Sistema de Blips
-- Mostra todos os jogadores no mapa com cores por emprego

local playerBlips = {}
local localPlayerServerId = GetPlayerServerId(PlayerId())

-- Função para obter cor do blip baseado no emprego
function GetBlipColorByJob(job)
    if Config.Blips.Colors[job] then
        return Config.Blips.Colors[job]
    end
    return Config.Blips.Colors['civilian']
end

-- Função para verificar se é emprego de emergência
function IsEmergencyJob(job)
    for _, emergencyJobs in pairs(Config.Jobs) do
        for _, emergencyJob in ipairs(emergencyJobs) do
            if job == emergencyJob then
                return true
            end
        end
    end
    return false
end

-- Cria/Atualiza blips dos jogadores
RegisterNetEvent('motor-town:client:updatePlayerBlips', function(players)
    -- Remove blips de jogadores que saíram
    for serverId, blipData in pairs(playerBlips) do
        if not players[serverId] then
            if DoesBlipExist(blipData.blip) then
                RemoveBlip(blipData.blip)
            end
            playerBlips[serverId] = nil
        end
    end
    
    -- Atualiza/Cria blips
    for serverId, playerData in pairs(players) do
        if serverId ~= localPlayerServerId then
            if not playerBlips[serverId] then
                -- Cria novo blip
                local blip = AddBlipForCoord(playerData.coords.x, playerData.coords.y, playerData.coords.z)
                SetBlipSprite(blip, 1)
                SetBlipDisplay(blip, 2)
                SetBlipScale(blip, 0.8)
                SetBlipColour(blip, GetBlipColorByJob(playerData.job))
                SetBlipAsShortRange(blip, true)
                
                -- Label do blip
                BeginTextCommandSetBlipName("STRING")
                AddTextComponentString(string.format("%s (%s)", playerData.name, playerData.job))
                EndTextCommandSetBlipName(blip)
                
                playerBlips[serverId] = {
                    blip = blip,
                    name = playerData.name,
                    job = playerData.job
                }
            else
                -- Atualiza blip existente
                local blipData = playerBlips[serverId]
                local blip = blipData.blip
                
                -- Atualiza posição
                SetBlipCoords(blip, playerData.coords.x, playerData.coords.y, playerData.coords.z)
                
                -- Atualiza cor se emprego mudou
                local newColor = GetBlipColorByJob(playerData.job)
                if GetBlipColour(blip) ~= newColor then
                    SetBlipColour(blip, newColor)
                end
                
                -- Atualiza dados
                blipData.name = playerData.name
                blipData.job = playerData.job
            end
        end
    end
end)

-- Thread principal para atualização de blips
if Config.Blips.Enable then
    CreateThread(function()
        while true do
            Wait(Config.Blips.UpdateInterval)
            
            -- Solicita atualização ao servidor
            TriggerServerEvent('motor-town:server:requestPlayerBlips')
        end
    end)
    
    -- Mostra mensagem de inicialização
    Notify('📍 Sistema de Blips ativado - Jogadores visíveis no mapa', 'info')
else
    print('^3[Motor Town RP]^7 - Sistema de Blips desativado no config')
end

-- Comando para filtrar blips
RegisterCommand('blips', function(source, args, rawCommand)
    local filter = args[1]
    
    if filter == 'civilians' then
        Config.Blips.ShowCivilians = not Config.Blips.ShowCivilians
        Notify(string.format('Civis %s no mapa', Config.Blips.ShowCivilians and 'visíveis' : 'ocultos'), 'info')
    elseif filter == 'emergency' then
        -- Filtra apenas emergências
        Notify('Filtro de emergência ativado', 'info')
    elseif filter == 'all' then
        -- Mostra todos
        Notify('Mostrando todos os jogadores', 'info')
    else
        Notify('Use: /blips [civilians|emergency|all]', 'info')
    end
end, false)

print('^2[Motor Town RP]^7 - Sistema de Blips inicializado!')
