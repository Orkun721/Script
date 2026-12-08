Config = {}

-- 'tr' | 'en'  (locales/<dil>.json)
Config.Locale = 'tr'

-- 'auto' | 'esx' | 'qb' | 'qbx'
Config.Framework = 'auto'

Config.Debug = false

---------------------------------------------------------------------
-- Admin / oluşturucu
---------------------------------------------------------------------
Config.Admin = {
    command = 'foodadmin',
    -- ACE izni (server.cfg: add_ace group.admin command allow)
    ace = 'command',
    -- Framework admin grupları (ESX group, QB permission)
    groups = { 'admin', 'superadmin', 'god' },
}

---------------------------------------------------------------------
-- Genel
---------------------------------------------------------------------
-- Mesaide olmadan pişirme / kasa kullanılamaz
Config.RequireDuty = true
-- QB / Qbox'ta mesai durumunu framework ile senkronize et
Config.SyncFrameworkDuty = true

-- Target etkileşim mesafesi
Config.InteractDistance = 2.0
-- Sunucunun kabul ettiği en uzak istasyon mesafesi (anti-exploit)
Config.MaxStationDistance = 5.0

-- Item görselleri (ox_inventory)
Config.ImagePath = 'nui://ox_inventory/web/images/%s.png'

---------------------------------------------------------------------
-- Pişirme
---------------------------------------------------------------------
Config.Cooking = {
    -- Tek seferde en fazla kaç adet
    maxAmount = 10,
    -- Skill check başarısız olunca yanık ürün ver (recipe.burnt tanımlıysa)
    giveBurntOnFail = true,
    -- Skill check'i tamamen kapat
    disableSkillCheck = false,
}

---------------------------------------------------------------------
-- Paketleme
---------------------------------------------------------------------
Config.Packaging = {
    item = 'food_bag',
    maxItems = 10,
    time = 3000,
}

---------------------------------------------------------------------
-- Kasa / Fatura
---------------------------------------------------------------------
Config.Register = {
    -- Ödeme yöntemleri
    methods = { 'cash', 'bank' },
    -- Varsayılan çalışan komisyonu (%) - patron panelinden değiştirilebilir
    defaultCommission = 10,
    maxCommission = 50,
    -- Faturanın geçerli olduğu süre (saniye)
    billTimeout = 60,
    -- Müşteri kasaya en fazla bu kadar uzakta olabilir
    customerDistance = 6.0,
    -- true: ödeme yapılınca ürünler çalışanın envanterinden müşteriye geçer
    -- false: sadece para alınır, ürünler elden/tepsiden verilir
    giveItems = true,
}

---------------------------------------------------------------------
-- Maaş
---------------------------------------------------------------------
Config.Salary = {
    enabled = true,
    -- Dakika
    interval = 15,
    -- Sadece mesaideki çalışanlara öde
    onlyOnDuty = true,
    -- Patronun bir rütbeye verebileceği en yüksek maaş
    max = 5000,
}

---------------------------------------------------------------------
-- Stok (ox_inventory stash)
---------------------------------------------------------------------
Config.Stash = {
    slots = 50,
    weight = 150000,
}

Config.Tray = {
    slots = 10,
    weight = 20000,
}

---------------------------------------------------------------------
-- Varsayılan blip
---------------------------------------------------------------------
Config.DefaultBlip = {
    enabled = true,
    sprite = 106,
    color = 47,
    scale = 0.8,
}

---------------------------------------------------------------------
-- Arayüzdeki marka imzası (panel başlıkları ve fatura altı)
---------------------------------------------------------------------
Config.Branding = {
    enabled = true,
    text = 'Cosa Scripts',
}

---------------------------------------------------------------------
-- UI teması (CSS değişkenleri)
---------------------------------------------------------------------
Config.Theme = {
    accent = '#ff7a2f',
    accentSoft = 'rgba(255, 122, 47, 0.14)',
    success = '#3ecf8e',
    danger = '#ff4d5e',
}
