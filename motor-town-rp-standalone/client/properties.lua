-- Motor Town RP - Properties System
-- Standalone Version

local ownedProperties = {}
local currentProperty = nil

-- Property command
RegisterCommand('propriedade', function(source, args)
    local action = args[1]
    
    if not action then
        ShowPropertiesMenu()
        return
    end
    
    if action == 'buy' then
        OpenPropertyPurchaseMenu()
    elseif action == 'list' then
        ShowOwnedProperties()
    elseif action == 'rent' then
        OpenRentalMenu()
    end
end, false)

-- Show properties menu
function ShowPropertiesMenu()
    lib.showContext({
        id = 'properties_menu',
        title = 'Propriedades',
        options = {
            {
                title = '🏠 Comprar Imóvel',
                description = string.format('Preços a partir de $%s', Config.Properties.MinPrice),
                onSelect = function()
                    OpenPropertyPurchaseMenu()
                end
            },
            {
                title = '📋 Meus Imóveis',
                description = #ownedProperties .. ' propriedade(s)',
                onSelect = function()
                    ShowOwnedProperties()
                end
            },
            {
                title = '🏢 Alugar',
                description = string.format('$%s/dia', Config.Properties.RentPrice),
                onSelect = function()
                    OpenRentalMenu()
                end
            }
        }
    })
end

-- Open property purchase menu
function OpenPropertyPurchaseMenu()
    local options = {}
    
    for i, property in ipairs(Config.Properties.BuyableHouses) do
        table.insert(options, {
            title = property.label,
            description = string.format('$%s', property.price),
            onSelect = function()
                BuyProperty(property.id, property.price)
            end
        })
    end
    
    lib.showContext({
        id = 'buy_property',
        title = 'Comprar Imóvel',
        options = options
    })
end

-- Buy property
function BuyProperty(propertyId, price)
    TriggerServerEvent('motortown:server:buyProperty', propertyId, price)
end

-- Server response for property purchase
RegisterNetEvent('motortown:client:propertyPurchased', function(propertyData)
    table.insert(ownedProperties, propertyData)
    
    lib.notify({
        title = '🎉 Parabéns!',
        description = 'Você comprou um novo imóvel!',
        type = 'success',
        duration = 5000
    })
end)

-- Show owned properties
function ShowOwnedProperties()
    if #ownedProperties == 0 then
        lib.notify({
            title = 'Propriedades',
            description = 'Você não possui imóveis.',
            type = 'info'
        })
        return
    end
    
    local options = {}
    
    for i, property in ipairs(ownedProperties) do
        table.insert(options, {
            title = string.format('🏠 Propriedade #%d', property.property_id),
            description = string.format('Tipo: %s | Valor: $%s', property.property_type, property.purchase_price),
            onSelect = function()
                ManageProperty(property)
            end
        })
    end
    
    lib.showContext({
        id = 'owned_properties',
        title = 'Meus Imóveis',
        options = options
    })
end

-- Manage property
function ManageProperty(property)
    lib.showContext({
        id = 'manage_property_' .. property.id,
        title = 'Gerenciar Propriedade',
        options = {
            {
                title = '🚗 Ir para Propriedade',
                description = 'Teleportar para o imóvel',
                onSelect = function()
                    GoToProperty(property)
                end
            },
            {
                title = '🏠 Entrar na Casa',
                description = 'Entrar no interior',
                onSelect = function()
                    EnterHouse(property)
                end
            },
            {
                title = '📦 Armazenamento',
                description = 'Acessar baú/guarda-roupa',
                onSelect = function()
                    AccessStorage(property)
                end
            },
            {
                title = '🎨 Decoração',
                description = 'Personalizar interior (Em breve)',
                disabled = true,
                onSelect = function()
                    lib.notify({
                        title = 'Em Breve',
                        description = 'Sistema de decoração em desenvolvimento!',
                        type = 'info'
                    })
                end
            }
        }
    })
end

-- Go to property location
function GoToProperty(property)
    local propertyData = Config.Properties.BuyableHouses[property.property_id]
    if propertyData then
        SetEntityCoords(PlayerPedId(), propertyData.pos.x, propertyData.pos.y, propertyData.pos.z)
        lib.notify({
            title = 'Propriedade',
            description = 'Você chegou ao seu imóvel.',
            type = 'success'
        })
    end
end

-- Enter house (interior)
function EnterHouse(property)
    local interiorCoords = Config.Properties.InteriorCoords[property.property_id]
    if interiorCoords then
        SetEntityCoords(PlayerPedId(), interiorCoords.x, interiorCoords.y, interiorCoords.z)
        lib.notify({
            title = 'Casa',
            description = 'Bem-vindo ao seu lar!',
            type = 'success'
        })
    end
end

-- Access storage
function AccessStorage(property)
    -- Integration with ox_inventory
    if exports.ox_inventory then
        exports.ox_inventory:openInventory('stash', 'property_' .. property.id)
    else
        lib.notify({
            title = 'Erro',
            description = 'ox_inventory não encontrado.',
            type = 'error'
        })
    end
end

-- Rental menu
function OpenRentalMenu()
    lib.inputDialog('Alugar Propriedade', {
        { text = 'Dias de aluguel', number = true, min = 1, max = 30, default = 7 }
    }, function(result)
        if result then
            local days = tonumber(result[1])
            local totalCost = Config.Properties.RentPrice * days
            
            TriggerServerEvent('motortown:server:rentProperty', days, totalCost)
        end
    end)
end

-- Server events
RegisterNetEvent('motortown:client:propertiesList', function(properties)
    ownedProperties = properties
end)

RegisterNetEvent('motortown:client:propertyRented', function(rentalData)
    lib.notify({
        title = '✅ Aluguel Confirmado',
        description = string.format('Aluguel por %d dias confirmado!', rentalData.days),
        type = 'success'
    })
end)

RegisterNetEvent('motortown:client:propertyTax', function(amount)
    lib.notify({
        title = '💰 Imposto Predial',
        description = string.format('Imposto semanal: -$%s', amount),
        type = 'error'
    })
end)

exports('GetOwnedProperties', function()
    return ownedProperties
end)

exports('ShowPropertiesMenu', ShowPropertiesMenu)
exports('BuyProperty', BuyProperty)
exports('EnterHouse', EnterHouse)
