-- Motor Town RP - Client Main
-- Principal arquivo cliente da framework

local QBCore = nil
local ESX = nil
local PlayerData = {}
local isLoggedIn = false

-- Inicialização baseada no framework
if Config.Framework == 'QBCore' then
    QBCore = exports['qb-core']:GetCoreObject()
    RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
        isLoggedIn = true
        PlayerData = QBCore.Functions.GetPlayerData()
        TriggerServerEvent('motor-town:server:requestPlayerData')
    end)
    RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
        isLoggedIn = false
        PlayerData = {}
    end)
elseif Config.Framework == 'ESX' then
    ESX = exports['es_extended']:getSharedObject()
    RegisterNetEvent('esx:playerLoaded', function(xPlayer)
        isLoggedIn = true
        PlayerData = xPlayer
        TriggerServerEvent('motor-town:server:requestPlayerData')
    end)
    RegisterNetEvent('esx:playerLogout', function()
        isLoggedIn = false
        PlayerData = {}
    end)
end

-- Funções utilitárias globais
function GetPlayerJob()
    if Config.Framework == 'QBCore' and PlayerData.job then
        return PlayerData.job.name
    elseif Config.Framework == 'ESX' and PlayerData.job then
        return PlayerData.job.name
    end
    return 'civilian'
end

function GetPlayerGrade()
    if Config.Framework == 'QBCore' and PlayerData.job then
        return PlayerData.job.grade.level
    elseif Config.Framework == 'ESX' and PlayerData.job then
        return PlayerData.job.grade
    end
    return 0
end

function Notify(message, type)
    type = type or 'primary'
    if Config.Framework == 'QBCore' then
        QBCore.Functions.Notify(message, type)
    elseif Config.Framework == 'ESX' then
        ESX.ShowNotification(message)
    else
        -- Fallback usando ox_lib
        lib.notify({ title = 'Motor Town RP', description = message, type = type })
    end
end

-- Comando para abrir MDT
RegisterCommand(Config.Commands.OpenMDT, function()
    if not isLoggedIn then return end
    TriggerEvent('motor-town:client:openMDT')
end, false)

-- Comando para chamar emergência
RegisterCommand(Config.Commands.CallEmergency, function(source, args, rawCommand)
    if not isLoggedIn then return end
    
    local serviceType = args[1]
    local reason = table.concat(args, ' ', 2)
    
    if not serviceType then
        Notify('Use: /chamar [serviço] [motivo]', 'error')
        return
    end
    
    TriggerServerEvent('motor-town:server:callEmergency', serviceType, reason)
end, false)

-- Evento para receber dados do jogador
RegisterNetEvent('motor-town:client:updatePlayerData', function(data)
    PlayerData = data
end)

-- Thread principal para verificar estado do jogador
CreateThread(function()
    while true do
        Wait(5000)
        if isLoggedIn then
            -- Atualiza posição do jogador para blips
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            TriggerServerEvent('motor-town:server:updatePlayerPosition', coords)
        end
    end
end)

print('^2[Motor Town RP]^7 - Cliente inicializado com sucesso!')
