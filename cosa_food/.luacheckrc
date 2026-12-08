std = 'lua54'
max_line_length = false
allow_defined_top = true
read_globals = {
    'lib', 'cache', 'locale', 'exports', 'json', 'vec3', 'vector3', 'MySQL', 'source',
    'GetGameTimer', 'Wait', 'CreateThread', 'SetTimeout',
}
ignore = {
    '212', -- unused argument
    '631', -- line too long
}
-- fxmanifest DSL ve FiveM native'leri (PascalCase) kontrol dışı
files['fxmanifest.lua'] = { ignore = { '113' } }
globals = { 'LocalPlayer' }
-- ox_inventory'ye kopyalanacak parça; tek başına geçerli bir Lua dosyası değil
exclude_files = { 'web/**', 'docs/**' }
