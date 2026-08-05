-- Motor Town RP - Radio System
-- Standalone Version ( integrates with pma-voice)

local currentChannel = nil
local callsign = nil
local isTransmitting = false
local radioEnabled = true

-- Set radio channel
RegisterCommand(Config.Commands.Radio, function(source, args)
    if not Config.Radio.Enable then return end
    
    local channel = tonumber(args[1])
    
    if not channel then
        lib.notify({
            title = 'Rádio',
            description = 'Uso: /radio [frequência] ou /radio off',
            type = 'info'
        })
        return
    end
    
    if channel == 0 or args[1] == 'off' then
        -- Turn off radio
        currentChannel = nil
        exports.pma-voice:setRadioChannel(0)
        lib.notify({
            title = 'Rádio',
            description = 'Rádio desligado.',
            type = 'error'
        })
        TriggerEvent('motortown:client:radioOff')
    else
        -- Set channel
        currentChannel = channel
        exports.pma-voice:setRadioChannel(channel)
        
        lib.notify({
            title = 'Rádio',
            description = string.format('Canal definido para %d', channel),
            type = 'success'
        })
        
        TriggerEvent('motortown:client:radioOn', channel)
        
        // Play static sound
        if Config.Radio.SoundEffects then
            SendNUIMessage({
                action = 'playSound',
                sound = 'static'
            })
        end
    end
end, false)

-- Set callsign
RegisterCommand(Config.Commands.Callsign, function(source, args)
    if not currentJob then
        lib.notify({
            title = 'Erro',
            description = 'Você precisa estar trabalhando para definir um callsign.',
            type = 'error'
        })
        return
    end
    
    local newCallsign = table.concat(args, ' ')
    
    if not newCallsign or #newCallsign < 2 then
        lib.notify({
            title = 'Erro',
            description = 'Callsign inválido.',
            type = 'error'
        })
        return
    end
    
    callsign = newCallsign
    TriggerServerEvent('motortown:server:setCallsign', currentJob, callsign)
    
    lib.notify({
        title = 'Rádio',
        description = string.format('Seu callsign é agora: %s', callsign),
        type = 'success'
    })
end, false)

-- Auto-set callsign based on job
RegisterNetEvent('motortown:client:setJob', function(jobName)
    currentJob = jobName
    
    if jobName and Config.Radio.CallsignFormat[jobName] then
        -- Generate default callsign
        local format = Config.Radio.CallsignFormat[jobName]
        local randomNum = math.random(1, 99)
        callsign = string.format(format, randomNum)
        
        lib.notify({
            title = 'Rádio',
            description = string.format('Seu callsign automático: %s', callsign),
            type = 'info'
        })
    end
end)

-- Voice transmission handler
CreateThread(function()
    while true do
        Wait(0)
        
        if IsControlPressed(0, 38) then -- T key (configurable)
            if not isTransmitting and currentChannel then
                isTransmitting = true
                TriggerEvent('motortown:client:startTransmitting', currentChannel, callsign)
                
                SendNUIMessage({
                    action = 'radioTransmit',
                    transmitting = true,
                    channel = currentChannel,
                    callsign = callsign
                })
            end
        else
            if isTransmitting then
                isTransmitting = false
                TriggerEvent('motortown:client:stopTransmitting')
                
                SendNUIMessage({
                    action = 'radioTransmit',
                    transmitting = false
                })
            end
        end
    end
end)

-- Emergency channel quick access
RegisterCommand('911', function(source, args)
    if not Config.Radio.Enable then return end
    
    currentChannel = Config.Radio.EmergencyChannel
    exports.pma-voice:setRadioChannel(Config.Radio.EmergencyChannel)
    
    lib.notify({
        title = '🚨 EMERGÊNCIA',
        description = 'Conectado ao canal 911',
        type = 'error',
        duration = 3000
    })
end, false)

exports('GetCurrentChannel', function()
    return currentChannel
end)

exports('GetCallsign', function()
    return callsign
end)

exports('IsTransmitting', function()
    return isTransmitting
end)

exports('SetRadioEnabled', function(enabled)
    radioEnabled = enabled
end)
