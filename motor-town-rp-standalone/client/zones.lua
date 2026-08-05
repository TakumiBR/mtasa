-- Motor Town RP - Zones System (Job Locations & Interactions)
-- Standalone Version

local activeZones = {}

-- Create job zones using ox_lib
for zoneName, zoneData in pairs(Config.JobZones) do
    local zone = lib.points.new({
        coords = zoneData.Pos,
        distance = 10.0,
        zoneName = zoneName,
        job = zoneData.Job,
        type = zoneData.Type,
        label = zoneData.Label
    })
    
    function zone:nearby()
        -- Draw marker
        DrawMarker(2, self.coords.x, self.coords.y, self.coords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 
            1.5, 1.5, 1.0, 255, 100, 0, 150, false, true, 2, false, nil, nil, false)
        
        -- Show text UI when close
        if self.distance < 3.0 then
            lib.showTextUI(string.format('[E] - %s', self.label))
            
            if IsControlJustPressed(0, 38) then -- E key
                HandleZoneInteraction(self)
            end
        end
    end
    
    table.insert(activeZones, zone)
end

-- Handle zone interactions
function HandleZoneInteraction(zone)
    local currentJob = exports.motor-town-rp:GetCurrentJob()
    
    if not HasJob(zone.job) and zone.job ~= 'civilian' then
        lib.notify({
            title = 'Erro',
            description = 'Você precisa ter este emprego para acessar.',
            type = 'error'
        })
        return
    end
    
    -- Different actions based on zone type
    if zone.type == 'station' then
        OpenStationMenu(zone.job)
    elseif zone.type == 'shop' then
        OpenShopMenu(zone.job)
    elseif zone.type == 'depot' then
        OpenDepotMenu(zone.job)
    elseif zone.type == 'stand' then
        OpenStandMenu(zone.job)
    end
end

-- Station menu (Police, Fire, EMS)
function OpenStationMenu(job)
    local options = {}
    
    if Config.Jobs.Police[job] or Config.Jobs.Sheriff[job] then
        options = {
            {
                title = '🚔 Viatura',
                description = 'Retirar veículo policial',
                onSelect = function()
                    SpawnPoliceVehicle()
                end
            },
            {
                title = '📋 MDT',
                description = 'Abrir terminal de dados',
                onSelect = function()
                    TriggerEvent('motortown:client:openMDT')
                end
            },
            {
                title = '🔫 Armamento',
                description = 'Pegar equipamento',
                onSelect = function()
                    GetPoliceEquipment()
                end
            },
            {
                title = '👮 Entrar/Sair de Serviço',
                description = 'Alternar status de duty',
                onSelect = function()
                    ToggleDuty()
                end
            }
        }
    elseif Config.Jobs.Fire[job] then
        options = {
            {
                title = '🚒 Caminhão de Bombeiros',
                description = 'Retirar veículo',
                onSelect = function()
                    SpawnFireVehicle()
                end
            },
            {
                title = '🧯 Equipamento',
                description = 'Pegar extintor e equipamentos',
                onSelect = function()
                    GetFireEquipment()
                end
            },
            {
                title = '🚨 Entrar/Sair de Serviço',
                description = 'Alternar status',
                onSelect = function()
                    ToggleDuty()
                end
            }
        }
    elseif Config.Jobs.EMS[job] then
        options = {
            {
                title = '🚑 Ambulância',
                description = 'Retirar veículo',
                onSelect = function()
                    SpawnAmbulance()
                end
            },
            {
                title = '💊 Kit Médico',
                description = 'Pegar suprimentos médicos',
                onSelect = function()
                    GetMedicalSupplies()
                end
            },
            {
                title = '🏥 Entrar/Sair de Serviço',
                description = 'Alternar status',
                onSelect = function()
                    ToggleDuty()
                end
            }
        }
    end
    
    lib.showContext({
        id = 'station_menu_' .. job,
        title = zone.label,
        options = options
    })
end

-- Shop menu (Mechanic, Pizza)
function OpenShopMenu(job)
    local options = {}
    
    if job == 'mechanic' then
        options = {
            {
                title = '🔧 Consertar Veículo',
                description = '$500',
                onSelect = function()
                    RepairPlayerVehicle()
                end
            },
            {
                title = '🎨 Tuning',
                description = 'Customizar veículo',
                onSelect = function()
                    OpenTuningStation()
                end
            },
            {
                title = '⛽ Abastecer',
                description = 'Tanque completo',
                onSelect = function()
                    RefuelPlayerVehicle()
                end
            },
            {
                title = '🚗 Reboque',
                description = 'Chamar reboque',
                onSelect = function()
                    RequestTowTruck()
                end
            }
        }
    elseif job == 'pizza' then
        options = {
            {
                title = '🍕 Pegar Pedido',
                description = 'Iniciar entrega',
                onSelect = function()
                    StartPizzaDelivery()
                end
            },
            {
                title = '🛵 Scooter da Pizza',
                description = 'Retirar veículo',
                onSelect = function()
                    SpawnPizzaVehicle()
                end
            }
        }
    end
    
    lib.showContext({
        id = 'shop_menu_' .. job,
        title = zone.label,
        options = options
    })
end

-- Depot menu (Trucker, Garbage)
function OpenDepotMenu(job)
    local options = {}
    
    if job == 'trucker' then
        options = {
            {
                title = '🚚 Caminhão',
                description = 'Retirar veículo de carga',
                onSelect = function()
                    SpawnTruck()
                end
            },
            {
                title = '📦 Pegar Carga',
                description = 'Iniciar missão de entrega',
                onSelect = function()
                    StartTruckerMission()
                end
            },
            {
                title = '📋 Contratos',
                description = 'Ver contratos disponíveis',
                onSelect = function()
                    ShowContractsMenu()
                end
            }
        }
    elseif job == 'garbage' then
        options = {
            {
                title = '🗑️ Caminhão de Lixo',
                description = 'Retirar veículo',
                onSelect = function()
                    SpawnGarbageTruck()
                end
            },
            {
                title = '♻️ Iniciar Rota',
                description = 'Começar coleta de lixo',
                onSelect = function()
                    StartGarbageCollection()
                end
            }
        }
    end
    
    lib.showContext({
        id = 'depot_menu_' .. job,
        title = zone.label,
        options = options
    })
end

-- Stand menu (Taxi)
function OpenStandMenu(job)
    if job == 'taxi' then
        lib.showContext({
            id = 'taxi_stand',
            title = zone.label,
            options = {
                {
                    title = '🚕 Táxi',
                    description = 'Retirar veículo',
                    onSelect = function()
                        SpawnTaxi()
                    end
                },
                {
                    title = '📞 Aceitar Corrida',
                    description = 'Esperar por passageiros',
                    onSelect = function()
                        WaitForTaxiCustomer()
                    end
                },
                {
                    title = '📍 Ver Destinos',
                    description = 'Locais populares',
                    onSelect = function()
                        ShowTaxiDestinations()
                    end
                }
            }
        })
    end
end

-- Vehicle spawn functions (placeholders - implement with your vehicle system)
function SpawnPoliceVehicle()
    lib.notify({
        title = 'Viatura',
        description = 'Veículo policial será spawnado em breve!',
        type = 'info'
    })
end

function SpawnFireVehicle()
    lib.notify({
        title = 'Bombeiros',
        description = 'Caminhão de bombeiros será spawnado!',
        type = 'info'
    })
end

function SpawnAmbulance()
    lib.notify({
        title = 'EMS',
        description = 'Ambulância será spawnada!',
        type = 'info'
    })
end

function SpawnTruck()
    lib.notify({
        title = 'Caminhoneiro',
        description = 'Caminhão será spawnado!',
        type = 'info'
    })
end

function SpawnGarbageTruck()
    lib.notify({
        title = 'Lixo',
        description = 'Caminhão de lixo será spawnado!',
        type = 'info'
    })
end

function SpawnTaxi()
    lib.notify({
        title = 'Taxista',
        description = 'Táxi será spawnado!',
        type = 'info'
    })
end

function SpawnPizzaVehicle()
    lib.notify({
        title = 'Pizza',
        description = 'Scooter será spawnada!',
        type = 'info'
    })
end

-- Equipment functions
function GetPoliceEquipment()
    lib.notify({
        title = 'Polícia',
        description = 'Equipamento recebido!',
        type = 'success'
    })
end

function GetFireEquipment()
    lib.notify({
        title = 'Bombeiros',
        description = 'Extintor recebido!',
        type = 'success'
    })
end

function GetMedicalSupplies()
    lib.notify({
        title = 'EMS',
        description = 'Kit médico recebido!',
        type = 'success'
    })
end

-- Mission functions
function StartTruckerMission()
    lib.notify({
        title = 'Carga',
        description = 'Missão de entrega iniciada!',
        type = 'success'
    })
end

function StartGarbageCollection()
    lib.notify({
        title = 'Coleta',
        description = 'Rota de coleta iniciada!',
        type = 'success'
    })
end

function StartPizzaDelivery()
    lib.notify({
        title = 'Entrega',
        description = 'Pedido recebido! Entregue em 5 minutos.',
        type = 'success'
    })
end

function WaitForTaxiCustomer()
    lib.notify({
        title = 'Taxista',
        description = 'Aguardando passageiros...',
        type = 'info'
    })
end

function ShowTaxiDestinations()
    lib.showContext({
        id = 'taxi_destinations',
        title = 'Destinos Populares',
        options = {
            {
                title = '🛫 Aeroporto',
                description = '$150',
                onSelect = function()
                    StartTaxiTrip('airport')
                end
            },
            {
                title = '🏢 Centro',
                description = '$75',
                onSelect = function()
                    StartTaxiTrip('downtown')
                end
            },
            {
                title = '🏖️ Praia',
                description = '$100',
                onSelect = function()
                    StartTaxiTrip('beach')
                end
            }
        }
    })
end

function StartTaxiTrip(destination)
    lib.notify({
        title = 'Corrida',
        description = 'Levando passageiro para ' .. destination,
        type = 'success'
    })
end

-- Toggle duty
function ToggleDuty()
    TriggerServerEvent('motortown:server:toggleDuty')
end

exports('GetActiveZones', function()
    return activeZones
end)
