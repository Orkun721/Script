--[[
    Menü kategorileri (UI'da sol menü)
    icon: lucide ikon adı (https://lucide.dev/icons)
]]
Config.Categories = {
    burgers  = { label = 'Burgerler', icon = 'beef', order = 1 },
    sides    = { label = 'Yan Ürünler', icon = 'popcorn', order = 2 },
    pizzas   = { label = 'Pizzalar', icon = 'pizza', order = 3 },
    bakery   = { label = 'Fırın', icon = 'croissant', order = 4 },
    drinks   = { label = 'İçecekler', icon = 'cup-soda', order = 5 },
    coffee   = { label = 'Kahveler', icon = 'coffee', order = 6 },
}

--[[
    Tarifler

    station     : hangi istasyon tipinde yapılır (config/stations.lua)
    category    : Config.Categories anahtarı
    time        : bir adet için süre (ms) - "hız" upgrade'i ile kısalır
    ingredients : { item = adet }
    output      : { item = 'item_adi', count = 1 }
    skillCheck  : ox_lib skillCheck zorluğu, false = yok
    burnt       : skill check başarısız olunca verilecek item (opsiyonel)
]]
Config.Recipes = {
    classic_burger = {
        station = 'grill', category = 'burgers', time = 8000,
        ingredients = { burger_bun = 1, raw_patty = 1, cheese_slice = 1, lettuce = 1 },
        output = { item = 'classic_burger', count = 1 },
        skillCheck = { 'easy', 'easy' }, burnt = 'burnt_food',
    },
    double_burger = {
        station = 'grill', category = 'burgers', time = 11000,
        ingredients = { burger_bun = 1, raw_patty = 2, cheese_slice = 2, lettuce = 1, tomato = 1 },
        output = { item = 'double_burger', count = 1 },
        skillCheck = { 'easy', 'medium' }, burnt = 'burnt_food',
    },
    fries = {
        station = 'fryer', category = 'sides', time = 6000,
        ingredients = { potato = 2 },
        output = { item = 'fries', count = 1 },
        skillCheck = { 'easy' }, burnt = 'burnt_food',
    },
    onion_rings = {
        station = 'fryer', category = 'sides', time = 6000,
        ingredients = { onion = 1, flour = 1 },
        output = { item = 'onion_rings', count = 1 },
        skillCheck = { 'easy' }, burnt = 'burnt_food',
    },
    cola = {
        station = 'drinks', category = 'drinks', time = 3000,
        ingredients = { cola_syrup = 1 },
        output = { item = 'cola', count = 1 },
        skillCheck = false,
    },
    milkshake = {
        station = 'drinks', category = 'drinks', time = 5000,
        ingredients = { milk = 1, ice_cream = 1, sugar = 1 },
        output = { item = 'milkshake', count = 1 },
        skillCheck = false,
    },
    pizza_margherita = {
        station = 'oven', category = 'pizzas', time = 12000,
        ingredients = { flour = 1, pizza_sauce = 1, mozzarella = 1 },
        output = { item = 'pizza_margherita', count = 4 },
        skillCheck = { 'easy', 'medium' }, burnt = 'burnt_food',
    },
    pizza_pepperoni = {
        station = 'oven', category = 'pizzas', time = 13000,
        ingredients = { flour = 1, pizza_sauce = 1, mozzarella = 1, pepperoni = 1 },
        output = { item = 'pizza_pepperoni', count = 4 },
        skillCheck = { 'easy', 'medium' }, burnt = 'burnt_food',
    },
    garlic_bread = {
        station = 'oven', category = 'bakery', time = 6000,
        ingredients = { flour = 1, garlic = 1, butter = 1 },
        output = { item = 'garlic_bread', count = 2 },
        skillCheck = { 'easy' }, burnt = 'burnt_food',
    },
    croissant = {
        station = 'oven', category = 'bakery', time = 7000,
        ingredients = { flour = 1, butter = 1 },
        output = { item = 'croissant', count = 2 },
        skillCheck = { 'easy' }, burnt = 'burnt_food',
    },
    donut = {
        station = 'prep', category = 'bakery', time = 5000,
        ingredients = { flour = 1, sugar = 1 },
        output = { item = 'donut', count = 2 },
        skillCheck = false,
    },
    coffee = {
        station = 'coffee', category = 'coffee', time = 4000,
        ingredients = { coffee_beans = 1 },
        output = { item = 'coffee', count = 1 },
        skillCheck = false,
    },
    latte = {
        station = 'coffee', category = 'coffee', time = 5000,
        ingredients = { coffee_beans = 1, milk = 1 },
        output = { item = 'latte', count = 1 },
        skillCheck = false,
    },
}
