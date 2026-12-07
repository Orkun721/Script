-- ox_inventory/data/items.lua dosyasına ekle
-- (resource adını değiştirdiysen 'food-business' kısmını da değiştir)

-- Yiyecek / içecekler (ısırma sistemi)
['classic_burger'] = { label = 'Klasik Burger', weight = 250, stack = true, close = true, client = { export = 'food-business.consume' } },
['double_burger'] = { label = 'Duble Burger', weight = 250, stack = true, close = true, client = { export = 'food-business.consume' } },
['fries'] = { label = 'Patates Kızartması', weight = 250, stack = true, close = true, client = { export = 'food-business.consume' } },
['onion_rings'] = { label = 'Soğan Halkası', weight = 250, stack = true, close = true, client = { export = 'food-business.consume' } },
['cola'] = { label = 'Kola', weight = 350, stack = true, close = true, client = { export = 'food-business.consume' } },
['milkshake'] = { label = 'Milkshake', weight = 350, stack = true, close = true, client = { export = 'food-business.consume' } },
['pizza_margherita'] = { label = 'Margarita Pizza Dilimi', weight = 250, stack = true, close = true, client = { export = 'food-business.consume' } },
['pizza_pepperoni'] = { label = 'Pepperoni Pizza Dilimi', weight = 250, stack = true, close = true, client = { export = 'food-business.consume' } },
['garlic_bread'] = { label = 'Sarımsaklı Ekmek', weight = 250, stack = true, close = true, client = { export = 'food-business.consume' } },
['coffee'] = { label = 'Filtre Kahve', weight = 350, stack = true, close = true, client = { export = 'food-business.consume' } },
['latte'] = { label = 'Latte', weight = 350, stack = true, close = true, client = { export = 'food-business.consume' } },
['croissant'] = { label = 'Kruvasan', weight = 250, stack = true, close = true, client = { export = 'food-business.consume' } },
['donut'] = { label = 'Donut', weight = 250, stack = true, close = true, client = { export = 'food-business.consume' } },
['burnt_food'] = { label = 'Yanmış Yemek', weight = 250, stack = true, close = true, client = { export = 'food-business.consume' } },

-- Yemek paketi
['food_bag'] = { label = 'Yemek Paketi', weight = 500, stack = false, close = true, client = { export = 'food-business.openBag' } },

-- Malzemeler
['burger_bun'] = { label = 'Hamburger Ekmeği', weight = 100, stack = true },
['raw_patty'] = { label = 'Çiğ Köfte', weight = 100, stack = true },
['cheese_slice'] = { label = 'Dilim Peynir', weight = 100, stack = true },
['lettuce'] = { label = 'Marul', weight = 100, stack = true },
['tomato'] = { label = 'Domates', weight = 100, stack = true },
['potato'] = { label = 'Patates', weight = 100, stack = true },
['onion'] = { label = 'Soğan', weight = 100, stack = true },
['cola_syrup'] = { label = 'Kola Şurubu', weight = 100, stack = true },
['milk'] = { label = 'Süt', weight = 100, stack = true },
['ice_cream'] = { label = 'Dondurma', weight = 100, stack = true },
['flour'] = { label = 'Un', weight = 100, stack = true },
['pizza_sauce'] = { label = 'Pizza Sosu', weight = 100, stack = true },
['mozzarella'] = { label = 'Mozzarella', weight = 100, stack = true },
['pepperoni'] = { label = 'Pepperoni', weight = 100, stack = true },
['garlic'] = { label = 'Sarımsak', weight = 100, stack = true },
['butter'] = { label = 'Tereyağı', weight = 100, stack = true },
['coffee_beans'] = { label = 'Kahve Çekirdeği', weight = 100, stack = true },
['sugar'] = { label = 'Şeker', weight = 100, stack = true },
