-- Motor Town RP - Contracts System
-- Standalone Version

local activeContracts = {}
local currentContract = nil

-- Open contracts menu
RegisterCommand(Config.Commands.Contract, function(source, args)
    local action = args[1]
    
    if not action then
        ShowContractsMenu()
        return
    end
    
    if action == 'list' then
        ShowContractsMenu()
    elseif action == 'accept' then
        AcceptContract(tonumber(args[2]))
    elseif action == 'abandon' then
        AbandonCurrentContract()
    elseif action == 'progress' then
        ShowContractProgress()
    end
end, false)

-- Show available contracts
function ShowContractsMenu()
    TriggerServerEvent('motortown:server:getAvailableContracts')
end

-- Receive contracts list from server
RegisterNetEvent('motortown:client:contractsList', function(contracts)
    local options = {}
    
    for i, contract in ipairs(contracts) do
        table.insert(options, {
            title = string.format('📋 %s', contract.contract_name),
            description = string.format('%s | Recompensa: $%s + %d XP | Tempo: %d min', 
                Config.Contracts.Types[contract.contract_type].name,
                contract.reward,
                contract.xp_reward,
                contract.time_limit / 60),
            onSelect = function()
                AcceptContract(contract.id)
            end
        })
    end
    
    if #options == 0 then
        lib.notify({
            title = 'Contratos',
            description = 'Nenhum contrato disponível no momento.',
            type = 'info'
        })
        return
    end
    
    lib.showContext({
        id = 'contracts_list',
        title = 'Contratos Disponíveis',
        options = options
    })
end)

-- Accept contract
function AcceptContract(contractId)
    if currentContract then
        lib.notify({
            title = 'Erro',
            description = 'Você já tem um contrato ativo.',
            type = 'error'
        })
        return
    end
    
    TriggerServerEvent('motortown:server:acceptContract', contractId)
end

-- Server response for accepted contract
RegisterNetEvent('motortown:client:contractAccepted', function(contractData)
    currentContract = contractData
    
    lib.notify({
        title = '✅ Contrato Aceito',
        description = contractData.contract_name,
        type = 'success',
        duration = 5000
    })
    
    -- Add blip for contract location
    if contractData.location then
        local blip = AddBlipForCoord(contractData.location.x, contractData.location.y, contractData.location.z)
        SetBlipSprite(blip, 478)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, 1.0)
        SetBlipColour(blip, 5)
        SetBlipAsShortRange(blip, false)
        
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Contrato: " .. contractData.contract_name)
        EndTextCommandSetBlipName(blip)
        
        currentContract.blip = blip
    end
end)

-- Update contract progress
RegisterNetEvent('motortown:client:contractProgress', function(progress, total)
    if currentContract then
        currentContract.progress = progress
        currentContract.total = total
        
        SendNUIMessage({
            action = 'updateContractProgress',
            progress = progress,
            total = total
        })
        
        if progress >= total then
            CompleteContract()
        end
    end
end)

-- Complete contract
function CompleteContract()
    if not currentContract then return end
    
    TriggerServerEvent('motortown:server:completeContract', currentContract.id)
end

-- Contract completion response
RegisterNetEvent('motortown:client:contractCompleted', function(reward, xpReward, bonus)
    local totalReward = reward + (bonus or 0)
    
    lib.notify({
        title = '🎉 Contrato Completo!',
        description = string.format('Recompensa: $%s + %d XP', totalReward, xpReward),
        type = 'success',
        duration = 7000
    })
    
    -- Remove blip
    if currentContract and currentContract.blip then
        RemoveBlip(currentContract.blip)
    end
    
    currentContract = nil
end)

-- Contract failed/expired
RegisterNetEvent('motortown:client:contractFailed', function(reason)
    lib.notify({
        title = '❌ Contrato Falhou',
        description = reason or 'Tempo esgotado',
        type = 'error',
        duration = 5000
    })
    
    -- Remove blip
    if currentContract and currentContract.blip then
        RemoveBlip(currentContract.blip)
    end
    
    currentContract = nil
end)

-- Abandon contract
function AbandonCurrentContract()
    if not currentContract then
        lib.notify({
            title = 'Erro',
            description = 'Você não tem um contrato ativo.',
            type = 'error'
        })
        return
    end
    
    TriggerServerEvent('motortown:server:abandonContract', currentContract.id)
    
    -- Remove blip
    if currentContract.blip then
        RemoveBlip(currentContract.blip)
    end
    
    currentContract = nil
    
    lib.notify({
        title = 'Contrato',
        description = 'Contrato abandonado.',
        type = 'info'
    })
end

-- Show contract progress
function ShowContractProgress()
    if not currentContract then
        lib.notify({
            title = 'Erro',
            description = 'Você não tem um contrato ativo.',
            type = 'error'
        })
        return
    end
    
    local timeRemaining = math.max(0, currentContract.deadline_at - os.time())
    local minutes = math.floor(timeRemaining / 60)
    local seconds = timeRemaining % 60
    
    lib.showContext({
        id = 'contract_progress',
        title = currentContract.contract_name,
        options = {
            {
                title = '📊 Progresso',
                description = string.format('%d/%d', currentContract.progress, currentContract.total),
                icon = 'chart-bar'
            },
            {
                title = '⏰ Tempo Restante',
                description = string.format('%dm %ds', minutes, seconds),
                icon = 'clock'
            },
            {
                title = '💰 Recompensa',
                description = string.format('$%s + %d XP', currentContract.reward, currentContract.xp_reward),
                icon = 'coins'
            },
            {
                title = '🚫 Abandonar Contrato',
                description = 'Desistir do contrato atual',
                onSelect = function()
                    AbandonCurrentContract()
                end
            }
        }
    })
end

-- Group contract support
RegisterNetEvent('motortown:client:groupContractJoin', function(groupId)
    lib.notify({
        title = 'Contrato em Grupo',
        description = 'Você entrou no contrato em grupo!',
        type = 'success'
    })
end)

exports('GetCurrentContract', function()
    return currentContract
end)

exports('ShowContractsMenu', ShowContractsMenu)
exports('AcceptContract', AcceptContract)
exports('AbandonCurrentContract', AbandonCurrentContract)
exports('ShowContractProgress', ShowContractProgress)
