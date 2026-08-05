-- Motor Town RP - Server Main
-- Standalone Version

local PlayersData = {}

-- Initialize MySQL
MySQL.ready(function()
    print('^2[Motor Town RP]^7 - ^3Conexão com banco de dados estabelecida^7')
    
    -- Create tables if not exist (optional, schema.sql should be run manually)
    -- You can uncomment to auto-create tables on server start
    -- MySQL.query('CREATE TABLE IF NOT EXISTS...')
end)

-- Get player identifier
local function GetIdentifier(source)
    local identifiers = GetPlayerIdentifiers(source)
    for _, id in ipairs(identifiers) do
        if string.find(id, 'steam:') then
            return id
        end
    end
    return identifiers[1]
end

-- Load player data from database
function LoadPlayerData(identifier)
    local playerData = {
        identifier = identifier,
        jobs = {},
        currentJob = nil,
        onDuty = false,
        callsign = nil,
        radioChannel = nil,
        company = nil,
        vehicles = {},
        properties = {}
    }
    
    -- Load player money/bank
    local player = MySQL.single.await('SELECT * FROM players WHERE identifier = ?', {identifier})
    if player then
        playerData.money = player.money
        playerData.bank = player.bank
        playerData.position = json.decode(player.position)
    else
        -- Create new player
        MySQL.insert('INSERT INTO players (identifier, money, bank, position) VALUES (?, ?, ?, ?)', {
            identifier, 5000, 0, '{"x":-1034.5,"y":-2735.6,"z":12.8}'
        })
        playerData.money = 5000
        playerData.bank = 0
    end
    
    -- Load jobs
    local jobs = MySQL.query.await('SELECT * FROM player_jobs WHERE identifier = ?', {identifier})
    for _, job in ipairs(jobs) do
        playerData.jobs[job.job_name] = {
            name = job.job_name,
            xp = job.xp,
            level = job.level,
            is_on_duty = job.is_on_duty == 1,
            callsign = job.callsign,
            radio_channel = job.radio_channel
        }
        
        if job.is_on_duty == 1 then
            playerData.currentJob = job.job_name
            playerData.onDuty = true
            playerData.callsign = job.callsign
            playerData.radioChannel = job.radio_channel
        end
    end
    
    -- Load vehicles
    local vehicles = MySQL.query.await('SELECT * FROM player_vehicles WHERE identifier = ?', {identifier})
    playerData.vehicles = vehicles
    
    -- Load properties
    local properties = MySQL.query.await('SELECT * FROM player_properties WHERE identifier = ?', {identifier})
    playerData.properties = properties
    
    -- Load company
    local company = MySQL.single.await('SELECT * FROM companies WHERE owner_identifier = ? AND is_active = 1', {identifier})
    if company then
        playerData.company = company
    end
    
    -- Check if first join
    local firstJoin = #jobs == 0
    
    return playerData, firstJoin
end

-- Save player data
function SavePlayerData(identifier, data)
    -- Update player position
    if data.position then
        MySQL.update('UPDATE players SET position = ? WHERE identifier = ?', {
            json.encode(data.position), identifier
        })
    end
    
    -- Update jobs
    for jobName, jobData in pairs(data.jobs or {}) do
        MySQL.insert('INSERT INTO player_jobs (identifier, job_name, xp, level, is_on_duty, callsign, radio_channel) VALUES (?, ?, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE xp = ?, level = ?, is_on_duty = ?, callsign = ?, radio_channel = ?', {
            identifier, jobName, jobData.xp, jobData.level, jobData.is_on_duty and 1 or 0, jobData.callsign, jobData.radio_channel,
            jobData.xp, jobData.level, jobData.is_on_duty and 1 or 0, jobData.callsign, jobData.radio_channel
        })
    end
end

-- Event: Player joined
AddEventHandler('playerConnecting', function()
    local source = source
    local identifier = GetIdentifier(source)
    
    if not identifier then
        DropPlayer(source, 'Não foi possível identificar seu jogador.')
        return
    end
    
    print('^2[Motor Town RP]^7 - Jogador conectando: ' .. identifier)
end)

AddEventHandler('playerDropped', function(reason)
    local source = source
    local identifier = GetIdentifier(source)
    
    if identifier and PlayersData[identifier] then
        -- Save player data before disconnect
        SavePlayerData(identifier, PlayersData[identifier])
        PlayersData[identifier] = nil
        print('^2[Motor Town RP]^7 - Jogador desconectou: ' .. identifier)
    end
end)

-- Request player data
RegisterNetEvent('motortown:server:requestData', function()
    local source = source
    local identifier = GetIdentifier(source)
    
    if not identifier then return end
    
    local playerData, firstJoin = LoadPlayerData(identifier)
    PlayersData[identifier] = playerData
    
    TriggerClientEvent('motortown:client:init', source, {
        identifier = identifier,
        jobs = playerData.jobs,
        currentJob = playerData.currentJob,
        onDuty = playerData.onDuty,
        callsign = playerData.callsign,
        radioChannel = playerData.radioChannel,
        company = playerData.company,
        vehicles = playerData.vehicles,
        properties = playerData.properties,
        firstJoin = firstJoin
    })
end)

-- Add XP to player
function AddXP(identifier, jobName, amount)
    if not identifier or not jobName or not amount then return false end
    
    local playerData = PlayersData[identifier]
    if not playerData then return false end
    
    local currentXP = playerData.jobs[jobName] and playerData.jobs[jobName].xp or 0
    local newXp = currentXP + amount
    local newLevel = math.floor(math.sqrt(newXp / 10)) + 1
    
    if newLevel > Config.XP.MaxLevel then
        newLevel = Config.XP.MaxLevel
    end
    
    playerData.jobs[jobName] = playerData.jobs[jobName] or {}
    playerData.jobs[jobName].xp = newXp
    playerData.jobs[jobName].level = newLevel
    playerData.jobs[jobName].name = jobName
    
    -- Save to database
    MySQL.insert('INSERT INTO player_jobs (identifier, job_name, xp, level) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE xp = ?, level = ?', {
        identifier, jobName, newXp, newLevel, newXp, newLevel
    })
    
    -- Notify all clients with this job
    for src, data in pairs(PlayersData) do
        if data.identifier == identifier then
            TriggerClientEvent('motortown:client:updateJob', src, jobName, playerData.jobs[jobName])
            
            if newLevel > (currentXP and math.floor(math.sqrt(currentXP / 10)) + 1 or 0) then
                lib.notify({
                    source = src,
                    title = 'Subiu de Nível!',
                    description = string.format('Você alcançou o nível %d em %s!', newLevel, jobName),
                    type = 'success'
                })
            end
        end
    end
    
    return true
end

exports('AddXP', AddXP)

-- Get player job data
function GetPlayerJobData(identifier, jobName)
    local playerData = PlayersData[identifier]
    if not playerData then return nil end
    return playerData.jobs[jobName]
end

exports('GetPlayerJobData', GetPlayerJobData)

-- Get player level
function GetPlayerLevel(identifier, jobName)
    local jobData = GetPlayerJobData(identifier, jobName)
    return jobData and jobData.level or 1
end

exports('GetPlayerLevel', GetPlayerLevel)

-- Global utility functions
_G.GetPlayerJobData = GetPlayerJobData
_G.GetPlayerLevel = GetPlayerLevel
_G.AddXP = AddXP

print('^2[Motor Town RP]^7 - ^3Servidor iniciado com sucesso!^7')
print('^2[Motor Town RP]^7 - Versão Standalone (oxmysql, ox_lib, ox_inventory)')
