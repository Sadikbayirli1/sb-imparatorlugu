extends RefCounted
## v0.7 ilerleme: seviye ve tecrübe (XP), unvanlar, başarımlar, günlük görevler, günlük giriş serisi,
## istatistik sayaçları, ayarlar ve reklam sayaçları. user://sb_ilerleme.json'a kaydedilir.
## Oyunun her yerinden ana.ilerleme.olay("satis", {...}) gibi bildirilir.

signal seviye_atladi(seviye: int, odul: float)
signal basarim_acildi(b: Dictionary)
signal gorev_tamam(g: Dictionary)

const KAYIT_YOLU := "user://sb_ilerleme.json"
const DUKKANLAR := ["cay", "manav", "pastane", "kafe", "dondurma", "kuruyemis", "doner", "cicek", "balik"]
const DUKKAN_AD := {"cay": "Çay Ocağı", "manav": "Manav", "pastane": "Pastane", "kafe": "Kafe", "dondurma": "Dondurmacı",
	"kuruyemis": "Kuruyemiş", "doner": "Dönerci", "cicek": "Çiçekçi", "balik": "Balık Restoranı"}
const DUKKAN_YER := {"cay": "Çay Ocağı'nda", "manav": "Manav'da", "pastane": "Pastane'de", "kafe": "Kafe'de",
	"dondurma": "Dondurmacı'da", "kuruyemis": "Kuruyemiş'te", "doner": "Dönerci'de", "cicek": "Çiçekçi'de", "balik": "Balık Restoranı'nda"}
const GIRIS_ODUL := [100.0, 150.0, 200.0, 300.0, 400.0, 500.0, 1000.0]
const REKLAM_GUNLUK := 8

const UNVANLAR := [[1, "Çırak Esnaf"], [3, "Esnaf"], [6, "Tüccar"], [10, "Patron"], [15, "İş İnsanı"],
	[20, "Holding Sahibi"], [25, "Sanayici"], [30, "İmparator"], [40, "Efsane İmparator"]]

# tur: sayac (anahtar), net, sira, gun, seviye, altin, seri, kredi, calisan_hepsi, kafe_luks, hepsi_satti, insaat
const BASARIMLAR := [
	{"id": "ilk_satis", "ad": "Siftah!", "aciklama": "İlk satışını yap.", "tur": "sayac", "anahtar": "satis", "hedef": 1, "odul": 50.0, "ikon": "★"},
	{"id": "satis_100", "ad": "Esnaf Eli", "aciklama": "Toplam 100 ürün sat.", "tur": "sayac", "anahtar": "satis", "hedef": 100, "odul": 200.0, "ikon": "★"},
	{"id": "satis_1000", "ad": "Bereketli Kasa", "aciklama": "Toplam 1.000 ürün sat.", "tur": "sayac", "anahtar": "satis", "hedef": 1000, "odul": 1000.0, "ikon": "★"},
	{"id": "satis_10000", "ad": "Satış Makinesi", "aciklama": "Toplam 10.000 ürün sat.", "tur": "sayac", "anahtar": "satis", "hedef": 10000, "odul": 5000.0, "ikon": "★"},
	{"id": "hepsi_satti", "ad": "Çok Yönlü Patron", "aciklama": "9 dükkanın hepsinde en az bir satış yap.", "tur": "hepsi_satti", "hedef": 9, "odul": 1500.0, "ikon": "♛"},
	{"id": "mini_10", "ad": "Ustanın Eli", "aciklama": "10 mini oyunu MÜKEMMEL bitir.", "tur": "sayac", "anahtar": "mukemmel", "hedef": 10, "odul": 300.0, "ikon": "✦"},
	{"id": "mini_100", "ad": "Altın Eller", "aciklama": "100 mini oyunu MÜKEMMEL bitir.", "tur": "sayac", "anahtar": "mukemmel", "hedef": 100, "odul": 2500.0, "ikon": "✦"},
	{"id": "mini_500", "ad": "Hünerli Usta", "aciklama": "500 mini oyun oyna.", "tur": "sayac", "anahtar": "mini", "hedef": 500, "odul": 4000.0, "ikon": "✦"},
	{"id": "bahsis_50", "ad": "Gönül Kazanan", "aciklama": "50 bahşiş topla.", "tur": "sayac", "anahtar": "bahsis", "hedef": 50, "odul": 500.0, "ikon": "♥"},
	{"id": "gun_7", "ad": "İlk Hafta", "aciklama": "7 iş günü geride bırak.", "tur": "gun", "hedef": 7, "odul": 300.0, "ikon": "☀"},
	{"id": "gun_30", "ad": "Bir Ay Dayandın", "aciklama": "30 iş günü geride bırak.", "tur": "gun", "hedef": 30, "odul": 1500.0, "ikon": "☀"},
	{"id": "gun_100", "ad": "Mahallenin Demirbaşı", "aciklama": "100 iş günü geride bırak.", "tur": "gun", "hedef": 100, "odul": 6000.0, "ikon": "☀"},
	{"id": "net_10k", "ad": "Beş Haneli", "aciklama": "Net değerin 10.000 TL olsun.", "tur": "net", "hedef": 10000, "odul": 500.0, "ikon": "₺"},
	{"id": "net_100k", "ad": "Altı Haneli", "aciklama": "Net değerin 100.000 TL olsun.", "tur": "net", "hedef": 100000, "odul": 3000.0, "ikon": "₺"},
	{"id": "net_1m", "ad": "Milyoner", "aciklama": "Net değerin 1.000.000 TL olsun.", "tur": "net", "hedef": 1000000, "odul": 20000.0, "ikon": "₺"},
	{"id": "sira_1", "ad": "Mahallenin Bir Numarası", "aciklama": "Liderlik tablosunda 1. ol.", "tur": "sira", "hedef": 1, "odul": 5000.0, "ikon": "♛"},
	{"id": "ilk_calisan", "ad": "İlk Eleman", "aciklama": "Bir çalışan işe al.", "tur": "sayac", "anahtar": "calisan", "hedef": 1, "odul": 100.0, "ikon": "☺"},
	{"id": "calisan_hepsi", "ad": "Kendi Kendine Dönen Çark", "aciklama": "9 dükkanın hepsinde en az bir çalışan olsun.", "tur": "calisan_hepsi", "hedef": 9, "odul": 4000.0, "ikon": "☺"},
	{"id": "yuk_1", "ad": "Yatırımcı", "aciklama": "İlk yükseltmeni satın al.", "tur": "sayac", "anahtar": "yukseltme", "hedef": 1, "odul": 100.0, "ikon": "▲"},
	{"id": "yuk_20", "ad": "Modern İşletme", "aciklama": "20 yükseltme satın al.", "tur": "sayac", "anahtar": "yukseltme", "hedef": 20, "odul": 3000.0, "ikon": "▲"},
	{"id": "kafe_luks", "ad": "Lüks Hayat", "aciklama": "Kafeyi Lüks Kafe'ye büyüt.", "tur": "kafe_luks", "hedef": 1, "odul": 3000.0, "ikon": "☕"},
	{"id": "cark_7", "ad": "Şans Benden Yana", "aciklama": "Günlük çarkı 7 kez çevir.", "tur": "sayac", "anahtar": "cark", "hedef": 7, "odul": 300.0, "ikon": "✪"},
	{"id": "seri_7", "ad": "Sadık Patron", "aciklama": "7 gün üst üste oyuna gir.", "tur": "seri", "hedef": 7, "odul": 700.0, "ikon": "✪"},
	{"id": "altin_10", "ad": "Altın Biriktiren", "aciklama": "Kasanda 10 gram altın olsun.", "tur": "altin", "hedef": 10, "odul": 400.0, "ikon": "◆"},
	{"id": "kredi_800", "ad": "Bankanın Gözdesi", "aciklama": "Kredi notun 800'e çıksın.", "tur": "kredi", "hedef": 800, "odul": 800.0, "ikon": "◆"},
	{"id": "gorev_10", "ad": "Görev Adamı", "aciklama": "10 günlük görev tamamla.", "tur": "sayac", "anahtar": "gorev", "hedef": 10, "odul": 500.0, "ikon": "✔"},
	{"id": "gorev_50", "ad": "Disiplin", "aciklama": "50 günlük görev tamamla.", "tur": "sayac", "anahtar": "gorev", "hedef": 50, "odul": 2500.0, "ikon": "✔"},
	{"id": "seviye_10", "ad": "Patron Oldun", "aciklama": "10. seviyeye ulaş.", "tur": "seviye", "hedef": 10, "odul": 1000.0, "ikon": "♛"},
	{"id": "seviye_25", "ad": "Sanayici", "aciklama": "25. seviyeye ulaş.", "tur": "seviye", "hedef": 25, "odul": 6000.0, "ikon": "♛"},
	{"id": "insaat_1", "ad": "İlk Temel", "aciklama": "Müteahhitlikte ilk binanı tamamla.", "tur": "sayac", "anahtar": "insaat", "hedef": 1, "odul": 2000.0, "ikon": "▣"},
	{"id": "insaat_5", "ad": "Şehri Sen Kur", "aciklama": "5 bina tamamla.", "tur": "sayac", "anahtar": "insaat", "hedef": 5, "odul": 8000.0, "ikon": "▣"},
]

var dunya = null
var xp: int = 0
var seviye: int = 1
var sayac := {}
var basarim := {}                  # id -> tarih (açıldı)
var gorev_tarih: String = ""
var gorevler: Array = []
var gorev_bonus_alindi: bool = false
var seri: int = 0
var son_giris: String = ""
var giris_alindi: String = ""      # ödülün alındığı tarih
var reklam_tarih: String = ""
var reklam_sayi: int = 0
var ekstra_cark: String = ""       # reklamla ek çark hakkı kullanılan tarih
var ekstra_cark_hak: bool = false
var ayar := {"dusuk_efekt": false, "titresim": true, "ses": true, "son_surum": ""}
var kayit_aktif: bool = true
var kirli: bool = false            # olaylar dosyaya hemen yazılmaz; ana 15 sn'de bir kaydeder


func _init(d = null) -> void:
	dunya = d


# =====================================================================
#  SEVİYE
# =====================================================================
static func gerekli(l: int) -> int:
	var k := l - 1
	return 100 + 50 * k + 10 * k * k


static func unvan(l: int) -> String:
	var u: String = UNVANLAR[0][1]
	for x in UNVANLAR:
		if l >= int(x[0]):
			u = x[1]
	return u


func xp_oran() -> float:
	return clampf(float(xp) / float(gerekli(seviye)), 0.0, 1.0)


func xp_ekle(n: int) -> void:
	if n <= 0:
		return
	xp += n
	while xp >= gerekli(seviye):
		xp -= gerekli(seviye)
		seviye += 1
		var odul := 50.0 * float(seviye)
		if dunya != null:
			dunya.gelir(odul)
			dunya.haber("SEVİYE ATLADIN: %d. seviye (%s), %d TL ödül!" % [seviye, unvan(seviye), int(odul)])
		seviye_atladi.emit(seviye, odul)


# =====================================================================
#  OLAYLAR
# =====================================================================
func say(anahtar: String, n: float = 1.0) -> void:
	sayac[anahtar] = float(sayac.get(anahtar, 0.0)) + n


func s(anahtar: String) -> float:
	return float(sayac.get(anahtar, 0.0))


func olay(tur: String, d: Dictionary = {}) -> void:
	gunluk_kontrol()
	match tur:
		"satis":
			var adet := int(d.get("adet", 1))
			var dk := str(d.get("dukkan", ""))
			say("satis", adet)
			say("satis_" + dk, adet)
			say("ciro", float(d.get("tutar", 0.0)))
			_gorev_ilerle("satis_d", adet, dk)
			_gorev_ilerle("satis", adet)
			_gorev_ilerle("ciro", int(round(float(d.get("tutar", 0.0)))))
			if bool(d.get("oyuncu", false)):
				xp_ekle(mini(adet, 3) * 2)
			elif randf() < 0.25:
				xp_ekle(1)                 # çalışanların satışı da biraz tecrübe getirir
		"mini":
			var k := float(d.get("kalite", 0.0))
			say("mini")
			_gorev_ilerle("mini", 1)
			if k >= 0.9:
				say("mukemmel")
				_gorev_ilerle("mukemmel", 1)
				xp_ekle(6)
			else:
				xp_ekle(2)
		"bahsis":
			say("bahsis")
			_gorev_ilerle("bahsis", 1)
		"gun_bitti":
			say("gun")
			_gorev_ilerle("gun", 1)
			xp_ekle(15)
		"cark":
			say("cark")
			_gorev_ilerle("cark", 1)
			xp_ekle(10)
		"yukseltme":
			say("yukseltme")
			_gorev_ilerle("yatirim", 1)
			xp_ekle(20)
		"calisan":
			say("calisan")
			_gorev_ilerle("yatirim", 1)
			xp_ekle(10)
		"insaat":
			say("insaat")
			xp_ekle(80)
		"reklam":
			say("reklam")
	kirli = true


# =====================================================================
#  BAŞARIMLAR
# =====================================================================
func basarim_degeri(b: Dictionary, ana) -> float:
	match str(b["tur"]):
		"sayac":
			return s(str(b["anahtar"]))
		"net":
			return dunya.net_deger() if dunya != null else 0.0
		"sira":
			return 1.0 if dunya != null and dunya.siram() == 1 and dunya.siralama().size() >= 4 else 0.0
		"gun":
			return float(dunya.dunya_gun - 1) if dunya != null else 0.0
		"seviye":
			return float(seviye)
		"altin":
			return dunya.altin_gr if dunya != null else 0.0
		"kredi":
			return float(dunya.kredi_notu) if dunya != null else 0.0
		"seri":
			return float(seri)
		"hepsi_satti":
			var n := 0
			for dk in DUKKANLAR:
				if s("satis_" + dk) > 0.0:
					n += 1
			return float(n)
		"calisan_hepsi":
			if ana == null:
				return 0.0
			var m := 0
			if ana.cay.calisan_sayisi() > 0:
				m += 1
			if ana.manav.calisan_sayisi() > 0:
				m += 1
			for id in ana.dukkanlar.keys():
				if ana.dukkanlar[id].calisan_sayisi() > 0:
					m += 1
			return float(m)
		"kafe_luks":
			if ana != null and ana.dukkanlar.has("kafe"):
				return 1.0 if ana.dukkanlar["kafe"].kademe >= 2 else 0.0
	return 0.0


func basarim_kontrol(ana) -> void:
	for b in BASARIMLAR:
		if basarim.has(b["id"]):
			continue
		if basarim_degeri(b, ana) >= float(b["hedef"]):
			basarim[b["id"]] = Time.get_date_string_from_system()
			if dunya != null:
				dunya.gelir(float(b["odul"]))
				dunya.haber("BAŞARIM: %s (+%d TL)" % [b["ad"], int(b["odul"])])
			xp_ekle(30)
			basarim_acildi.emit(b)
			kaydet()


func acik_basarim() -> int:
	return basarim.size()


# =====================================================================
#  GÜNLÜK GÖREVLER ve GİRİŞ SERİSİ (gerçek takvim günü)
# =====================================================================
func gunluk_kontrol(net: float = -1.0) -> void:
	var bugun := Time.get_date_string_from_system()
	if gorev_tarih == bugun and not gorevler.is_empty():
		return
	if net < 0.0:
		net = dunya.net_deger() if dunya != null else 1000.0
	gorev_tarih = bugun
	gorev_bonus_alindi = false
	gorevler = gorev_uret(bugun, net)
	if ekstra_cark != bugun:
		ekstra_cark_hak = false
	kaydet()


static func gorev_uret(tarih: String, net: float) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(tarih + "sb")
	var odul := clampf(round((120.0 + net * 0.015) / 10.0) * 10.0, 120.0, 2500.0)
	var l: Array = []
	var dk: String = DUKKANLAR[rng.randi() % DUKKANLAR.size()]
	var h := 12 if dk == "cay" or dk == "manav" else 20
	l.append({"tur": "satis_d", "dukkan": dk, "hedef": h, "metin": "%s %d satış yap" % [DUKKAN_YER[dk], h]})
	var havuz := [
		{"tur": "ciro", "hedef": int(clampf(round(net * 0.08 / 50.0) * 50.0, 400.0, 30000.0)), "metin": "Bugün %s TL ciro yap"},
		{"tur": "mukemmel", "hedef": 3, "metin": "%s mini oyunu MÜKEMMEL bitir"},
		{"tur": "mini", "hedef": 8, "metin": "%s mini oyun oyna"},
		{"tur": "gun", "hedef": 2, "metin": "%s iş günü bitir"},
		{"tur": "cark", "hedef": 1, "metin": "Günlük çarkı çevir"},
		{"tur": "yatirim", "hedef": 1, "metin": "Bir yükseltme ya da çalışan al"},
		{"tur": "bahsis", "hedef": 4, "metin": "%s bahşiş topla"},
		{"tur": "satis", "hedef": 60, "metin": "Toplam %s ürün sat"},
	]
	for i in range(2):
		var g: Dictionary = havuz.pop_at(rng.randi() % havuz.size())
		var m := str(g["metin"])
		if m.contains("%s"):
			m = m % _binlik(int(g["hedef"]))
		g["metin"] = m
		l.append(g)
	for g2 in l:
		g2["ilerleme"] = 0
		g2["alindi"] = false
		g2["katlandi"] = false
		g2["odul"] = odul
		g2["xp"] = 50
	return l


static func _binlik(n: int) -> String:
	var s0 := str(absi(n))
	var out := ""
	while s0.length() > 3:
		out = "." + s0.substr(s0.length() - 3) + out
		s0 = s0.substr(0, s0.length() - 3)
	return ("-" if n < 0 else "") + s0 + out


func _gorev_ilerle(tur: String, n: int, dukkan: String = "") -> void:
	for g in gorevler:
		if str(g["tur"]) != tur or bool(g["alindi"]):
			continue
		if tur == "satis_d" and str(g["dukkan"]) != dukkan:
			continue
		var once := int(g["ilerleme"]) >= int(g["hedef"])
		g["ilerleme"] = mini(int(g["hedef"]), int(g["ilerleme"]) + n)
		if not once and int(g["ilerleme"]) >= int(g["hedef"]):
			gorev_tamam.emit(g)


func gorev_hazir(g: Dictionary) -> bool:
	return int(g["ilerleme"]) >= int(g["hedef"]) and not bool(g["alindi"])


func hazir_sayisi() -> int:
	gunluk_kontrol()
	var n := 0
	for g in gorevler:
		if gorev_hazir(g):
			n += 1
	if bonus_hazir():
		n += 1
	if giris_hazir():
		n += 1
	return n


func gorev_al(i: int, carpan: float = 1.0) -> float:
	if i < 0 or i >= gorevler.size():
		return 0.0
	var g: Dictionary = gorevler[i]
	if not gorev_hazir(g):
		return 0.0
	g["alindi"] = true
	var odul := float(g["odul"]) * carpan
	if dunya != null:
		dunya.gelir(odul)
	say("gorev")
	xp_ekle(int(g["xp"]))
	kaydet()
	return odul


# görev ödülü alındıktan sonra reklamla bir kez daha (2x) almak
func gorev_katla(i: int) -> float:
	if i < 0 or i >= gorevler.size():
		return 0.0
	var g: Dictionary = gorevler[i]
	if not bool(g["alindi"]) or bool(g["katlandi"]):
		return 0.0
	g["katlandi"] = true
	var odul := float(g["odul"])
	if dunya != null:
		dunya.gelir(odul)
	kaydet()
	return odul


func bonus_hazir() -> bool:
	if gorev_bonus_alindi or gorevler.is_empty():
		return false
	for g in gorevler:
		if not bool(g["alindi"]):
			return false
	return true


func bonus_odul() -> float:
	return float(gorevler[0]["odul"]) * 2.0 if not gorevler.is_empty() else 0.0


func bonus_al() -> float:
	if not bonus_hazir():
		return 0.0
	gorev_bonus_alindi = true
	var o := bonus_odul()
	if dunya != null:
		dunya.gelir(o)
		dunya.altin_gr += 1.0
	xp_ekle(60)
	kaydet()
	return o


# günlük giriş: seri günü hesapla (ödülü almadan)
func giris_hazir() -> bool:
	return giris_alindi != Time.get_date_string_from_system()


func giris_seri_hesapla() -> int:
	var bugun := Time.get_date_string_from_system()
	if son_giris == bugun:
		return seri
	var dun := Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_system()) - 86400)
	return seri + 1 if son_giris == dun else 1


func giris_odulu() -> float:
	var sr := giris_seri_hesapla()
	return GIRIS_ODUL[clampi(sr, 1, 7) - 1] + (500.0 if sr > 7 and sr % 7 == 0 else 0.0)


func giris_al(carpan: float = 1.0) -> float:
	if not giris_hazir():
		return 0.0
	seri = giris_seri_hesapla()
	son_giris = Time.get_date_string_from_system()
	giris_alindi = son_giris
	var o := giris_odulu_seri(seri) * carpan
	if dunya != null:
		dunya.gelir(o)
	xp_ekle(10)
	kaydet()
	return o


static func giris_odulu_seri(sr: int) -> float:
	return GIRIS_ODUL[clampi(sr, 1, 7) - 1] + (500.0 if sr > 7 and sr % 7 == 0 else 0.0)


# =====================================================================
#  REKLAM SAYACI (ödüllü reklam günlük sınırı)
# =====================================================================
func reklam_kalan() -> int:
	if reklam_tarih != Time.get_date_string_from_system():
		return REKLAM_GUNLUK
	return maxi(0, REKLAM_GUNLUK - reklam_sayi)


func reklam_izlendi() -> void:
	var bugun := Time.get_date_string_from_system()
	if reklam_tarih != bugun:
		reklam_tarih = bugun
		reklam_sayi = 0
	reklam_sayi += 1
	say("reklam")
	kaydet()


func ekstra_cark_alinabilir() -> bool:
	return ekstra_cark != Time.get_date_string_from_system()


# =====================================================================
#  KAYIT
# =====================================================================
func kaydet() -> void:
	kirli = false
	if not kayit_aktif:
		return
	var d := {
		"surum": 1, "xp": xp, "seviye": seviye, "sayac": sayac, "basarim": basarim, "gorev_tarih": gorev_tarih,
		"gorevler": gorevler, "gorev_bonus_alindi": gorev_bonus_alindi, "seri": seri, "son_giris": son_giris,
		"giris_alindi": giris_alindi, "reklam_tarih": reklam_tarih, "reklam_sayi": reklam_sayi,
		"ekstra_cark": ekstra_cark, "ekstra_cark_hak": ekstra_cark_hak, "ayar": ayar,
	}
	var f := FileAccess.open(KAYIT_YOLU, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))
		f.close()


func yukle() -> void:
	if not kayit_aktif or not FileAccess.file_exists(KAYIT_YOLU):
		return
	var f := FileAccess.open(KAYIT_YOLU, FileAccess.READ)
	if not f:
		return
	var d = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(d) != TYPE_DICTIONARY:
		return
	xp = maxi(0, int(d.get("xp", 0)))
	seviye = maxi(1, int(d.get("seviye", 1)))
	var sy = d.get("sayac", {})
	if typeof(sy) == TYPE_DICTIONARY:
		for k in sy.keys():
			sayac[str(k)] = float(sy[k])
	var bs = d.get("basarim", {})
	if typeof(bs) == TYPE_DICTIONARY:
		for k in bs.keys():
			basarim[str(k)] = str(bs[k])
	gorev_tarih = str(d.get("gorev_tarih", ""))
	gorevler = []
	var gl = d.get("gorevler", [])
	if typeof(gl) == TYPE_ARRAY:
		for g in gl:
			if typeof(g) == TYPE_DICTIONARY and g.has("tur") and g.has("hedef"):
				g["ilerleme"] = int(g.get("ilerleme", 0))
				g["hedef"] = int(g["hedef"])
				g["alindi"] = bool(g.get("alindi", false))
				g["katlandi"] = bool(g.get("katlandi", false))
				g["odul"] = float(g.get("odul", 120.0))
				g["xp"] = int(g.get("xp", 50))
				g["dukkan"] = str(g.get("dukkan", ""))
				g["metin"] = str(g.get("metin", ""))
				gorevler.append(g)
	gorev_bonus_alindi = bool(d.get("gorev_bonus_alindi", false))
	seri = int(d.get("seri", 0))
	son_giris = str(d.get("son_giris", ""))
	giris_alindi = str(d.get("giris_alindi", ""))
	reklam_tarih = str(d.get("reklam_tarih", ""))
	reklam_sayi = int(d.get("reklam_sayi", 0))
	ekstra_cark = str(d.get("ekstra_cark", ""))
	ekstra_cark_hak = bool(d.get("ekstra_cark_hak", false))
	var ay = d.get("ayar", {})
	if typeof(ay) == TYPE_DICTIONARY:
		for k in ayar.keys():
			if ay.has(k):
				ayar[k] = ay[k]
