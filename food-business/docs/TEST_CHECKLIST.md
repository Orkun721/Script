# Oyun içi test listesi

Her framework'te (ESX, QBCore, Qbox) ayrı ayrı dene. Konsolda `[food-business] X işletme yüklendi (framework: ...)` satırını kontrol et.

## 1. Oluşturucu (admin)
- [ ] `/foodadmin` paneli açıyor. Admin olmayan oyuncu "yetkin yok" uyarısı alıyor.
- [ ] Yeni işletme oluşturuluyor: ad, sistem adı, meslek, şablon. Kaydedince listede görünüyor.
- [ ] Menü sekmesinde tarif açılıp kapatılabiliyor ve kaydediliyor.
- [ ] İstasyonlar sekmesinden **Izgara** ekleniyor. Yerleştirme kutusu görünüyor; döndürme ve boyut tuşları çalışıyor. E ile kaydediliyor ve panel tekrar açılıyor.
- [ ] Tüm istasyon tiplerinden en az birer tane yerleştirildi: kasa, depo, patron, mesai, paketleme, tepsi.
- [ ] İstasyon **Taşı**, **Sil** ve **Işınlan** butonları çalışıyor.
- [ ] İkinci bir oyuncuda target'lar restart olmadan anında güncelleniyor.
- [ ] Blip haritada doğru yerde ve doğru isimle görünüyor.
- [ ] Admin bakiye ayarlama çalışıyor.

## 2. Mesai ve pişirme
- [ ] Meslek dışı oyuncu çalışan target'larını görmüyor.
- [ ] Mesaiye girmeden pişirme target'ı görünmüyor (`Config.RequireDuty`).
- [ ] Malzemesi eksik tarif "Malzeme yetersiz" gösteriyor.
- [ ] Pişirme süresince progress, animasyon ve beceri testi çalışıyor; ürün veriliyor.
- [ ] Beceri testi başarısız olunca yanık ürün geliyor.
- [ ] Progress iptal edilince malzeme gitmiyor.
- [ ] Çoklu adet pişirme sırayla çalışıyor.

## 3. Yeme
- [ ] Burger kullanılınca elde prop beliriyor; E ile ısırılıyor, açlık artıyor.
- [ ] X ile bırakınca item "x/y ısırık kaldı" açıklamasıyla envanterde duruyor.
- [ ] Yarım yemek tekrar kullanılınca kaldığı yerden devam ediyor.
- [ ] Yığından (5 adet) bir burger yenince diğer 4 tanesi tam kalıyor.
- [ ] İçecek susuzluğu dolduruyor.

## 4. Paketleme
- [ ] Paketleme istasyonunda ürünler seçilip paketleniyor; `food_bag` item'ı açıklamalı olarak geliyor.
- [ ] Yarım yenmiş ürünler paketlenemiyor.
- [ ] Paket kullanılınca içindeki ürünler envantere geçiyor.

## 5. Kasa
- [ ] Kasa açılıyor, ürün fiyatları patronun belirlediği fiyatlarla görünüyor.
- [ ] Yakındaki müşteri listede görünüyor; **Yenile** çalışıyor.
- [ ] Müşteriye fatura ekranı geliyor; nakit ve kartla ödeme ikisi de çalışıyor.
- [ ] Ödemede ürünler çalışandan müşteriye geçiyor; para işletme kasasına giriyor; çalışan komisyon alıyor.
- [ ] Reddetme, ESC ve süre dolması çalışanı bilgilendiriyor.
- [ ] Parası yetmeyen müşteriye uyarı geliyor ve hiçbir şey değişmiyor.

## 6. Patron paneli
- [ ] Genel bakışta ciro, grafik ve son işlemler doğru.
- [ ] Yakındaki oyuncu işe alınabiliyor. Rütbe değiştirme ve kovma çalışıyor (çevrimdışı oyuncu dahil).
- [ ] Kendi rütbesinden yüksek ya da eşit olan çalışanı yönetemiyor.
- [ ] Maaş kaydediliyor; `Config.Salary.interval` sonunda mesaideki çalışana ödeniyor.
- [ ] Fiyat aralık dışına çıkamıyor; kasada yeni fiyat görünüyor.
- [ ] Tedarik alınca malzemeler depoya giriyor ve bakiye düşüyor.
- [ ] Upgrade satın alınca pişirme süresi kısalıyor; depo büyüme upgrade'i depo kapasitesini artırıyor.
- [ ] Para yatırma ve çekme çalışıyor; işlem geçmişine yazılıyor.
