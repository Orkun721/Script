# cosa_food — Cosa Scripts

ESX / QBCore / Qbox için restoran ve yemek işletmesi sistemi. İşletmeler **oyunun içinden** kurulur, config dosyasına dokunmak gerekmez.

## Özellikler

- **Oyun içi işletme oluşturucu** (`/foodadmin`)
  - İşletme oluşturma ve düzenleme: ad, meslek, şablon, menü, blip.
  - İstasyon ekleme: raycast ile bakılan yere yerleştirilir. Döndürme, boyut ve yükseklik ayarlanabilir.
  - İstasyon taşıma, silme ve istasyona ışınlanma.
  - Değişiklikler restart olmadan anında herkese yansır.
- **Pişirme**
  - Kategorili menü arayüzü; malzeme var/yok göstergesi ve adet seçimi.
  - Progress bar, animasyon ve prop.
  - İsteğe bağlı beceri testi; başarısız olursa yanık ürün çıkar.
- **Isırma sistemi:** Yiyecekler parça parça yenir. Kalan ısırık sayısı item metadata'sında tutulur; yemek yarıda bırakılıp sonra devam edilebilir.
- **Paketleme:** Birden fazla ürün tek bir yemek paketine konur. Müşteri paketi kullanınca ürünler envanterine geçer.
- **Kasa (POS)**
  - Sepet oluşturulur ve yakındaki müşteriye fatura kesilir.
  - Müşteri nakit veya kartla öder ya da reddeder.
  - Satışı yapan çalışana komisyon ödenir.
- **Patron paneli**
  - Genel bakış: ciro, gider ve 7 günlük satış grafiği.
  - Çalışanlar: işe alma, kovma ve rütbe değiştirme (çevrimdışı oyuncular dahil).
  - Rütbe bazlı maaş: işletme kasasından ödenir.
  - Fiyatlar: admin'in belirlediği min-max aralığında.
  - Tedarik: malzeme siparişi doğrudan işletme deposuna girer.
  - Geliştirmeler: pişirme hızı, ekstra ürün şansı, depo kapasitesi ve servis ücreti.
  - Kasa: para yatırma, çekme ve işlem geçmişi.
- **Güvenlik:** Tüm kontroller sunucu tarafında yapılır: meslek, mesai, mesafe, envanter, süre doğrulama, fiyat aralığı ve istek sınırı.
- **Diğer:** Discord webhook logları, açık hook dosyası (`server/open.lua`), TR/EN dil desteği, config'ten tema rengi.
- **Marka imzası:** Panellerde ve faturada küçük "Cosa Scripts" rozeti. `Config.Branding.enabled = false` ile kapatılır, `text` ile yazı değiştirilir.

## Gereksinimler

- [ox_lib](https://github.com/overextended/ox_lib)
- [ox_inventory](https://github.com/overextended/ox_inventory)
- [ox_target](https://github.com/overextended/ox_target)
- [oxmysql](https://github.com/overextended/oxmysql)
- Framework olarak `es_extended`, `qb-core` veya `qbx_core`

## Kurulum

1. `cosa_food` klasörünü `resources` içine at.
2. `docs/ox_inventory_items.lua` içindeki itemleri `ox_inventory/data/items.lua` dosyasına ekle.
3. Item görsellerini (`classic_burger.png` vb.) `ox_inventory/web/images/` klasörüne koy.
4. `server.cfg` dosyasına ekle (framework ve ox kaynaklarından **sonra**):
   ```
   ensure cosa_food
   ```
5. Tablolar ilk açılışta otomatik oluşturulur (`config/server.lua` → `AutoCreateTables`). İstersen `sql/install.sql` dosyasını elle de çalıştırabilirsin.
6. Admin yetkisi için `server.cfg` dosyasına ekle:
   ```
   add_ace group.admin command allow
   ```
7. Oyunda `/foodadmin` komutunu yaz, işletmeyi oluştur ve istasyonları yerleştir.

> İşletmenin bağlı olduğu meslek (job) framework'ünde tanımlı olmalı, örneğin `burgershot`. Patron paneli, framework'te `isboss` / `boss` olan rütbelerde açılır.

## Yerleştirme kontrolleri

| Tuş | İşlem |
| --- | --- |
| E | Kaydet |
| Backspace / Sağ tık | İptal |
| Fare tekerleği | Döndür (Shift ile hızlı) |
| Sol / Sağ ok | Genişlik |
| Yukarı / Aşağı ok | Derinlik |
| PageUp / PageDown | Yükseklik |
| Q / Z | Kutuyu yukarı / aşağı kaydır |

## İstasyon tipleri

`config/stations.lua` dosyasında tanımlıdır:

| Tip | Açıklama |
| --- | --- |
| `grill`, `fryer`, `oven`, `prep`, `drinks`, `coffee` | Pişirme istasyonları; tarifler `recipe.station` alanına göre ayrılır |
| `packaging` | Paketleme |
| `register` | Kasa (POS) |
| `stock` | İşletme deposu (sadece çalışanlar) |
| `boss` | Patron paneli |
| `duty` | Mesai giriş / çıkış |
| `tray` | Herkese açık tepsi |

## Yeni yemek ekleme

1. `config/items.lua` → `Config.Items` içine ürünü ekle: etiket, ısırık sayısı, açlık/susuzluk değerleri, fiyat aralığı, prop ve animasyon.
2. Gerekirse `Config.Ingredients` içine malzemeleri ekle; tedarik fiyatı da burada belirlenir.
3. `config/recipes.lua` → `Config.Recipes` içine tarifi ekle: istasyon, kategori, süre, malzemeler ve çıktı.
4. Item'ı `ox_inventory/data/items.lua` dosyasına `client = { export = 'cosa_food.consume' }` ile ekle.
5. Oyunda `/foodadmin` → işletme → **Menü** sekmesinden tarifi işletmenin menüsüne ekle.

## Hook'lar (`server/open.lua`)

Bu dosya şifrelenmez; kendi sistemlerine bağlanmak için kullanılır.

| Hook | Ne zaman |
| --- | --- |
| `Hooks.CanCook(src, business, recipeId)` | Pişirme başlamadan önce; `false` dönerse pişirme engellenir |
| `Hooks.OnCooked(...)` | Pişirme bittikten sonra |
| `Hooks.OnSale(data)` | Satış tamamlandığında |
| `Hooks.OnSalaryPaid(...)` | Maaş ödendiğinde |
| `Hooks.OnBossAction(...)` | Patron panelinde bir işlem yapıldığında |
| `Hooks.OnConsume(...)` | Bir yemek ısırıldığında |

## Event adları

Tüm event ve callback adları resource adıyla öneklenir: `<resource>:<ad>`, örneğin `cosa_food:cook:start`. Resource klasörünün adını değiştirirsen event'ler de otomatik değişir.

## Arayüz (geliştirme)

```bash
cd web
npm install
npm run dev     # tarayıcıda örnek verilerle: http://localhost:5173/?screen=boss
npm run build   # web/dist çıktısı (oyunda kullanılan)
```

`?screen=` için geçerli değerler: `cook`, `package`, `register`, `bill`, `boss`, `creator`.

## Escrow

`fxmanifest.lua` içindeki `escrow_ignore` ile şu dosyalar açık kalır:

- `config/`
- `locales/`
- `bridge/`
- `shared/utils.lua`
- `server/open.lua`

Geri kalan kod şifrelenir.
