-- Motor Town RP - Sistema de Propriedades
-- Gerencia compra e aluguel de casas

local ownedProperties = {}
local rentedProperties = {}
local currentProperty = nil

-- Lista propriedades disponíveis
RegisterCommand('casas', function(source, args, rawCommand)
    TriggerServerEvent('motor-town:server:getAvailableProperties')
end, false)

-- Compra propriedade
RegisterCommand('comprarcasa', function(source, args, rawCommand)
    local propertyId = tonumber(args[1])
    
    if not propertyId then
        Notify('Use: /comprarcasa [id]', 'info')
        return
    end
    
    TriggerServerEvent('motor-town:server:buyProperty', propertyId)
end, false)

-- Aluga propriedade
RegisterCommand('alugarcasa', function(source, args, rawCommand)
    local propertyId = tonumber(args[1])
    
    if not propertyId then
        Notify('Use: /alugarcasa [id]', 'info')
        return
    end
    
    TriggerServerEvent('motor-town:server:rentProperty', propertyId)
end, false)

-- Teleporta para garagem
RegisterCommand(Config.Commands.Garage, function(source, args, rawCommand)
    if not currentProperty then
        Notify('Você não possui uma propriedade com garagem', 'error')
        return
    end
    
    local garageCoords = Config.Vehicles.GarageZones[1] -- Usa primeira zona
    
    if garageCoords then
        SetPedCoordsKeepVehicle(PlayerPedId(), garageCoords.x, garageCoords.y, garageCoords.z)
        Notify('📍 Teletransportado para garagem', 'success')
    end
end, false)

-- Evento: propriedades disponíveis
RegisterNetEvent('motor-town:client:showProperties', function(properties)
    SendNUIMessage({
        action = 'showProperties',
        properties = properties
    })
    
    -- Notifica no chat
    Notify('🏠 Propriedades disponíveis:', 'info')
    for _, prop in ipairs(properties) do
        Notify(string.format('ID %d - $%d', prop.id, prop.price), 'info')
    end
end)

-- Evento: propriedade comprada
RegisterNetEvent('motor-town:client:propertyPurchased', function(property)
    table.insert(ownedProperties, property)
    currentProperty = property
    
    Notify(string.format('🏠 Propriedade comprada por $%d!', property.price), 'success')
    Notify('Use /garagem para acessar sua garagem', 'info')
end)

-- Evento: propriedade alugada
RegisterNetEvent('motor-town:client:propertyRented', function(property)
    table.insert(rentedProperties, property)
    currentProperty = property
    
    Notify(string.format('🏠 Propriedade alugada por $%d/dia', property.rentPrice), 'success')
end)

-- Evento: pagamento de aluguel
RegisterNetEvent('motor-town:client:rentPayment', function(amount)
    Notify(string.format('💰 Aluguel pago: -$%d', amount), 'warning')
end)

-- Thread para verificar se está perto de propriedade
CreateThread(function()
    while true do
        Wait(2000)
        
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        
        for _, house in ipairs(Config.Properties.BuyableHouses) do
            local distance = #(coords - house.pos)
            
            if distance < 5.0 then
                DrawText3D(house.pos.x, house.pos.y, house.pos.z + 1.0,
                    string.format('~g~Casa à venda~w~\nPreço: ~g~$%d~w~\nPressione ~INPUT_CONTEXT~ para comprar', house.price))
                
                if IsControlJustPressed(0, 38) then -- E
                    ExecuteCommand(string.format('comprarcasa %d', house.id or 1))
                end
            end
        end
    end
end)

exports('GetOwnedProperties', function() return ownedProperties end)
exports('GetCurrentProperty', function() return currentProperty end)

print('^2[Motor Town RP]^7 - Sistema de Propriedades inicializado!')
