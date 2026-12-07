Bridge = {}

local function detect()
    if Config.Framework ~= 'auto' then return Config.Framework end
    if GetResourceState('qbx_core') == 'started' then return 'qbx' end
    if GetResourceState('qb-core') == 'started' then return 'qb' end
    if GetResourceState('es_extended') == 'started' then return 'esx' end
    return nil
end

Bridge.name = detect()

if not Bridge.name then
    print('^1[food-business] Desteklenen framework bulunamadı (es_extended / qb-core / qbx_core).^7')
end
