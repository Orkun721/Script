--[[
    İstasyon tipleri. Oluşturucuda admin bu tiplerden istediği kadar ekler.

    kind:
      'cook'      -> tarif menüsü açar (recipe.station == tip adı)
      'packaging' -> paketleme
      'register'  -> kasa (POS)
      'stock'     -> işletme deposu (stash)
      'boss'      -> patron paneli
      'duty'      -> mesai giriş/çıkış
      'tray'      -> herkese açık tepsi (stash)
    icon : Font Awesome (ox_target)
    uiIcon : lucide ikon adı (oluşturucu UI)
    size : varsayılan box zone boyutu
    anim : pişirme animasyonu (cook tipleri için)
]]
Config.StationTypes = {
    grill = {
        kind = 'cook', label = 'Izgara', icon = 'fa-solid fa-fire-burner', uiIcon = 'flame',
        size = vec3(1.4, 1.0, 1.2),
        anim = { dict = 'amb@prop_human_bbq@male@base', clip = 'base', flag = 1 },
        prop = { model = 'prop_fish_slice_01', bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
    },
    fryer = {
        kind = 'cook', label = 'Fritöz', icon = 'fa-solid fa-bowl-food', uiIcon = 'cooking-pot',
        size = vec3(1.2, 1.0, 1.2),
        anim = { dict = 'amb@prop_human_bbq@male@base', clip = 'base', flag = 1 },
    },
    oven = {
        kind = 'cook', label = 'Fırın', icon = 'fa-solid fa-pizza-slice', uiIcon = 'heater',
        size = vec3(1.4, 1.0, 1.4),
        anim = { dict = 'mini@repair', clip = 'fixing_a_ped', flag = 1 },
    },
    prep = {
        kind = 'cook', label = 'Hazırlık Tezgahı', icon = 'fa-solid fa-utensils', uiIcon = 'utensils',
        size = vec3(1.6, 1.0, 1.2),
        anim = { dict = 'anim@amb@business@coc@coc_unpack_cut@', clip = 'fullcut_cycle_v6_cokecutter', flag = 1 },
    },
    drinks = {
        kind = 'cook', label = 'İçecek Makinesi', icon = 'fa-solid fa-glass-water', uiIcon = 'cup-soda',
        size = vec3(1.0, 0.8, 1.4),
        anim = { dict = 'mp_ped_interaction', clip = 'handshake_guy_a', flag = 1 },
    },
    coffee = {
        kind = 'cook', label = 'Kahve Makinesi', icon = 'fa-solid fa-mug-hot', uiIcon = 'coffee',
        size = vec3(1.0, 0.8, 1.2),
        anim = { dict = 'mp_ped_interaction', clip = 'handshake_guy_a', flag = 1 },
    },
    packaging = {
        kind = 'packaging', label = 'Paketleme', icon = 'fa-solid fa-box', uiIcon = 'package',
        size = vec3(1.4, 1.0, 1.2),
        anim = { dict = 'mp_common', clip = 'givetake1_a', flag = 1 },
    },
    register = {
        kind = 'register', label = 'Kasa', icon = 'fa-solid fa-cash-register', uiIcon = 'calculator',
        size = vec3(0.8, 0.8, 1.0),
    },
    stock = {
        kind = 'stock', label = 'Depo', icon = 'fa-solid fa-boxes-stacked', uiIcon = 'warehouse',
        size = vec3(1.6, 1.0, 2.0),
    },
    boss = {
        kind = 'boss', label = 'Patron Paneli', icon = 'fa-solid fa-briefcase', uiIcon = 'briefcase',
        size = vec3(1.0, 1.0, 1.2),
    },
    duty = {
        kind = 'duty', label = 'Mesai', icon = 'fa-solid fa-clipboard-user', uiIcon = 'clipboard-check',
        size = vec3(0.8, 0.8, 1.2),
    },
    tray = {
        kind = 'tray', label = 'Tepsi', icon = 'fa-solid fa-hand-holding', uiIcon = 'hand-platter',
        size = vec3(0.8, 0.8, 0.8),
    },
}
