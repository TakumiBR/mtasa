-- Motor Town RP - Sistema de Zonas e Interação
-- Gerencia zonas 3D para empregos e interações

local jobZones = {}
local interactionZones = {}

-- Cria zonas de emprego
CreateThread(function()
    for zoneName, zoneData in pairs(Config.JobZones) do
        local blip = AddBlipForCoord(zoneData.Pos.x, zoneData.Pos.y, zoneData.Pos.z)
        SetBlipSprite(blip, 1)
        SetBlipDisplay(blip, 2)
        SetBlipScale(blip, 0.9)
        SetBlipColour(blip, 2) -- Verde
        SetBlipAsShortRange(blip, true)
        
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(zoneData.Label)
        EndTextCommandSetBlipName(blip)
        
        table.insert(jobZones, {
            name = zoneName,
            coords = zoneData.Pos,
            radius = zoneData.Radius,
            label = zoneData.Label,
            job = zoneData.Job,
            blip = blip
        })
    end
    
    print(string.format('^2[Motor Town RP]^7 - %d zonas de emprego criadas!', #jobZones))
end)

-- Thread para verificar proximidade com zonas
CreateThread(function()
    while true do
        Wait(500)
        local ped = PlayerPedId()
        local playerCoords = GetEntityCoords(ped)
        local isInZone = false
        
        for _, zone in ipairs(jobZones) do
            local distance = #(playerCoords - zone.coords)
            
            if distance < zone.radius + 5 then
                isInZone = true
                
                -- Mostra instrução na tela
                DrawText3D(zone.coords.x, zone.coords.y, zone.coords.z + 1.0, 
                    string.format('~g~%s~w~\nPressione ~INPUT_CONTEXT~ para interagir', zone.label))
                
                -- Interação para entrar em serviço
                if IsControlJustPressed(0, 38) then -- E
                    local playerJob = GetPlayerJob()
                    
                    if playerJob == zone.job or playerJob == 'civilian' then
                        if playerJob ~= zone.job then
                            TriggerEvent('motor-town:client:setJob', zone.job)
                        else
                            ExecuteCommand('onduty')
                        end
                    else
                        Notify('Você não pode trabalhar aqui', 'error')
                    end
                end
            end
        end
        
        if not isInZone then
            Wait(1000)
        end
    end
end)

-- Função para desenhar texto 3D
function DrawText3D(x, y, z, text)
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(true)
    AddTextComponentString(text)
    SetDrawOrigin(x, y, z, 0)
    DrawText(0.0, 0.0)
    local factor = (string.len(text)) / 370
    DrawRect(0.0, 0.0125, 0.017 + factor, 0.03, 0, 0, 0, 75)
    ClearDrawOrigin()
end

-- Sistema de interação com NPCs e objetos
function CreateInteractionZone(name, coords, radius, callback)
    table.insert(interactionZones, {
        name = name,
        coords = coords,
        radius = radius,
        callback = callback,
        active = false
    })
end

-- Exemplo: Zona de coleta de lixo
if Config.JobZones['Garbage_Depot'] then
    CreateInteractionZone('trash_bag', Config.JobZones['Garbage_Depot'].Pos, 2.0, function()
        Notify('🗑️ Coletando saco de lixo...', 'info')
        -- Lógica de coleta
    end)
end

exports('CreateInteractionZone', CreateInteractionZone)
exports('GetJobZones', function() return jobZones end)

print('^2[Motor Town RP]^7 - Sistema de Zonas inicializado!')
