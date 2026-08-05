-- Motor Town RP - Server Main
-- Principal arquivo servidor da framework

local QBCore = nil
local ESX = nil
local Players = {}

-- Inicialização baseada no framework
if Config.Framework == 'QBCore' then
    QBCore = exports['qb-core']:GetCoreObject()
elseif Config.Framework == 'ESX' then
    ESX = exports['es_extended']:getSharedObject()
end

-- Armazena dados dos jogadores
RegisterNetEvent('motor-town:server:requestPlayerData', function()
    local src = source
    local playerData = GetPlayerData(src)
    TriggerClientEvent('motor-town:client:updatePlayerData', src, playerData)
end)

-- Função para obter dados do jogador
function GetPlayerData(src)
    if Config.Framework == 'QBCore' then
        local Player = QBCore.Functions.GetPlayer(src)
        if Player then
            return {
                name = GetPlayerName(src),
                job = Player.PlayerData.job.name,
                grade = Player.PlayerData.job.grade.level,
                money = Player.PlayerData.money.cash
            }
        end
    elseif Config.Framework == 'ESX' then
        local xPlayer = ESX.GetPlayerFromId(src)
        if xPlayer then
            return {
                name = GetPlayerName(src),
                job = xPlayer.getJob().name,
                grade = xPlayer.getJob().grade,
                money = xPlayer.getAccount('money').money
            }
        end
    end
    
    return {
        name = GetPlayerName(src),
        job = 'civilian',
        grade = 0,
        money = 0
    }
end

-- Atualiza posição do jogador (para blips)
RegisterNetEvent('motor-town:server:updatePlayerPosition', function(coords)
    local src = source
    if not Players[src] then
        Players[src] = {}
    end
    Players[src].coords = coords
end)

-- Solicita lista de blips
RegisterNetEvent('motor-town:server:requestPlayerBlips', function()
    local src = source
    local blipData = {}
    
    for playerId, data in pairs(Players) do
        if GetPlayerName(playerId) then -- Verifica se jogador ainda está online
            blipData[playerId] = {
                name = GetPlayerName(playerId),
                job = data.job or 'civilian',
                coords = data.coords or vector3(0, 0, 0)
            }
        end
    end
    
    TriggerClientEvent('motor-town:client:updatePlayerBlips', src, blipData)
end)

-- Chama emergência
RegisterNetEvent('motor-town:server:callEmergency', function(serviceType, reason)
    local src = source
    local playerData = GetPlayerData(src)
    local coords = GetEntityCoords(GetPlayerPed(src))
    
    -- Notifica todos os jogadores do serviço
    for playerId, data in pairs(Players) do
        if data.job == serviceType or data.job == 'police' or data.job == 'fire' or data.job == 'ems' then
            TriggerClientEvent('motor-town:client:emergencyCall', playerId, {
                caller = playerData.name,
                type = serviceType,
                reason = reason,
                coords = coords
            })
        end
    end
    
    Notify(src, '🚨 Emergência reportada!', 'success')
end)

-- Quando jogador entra no servidor
AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
    local src = source
    Players[src] = {
        name = name,
        job = 'civilian',
        coords = vector3(0, 0, 0)
    }
end)

-- Quando jogador sai
AddEventHandler('playerDropped', function(reason)
    local src = source
    Players[src] = nil
end)

print('^2[Motor Town RP]^7 - Servidor inicializado com sucesso!')
