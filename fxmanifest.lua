fx_version 'cerulean'
game 'gta5'

author 'Betim'
description 'Garderobe & Outfit System med MySQL database og auto-tøjregistrering'
version '2.1.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}