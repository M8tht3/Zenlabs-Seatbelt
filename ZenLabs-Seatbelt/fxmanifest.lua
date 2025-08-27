fx_version 'cerulean'
game 'gta5'

description 'Seatbelt'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/fasten.mp3',
    'html/unfasten.mp3',
}

client_scripts {
    '@ox_lib/init.lua',
    'client/cl_main.lua'
}

lua54 'yes'
