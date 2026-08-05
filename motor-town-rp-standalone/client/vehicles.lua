-- Motor Town RP - Vehicles System
-- Standalone Version

local ownedVehicles = {}
local currentVehicle = nil
local vehicleKeys = {}

-- Vehicle command
RegisterCommand(Config.Commands.Garage, function(source, args)
    local action = args[1]
    
    if not action then
        ShowGarageMenu()
        return
    end
    
    if action == 'list' then
        ShowGarageMenu()
    elseif action == 'spawn' then
        SpawnVehicle(args[2])
    elseif action == 'store' then
        StoreCurrentVehicle()
    elseif action == 'insurance' then
        InsureVehicle(args[2])
    end
end, false)

-- Show garage menu
function ShowGarageMenu()
    if #ownedVehicles == 0 then
        lib.notify({
            title = 'Garagem',
            description = 'Você não possui veículos.',
            type = 'info'
        })
        return
    end
    
    local options = {}
    
    for i, vehicle in ipairs(ownedVehicles) do
        local status = vehicle.is_stored and '📦 Guardado' or '🚗 Na rua'
        local insurance = vehicle.insurance and '✅ Segurado' or '❌ Sem seguro'
        
        table.insert(options, {
            title = string.format('%s - %s', vehicle.vehicle_plate, vehicle.vehicle_model),
            description = string.format('%s | %s', status, insurance),
            onSelect = function()
                VehicleActions(vehicle)
            end
        })
    end
    
    lib.showContext({
        id = 'garage_menu',
        title = 'Minha Garagem',
        options = options
    })
end

-- Vehicle actions menu
function VehicleActions(vehicle)
    local options = {}
    
    if vehicle.is_stored then
        table.insert(options, {
            title = '🚗 Retirar Veículo',
            description = 'Spawnar veículo da garagem',
            onSelect = function()
                SpawnVehicle(vehicle.id)
            end
        })
    else
        table.insert(options, {
            title = '📦 Guardar Veículo',
            description = 'Retornar veículo para garagem',
            onSelect = function()
                StoreVehicle(vehicle.id)
            end
        })
    end
    
    table.insert(options, {
        title = '🔧 Consertar',
        description = 'Reparar veículo (custo extra)',
        onSelect = function()
            RepairVehicle(vehicle.id)
        end
    })
    
    table.insert(options, {
        title = '⛽ Abastecer',
        description = string.format('$%s/litro', Config.Vehicles.FuelPrice),
        onSelect = function()
            RefuelVehicle(vehicle.id)
        end
    })
    
    if not vehicle.insurance then
        table.insert(options, {
            title = '🛡️ Fazer Seguro',
            description = string.format('$%s/semana', Config.Vehicles.InsuranceCost),
            onSelect = function()
                InsureVehicle(vehicle.id)
            end
        })
    end
    
    table.insert(options, {
        title = '🎨 Tuning',
        description = GetJobLevel('mechanic') >= Config.Vehicles.TuningUnlockLevel and 'Customizar veículo' or 'Requer nível 5 de mecânico',
        disabled = GetJobLevel('mechanic') < Config.Vehicles.TuningUnlockLevel,
        onSelect = function()
            OpenTuningMenu(vehicle)
        end
    })
    
    lib.showContext({
        id = 'vehicle_actions_' .. vehicle.id,
        title = vehicle.vehicle_plate,
        options = options
    })
end

-- Spawn vehicle
function SpawnVehicle(vehicleId)
    local vehicle = GetVehicleById(vehicleId)
    if not vehicle then return end
    
    -- Find spawn point
    local spawnPoint = Config.Vehicles.SpawnPoints[1]
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    
    -- Spawn vehicle
    local model = GetHashKey(vehicle.vehicle_model)
    RequestModel(model)
    
    while not HasModelLoaded(model) do
        Wait(0)
    end
    
    local spawnedVehicle = CreateVehicle(model, spawnPoint.x, spawnPoint.y, spawnPoint.z, 0.0, true, false)
    
    -- Set vehicle state
    if vehicle.vehicle_state then
        local state = json.decode(vehicle.vehicle_state)
        SetVehicleModKit(spawnedVehicle, 0)
        
        -- Apply mods from state
        if state.mods then
            for modType, modIndex in pairs(state.mods) do
                SetVehicleMod(spawnedVehicle, tonumber(modType), tonumber(modIndex), false)
            end
        end
        
        -- Set colors
        if state.colorPrimary then
            SetVehicleCustomPrimaryColour(spawnedVehicle, state.colorPrimary.r, state.colorPrimary.g, state.colorPrimary.b)
        end
        
        if state.colorSecondary then
            SetVehicleCustomSecondaryColour(spawnedVehicle, state.colorSecondary.r, state.colorSecondary.g, state.colorSecondary.b)
        end
    end
    
    -- Set fuel and health
    -- Note: This depends on your fuel script integration
    
    -- Give keys to player
    vehicleKeys[vehicleId] = true
    
    -- Update stored status
    TriggerServerEvent('motortown:server:setVehicleStored', vehicleId, false)
    
    lib.notify({
        title = 'Veículo',
        description = 'Veículo retirado da garagem!',
        type = 'success'
    })
    
    SetPedIntoVehicle(PlayerPedId(), spawnedVehicle, -1)
end

-- Store vehicle
function StoreVehicle(vehicleId)
    local ped = PlayerPedId()
    local vehicle = GetVehicleById(vehicleId)
    
    if not vehicle then return end
    
    -- Check if player is near vehicle
    local playerVehicle = GetVehiclePedIsIn(ped, false)
    if playerVehicle ~= 0 then
        local plate = GetVehicleNumberPlateText(playerVehicle)
        if plate == vehicle.vehicle_plate then
            -- Save vehicle state before storing
            local vehicleState = SaveVehicleState(playerVehicle)
            
            TriggerServerEvent('motortown:server:setVehicleStored', vehicleId, true, vehicleState)
            
            DeleteVehicle(playerVehicle)
            
            lib.notify({
                title = 'Veículo',
                description = 'Veículo guardado na garagem!',
                type = 'success'
            })
        end
    else
        lib.notify({
            title = 'Erro',
            description = 'Entre no veículo para guardá-lo.',
            type = 'error'
        })
    end
end

-- Save vehicle state
function SaveVehicleState(vehicle)
    local state = {
        mods = {},
        colorPrimary = {r = 0, g = 0, b = 0},
        colorSecondary = {r = 0, g = 0, b = 0},
        fuel = 100,
        engineHealth = 1000,
        bodyHealth = 1000
    }
    
    -- Get mods
    for i = 0, 49 do
        state.mods[i] = GetVehicleMod(vehicle, i)
    end
    
    -- Get colors
    local r, g, b = GetVehicleCustomPrimaryColour(vehicle)
    if r then
        state.colorPrimary = {r = r, g = g, b = b}
    end
    
    r, g, b = GetVehicleCustomSecondaryColour(vehicle)
    if r then
        state.colorSecondary = {r = r, g = g, b = b}
    end
    
    -- Health and fuel (depends on implementation)
    state.engineHealth = GetVehicleEngineHealth(vehicle)
    state.bodyHealth = GetVehicleBodyHealth(vehicle)
    
    return json.encode(state)
end

-- Repair vehicle
function RepairVehicle(vehicleId)
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    
    if vehicle ~= 0 then
        SetVehicleFixed(vehicle)
        SetVehicleDeformationFixed(vehicle)
        SetVehicleUndriveable(vehicle, false)
        
        lib.notify({
            title = '🔧 Conserto',
            description = 'Veículo reparado!',
            type = 'success'
        })
    else
        lib.notify({
            title = 'Erro',
            description = 'Entre no veículo para consertar.',
            type = 'error'
        })
    end
end

-- Refuel vehicle
function RefuelVehicle(vehicleId)
    lib.notify({
        title = '⛽ Combustível',
        description = 'Sistema de combustível em desenvolvimento!',
        type = 'info'
    })
end

-- Insure vehicle
function InsureVehicle(vehicleId)
    TriggerServerEvent('motortown:server:insureVehicle', vehicleId)
end

-- Open tuning menu
function OpenTuningMenu(vehicle)
    lib.showContext({
        id = 'tuning_menu',
        title = '🎨 Tuning',
        options = {
            {
                title = '🎨 Pintura',
                description = 'Mudar cor do veículo',
                onSelect = function()
                    ChangeVehicleColor()
                end
            },
            {
                title = '🛞 Rodas',
                description = 'Trocar rodas',
                onSelect = function()
                    ChangeVehicleWheels()
                end
            },
            {
                title = '⚙️ Performance',
                description = 'Melhorar motor, turbo, etc',
                onSelect = function()
                    UpgradeVehiclePerformance()
                end
            },
            {
                title = '🎭 Estética',
                description = 'Para-choques, spoilers, etc',
                onSelect = function()
                    ModifyVehicleAppearance()
                end
            }
        }
    })
end

-- Helper functions
function GetVehicleById(id)
    for _, vehicle in ipairs(ownedVehicles) do
        if vehicle.id == id then
            return vehicle
        end
    end
    return nil
end

function ChangeVehicleColor()
    lib.inputDialog('Pintura do Veículo', {
        { text = 'Vermelho (0-255)', number = true, min = 0, max = 255, default = 0 },
        { text = 'Verde (0-255)', number = true, min = 0, max = 255, default = 0 },
        { text = 'Azul (0-255)', number = true, min = 0, max = 255, default = 255 }
    }, function(result)
        if result then
            local ped = PlayerPedId()
            local vehicle = GetVehiclePedIsIn(ped, false)
            if vehicle ~= 0 then
                SetVehicleCustomPrimaryColour(vehicle, tonumber(result[1]), tonumber(result[2]), tonumber(result[3]))
            end
        end
    end)
end

function ChangeVehicleWheels()
    -- Wheel selection would go here
    lib.notify({
        title = 'Rodas',
        description = 'Selecione o tipo de roda no menu de modificação',
        type = 'info'
    })
end

function UpgradeVehiclePerformance()
    -- Performance upgrades
    lib.notify({
        title = 'Performance',
        description = 'Melhore motor, transmissão, freios e turbo',
        type = 'info'
    })
end

function ModifyVehicleAppearance()
    -- Appearance modifications
    lib.notify({
        title = 'Estética',
        description = 'Adicione spoilers, para-choques, saias laterais',
        type = 'info'
    })
end

-- Server events
RegisterNetEvent('motortown:client:vehiclesList', function(vehicles)
    ownedVehicles = vehicles
end)

RegisterNetEvent('motortown:client:vehicleInsured', function(vehicleId)
    lib.notify({
        title = '🛡️ Seguro',
        description = 'Veículo segurado com sucesso!',
        type = 'success'
    })
end)

exports('GetOwnedVehicles', function()
    return ownedVehicles
end)

exports('ShowGarageMenu', ShowGarageMenu)
exports('SpawnVehicle', SpawnVehicle)
exports('StoreVehicle', StoreVehicle)
