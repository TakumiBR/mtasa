-- Motor Town RP - Sistema de Veículos
-- Gerencia compra, tuning e seguro de veículos

local ownedVehicles = {}
local currentVehicle = nil
local vehicleInsurance = {}

-- Spawna veículo (admin)
RegisterCommand(Config.Commands.SpawnVehicle, function(source, args, rawCommand)
    local model = args[1]
    
    if not model then
        Notify('Use: /veh [modelo]', 'info')
        return
    end
    
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(10)
    end
    
    local vehicle = CreateVehicle(model, coords.x, coords.y, coords.z, 0.0, true, false)
    SetPedIntoVehicle(ped, vehicle, -1)
    
    Notify(string.format('🚗 Veículo %s spawnado!', model), 'success')
end, true) -- Apenas admin

-- Compra veículo
RegisterCommand('comprarveiculo', function(source, args, rawCommand)
    local vehicleName = args[1]
    
    if not vehicleName then
        Notify('Use: /comprarveiculo [nome]', 'info')
        return
    end
    
    TriggerServerEvent('motor-town:server:buyVehicle', vehicleName)
end, false)

-- Paga seguro
RegisterCommand('pagarseguro', function(source, args, rawCommand)
    local plate = args[1]
    
    if not plate then
        Notify('Use: /pagarseguro [placa]', 'info')
        return
    end
    
    TriggerServerEvent('motor-town:server:payInsurance', plate)
end, false)

-- Abre menu de tuning
RegisterCommand('tuning', function(source, args, rawCommand)
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    
    if vehicle == 0 then
        Notify('Você precisa estar em um veículo', 'error')
        return
    end
    
    -- Verifica nível necessário
    local playerLevel = GetPlayerXP('mechanic').level
    if playerLevel < Config.Vehicles.TuningUnlockLevel then
        Notify(string.format('Nível mínimo de mecânico: %d', Config.Vehicles.TuningUnlockLevel), 'error')
        return
    end
    
    SendNUIMessage({
        action = 'openTuningMenu',
        vehicle = VehToNet(vehicle)
    })
    SetNuiFocus(true, true)
end, false)

-- Evento: veículo comprado
RegisterNetEvent('motor-town:client:vehiclePurchased', function(vehicleData)
    table.insert(ownedVehicles, vehicleData)
    
    Notify(string.format('🚗 Veículo comprado: %s', vehicleData.model), 'success')
    Notify(string.format('Placa: %s', vehicleData.plate), 'info')
end)

-- Evento: seguro pago
RegisterNetEvent('motor-town:client:insurancePaid', function(plate)
    vehicleInsurance[plate] = true
    Notify('✅ Seguro pago com sucesso!', 'success')
end)

-- Evento: veículo despawnado (destruído)
RegisterNetEvent('motor-town:client:vehicleDestroyed', function(plate)
    if vehicleInsurance[plate] then
        Notify('🚑 Seu veículo foi recuperado pelo seguro', 'info')
    else
        Notify('❌ Veículo destruído! Contrate seguro para recuperação', 'error')
    end
end)

-- Thread para verificar veículo atual
CreateThread(function()
    while true do
        Wait(2000)
        
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)
        
        if vehicle ~= 0 then
            local netId = VehToNet(vehicle)
            local plate = GetVehicleNumberPlateText(vehicle)
            
            currentVehicle = {
                netId = netId,
                plate = plate,
                model = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))
            }
        else
            currentVehicle = nil
        end
    end
end)

-- Aplica modificação no veículo
RegisterNUICallback('applyTuning', function(data, cb)
    local vehicle = GetVehicleFromNetworkId(data.vehicleNetId)
    
    if DoesEntityExist(vehicle) then
        -- Aplica cor
        if data.color then
            SetVehicleCustomPrimaryColour(vehicle, data.color.r, data.color.g, data.color.b)
        end
        
        -- Aplica rodas
        if data.wheels then
            SetVehicleWheelType(vehicle, data.wheels)
        end
        
        Notify('🔧 Modificações aplicadas!', 'success')
    end
    
    SetNuiFocus(false, false)
    cb('ok')
end)

exports('GetOwnedVehicles', function() return ownedVehicles end)
exports('GetCurrentVehicle', function() return currentVehicle end)

print('^2[Motor Town RP]^7 - Sistema de Veículos inicializado!')
