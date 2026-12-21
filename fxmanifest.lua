fx_version 'cerulean'
game 'gta5'

author 'jonathan'
description 'Proximity-based local NPCs with optional saved appearances'

shared_script 'config.lua'
client_scripts {
    'client/appearance.lua',
    'client/main.lua'
}
server_scripts {
    'server/identifiers.lua',
    'server/appearance.lua',
    'server/main.lua'
}
