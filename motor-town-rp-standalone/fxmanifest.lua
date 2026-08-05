fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Motor Town RP Team'
description 'Motor Town RP - Standalone Framework with Jobs, XP System, MDT, Radio, Companies and More'
version '1.0.0'

-- Dependencies (Standalone Version)
dependency 'oxmysql'
dependency 'ox_lib'
dependency 'ox_inventory'
dependency 'pma-voice'

-- Database Schema
escrow_ignore {
    'sql/**',
    'config.lua'
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua',
    'client/jobs.lua',
    'client/xp.lua',
    'client/blips.lua',
    'client/radio.lua',
    'client/mdt.lua',
    'client/companies.lua',
    'client/contracts.lua',
    'client/properties.lua',
    'client/vehicles.lua',
    'client/zones.lua',
    'client/incidents.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}

-- Optional Integrations
-- Uncomment if using ps-dispatch
-- dependency 'ps-dispatch'

-- Commands Registration
exports('GetPlayerJobData', function(playerId, jobName)
    return GetPlayerJobData(playerId, jobName)
end)

exports('GetPlayerLevel', function(playerId, jobName)
    return GetPlayerLevel(playerId, jobName)
end)

exports('AddXP', function(identifier, jobName, amount)
    return AddXP(identifier, jobName, amount)
end)

exports('CreateIncident', function(data)
    return CreateIncident(data)
end)

exports('GetActiveIncidents', function()
    return GetActiveIncidents()
end)

exports('GetPlayerCompany', function(identifier)
    return GetPlayerCompany(identifier)
end)
