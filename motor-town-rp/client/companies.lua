-- Motor Town RP - Sistema de Empresas
-- Gerencia compra e gestão de empresas com motoristas IA

local ownedCompanies = {}
local aiDrivers = {}
local currentCompany = nil

-- Abre menu de empresas
RegisterNetEvent('motor-town:client:openCompaniesMenu', function()
    SendNUIMessage({
        action = 'openCompaniesMenu',
        companies = ownedCompanies,
        canBuy = GetPlayerXP(GetPlayerJob()).level >= Config.Companies.MinLevel
    })
    SetNuiFocus(true, true)
end)

-- Compra empresa
RegisterCommand('comprarempresa', function(source, args, rawCommand)
    local companyType = args[1]
    
    if not companyType then
        Notify('Use: /comprarempresa [tipo]', 'info')
        Notify('Tipos: transportadora, onibus, oficina', 'info')
        return
    end
    
    local playerLevel = GetPlayerXP(GetPlayerJob()).level
    
    if playerLevel < Config.Companies.MinLevel then
        Notify(string.format('Nível mínimo necessário: %d', Config.Companies.MinLevel), 'error')
        return
    end
    
    TriggerServerEvent('motor-town:server:buyCompany', companyType)
end, false)

-- Contrata motorista IA
RegisterCommand('contratarmotorista', function(source, args, rawCommand)
    if not currentCompany then
        Notify('Você não possui uma empresa', 'error')
        return
    end
    
    if #aiDrivers >= Config.Companies.AI_Drivers.Max then
        Notify('Limite de motoristas atingido', 'error')
        return
    end
    
    TriggerServerEvent('motor-town:server:hireAIDriver', currentCompany)
end, false)

-- Evento: empresa comprada
RegisterNetEvent('motor-town:client:companyPurchased', function(companyData)
    table.insert(ownedCompanies, companyData)
    currentCompany = companyData.id
    
    Notify(string.format('🏢 Empresa comprada: %s', companyData.name), 'success')
    Notify('Motoristas IA podem ser contratados', 'info')
end)

-- Evento: motorista contratado
RegisterNetEvent('motor-town:client:driverHired', function(driverData)
    table.insert(aiDrivers, driverData)
    Notify(string.format('👤 Motorista %s contratado!', driverData.name), 'success')
end)

-- Evento: renda passiva recebida
RegisterNetEvent('motor-town:client:passiveIncome', function(amount, companyName)
    Notify(string.format('💰 Renda passiva recebida: $%d (%s)', amount, companyName), 'success')
end)

-- Thread para mostrar status da empresa
CreateThread(function()
    while true do
        Wait(5000)
        
        if currentCompany then
            -- Atualiza status dos motoristas
            for _, driver in ipairs(aiDrivers) do
                if driver.companyId == currentCompany then
                    -- Calcula eficiência baseada no nível
                    local efficiency = Config.Companies.AI_Drivers.Efficiency[string.format('Level %d', driver.level)] or 1.0
                    driver.efficiency = efficiency
                end
            end
        end
    end
end)

exports('GetOwnedCompanies', function() return ownedCompanies end)
exports('GetCurrentCompany', function() return currentCompany end)
exports('GetAIDrivers', function() return aiDrivers end)

print('^2[Motor Town RP]^7 - Sistema de Empresas inicializado!')
