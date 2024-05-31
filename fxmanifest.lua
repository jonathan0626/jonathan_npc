fx_version 'cerulean'
game 'gta5'

author 'jonathan'

shared_scripts {'@es_extended/locale.lua','@es_extended/imports.lua','locales/*.lua','config.lua'}
server_script {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'

}
client_script 'client/main.lua'


