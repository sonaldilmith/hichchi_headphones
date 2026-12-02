fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Sonal Dilmith / Harry Development'
description 'Best headphone script for fivem servers'
version '1.3.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_script 'client.lua'
server_script 'server.lua'

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/app.js',
    'web/style.css'
}

dependencies {
    'ox_lib',
    'xsound'
}

escrow_ignore {
    'config.lua',
    'ox_inventory_item.lua',
    'qb_inventory_item.lua',
    'hichchi_headphone.png',
    'README.md'
}
