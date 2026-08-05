-- Motor Town RP - Blips System
-- Standalone Version

local playerBlips = {}
local blipFilter = {
    showCivilians = true,
    showEmergency = true,
    showTeamOnly = false
}

-- Create/update player blips
function UpdatePlayerBlips()
    if not Config.Blips.Enable then return end
    
    local players = GetActivePlayers()
    local ped = PlayerPedId()
    local myCoords = GetEntityCoords(ped)
    
    for _, player in ipairs(players) do
        if player ~= PlayerId() then
            local targetPed = GetPlayerPed(player)
            local targetCoords = GetEntityCoords(targetPed)
            local distance = #(myCoords - targetCoords)
            
            -- Check max distance
            if distance <= Config.Blips.MaxDistance then
                local playerName = GetPlayerName(player)
                local playerJob = GetPlayerJobFromServer(player) -- Need server event
                
                -- Determine blip color
                local job = 'civilian'
                local color = Config.Blips.Colors['civilian']
                
                if playerJob then
                    for jobType, jobList in pairs(Config.Jobs) do
                        for _, jobName in ipairs(jobList) do
                            if playerJob == jobName then
                                job = jobName
                                color = Config.Blips.Colors[jobName] or Config.Blips.Colors['civilian']
                                break
                            end
                        end
                    end
                end
                
                -- Filter check
                if (job == 'civilian' and blipFilter.showCivilians) or 
                   (job ~= 'civilian' and blipFilter.showEmergency) then
                    
                    -- Create or update blip
                    if not playerBlips[player] then
                        local blip = AddBlipForEntity(targetPed)
                        SetBlipSprite(blip, Config.Blips.Sprite)
                        SetBlipDisplay(blip, 4)
                        SetBlipScale(blip, Config.Blips.Scale)
                        SetBlipColour(blip, color)
                        SetBlipAlpha(blip, Config.Blips.Alpha)
                        SetBlipAsShortRange(blip, false)
                        
                        BeginTextCommandSetBlipName("STRING")
                        AddTextComponentString(playerName .. " (" .. job .. ")")
                        EndTextCommandSetBlipName(blip)
                        
                        playerBlips[player] = {
                            blip = blip,
                            job = job,
                            color = color
                        }
                    else
                        -- Update color if job changed
                        if playerBlips[player].color ~= color then
                            SetBlipColour(playerBlips[player].blip, color)
                            playerBlips[player].color = color
                        end
                    end
                end
            else
                -- Remove blip if too far
                if playerBlips[player] then
                    RemoveBlip(playerBlips[player].blip)
                    playerBlips[player] = nil
                end
            end
        end
    end
    
    -- Clean up disconnected players
    for player, data in pairs(playerBlips) do
        if not DoesBlipExist(data.blip) then
            playerBlips[player] = nil
        end
    end
end

-- Update blips periodically
CreateThread(function()
    while true do
        Wait(Config.Blips.UpdateInterval)
        UpdatePlayerBlips()
    end
end)

-- Toggle blip filters
RegisterCommand(Config.Commands.ToggleBlips, function(source, args)
    local filterType = args[1]
    
    if filterType == 'civilians' then
        blipFilter.showCivilians = not blipFilter.showCivilians
        lib.notify({
            title = 'Filtro de Blips',
            description = string.format('Civis: %s', blipFilter.showCivilians and 'Ativado' or 'Desativado'),
            type = 'info'
        })
    elseif filterType == 'emergency' then
        blipFilter.showEmergency = not blipFilter.showEmergency
        lib.notify({
            title = 'Filtro de Blips',
            description = string.format('Emergência: %s', blipFilter.showEmergency and 'Ativado' ou 'Desativado'),
            type = 'info'
        })
    elseif filterType == 'team' then
        blipFilter.showTeamOnly = not blipFilter.showTeamOnly
        lib.notify({
            title = 'Filtro de Blips',
            description = string.format('Apenas Equipe: %s', blipFilter.showTeamOnly and 'Ativado' or 'Desativado'),
            type = 'info'
        })
    else
        -- Show current filters
        lib.showContext({
            id = 'blip_filters',
            title = 'Filtros de Blip',
            options = {
                {
                    title = 'Civis',
                    description = blipFilter.showCivilians and '✅ Ativado' or '❌ Desativado',
                    onSelect = function()
                        TriggerEvent('chat:addMessage', {
                            color = { 255, 255, 255 },
                            multiline = true,
                            args = {'Blips', '/toggleblips civilians'}
                        })
                    end
                },
                {
                    title = 'Emergência',
                    description = blipFilter.showEmergency and '✅ Ativado' or '❌ Desativado',
                    onSelect = function()
                        TriggerEvent('chat:addMessage', {
                            color = { 255, 255, 255 },
                            multiline = true,
                            args = {'Blips', '/toggleblips emergency'}
                        })
                    end
                },
                {
                    title = 'Apenas Equipe',
                    description = blipFilter.showTeamOnly and '✅ Ativado' or '❌ Desativado',
                    onSelect = function()
                        TriggerEvent('chat:addMessage', {
                            color = { 255, 255, 255 },
                            multiline = true,
                            args = {'Blips', '/toggleblips team'}
                        })
                    end
                }
            }
        })
    end
end, false)

-- Clear all blips (useful for debugging)
RegisterCommand('clearblips', function()
    for player, data in pairs(playerBlips) do
        RemoveBlip(data.blip)
        playerBlips[player] = nil
    end
    lib.notify({
        title = 'Blips',
        description = 'Todos os blips foram removidos.',
        type = 'success'
    })
end, false)

exports('UpdatePlayerBlips', UpdatePlayerBlips)
exports('SetBlipFilter', function(filter, value)
    if blipFilter[filter] ~= nil then
        blipFilter[filter] = value
    end
end)
exports('GetBlipFilter', function(filter)
    return blipFilter[filter]
end)
