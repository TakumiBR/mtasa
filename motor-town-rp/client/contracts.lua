-- Motor Town RP - Sistema de Contratos
-- Missões de longo prazo com recompensas especiais

local activeContracts = {}
local availableContracts = {}
local contractProgress = {}

-- Solicita contratos disponíveis
RegisterNetEvent('motor-town:client:requestContracts', function()
    TriggerServerEvent('motor-town:server:getAvailableContracts')
end)

-- Recebe contratos disponíveis
RegisterNetEvent('motor-town:client:updateAvailableContracts', function(contracts)
    availableContracts = contracts
    
    if IsNuiFocused() then
        SendNUIMessage({
            action = 'updateContracts',
            contracts = contracts
        })
    end
end)

-- Aceita contrato
RegisterCommand('aceitarcontrato', function(source, args, rawCommand)
    local contractId = tonumber(args[1])
    
    if not contractId then
        Notify('Use: /aceitarcontrato [id]', 'info')
        return
    end
    
    -- Verifica nível mínimo
    local playerLevel = GetPlayerXP(GetPlayerJob()).level
    if playerLevel < Config.Contracts.MinLevel then
        Notify(string.format('Nível mínimo necessário: %d', Config.Contracts.MinLevel), 'error')
        return
    end
    
    TriggerServerEvent('motor-town:server:acceptContract', contractId)
end, false)

-- Evento: contrato aceito
RegisterNetEvent('motor-town:client:contractAccepted', function(contract)
    table.insert(activeContracts, contract)
    contractProgress[contract.id] = 0
    
    Notify(string.format('📋 Contrato aceito: %s', contract.name), 'success')
    Notify(string.format('⏱️ Tempo limite: %d minutos', contract.timeLimit), 'info')
    Notify(string.format('💰 Recompensa: $%d', contract.reward), 'info')
end)

-- Evento: progresso do contrato atualizado
RegisterNetEvent('motor-town:client:contractProgress', function(contractId, progress)
    contractProgress[contractId] = progress
    
    SendNUIMessage({
        action = 'contractProgress',
        contractId = contractId,
        progress = progress
    })
end)

-- Evento: contrato completado
RegisterNetEvent('motor-town:client:contractCompleted', function(contract, bonus)
    -- Remove dos ativos
    for i, c in ipairs(activeContracts) do
        if c.id == contract.id then
            table.remove(activeContracts, i)
            break
        end
    end
    
    local totalReward = contract.reward + (bonus or 0)
    Notify(string.format('✅ Contrato completado! +$%d', totalReward), 'success')
    
    if bonus and bonus > 0 then
        Notify(string.format('🎉 Bônus por conclusão antecipada: +$%d', bonus), 'success')
    end
end)

-- Evento: contrato falhado
RegisterNetEvent('motor-town:client:contractFailed', function(contract)
    for i, c in ipairs(activeContracts) do
        if c.id == contract.id then
            table.remove(activeContracts, i)
            break
        end
    end
    
    Notify(string.format('❌ Contrato falhado: %s', contract.name), 'error')
end)

-- Thread para verificar tempo dos contratos
CreateThread(function()
    while true do
        Wait(60000) -- Verifica a cada minuto
        
        for _, contract in ipairs(activeContracts) do
            -- Atualiza timer no servidor
            TriggerServerEvent('motor-town:server:updateContractTimer', contract.id)
        end
    end
end)

exports('GetActiveContracts', function() return activeContracts end)
exports('GetContractProgress', function(id) return contractProgress[id] or 0 end)

print('^2[Motor Town RP]^7 - Sistema de Contratos inicializado!')
