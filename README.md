# S.B İmparatorluğu — v0.6.1

Dikey (mobil) işletme oyunu. Godot 4.3, GL Compatibility. Birden çok dükkan, banka,
rakipler ve liderlik tablosuyla tek bir "iş dünyası".

## v0.6.1 yenilikleri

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
- **Müteahhitlik** (arsa al, proje ve ekip seç, animasyonlu inşaat, sat ya da kirala, konut fiyat endeksi).
  Taslak kod `taslak_muteahhitlik/` klasöründe hazır bekliyor; oyuna bağlı değil (`.gdignore` ile Godot onu görmez).
- Ses efektleri, başarımlar, borsa
