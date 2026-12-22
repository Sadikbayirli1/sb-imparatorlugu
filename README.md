# S.B İmparatorluğu — v0.7.0

Dikey (mobil) işletme oyunu. Godot 4.3 ve 4.8 ile açılır (GL Compatibility). Dokuz dükkan, müteahhitlik,
banka, rakipler, görevler, başarımlar ve liderlik tablosuyla tek bir "iş dünyası". Her şey kodla çizilir,
hiçbir görsel ya da ses dosyası yok.

## v0.7 yenilikleri

### Yeni ana sayfa (baştan, sade)
- **Üstte:** seviye rozeti (tecrübe halkasıyla), adın ve unvanın, **"OYUNDA 12. GÜN · Öğle"** sayacı,
  sayarak değişen kasa, net değer ve sıra düğmesi.
- **Mevsim şeridi** ve kayan **haber yazısı**.
- **Büyük dükkan satırları:** 9 dükkan + Müteahhitlik. Her satırda dükkanın resmi, durumu, bugünkü cirosu
  ve mevsim bonusu. Parmakla kaydırılır, savurunca kayar, dokununca yaylanır.
- **Sabit alt menü:** ÇARK, GÖREVLER, BANKA, SIRALAMA, DAHA. Çark hakkın ya da alınacak görev ödülün varsa kırmızı rozet.
- Arka planda oyunun saatine göre **gündüz-gece gökyüzü**, akşam yanan şehir pencereleri ve mevsim süsü
  (kışın kar, baharda çiçek, yazın güneş, sonbaharda yaprak).

### Her dükkanın oynanışı farklı
Elle yapılan ilk aşama artık her dükkanda başka bir mini oyun. Mini oyunun kalitesi (★☆☆ - ★★★) vitrindeki
ürüne geçer: kaliteli ürün daha çok bahşiş ve itibar getirir. Çalışan da yapar (orta kalitede), sen istersen
makineye dokunup kendin yaparsın.

| Dükkan | Mini oyun | Hareket | Dükkana özel gün akışı |
|---|---|---|---|
| Pastane | Hamuru yoğur | Daralan halka altın çembere oturunca dokun (ritim) | Sabah kahvaltı kalabalığı; günde bir **toplu sipariş** gelebilir |
| Kafe | Kahveyi dök | Basılı tut, yeşil çizgide bırak; latte sanatı çıkar | İkindi kalabalığı; kalite bahşişi 2 kat etkiler; festival, yağmurlu gün |
| Dondurmacı | Tarifi ezberle | Gösterilen malzeme sırasını hatırla, sırayla ekle (hafıza) | Günlük **hava sıcaklığı**: sıcak günde kuyruk uzar, soğukta azalır |
| Kuruyemiş | Ayıkla | Taşlara ve çürüklere dokun, sağlamlara dokunma | Akşamüstü kalabalığı; **maç günü** çekirdek ve leblebi uçar |
| Dönerci | Döner kes | Kızaran yer bıçak çizgisine gelince aşağı kaydır | **Öğle kuyruğu**: müşteriler grup grup gelir; inşaat ekibi toplu sipariş |
| Çiçekçi | Buket yap | Siparişteki renkleri vazoya sürükle | **Özel günler** (Sevgililer, Anneler Günü), düğün siparişi |
| Balık | Pulları ayıkla | Parmağını balığın üstünde gezdir, pulları kazı | Akşam yemeği kalabalığı; **fırtına** (malzeme pahalı), **bereketli av** (ucuz) |

Çay ocağı (demlik, bardak, lavabo) ve manav (terazi) zaten kendine özgü, olduğu gibi kaldı.
Mağazadaki "kısaltma" yükseltmeleri artık mini oyunu kısaltır (daha az tur, daha geniş kazıyıcı vb.).

### Animasyon ve görsel detay
- Müşteriler kapıdan yürüyerek gelir, tezgaha yürür, giderken mutluysa kalp ve aldığı ürünle, kızgınsa "!!" ile çıkar.
  Kafalarının üstünde sabır yüzü (gülen → kızgın, ter damlası).
- Satışta paralar müşteriden kasaya uçar, "+45 TL" yazısı yükselir, kasa zıplar; bahşişte yıldızlar.
- Ürün düğmesinden makineye, makineden vitrine ürün simgesi uçar. Pişen makinelerden buhar çıkar.
- Yanan üründe ekran sarsılır, duman çıkar. Mükemmel mini oyunda konfeti ve parlama.
- Dükkanlarda pencereden gökyüzü: sabah, öğle, akşam, gece; akşam lambalar yanar, gece karanlık çöker.
- Yağmurlu günde sahnede yağmur, şenlik günlerinde bayraklar.
- Ekranlar arası yumuşak geçiş perdesi, açılan pencereler yaylanır, bütün düğmeler basınca içe göçer.
- Gün sonu raporu sayarak açılır, gün 1-5 yıldızla puanlanır, iyi günde konfeti.
- **Ses efektleri** (kodla üretilir): para, dokunma, mükemmel, hata, seviye, kapı zili, kesim, yanık.
- Ayarlarda **düşük efekt** (eski telefonlar için), titreşim ve ses açma/kapama.

### Yeni sistemler
- **Seviye ve unvan:** satış, mini oyun, gün bitirme, görev ve başarımlar tecrübe (XP) verir.
  Her seviyede para ödülü ve kutlama. Unvanlar: Çırak Esnaf → Esnaf → Tüccar → Patron → İş İnsanı → Holding Sahibi → Sanayici → İmparator.
- **31 başarım** (ilk satış, 10.000 satış, milyoner, 9 dükkanda çalışan, Lüks Kafe, ilk bina...). Açılınca bildirim ve para ödülü.
- **Günlük görevler:** her gerçek gün 3 görev (bir dükkanda satış, ciro, mükemmel mini oyun, gün bitirme...).
  Üçünü alınca **günün sandığı** (para + 1 gr altın).
- **Günlük giriş serisi:** 7 günlük ödül merdiveni (100 → 1.000 TL).
- **Sezonluk olaylar** (telefonun tarihine göre): Kış Festivali (kafe, çay, pastane), Bahar Şenliği (çiçekçi),
  Yaz Sıcakları (dondurma, balık), Hasat Zamanı (manav, kuruyemiş); Yılbaşı, Sevgililer Günü, Anneler Günü,
  23 Nisan, 29 Ekim ve hafta sonu bonusları.
- **Müteahhitlik açıldı:** arsa al, proje ve ekip seç, inşaatı izle, sat ya da kirala. Bina değeri net değere eklenir.
- **Oyun günü sayacı:** başladığın günden beri her gün sonu +1. Profil ekranında başlangıç tarihin yazar.
- **Profil (DAHA):** oyuncu adı (liderlik tablosunda görünür), istatistikler, haberler, ayarlar, sürüm.

### Tek tuşla güncelleme (oyundan çıkmadan)
GÜNCELLE'ye basınca APK **oyunun içinde** iner (ilerleme çubuğu, yüzde, MB), indirme bitince Android'in kurulum
ekranı **kendiliğinden** açılır. Oyuncu sadece "Yükle"ye basar. Tarayıcı açılmaz.
- Kurulum ekranı Godot'un kendi dosya paylaşımıyla açılır; ek eklenti gerekmez (SBGuncelleyici kuruluysa o kullanılır).
- **Bir kez yapılacak ayar:** Godot'ta Proje > Dışa Aktar > Android > **İzinler > Özel İzinler**'e
  `android.permission.REQUEST_INSTALL_PACKAGES` ekle. Bu izin APK'nın içinde olmazsa Android kurulumu açmaz.
- Android ilk seferde "bu kaynaktan yüklemeye izin ver" diye sorar: izni açıp geri dönünce kurulum devam eder.
  Kurulum ekranı kapandıysa oyundaki YÜKLE düğmesi tekrar açar. Aynı sürüm ikinci kez indirilmez.
- Önemli: bu tek tuş akışı v0.7.0 kurulduktan **sonraki** güncellemelerde çalışır. v0.6.2'den v0.7.0'a
  geçişte eski kod çalıştığı için bir kez tarayıcıdan indirilir.

### Reklam ve çevrim içi liderlik için hazırlık
- **`scripts/reklam.gd`:** oyunun geri kalanı yalnızca `ana.reklam.odullu_goster("yer", cb)` ve `ana.reklam.hazir()`
  çağırır. Şimdilik `TEST_MODU = true`: 3 saniyelik deneme reklamı gösterip ödülü verir. Ödüllü reklam yerleri:
  giriş ödülünü 2 kat alma, görev ödülünü 2 kat alma, çarkta günlük 1 ek çevirme. Günde en fazla 8 ödüllü reklam.
  Gerçek reklam eklentisi gelince sadece dosyanın sonundaki `_sdk_*` fonksiyonları doldurulur ve `TEST_MODU = false` yapılır.
  Ekran geçişlerinde tam ekran reklam için `gecis_goster()` hazır (şimdilik boş).
- **`scripts/cevrimici.gd`:** `puan_gonder()` ve `tablo_getir(cb)`. `SUNUCU_URL` boş olduğu sürece her şey
  cihazda: en iyi 10 günün saklanır, Sıralama > ÇEVRİM İÇİ sekmesinde görünür. Sunucu hazır olunca `SUNUCU_URL`
  doldurulur; beklenen uçlar ve gövde dosyanın başında yazıyor. Her cihaza rastgele bir kimlik atanır.
  Hile koruması (puanın makul artışı, sık gönderim sınırı) sunucuda yapılmalı.

### Kayıtlar
Eski kayıtlar silinmez. Yeni alanlar varsayılanla dolar (oyuncu adı, başlangıç tarihi, ürün kalitesi,
dükkanların günlük durumu). Yeni dosyalar: `user://sb_ilerleme.json` (seviye, görev, başarım, ayarlar),
`user://sb_cevrimici.json` (cihaz kimliği, yerel puanlar), `user://sb_muteahhit.json`.

### Yeni dosyalar
- `scripts/fx.gd` — efekt katmanı (parçacık, para uçuşu, sarsıntı, toast, geçiş)
- `scripts/minioyun.gd` — 7 dükkan mini oyunu
- `scripts/ilerleme.gd` — seviye, başarım, görev, giriş serisi, ayarlar
- `scripts/sezon.gd` — mevsimler ve özel günler; `scripts/gunisigi.gd` — gündüz-gece renkleri ve gökyüzü
- `scripts/ses.gd` — kodla üretilen ses efektleri
- `scripts/reklam.gd`, `scripts/cevrimici.gd` — reklam ve çevrim içi hazırlığı
- `scripts/gorevler.gd`, `basarimlar.gd`, `daha.gd`, `pencere.gd` — yeni ekranlar
- `scripts/muteahhit.gd`, `insaat_ciz.gd` — müteahhitlik (taslaktan oyuna alındı)

### Yeni sürüm yayınlama (her sürümde)
1. `scripts/guncelleme.gd` içindeki `SURUM` sabitini yeni sürüm yap (v0.7'de `0.7.0`).
2. APK'yı **aynı keystore** ile dışa aktar (Özel İzinler'de `REQUEST_INSTALL_PACKAGES` olsun).
3. GitHub'da Releases > Draft a new release, etiket `v0.7.0`, APK'yı `SB_Imparatorlugu.apk` adıyla ekle, yayınla.
4. En son depodaki `version.json`'da `surum`, `apk`, `boyut_mb` ve `notlar`'ı güncelle (APK yüklenmeden önce değil).

## v0.6.1 yenilikleri (eski)

### Dükkanı çalışanlara bırak, para getirsinler
- **Bütün 9 dükkanda** çalışanlar senin yaptığın her işi yapar. Dükkandan çıkıp ana menüye ya da başka
  dükkana gidebilirsin; çalışanı olan dükkan gün gün kendi kendine çalışır, para getirir.
- **Çay ocağı:** çalışanlar servis yapar, bardak yıkar, demliği demler, çay stoğu ve bardak biterse kendileri alır.
- **Manav:** çalışanlar tartıp satar, Hal'den eksik malı kendileri alır. Stokta olmayan kalemi atlayıp gerisini satar.
- **Yeni 7 dükkan:** tek bir çalışan bile her işi yapar (kendi işinde hızlı, diğerlerinde yarı hızda):
  müşterinin istediğini önce üretir, elle yapılan aşamayı yapar, biteni vitrine taşır, satar.
- Sabah hazırlığını ve yeni güne geçişi çalışanlar yapar.
- **Güvenlik:** kasada bir günlük kira + maaş + 100 TL yoksa çalışanlar yeni güne başlamaz, kasa eksiye
  düşmez. Ana sayfada kırmızı uyarı görünür.
- Tek çalışanı olan dükkanda "çalışan hastalandı" olayı dükkanı durdurmaz.
- Not: dükkanlar oyun açıkken çalışır; uygulama tamamen kapalıyken zaman ilerlemez.

### Ana sayfa yeniden düzenlendi
- Dükkan kartları 3 sütun: 9 dükkan tek bakışta, sayfa daha kısa.
- Animasyonlar: başlıkta parıltı ve uçuşan pullar, çalışanı olan dükkan kartında yürüyen küçük
  çalışanlar ve yükselen paralar, para ve gelir rakamları sayarak değişir, çark hakkın varsa ÇEVİR
  butonu nabız gibi atar, ana sayfaya dönüşte yumuşak geçiş.

### Denge
- Yeni dükkanlara daha çok müşteri gelir; döner, balık ve kahve gibi ürünler gün içinde daha geç bayatlar.
- Dondurma fiyatları yükseldi.

## v0.6 yenilikleri

### Bütün dükkanlar açık
Hiçbir dükkan için kuruluş parası yok: çay ocağı, manav ve 7 yeni dükkanın hepsi baştan açık,
istediğini oyna. Eski kayıtlarda manav kapalıysa açılışta kendiliğinden açılır.

### Büyük ANA MENÜ butonları
Her dükkanın sol üstünde büyük **◀ ANA MENÜ** butonu var. Sabah hazırlığı, menü ve gün sonu
pencerelerinde de büyük ANA MENÜ butonu bulunur. Banka, liderlik, rakipler ve çark ekranlarında
alttaki büyük buton ana menüye döner.

### Ana sayfa kaydırılır
Ana sayfa parmakla aşağı yukarı kaydırılır (fare tekerleği de çalışır). Sırayla: güncelleme şeridi,
genel durum, günlük çark, 9 dükkan kartı, iş dünyası, son haberler.

### Günlük çark
Gerçek takvim gününe göre günde 1 hak (telefonun tarihi). Ödüller: 50 / 100 / 250 / 500 / 1000 TL,
1 veya 2 gram altın, ya da 2 gün boyunca bütün dükkanlarda müşteri +%25. Ödül çevirir çevirmez
kayda yazılır, uygulama kapansa da kaybolmaz.

### Oyun içi güncelleme
1. Oyun açılınca GitHub'daki `version.json` okunur.
2. Yeni sürüm varsa büyük uyarı çıkar: **"Yeni sürüm mevcut (0.6.1)"**, **GÜNCELLE** / **DAHA SONRA**.
   Ana sayfadaki şeritte de GÜNCELLE butonu durur.
3. GÜNCELLE: APK oyunun içinde indirilir. İlerleme çubuğu, yüzde ve "12.4 MB / 48.7 MB" görünür, **İPTAL** var.
4. İndirme bitince Android'in kurulum ekranı açılır, oyuncu **Yükle**'ye basar.
   İlk seferde Android "Bu kaynaktan yüklemeye izin ver" ayarını açar: izin verip oyuna dönünce
   **KURULUMU AÇ**'a tekrar basılır.
5. Kayıtlar `user://` içinde durduğu için **aynı paket adı ve aynı imza anahtarı (keystore)** ile
   imzalanan yeni APK eski kayıtları silmez. Anahtarı kaybedersen ya da başka anahtarla imzalarsan
   Android güncellemeyi kabul etmez, eskiyi silmek gerekir ve kayıtlar gider. Keystore dosyasını sakla.

**GitHub (hazır):** depo https://github.com/Sadikbayirli1/sb-imparatorlugu
- Oyun sürüm bilgisini şuradan okur: `https://raw.githubusercontent.com/Sadikbayirli1/sb-imparatorlugu/main/version.json`
- Depo herkese açık kalmalı, yoksa oyun dosyalara erişemez.
- Her yeni sürümde:
  1. `scripts/guncelleme.gd` içindeki `SURUM` sabitini yeni sürüm yap (ör. `0.6.2`) ve APK'yı **aynı keystore** ile dışa aktar.
  2. GitHub'da **Releases > Draft a new release**, etiket `v0.6.2`, APK'yı `SB_Imparatorlugu.apk` adıyla ekleyip yayınla.
  3. Depodaki `version.json`'da `surum`, `apk` (etiketli indirme adresi), `boyut_mb` ve `notlar`'ı güncelle.
     Oyuncular bir sonraki açılışta güncelleme uyarısını görür.
- APK, AAB ve keystore dosyaları `.gitignore` ile depoya hiç yüklenmez. Keystore'u ayrı ve güvenli bir yerde sakla.

**Android kurulum eklentisi (kurulum ekranını açmak için gerekli):**
Godot 4.3 tek başına indirilen bir APK'yı Android'in kurulum ekranına veremez. Bunun için küçük bir
Android eklentisi yazıldı:
- Kaynak: `android_eklenti/SBGuncelleyici/` (Java, FileProvider, `REQUEST_INSTALL_PACKAGES` izni).
- Godot tarafı: `addons/sb_guncelleyici/` (v2 eklenti, dışa aktarma eklentisi).

Kurulum:
1. `android_eklenti/SBGuncelleyici` klasörünü Android Studio ile aç (JDK 17), **Build > Make Project**
   ya da terminalde `gradle assembleRelease`. Çıkan `build/outputs/aar/SBGuncelleyici-release.aar`
   dosyasını `addons/sb_guncelleyici/bin/` içine koy.
2. Godot'ta **Proje > Proje Ayarları > Eklentiler**'den "SB Güncelleyici"yi aç.
3. **Proje > Android Derleme Şablonunu Yükle** (Install Android Build Template).
4. Dışa aktarmada Android ayarında **Use Gradle Build**'i aç, **İzinler**'de **Internet**'i işaretle.

Eklenti yoksa (ya da masaüstünde) GÜNCELLE butonu APK'nın GitHub adresini tarayıcıda açar; o zaman
oyuncu indirilen dosyaya kendisi dokunup kurar (yedek yol).

### 7 yeni dükkan (ortak dükkan tabanı: `scripts/dukkan.gd`)
Hepsinde aynı akış: **ürüne dokun** (malzeme parası alınır) → makinede **ilk aşamayı elle yap**
(dokun: YOĞUR, ÖĞÜT, KARIŞTIR...) → diğer aşamalar kendiliğinden ilerler → **biten tepsiye dokun,
vitrine al** → müşteri gelince **VER**. Her dükkanın kendi fiyatları (MENÜ > FİYAT), yükseltmeleri
(MENÜ > MAĞAZA) ve 3 çalışanı (MENÜ > ÇALIŞAN: taşıyan, üreten, satan) vardır.
- **Tazelik:** her ürünün raf ömrü var; vitrinde gün içinde de bayatlar, bayatlayan çöpe gider.
  Taze ürün bahşiş ve itibar getirir, bayat ürün itibar kaybettirir.
- **Yanma:** fırın, kazan, ocak, ızgara: biten tepsiyi zamanında almazsan yanar.
- **İtibar** (0-100, yıldızlar): müşteri sayısını etkiler. Bekletilen müşteri gider, itibar düşer.
- **Fiyat:** önerilenin üstüne çıkarsan bazı müşteriler "çok pahalı" deyip gider.
- **Çalışanlar:** tek çalışan bile her işi yapar; çalışanın varsa sen yokken dükkan gün gün çalışır.

| Dükkan | Aşamalar | Öne çıkan |
|---|---|---|
| **S.B Pastane** | Hamur (YOĞUR) → Mayalanma → Fırın | Simit, poğaça, açma, kurabiye, su böreği, ekler; Pasta Atölyesi ile yaş pasta ve baklava. Fırında unutulan yanar. |
| **S.B Kafe** | Öğütme (ÖĞÜT) → Demleme | 3 kademe: **Seyyar Kahve Tezgahı** → **Küçük Kafe** (9.000 TL) → **Lüks Kafe** (32.000 TL). Her kademe görünümü, makine sayısını, müşteriyi, fiyatları ve menüyü büyütür. İçecekler çabuk soğur. |
| **S.B Dondurmacı** | Karışım (KARIŞTIR) → Makine → Olgunlaşma | Sade, kakaolu, çilekli, fıstıklı, kup; Maraş dövme tezgahı. |
| **S.B Kuruyemiş** | Ayıklama (AYIKLA) → Kavurma → Soğutma | Uzun raf ömrü, kavurmada unutulan yanar; hediye paketi bölümü. |
| **S.B Dönerci** | Hazırlık (DOĞRA) → Ocak | Dürüm, yarım ekmek, pilav üstü, ayran; tereyağ tavasıyla iskender. |
| **S.B Çiçekçi** | Düzenleme (DÜZENLE) → Paketleme | Kesme çiçek çabuk solar, saksılar uzun yaşar; aranjman atölyesi. |
| **S.B Balık Restoranı** | Temizleme (TEMİZLE) → Izgara | En pahalı menü, 3 ızgara; somon tedarikçisi, deniz manzaralı teras. |

Yeni rakipler: Şeker Pastanesi (pastane) ve Köşe Kahvecisi (kafe). Yeni olaylar: makine arızası,
fenomen paylaşımı.

## Kayıt (v0.6)
Eski kayıtlar bozulmaz, eksik alanlar varsayılanla dolar. Yeni dükkanlar `user://sb_<dükkan>.json`
dosyalarına kaydedilir (`sb_pastane.json`, `sb_kafe.json` ...). Rakipler artık adlarıyla eşlenir.

## Ana sayfa
- Toplam para, toplam gelir, toplam gider ve **net değer** (nakit + banka + altın + stok − borç).
- **Sıran** üstte görünür: kaçıncı sıradasın (rakipler dahil).
- Her dükkanın kendi görseli, altında durumu. Dokununca kaldığın yerden devam edersin.
- **İş Dünyası**: Banka, Liderlik Tablosu, Rakipler — ayrı ekranlar, hepsi ana sayfadan açılır.
- Son Haberler: olaylar, yeni rakipler, kredi/vade bildirimleri burada listelenir.
- Dükkandan çıksan bile "Kapat" demediysen (çalışanın varsa) dükkan arka planda çalışmaya devam eder.

## S.B Manav
- v0.6'dan beri baştan açıktır.
- **Terazi ile satış:** rafta 6 ürün (domates, salatalık, elma, muz, portakal, patates).
  Müşterinin istediği ürüne dokun, **KOY** ile tart (ibre yeşil aralığa gelsin), **VER**.
  Fazla koyduysan **AL** ile azalt. Yanlış ürün ya da yanlış miktar reddedilir, mal rafa geri döner.
  Bir müşteri birden çok kalem isteyebilir; **ATLA** ile o kalemi geçebilirsin.
- **Hal'den alım:** her ürünün günlük Hal fiyatı değişir. 10 kg veya 25 kg'lık paketlerle alırsın.
  Kapasite sınırlıdır (ürün başı 40 kg, raf yükseltmesiyle 60 kg).
- **Tazelik:** ürünler gün sonunda biraz bozulur (meyve/sebzeye göre farklı hızda). Çok bozulan ürün
  atılır (zarar yazılır). Soğuk hava deposu bozulmayı yarıya indirir.
- **Fiyatı sen belirlersin:** DEPO > FİYAT sekmesinden her ürüne ayrı fiyat verirsin.
- Kendi yükseltmeleri (tabela, branda, vitrin, elektronik terazi, raf sistemi, soğuk hava deposu, klima)
  ve kendi çalışanları vardır (çay ocağındakinin aynı türleri, ama işe alım %50 daha pahalı).

## Çalışanlar artık görünür
- Tezgahın üstünde küçük bir şerit var: her çalışanın avatarı, görevi ("Servis yapıyor",
  "Bardak yıkıyor", "Müşteri bekliyor", "Hasta/izinli") ve ilerleme çubuğu görünür.
  Boş kadrolar "BOŞ KADRO" yazar. Mağazadan işe aldığın çalışan hemen burada görünür.

## Lavabo artık daha belirgin
- Kirli bardak biriktiğinde **LAVABO sekmesi ve kirli bardak kutusu yanıp sönerek** uyarır.
- Kirli bardak kutusuna dokunmak doğrudan lavaboya götürür.

## İşyerinde olabilecek sıkıntılar (ve şanslar)
Her gün başı bir **OLAY** çekilebilir (yaklaşık %55 ihtimal), sabah hazırlığında görünür:
- Kötü: elektrik kesintisi (demleme yok), musluk arızası (yıkama yavaş), bardak kırılması,
  Hal'e giden kamyon gecikmesi, soğuk hava deposu arızası (bozulma 2x), fare istilası (stok kaybı),
  hırsızlık, belediye denetimi, vergi, yağmurlu hava (müşteri azalır), toptan zam, çalışan hastalığı.
- İyi: mahalle şenliği / turist kafilesi (müşteri artar), toptancı kampanyası (ucuz alım),
  hayırsever müşteri (ekstra bahşiş).

## Rakipler
Mahallede zamanla yeni rakip çay ocakları ve manavlar açılır, servetleri büyür, bazen indirim
kampanyası başlatıp müşterini çalarlar. **Reklam Kampanyası** (Rakipler ekranından) bir rakibin
etkisini 3 gün yarıya indirir. Üç büyük iş insanı da (Ayşe Hanım, Nuri Abi Ticaret, Anadolu Holding)
sırf liderlik tablosunda rakip olarak yarışır, dükkan açmazlar.

## Banka
- **Vadesiz mevduat:** günlük %0,3 faiz, istediğin an yatır/çek.
- **Vadeli hesap:** günlük %1 faiz (ana paraya), 5 gün kilitli; vadeden önce bozarsan %3 kesinti.
- **Kredi:** kredi notuna göre limit, günlük %1,5 faizle 10 günde taksitle öder; ödeyemezsen ceza borca eklenir ve kredi notu düşer,
  erken kapatırsan faizin yarısı silinir.
- **Altın:** gram altın fiyatı her gün oynar (grafikle gösterilir), alış/satışta %2 makas farkı var.

## Liderlik tablosu
Net değerine göre (nakit + banka + altın + stok değeri − borç) sekiz oyuncu/rakip sıralanır.
Kendi rekorların (en iyi gün kârı, en çok satış, kredi notu, geçen gün sayısı) altta listelenir.

## Gün süresi
Her dükkanda bir gün **3,5 dakika** (210 saniye) sürer, 08:00 → 20:00.

## Dosyalar
- `scripts/ana.gd` — kök yönetici: dükkanlar, ana sayfa, banka, liderlik, rakipler, ortak kayıt
- `scripts/dunya.gd` — ortak kasa, banka, altın, rakipler, haberler, rekorlar
- `scripts/olaylar.gd` — günlük olay listesi
- `scripts/cay.gd`, `manav.gd` — çay ocağı ve manavın oyun mantığı
- `scripts/dukkan.gd` — v0.6 ortak dükkan tabanı (7 yeni dükkan), `dveri.gd` — yeni dükkan verileri
- `scripts/dukkan_ciz.gd`, `makine_ciz.gd`, `kart_dukkan.gd`, `uikon.gd` — yeni dükkan çizimleri
- `scripts/hub_anim.gd` — ana sayfa animasyonları
- `scripts/cark.gd` — günlük çark, `guncelleme.gd` — oyun içi güncelleme
- `addons/sb_guncelleyici/`, `android_eklenti/` — Android kurulum eklentisi
- `scripts/veri.gd`, `mveri.gd` — çay ve manav verileri (demlik/ürün, yükseltme, çalışan)
- `scripts/hub.gd`, `banka.gd`, `liderlik.gd`, `rakipler.gd`, `ekran.gd`, `magaza.gd`, `ui.gd` — ortak arayüz
- `scripts/bardak.gd`, `demlik.gd`, `lavabo.gd`, `raf.gd`, `tarti.gd`, `personel.gd`, `musteri.gd`,
  `balon.gd`, `arkaplan.gd`, `bar.gd`, `grafik.gd`, `ikon.gd`, `kart_*.gd`, `urun_ciz.gd` — çizimler

## Kayıt
Dünya, çay ocağı ve manav ayrı dosyalarda kaydedilir (`user://sb_dunya.json`, `sb_cay.json`,
`sb_manav.json`) ve açılışta birlikte yüklenir.

## v0.5.1 düzeltmeleri
- İki dükkan açıkken dünya günü (faiz, taksit, altın, rakipler) iki kat hızlı ilerliyordu; artık en önde giden dükkanla bir kez ilerler.
- Kredi çekip vadeliye yatırarak bedava para kazanma açığı kapatıldı.
- Çalışanı olan dükkan arka planda ertesi güne kendiliğinden geçer (stok yeterliyse).
- Olay cezaları kasada olandan fazlasını almaz; geciken taksit cezası borca eklenir.
- Liderlik tablosunda henüz açılmamış rakipler görünmez; toplam müşteri rekoru tutulur.

## Sonraki fikirler
- Gerçek reklam eklentisi ve çevrim içi liderlik sunucusu (arayüzler hazır)
- Borsa, çevrim dışı kazanç
