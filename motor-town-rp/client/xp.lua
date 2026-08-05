-- Motor Town RP - Sistema de XP
-- Gerencia experiência e progressão dos jogadores

local PlayerXP = {}
local CurrentJob = 'civilian'
local ManualDriving = true -- Detecta se está dirigindo manualmente

-- Inicializa XP do jogador
RegisterNetEvent('motor-town:client:initXP', function(job, xpData)
    CurrentJob = job
    PlayerXP[job] = xpData or { level = 1, xp = 0, totalXP = 0 }
end)

-- Adiciona XP ao trabalho atual
RegisterNetEvent('motor-town:client:addXP', function(amount, job)
    job = job or CurrentJob
    
    if not PlayerXP[job] then
        PlayerXP[job] = { level = 1, xp = 0, totalXP = 0 }
    end
    
    -- Aplica multiplicadores
    local multiplier = ManualDriving and Config.XP.ManualMultiplier or Config.XP.AutoPilotMultiplier
    amount = math.floor(amount * multiplier)
    
    PlayerXP[job].xp = (PlayerXP[job].xp or 0) + amount
    PlayerXP[job].totalXP = (PlayerXP[job].totalXP or 0) + amount
    
    -- Verifica level up
    local requiredXP = Config.XP.LevelUpXP * PlayerXP[job].level
    if PlayerXP[job].xp >= requiredXP then
        PlayerXP[job].level = PlayerXP[job].level + 1
        PlayerXP[job].xp = PlayerXP[job].xp - requiredXP
        
        TriggerEvent('motor-town:client:levelUp', job, PlayerXP[job].level)
        Notify(string.format('🎉 Você subiu para o nível %d em %s!', PlayerXP[job].level, job), 'success')
        
        -- Salva no servidor
        TriggerServerEvent('motor-town:server:updateXP', job, PlayerXP[job])
    end
    
    -- Atualiza UI se existir
    SendNUIMessage({
        action = 'updateXP',
        job = job,
        level = PlayerXP[job].level,
        xp = PlayerXP[job].xp,
        requiredXP = requiredXP
    })
end)

-- Detecta direção manual vs piloto automático
local lastVehicle = 0
CreateThread(function()
    while true do
        Wait(1000)
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)
        
        if vehicle ~= 0 and vehicle ~= lastVehicle then
            lastVehicle = vehicle
            -- Verifica se o veículo tem piloto automático (mod específico)
            -- Por padrão, assume direção manual
            ManualDriving = true
        elseif vehicle == 0 then
            lastVehicle = 0
        end
        
        -- Rastreia distância percorrida
        if vehicle ~= 0 then
            local speed = GetEntitySpeed(vehicle)
            if speed > 1.0 then -- Se estiver se movendo
                local distance = speed * 0.447 -- Converte m/s para km/h aproximado
                TriggerServerEvent('motor-town:server:trackDistance', distance, ManualDriving)
            end
        end
    end
end)

-- Evento de level up
RegisterNetEvent('motor-town:client:levelUp', function(job, level)
    -- Toca som de level up
    PlaySoundFrontend(-1, 'Level_Up', 'HUD_BOSS_GOONS_SOUNDSET', true)
    
    -- Notificação visual
    lib.notify({
        title = 'Subiu de Nível!',
        description = string.format('Agora você é nível %d em %s', level, job),
        type = 'success',
        duration = 5000
    })
    
    -- Verifica desbloqueios
    if job == 'mechanic' and level >= Config.Vehicles.TuningUnlockLevel then
        Notify('🔧 Tuning de veículos desbloqueado!', 'success')
    end
    
    -- Envia para servidor para salvar
    TriggerServerEvent('motor-town:server:levelUp', job, level)
end)

-- Obtém XP atual
function GetPlayerXP(job)
    job = job or CurrentJob
    return PlayerXP[job] or { level = 1, xp = 0, totalXP = 0 }
end

-- Export functions
exports('GetPlayerXP', GetPlayerXP)
exports('GetCurrentJobXP', function() return GetPlayerXP(CurrentJob) end)

print('^2[Motor Town RP]^7 - Sistema de XP inicializado!')
