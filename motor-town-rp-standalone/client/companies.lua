-- Motor Town RP - Companies System
-- Standalone Version

local playerCompany = nil
local companyMenuOpen = false

-- Buy company
RegisterCommand(Config.Commands.Company, function(source, args)
    local action = args[1]
    
    if not action then
        lib.showContext({
            id = 'company_menu',
            title = 'Empresas',
            options = {
                {
                    title = '🏢 Comprar Empresa',
                    description = string.format('Custo: $%s | Nível Mínimo: %d', Config.Companies.Cost, Config.Companies.MinLevel),
                    onSelect = function()
                        OpenCompanyPurchaseMenu()
                    end
                },
                {
                    title = '📊 Minha Empresa',
                    description = playerCompany and 'Gerenciar sua empresa' or 'Você não possui uma empresa',
                    disabled = not playerCompany,
                    onSelect = function()
                        OpenCompanyManagementMenu()
                    end
                },
                {
                    title = '👥 Contratar Motorista IA',
                    description = playerCompany and string.format('Salário: $%s/semana', Config.Companies.AI_Drivers.Salary) or 'Precisa de uma empresa',
                    disabled = not playerCompany,
                    onSelect = function()
                        HireAIDriver()
                    end
                },
                {
                    title = '💰 Coletar Lucro',
                    description = playerCompany and 'Coletar renda passiva' or 'Precisa de uma empresa',
                    disabled = not playerCompany,
                    onSelect = function()
                        CollectCompanyIncome()
                    end
                }
            }
        })
        return
    end
    
    if action == 'buy' then
        OpenCompanyPurchaseMenu()
    elseif action == 'manage' then
        OpenCompanyManagementMenu()
    elseif action == 'hire' then
        HireAIDriver()
    elseif action == 'collect' then
        CollectCompanyIncome()
    end
end, false)

-- Open company purchase menu
function OpenCompanyPurchaseMenu()
    local playerLevel = GetHighestJobLevel()
    
    if playerLevel < Config.Companies.MinLevel then
        lib.notify({
            title = 'Erro',
            description = string.format('Nível mínimo necessário: %d', Config.Companies.MinLevel),
            type = 'error'
        })
        return
    end
    
    lib.inputDialog('Comprar Empresa', {
        { text = 'Nome da Empresa', placeholder = 'Ex: Speedy Transport' },
        { 
            text = 'Tipo', 
            select = {
                { value = 'transport', label = 'Transportadora' },
                { value = 'bus', label = 'Empresa de Ônibus' },
                { value = 'mechanic', label = 'Oficina Mecânica' },
                { value = 'taxi', label = 'Empresa de Táxi' },
                { value = 'trash', label = 'Coleta de Lixo' }
            }
        }
    }, function(result)
        if result then
            TriggerServerEvent('motortown:server:buyCompany', {
                name = result[1],
                type = result[2]
            })
        end
    end)
end

-- Get highest job level
function GetHighestJobLevel()
    local jobs = exports.motor-town-rp:GetPlayerJobs()
    local maxLevel = 0
    
    for _, jobData in pairs(jobs) do
        if jobData.level > maxLevel then
            maxLevel = jobData.level
        end
    end
    
    return maxLevel
end

-- Open company management menu
function OpenCompanyManagementMenu()
    if not playerCompany then return end
    
    lib.showContext({
        id = 'company_management',
        title = playerCompany.company_name,
        options = {
            {
                title = '💰 Saldo',
                description = string.format('$%s', playerCompany.balance),
                icon = 'coins'
            },
            {
                title = '📈 Nível',
                description = tostring(playerCompany.level),
                icon = 'chart-line'
            },
            {
                title = '👥 Motoristas IA',
                description = string.format('%d/%d', playerCompany.ai_drivers_count, playerCompany.max_ai_drivers),
                icon = 'users'
            },
            {
                title = '👨‍💼 Contratar Motorista',
                description = string.format('$%s', Config.Companies.UpgradeCosts['driver_slot']),
                onSelect = function()
                    HireAIDriver()
                end
            },
            {
                title = '⬆️ Melhorar Empresa',
                description = string.format('$%s', Config.Companies.UpgradeCosts['income_boost']),
                onSelect = function()
                    UpgradeCompany()
                end
            },
            {
                title = '💰 Coletar Lucro',
                description = 'Coletar renda passiva acumulada',
                onSelect = function()
                    CollectCompanyIncome()
                end
            }
        }
    })
end

-- Hire AI Driver
function HireAIDriver()
    if not playerCompany then return end
    
    if playerCompany.ai_drivers_count >= playerCompany.max_ai_drivers then
        lib.notify({
            title = 'Erro',
            description = 'Número máximo de motoristas atingido.',
            type = 'error'
        })
        return
    end
    
    lib.inputDialog('Contratar Motorista IA', {
        { text = 'Nome do Motorista', placeholder = 'Ex: João Silva' },
        { text = 'Nível (1-10)', number = true, min = 1, max = 10, default = 1 }
    }, function(result)
        if result then
            TriggerServerEvent('motortown:server:hireAIDriver', {
                name = result[1],
                level = tonumber(result[2]) or 1
            })
        end
    end)
end

-- Upgrade Company
function UpgradeCompany()
    if not playerCompany then return end
    
    lib.showContext({
        id = 'company_upgrades',
        title = 'Melhorias',
        options = {
            {
                title = 'Vaga de Motorista',
                description = string.format('+$1 vaga | Custo: $%s', Config.Companies.UpgradeCosts['driver_slot']),
                onSelect = function()
                    TriggerServerEvent('motortown:server:upgradeCompany', 'driver_slot')
                end
            },
            {
                title = 'Boost de Renda',
                description = string.format('+10%% renda | Custo: $%s', Config.Companies.UpgradeCosts['income_boost']),
                onSelect = function()
                    TriggerServerEvent('motortown:server:upgradeCompany', 'income_boost')
                end
            }
        }
    })
end

-- Collect Income
function CollectCompanyIncome()
    if not playerCompany then return end
    
    TriggerServerEvent('motortown:server:collectCompanyIncome')
end

-- Server events
RegisterNetEvent('motortown:client:companyPurchased', function(companyData)
    playerCompany = companyData
    lib.notify({
        title = '🎉 Parabéns!',
        description = string.format('Você agora é dono da %s!', companyData.company_name),
        type = 'success',
        duration = 7000
    })
end)

RegisterNetEvent('motortown:client:companyUpdated', function(companyData)
    playerCompany = companyData
end)

RegisterNetEvent('motortown:client:companyIncome', function(amount)
    lib.notify({
        title = '💰 Lucro Coletado',
        description = string.format('Você coletou $%s da sua empresa!', amount),
        type = 'success'
    })
end)

RegisterNetEvent('motortown:client:driverHired', function(driverData)
    lib.notify({
        title = '👨‍💼 Motorista Contratado',
        description = string.format('%s foi contratado como motorista nível %d!', driverData.name, driverData.level),
        type = 'success'
    })
end)

exports('GetPlayerCompany', function()
    return playerCompany
end)

exports('OpenCompanyMenu', function()
    TriggerEvent('chat:addSuggestion', '/' .. Config.Commands.Company, 'Gerenciar empresas', {})
    lib.showContext({ id = 'company_menu' })
end)
