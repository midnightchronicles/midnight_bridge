fx_version 'cerulean'
game 'gta5'

name 'midnight_bridge'
author 'Midnight studios store'
description 'Framework-agnostic bridge for Midnight resources'
version '1.0.0'
license 'GPL-3.0-only'

dependencies {
    'ox_lib',
}

shared_scripts {
    '@ox_lib/init.lua',
    'config/providers.lua',
    'config/detect.lua',
    'library/core/util.lua',
    'library/core/locale.lua',
    'library/core/loader.lua',
    'import.lua',
}

client_scripts {
    'library/core/virtual.lua',
    'library/core/host.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'library/core/virtual.lua',
    'library/core/jobcount.lua',
    'library/core/money.lua',
    'library/core/host.lua',
}

files {
    'import.lua',
    'library/**/*.lua',
    'locales/*.json',
}

exports {
    'GetBridge',
    'GetModule',
    'GetProviders',
    'Locale',
}
