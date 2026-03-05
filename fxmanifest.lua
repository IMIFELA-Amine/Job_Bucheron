-- fxmanifest.lua
fx_version 'cerulean'
game 'gta5'
lua54 'yes'

description 'Script de métier Bûcheron'
version '1.0.0'

-- Importation des librairies ESX et ox_lib pour pouvoir les utiliser
shared_scripts {
    '@es_extended/imports.lua',
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}