fx_version 'cerulean'
game 'gta5'

author 'Motor Town RP Team'
description 'Framework completa para FiveM inspirada em Motor Town: Behind The Wheel'
version '1.0.0'

lua54 'yes'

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
    'client/zones.lua'
}

server_scripts {
    '@oxmysql/lib/exports.lua',
    'server/main.lua',
    'server/jobs.lua',
    'server/xp.lua',
    'server/radio.lua',
    'server/mdt.lua',
    'server/companies.lua',
    'server/contracts.lua',
    'server/properties.lua',
    'server/vehicles.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/build/**/*'
}

dependencies {
    '/server:5128',
    '/onesync',
    'oxmysql',
    'ox_lib'
}
