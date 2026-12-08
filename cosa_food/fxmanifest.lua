fx_version 'cerulean'
game 'gta5'
lua54 'yes'
use_experimental_fxv2_oal 'yes'

name 'cosa_food'
author 'Cosa Scripts'
description 'Restaurant & food business system with in-game business creator'
version '1.0.0'

dependencies {
    'ox_lib',
    'ox_inventory',
    'ox_target',
    'oxmysql',
}

shared_scripts {
    '@ox_lib/init.lua',
    'config/config.lua',
    'config/items.lua',
    'config/recipes.lua',
    'config/stations.lua',
    'config/upgrades.lua',
    'config/presets.lua',
    'shared/utils.lua',
    'bridge/init.lua',
}

client_scripts {
    'bridge/client/*.lua',
    'client/main.lua',
    'client/nui.lua',
    'client/businesses.lua',
    'client/creator.lua',
    'client/cooking.lua',
    'client/eating.lua',
    'client/packaging.lua',
    'client/register.lua',
    'client/boss.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'config/server.lua',
    'bridge/server/*.lua',
    'server/open.lua',
    'server/logs.lua',
    'server/database.lua',
    'server/main.lua',
    'server/businesses.lua',
    'server/creator.lua',
    'server/cooking.lua',
    'server/consumables.lua',
    'server/packaging.lua',
    'server/register.lua',
    'server/boss.lua',
    'server/salary.lua',
}

ui_page 'web/dist/index.html'

files {
    'locales/*.json',
    'web/dist/index.html',
    'web/dist/assets/*',
}

escrow_ignore {
    'config/*.lua',
    'locales/*.json',
    'bridge/**/*.lua',
    'bridge/init.lua',
    'server/open.lua',
    'shared/utils.lua',
}
