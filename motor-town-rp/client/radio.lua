-- Motor Town RP - Sistema de Rádio PX
-- Comunicação por proximidade e canais de rádio

local currentRadioChannel = nil
local callsign = nil
local isTransmitting = false
local radioEnabled = Config.Radio.Enable

-- Inicializa sistema de rádio
if radioEnabled then
    -- Configura tecla para falar no rádio
    RegisterKeyMapping('+radioTalk', 'Falar no Rádio', 'keyboard', Config.Radio.TalkKey)
    RegisterCommand('+radioTalk', function()
        if currentRadioChannel and radioEnabled then
            isTransmitting = true
            -- Ativa efeito de rádio no voice chat
            TriggerEvent('pma-voice:setVoiceProperty', 'radioEnabled', true)
        end
    end, false)
    
    RegisterCommand('-radioTalk', function()
        if isTransmitting then
            isTransmitting = false
            TriggerEvent('pma-voice:setVoiceProperty', 'radioEnabled', false)
        end
    end, false)
end

-- Comando para entrar/sair do rádio
RegisterCommand(Config.Commands.Radio, function(source, args, rawCommand)
    if not radioEnabled then
        Notify('Sistema de rádio está desativado', 'error')
        return
    end
    
    local channel = args[1]
    
    if channel == 'off' then
        -- Sai do rádio
        if currentRadioChannel then
            currentRadioChannel = nil
            Notify('📻 Você desligou o rádio', 'info')
            TriggerServerEvent('motor-town:server:leaveRadioChannel')
            
            -- Remove efeito de rádio
            TriggerEvent('pma-voice:setVoiceProperty', 'radioEnabled', false)
        else
            Notify('Você já está fora do rádio', 'info')
        end
    elseif channel then
        -- Entra em um canal
        channel = tonumber(channel)
        if not channel or channel < 1 or channel > 9999 then
            Notify('Canal inválido! Use um número entre 1 e 9999', 'error')
            return
        end
        
        currentRadioChannel = channel
        Notify(string.format('📻 Você entrou no canal %d', channel), 'success')
        TriggerServerEvent('motor-town:server:joinRadioChannel', channel)
        
        -- Toca som de estática
        if Config.Radio.SoundEffects then
            PlaySoundFrontend(-1, 'Static', 'DLC_HEIST_HACKING_SNAKE_SOUNDS', true)
        end
    else
        -- Mostra status atual
        if currentRadioChannel then
            Notify(string.format('📻 Canal atual: %d | Callsign: %s', currentRadioChannel, callsign or 'Não definido'), 'info')
        else
            Notify('📻 Rádio desligado. Use /radio [canal] para ligar', 'info')
        end
    end
end, false)

-- Comando para definir callsign
RegisterCommand(Config.Commands.Callsign, function(source, args, rawCommand)
    if not radioEnabled then return end
    
    local newCallsign = table.concat(args, ' ')
    
    if not newCallsign or #newCallsign < 2 then
        Notify('Use: /callsign [seu indicativo]', 'info')
        return
    end
    
    -- Valida formato baseado no emprego
    local job = GetPlayerJob()
    local format = Config.Radio.CallsignFormat[job]
    
    if format then
        -- Emprego de emergência requer formato específico
        Notify(string.format('Seu callsign foi definido como: %s', newCallsign), 'success')
    end
    
    callsign = newCallsign
    TriggerServerEvent('motor-town:server:updateCallsign', callsign)
end, false)

-- Evento para receber atualização de rádio
RegisterNetEvent('motor-town:client:radioUpdate', function(data)
    if data.action == 'joined' then
        Notify(string.format('👤 %s entrou no canal', data.playerName), 'info')
    elseif data.action == 'left' then
        Notify(string.format('👤 %s saiu do canal', data.playerName), 'info')
    elseif data.action == 'transmit' then
        -- Jogador começou a transmitir
        if data.channel == currentRadioChannel then
            -- Mostra indicador visual
            SendNUIMessage({
                action = 'radioTransmit',
                playerName = data.playerName,
                callsign = data.callsign
            })
        end
    end
end)

-- Integração com MDT - mostra canal de rádio ativo
function GetRadioStatus()
    return {
        channel = currentRadioChannel,
        callsign = callsign,
        enabled = radioEnabled,
        transmitting = isTransmitting
    }
end

exports('GetRadioChannel', function() return currentRadioChannel end)
exports('GetCallsign', function() return callsign end)

print('^2[Motor Town RP]^7 - Sistema de Rádio inicializado!')
