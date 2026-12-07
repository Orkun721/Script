--[[
    Hazır işletme şablonları. Oluşturucuda bir şablon seçildiğinde
    menüye bu tarifler otomatik eklenir (sonradan değiştirilebilir).
]]
Config.Presets = {
    burger = {
        label = 'Burger Dükkanı',
        recipes = { 'classic_burger', 'double_burger', 'fries', 'onion_rings', 'cola', 'milkshake' },
        blip = { sprite = 106, color = 47 },
    },
    pizza = {
        label = 'Pizzacı',
        recipes = { 'pizza_margherita', 'pizza_pepperoni', 'garlic_bread', 'cola' },
        blip = { sprite = 267, color = 1 },
    },
    cafe = {
        label = 'Kafe',
        recipes = { 'coffee', 'latte', 'croissant', 'donut', 'milkshake' },
        blip = { sprite = 214, color = 21 },
    },
    custom = {
        label = 'Boş Şablon',
        recipes = {},
        blip = { sprite = 106, color = 0 },
    },
}
