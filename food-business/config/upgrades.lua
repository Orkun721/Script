--[[
    İşletme geliştirmeleri (patron paneli -> Geliştirmeler)

    effect:
      'cookSpeed'   -> pişirme süresi çarpanı (0.8 = %20 daha hızlı)
      'bonusChance' -> ekstra ürün çıkma şansı (%)
      'storage'     -> depo slot/ağırlık çarpanı
      'commission'  -> kasa satışlarında işletmeye ek bahşiş (%)
    levels: her seviyenin fiyatı ve değeri
]]
Config.Upgrades = {
    cookSpeed = {
        label = 'Profesyonel Ekipman',
        description = 'Tüm istasyonlarda pişirme süresini kısaltır.',
        icon = 'gauge',
        effect = 'cookSpeed',
        format = 'speed',
        levels = {
            { price = 15000, value = 0.9 },
            { price = 35000, value = 0.8 },
            { price = 75000, value = 0.65 },
        },
    },
    bonusChance = {
        label = 'Usta Şef Eğitimi',
        description = 'Pişirmede ekstra ürün çıkma şansı verir.',
        icon = 'chef-hat',
        effect = 'bonusChance',
        format = 'percent',
        levels = {
            { price = 20000, value = 10 },
            { price = 45000, value = 20 },
            { price = 90000, value = 30 },
        },
    },
    storage = {
        label = 'Geniş Depo',
        description = 'İşletme deposunun kapasitesini artırır.',
        icon = 'warehouse',
        effect = 'storage',
        format = 'multiplier',
        levels = {
            { price = 10000, value = 1.5 },
            { price = 25000, value = 2.0 },
        },
    },
    tips = {
        label = 'Sadakat Programı',
        description = 'Her satışta müşteriden ek servis ücreti alınır, işletme kasasına gider.',
        icon = 'heart-handshake',
        effect = 'commission',
        format = 'percent',
        levels = {
            { price = 25000, value = 3 },
            { price = 60000, value = 6 },
        },
    },
}
