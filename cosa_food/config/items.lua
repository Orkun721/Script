-- Hazır animasyon / prop şablonları
local Anim = {
    eat = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger', flag = 49 },
    drink = { dict = 'mp_player_intdrink', clip = 'loop_bottle', flag = 49 },
    coffee = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_c', flag = 49 },
}

local Bone = {
    leftHand = 18905,
    rightHand = 28422,
    rightHandAlt = 57005,
}

--[[
    Satılabilir / tüketilebilir ürünler.

    type      : 'food' | 'drink'
    bites     : kaç ısırıkta / yudumda biter
    hunger    : TOPLAM açlık doldurma (0-100), ısırık başına bölünür
    thirst    : TOPLAM susuzluk doldurma (0-100)
    stress    : TOPLAM stres azaltma (0-100)
    biteTime  : bir ısırığın süresi (ms)
    price     : patronun koyabileceği fiyat aralığı ve varsayılan fiyat
    prop      : elde tutulan obje
    anim      : animasyon
]]
Config.Items = {
    -- BURGER -----------------------------------------------------------
    classic_burger = {
        label = 'Klasik Burger', type = 'food', bites = 4, hunger = 40, thirst = 0, stress = 5, biteTime = 2500,
        price = { min = 40, max = 200, default = 90 },
        prop = { model = 'prop_cs_burger_01', bone = Bone.leftHand, pos = vec3(0.13, 0.05, 0.02), rot = vec3(-50.0, 16.0, 60.0) },
        anim = Anim.eat,
    },
    double_burger = {
        label = 'Duble Burger', type = 'food', bites = 6, hunger = 60, thirst = 0, stress = 8, biteTime = 2500,
        price = { min = 60, max = 300, default = 140 },
        prop = { model = 'prop_cs_burger_01', bone = Bone.leftHand, pos = vec3(0.13, 0.05, 0.02), rot = vec3(-50.0, 16.0, 60.0) },
        anim = Anim.eat,
    },
    fries = {
        label = 'Patates Kızartması', type = 'food', bites = 5, hunger = 20, thirst = -2, stress = 2, biteTime = 2000,
        price = { min = 15, max = 100, default = 35 },
        prop = { model = 'prop_food_bs_chips', bone = Bone.leftHand, pos = vec3(0.09, -0.06, 0.05), rot = vec3(300.0, 150.0, 0.0) },
        anim = Anim.eat,
    },
    onion_rings = {
        label = 'Soğan Halkası', type = 'food', bites = 4, hunger = 15, thirst = -2, stress = 2, biteTime = 2000,
        price = { min = 15, max = 100, default = 30 },
        prop = { model = 'prop_food_bs_chips', bone = Bone.leftHand, pos = vec3(0.09, -0.06, 0.05), rot = vec3(300.0, 150.0, 0.0) },
        anim = Anim.eat,
    },
    cola = {
        label = 'Kola', type = 'drink', bites = 4, hunger = 0, thirst = 35, stress = 3, biteTime = 2000,
        price = { min = 10, max = 80, default = 20 },
        prop = { model = 'prop_food_bs_soda_01', bone = Bone.rightHand, pos = vec3(0.0, 0.0, -0.1), rot = vec3(0.0, 0.0, 0.0) },
        anim = Anim.drink,
    },
    milkshake = {
        label = 'Milkshake', type = 'drink', bites = 4, hunger = 10, thirst = 30, stress = 6, biteTime = 2000,
        price = { min = 20, max = 120, default = 45 },
        prop = { model = 'prop_food_bs_soda_01', bone = Bone.rightHand, pos = vec3(0.0, 0.0, -0.1), rot = vec3(0.0, 0.0, 0.0) },
        anim = Anim.drink,
    },

    -- PIZZA ------------------------------------------------------------
    pizza_margherita = {
        label = 'Margarita Pizza Dilimi', type = 'food', bites = 4, hunger = 35, thirst = 0, stress = 5, biteTime = 2500,
        price = { min = 30, max = 180, default = 70 },
        prop = { model = 'prop_sandwich_01', bone = Bone.leftHand, pos = vec3(0.13, 0.05, 0.02), rot = vec3(-50.0, 16.0, 60.0) },
        anim = Anim.eat,
    },
    pizza_pepperoni = {
        label = 'Pepperoni Pizza Dilimi', type = 'food', bites = 4, hunger = 40, thirst = 0, stress = 5, biteTime = 2500,
        price = { min = 35, max = 200, default = 80 },
        prop = { model = 'prop_sandwich_01', bone = Bone.leftHand, pos = vec3(0.13, 0.05, 0.02), rot = vec3(-50.0, 16.0, 60.0) },
        anim = Anim.eat,
    },
    garlic_bread = {
        label = 'Sarımsaklı Ekmek', type = 'food', bites = 3, hunger = 18, thirst = -2, stress = 2, biteTime = 2000,
        price = { min = 10, max = 80, default = 25 },
        prop = { model = 'prop_sandwich_01', bone = Bone.leftHand, pos = vec3(0.13, 0.05, 0.02), rot = vec3(-50.0, 16.0, 60.0) },
        anim = Anim.eat,
    },

    -- KAFE -------------------------------------------------------------
    coffee = {
        label = 'Filtre Kahve', type = 'drink', bites = 4, hunger = 0, thirst = 20, stress = 10, biteTime = 2500,
        price = { min = 10, max = 80, default = 25 },
        prop = { model = 'p_amb_coffeecup_01', bone = Bone.rightHand, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
        anim = Anim.coffee,
    },
    latte = {
        label = 'Latte', type = 'drink', bites = 4, hunger = 5, thirst = 25, stress = 12, biteTime = 2500,
        price = { min = 15, max = 100, default = 35 },
        prop = { model = 'p_amb_coffeecup_01', bone = Bone.rightHand, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
        anim = Anim.coffee,
    },
    croissant = {
        label = 'Kruvasan', type = 'food', bites = 3, hunger = 20, thirst = 0, stress = 3, biteTime = 2000,
        price = { min = 10, max = 80, default = 25 },
        prop = { model = 'prop_sandwich_01', bone = Bone.leftHand, pos = vec3(0.13, 0.05, 0.02), rot = vec3(-50.0, 16.0, 60.0) },
        anim = Anim.eat,
    },
    donut = {
        label = 'Donut', type = 'food', bites = 3, hunger = 15, thirst = 0, stress = 6, biteTime = 2000,
        price = { min = 10, max = 60, default = 20 },
        prop = { model = 'prop_amb_donut', bone = Bone.leftHand, pos = vec3(0.13, 0.05, 0.02), rot = vec3(-50.0, 16.0, 60.0) },
        anim = Anim.eat,
    },

    -- YANIK ÜRÜN (satılamaz, yenebilir ama doyurmaz) ----------------------
    burnt_food = {
        label = 'Yanmış Yemek', type = 'food', bites = 2, hunger = 2, thirst = 0, stress = -5, biteTime = 2000,
        sellable = false,
        prop = { model = 'prop_cs_burger_01', bone = Bone.leftHand, pos = vec3(0.13, 0.05, 0.02), rot = vec3(-50.0, 16.0, 60.0) },
        anim = Anim.eat,
    },
}

--[[
    Malzemeler: patron panelindeki "Tedarik" sekmesinden satın alınır,
    işletme stoğuna (stash) eklenir.
]]
Config.Ingredients = {
    burger_bun   = { label = 'Hamburger Ekmeği', price = 4 },
    raw_patty    = { label = 'Çiğ Köfte', price = 8 },
    cheese_slice = { label = 'Dilim Peynir', price = 3 },
    lettuce      = { label = 'Marul', price = 2 },
    tomato       = { label = 'Domates', price = 2 },
    potato       = { label = 'Patates', price = 2 },
    onion        = { label = 'Soğan', price = 2 },
    cola_syrup   = { label = 'Kola Şurubu', price = 3 },
    milk         = { label = 'Süt', price = 3 },
    ice_cream    = { label = 'Dondurma', price = 5 },
    flour        = { label = 'Un', price = 3 },
    pizza_sauce  = { label = 'Pizza Sosu', price = 4 },
    mozzarella   = { label = 'Mozzarella', price = 5 },
    pepperoni    = { label = 'Pepperoni', price = 6 },
    garlic       = { label = 'Sarımsak', price = 2 },
    butter       = { label = 'Tereyağı', price = 3 },
    coffee_beans = { label = 'Kahve Çekirdeği', price = 5 },
    sugar        = { label = 'Şeker', price = 1 },
}
