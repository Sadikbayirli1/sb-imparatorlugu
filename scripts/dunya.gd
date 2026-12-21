extends RefCounted
## Ortak dünya durumu: kasa, banka, altın, rakipler, haberler, rekorlar.

const DVERI := preload("res://scripts/dveri.gd")
const KAYIT_YOLU := "user://sb_dunya.json"
const MEVDUAT_ORAN := 0.003        # günlük (bileşik)
const VADELI_ORAN := 0.010         # günlük (ana paraya basit faiz)
const VADELI_GUN := 5
const KREDI_ORAN := 0.015          # günlük (basit faiz) — vadeliden yüksek olmalı
const KREDI_VADE := 10
const KREDI_SECENEK := [500.0, 1000.0, 2500.0, 5000.0, 10000.0]
const MANAV_KURULUS := 1500.0

var para: float = 150.0
var toplam_gelir: float = 0.0
var toplam_gider: float = 0.0
var dunya_gun: int = 1

var mevduat: float = 0.0
var vadeli: Array = []             # {tutar, ana, kalan}
var kredi_borc: float = 0.0
var kredi_taksit: float = 0.0
var kredi_kalan: int = 0
var kredi_faiz_bakiye: float = 0.0
var kredi_notu: int = 600
var kredi_gecikme: int = 0

var altin_gr: float = 0.0
var altin_fiyat: float = 100.0
var altin_gecmis: Array = [100.0]

var manav_acik: bool = false
var dukkan_gun := {"cay": 0, "manav": 0}  # her dükkanın kaç gün geçirdiği
var dukkan_gun_max: int = 0               # dünya bu sayıyı geçen ilk dükkanla ilerler
var oyuncu_adi: String = "Sen"
var baslangic: String = ""                # oyuna başlanan gerçek tarih
var cark_son: String = ""                 # son çark çevrilen gerçek tarih (YYYY-MM-DD)
var cark_talep_gun: int = 0               # çarktan gelen müşteri bonusu (kalan gün)
var rakipler: Array = []
var haberler: Array = []
var rekorlar := {"en_iyi_gun": 0.0, "en_cok_satis": 0, "toplam_musteri": 0}

var stok_degeri_fn: Callable = Callable()


func _init() -> void:
	rakipleri_kur()


func rakipleri_kur() -> void:
	rakipler = [
		_rakip("Köşedeki Çay Evi", "cay", 3, 0.10, 900.0, false),
		_rakip("Hacı Bey Çay Bahçesi", "cay", 9, 0.14, 2200.0, false),
		_rakip("Taze Pazar Manav", "manav", 4, 0.10, 1500.0, false),
		_rakip("Mega Market", "manav", 10, 0.16, 9000.0, false),
		_rakip("Şeker Pastanesi", "pastane", 12, 0.10, 4000.0, false),
		_rakip("Köşe Kahvecisi", "kafe", 16, 0.10, 6000.0, false),
		_rakip("Ayşe Hanım", "", 0, 0.0, 2600.0, true),
		_rakip("Nuri Abi Ticaret", "", 0, 0.0, 6500.0, true),
		_rakip("Anadolu Holding", "", 0, 0.0, 42000.0, true),
	]


func _rakip(ad: String, dukkan: String, acilis: int, guc: float, servet: float, tycoon: bool) -> Dictionary:
	return {
		"ad": ad, "dukkan": dukkan, "acilis": acilis, "guc": guc, "servet": servet,
		"tycoon": tycoon, "acildi": dukkan == "" , "kampanya": 0, "guc_gecici": 0.0, "gecici_gun": 0,
	}


# ------------------------------------------------------------ para
# iki dükkan da gün bitirince dünya iki kez ilerlemesin
func dukkan_gun_gecti(kaynak: String) -> bool:
	dukkan_gun[kaynak] = int(dukkan_gun.get(kaynak, 0)) + 1
	if int(dukkan_gun[kaynak]) > dukkan_gun_max:
		dukkan_gun_max = int(dukkan_gun[kaynak])
		gun_ilerle()
		return true
	return false


# olay cezaları gibi zorunlu kesintiler: kasada olandan fazlası alınmaz
func gider_sinirli(t: float) -> float:
	var g := minf(t, maxf(para, 0.0))
	gider(g)
	return g


func gelir(t: float) -> void:
	para += t
	toplam_gelir += t


func gider(t: float) -> void:
	para -= t
	toplam_gider += t


func net_deger() -> float:
	var v := para + mevduat + altin_gr * altin_fiyat - kredi_borc
	for d in vadeli:
		v += float(d["tutar"])
	if stok_degeri_fn.is_valid():
		v += float(stok_degeri_fn.call())
	return v


func haber(metin: String) -> void:
	haberler.push_front(metin)
	while haberler.size() > 30:
		haberler.pop_back()


func rekor(ad: String, deger: float) -> void:
	if deger > float(rekorlar.get(ad, 0.0)):
		rekorlar[ad] = deger


# ------------------------------------------------------------ rakipler
func cark_talep() -> float:
	return 0.25 if cark_talep_gun > 0 else 0.0


func rakip_etkisi(dukkan: String) -> float:
	var t := 0.0
	for r in rakipler:
		if r["dukkan"] == dukkan and r["acildi"]:
			var g := float(r["guc"]) + float(r["guc_gecici"])
			if int(r["kampanya"]) > 0:
				g *= 0.5
			t += g
	return clampf(1.0 - t, 0.5, 1.0)


func kampanya_bedeli(r: Dictionary) -> float:
	return 150.0 + 800.0 * float(r["guc"])


func kampanya_yap(i: int) -> bool:
	var r: Dictionary = rakipler[i]
	if not r["acildi"] or r["dukkan"] == "" or int(r["kampanya"]) > 0:
		return false
	var b := kampanya_bedeli(r)
	if para < b:
		return false
	gider(b)
	r["kampanya"] = 3
	haber("Reklam kampanyası: %s'in etkisi 3 gün yarıya indi." % r["ad"])
	return true


func siralama() -> Array:
	var l: Array = []
	for r in rakipler:
		if not r["acildi"]:
			continue
		l.append({"ad": r["ad"], "servet": float(r["servet"]), "oyuncu": false, "dukkan": r["dukkan"]})
	l.append({"ad": oyuncu_adi, "servet": net_deger(), "oyuncu": true, "dukkan": ""})
	l.sort_custom(func(a, b): return a["servet"] > b["servet"])
	return l


func siram() -> int:
	var l := siralama()
	for i in range(l.size()):
		if l[i]["oyuncu"]:
			return i + 1
	return l.size()


# ------------------------------------------------------------ günlük ilerleme
func gun_ilerle() -> void:
	dunya_gun += 1
	if cark_talep_gun > 0:
		cark_talep_gun -= 1

	# mevduat faizi
	if mevduat > 0.0:
		var f := mevduat * MEVDUAT_ORAN
		mevduat += f
		toplam_gelir += f
	for d in vadeli:
		if int(d["kalan"]) > 0:
			var f2 := float(d.get("ana", d["tutar"])) * VADELI_ORAN
			d["tutar"] = float(d["tutar"]) + f2
			d["kalan"] = int(d["kalan"]) - 1
			toplam_gelir += f2

	# kredi taksiti
	if kredi_kalan > 0:
		if para >= kredi_taksit:
			var fz := kredi_faiz_bakiye / float(kredi_kalan)
			para -= kredi_taksit
			toplam_gider += fz
			kredi_faiz_bakiye -= fz
			kredi_borc -= kredi_taksit
			kredi_kalan -= 1
			kredi_notu = mini(900, kredi_notu + 5)
			if kredi_kalan <= 0:
				kredi_borc = 0.0
				kredi_faiz_bakiye = 0.0
				haber("Banka: Kredin tamamen ödendi. Tebrikler!")
		else:
			var ceza := kredi_taksit * 0.05
			kredi_borc += ceza          # ceza borca eklenir, kasa eksiye düşmez
			kredi_taksit = kredi_borc / float(kredi_kalan)
			toplam_gider += ceza
			kredi_gecikme += 1
			kredi_notu = maxi(300, kredi_notu - 40)
			haber("Banka: Taksit ödenemedi! Gecikme cezası %d TL." % int(ceza))

	# altın
	var degisim := randf_range(-0.05, 0.05) + (100.0 - altin_fiyat) * 0.002
	altin_fiyat = clampf(altin_fiyat * (1.0 + degisim), 60.0, 180.0)
	altin_gecmis.append(altin_fiyat)
	while altin_gecmis.size() > 14:
		altin_gecmis.pop_front()

	# rakipler
	for r in rakipler:
		var buyume := randf_range(0.0, 0.03) if r["tycoon"] else randf_range(-0.012, 0.055)
		r["servet"] = maxf(200.0, float(r["servet"]) * (1.0 + buyume))
		if int(r["kampanya"]) > 0:
			r["kampanya"] = int(r["kampanya"]) - 1
		if int(r["gecici_gun"]) > 0:
			r["gecici_gun"] = int(r["gecici_gun"]) - 1
			if int(r["gecici_gun"]) <= 0:
				r["guc_gecici"] = 0.0
		if r["dukkan"] != "":
			if not r["acildi"] and dunya_gun >= int(r["acilis"]):
				r["acildi"] = true
				haber("Yeni rakip: %s mahalleye açıldı! (%s)" % [r["ad"], DVERI.ad(r["dukkan"]).to_lower()])
			elif r["acildi"] and int(r["gecici_gun"]) <= 0 and randf() < 0.08:
				r["guc_gecici"] = 0.06
				r["gecici_gun"] = 2
				haber("%s indirim kampanyası başlattı, müşteriler oraya kayıyor!" % r["ad"])


# ------------------------------------------------------------ kayıt
func kaydet() -> void:
	var d := {
		"para": para, "toplam_gelir": toplam_gelir, "toplam_gider": toplam_gider, "dunya_gun": dunya_gun,
		"mevduat": mevduat, "vadeli": vadeli, "kredi_borc": kredi_borc, "kredi_taksit": kredi_taksit,
		"kredi_kalan": kredi_kalan, "kredi_faiz_bakiye": kredi_faiz_bakiye, "kredi_notu": kredi_notu,
		"kredi_gecikme": kredi_gecikme, "altin_gr": altin_gr, "altin_fiyat": altin_fiyat,
		"altin_gecmis": altin_gecmis, "manav_acik": manav_acik,
		"dukkan_gun": dukkan_gun, "dukkan_gun_max": dukkan_gun_max, "rakipler": rakipler,
		"haberler": haberler, "rekorlar": rekorlar, "cark_son": cark_son, "cark_talep_gun": cark_talep_gun,
		"oyuncu_adi": oyuncu_adi, "kayit_surum": 7, "baslangic": baslangic,
	}
	var f := FileAccess.open(KAYIT_YOLU, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))
		f.close()


func yukle() -> void:
	if not FileAccess.file_exists(KAYIT_YOLU):
		return
	var f := FileAccess.open(KAYIT_YOLU, FileAccess.READ)
	if not f:
		return
	var d = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(d) != TYPE_DICTIONARY:
		return
	para = float(d.get("para", para))
	toplam_gelir = float(d.get("toplam_gelir", 0.0))
	toplam_gider = float(d.get("toplam_gider", 0.0))
	dunya_gun = int(d.get("dunya_gun", 1))
	mevduat = float(d.get("mevduat", 0.0))
	vadeli = []
	for v in d.get("vadeli", []):
		vadeli.append({"tutar": float(v["tutar"]), "ana": float(v.get("ana", v["tutar"])), "kalan": int(v["kalan"])})
	kredi_borc = float(d.get("kredi_borc", 0.0))
	kredi_taksit = float(d.get("kredi_taksit", 0.0))
	kredi_kalan = int(d.get("kredi_kalan", 0))
	kredi_faiz_bakiye = float(d.get("kredi_faiz_bakiye", 0.0))
	kredi_notu = int(d.get("kredi_notu", 600))
	kredi_gecikme = int(d.get("kredi_gecikme", 0))
	altin_gr = float(d.get("altin_gr", 0.0))
	altin_fiyat = float(d.get("altin_fiyat", 100.0))
	altin_gecmis = []
	for a in d.get("altin_gecmis", [100.0]):
		altin_gecmis.append(float(a))
	manav_acik = bool(d.get("manav_acik", false))
	var dg = d.get("dukkan_gun", {})
	if typeof(dg) == TYPE_DICTIONARY:
		for k in dg.keys():
			dukkan_gun[str(k)] = int(dg[k])
	dukkan_gun_max = int(d.get("dukkan_gun_max", 0))
	var rk = d.get("rakipler", [])
	if typeof(rk) == TYPE_ARRAY:
		# v0.6: rakipler ada göre eşlenir (yeni rakipler eklenince eski kayıt bozulmasın)
		var kayitli := {}
		for r0 in rk:
			if typeof(r0) == TYPE_DICTIONARY:
				kayitli[str(r0.get("ad", ""))] = r0
		for i in range(rakipler.size()):
			if not kayitli.has(rakipler[i]["ad"]):
				continue
			var r: Dictionary = kayitli[rakipler[i]["ad"]]
			rakipler[i]["servet"] = float(r.get("servet", rakipler[i]["servet"]))
			rakipler[i]["acildi"] = bool(r.get("acildi", rakipler[i]["acildi"]))
			rakipler[i]["kampanya"] = int(r.get("kampanya", 0))
			rakipler[i]["guc_gecici"] = float(r.get("guc_gecici", 0.0))
			rakipler[i]["gecici_gun"] = int(r.get("gecici_gun", 0))
	haberler = []
	for h in d.get("haberler", []):
		haberler.append(str(h))
	cark_son = str(d.get("cark_son", ""))
	cark_talep_gun = int(d.get("cark_talep_gun", 0))
	baslangic = str(d.get("baslangic", ""))
	oyuncu_adi = str(d.get("oyuncu_adi", "Sen")).strip_edges().substr(0, 16)
	if oyuncu_adi == "":
		oyuncu_adi = "Sen"
	var rc: Dictionary = d.get("rekorlar", {})
	for k in rekorlar.keys():
		rekorlar[k] = float(rc.get(k, rekorlar[k]))


# ------------------------------------------------------------ banka işlemleri
func kredi_limiti() -> float:
	var l := maxf(500.0, net_deger() * 0.6) * float(kredi_notu) / 600.0
	return minf(l, 20000.0)


func yatir(t: float) -> bool:
	if t <= 0.0 or para < t:
		return false
	para -= t
	mevduat += t
	return true


func cek(t: float) -> bool:
	if t <= 0.0 or mevduat < t - 0.001:
		return false
	mevduat -= t
	para += t
	return true


func vadeli_ac(t: float) -> bool:
	if t <= 0.0 or para < t:
		return false
	para -= t
	vadeli.append({"tutar": t, "ana": t, "kalan": VADELI_GUN})
	return true


func vadeli_bitir(i: int) -> bool:
	if i < 0 or i >= vadeli.size():
		return false
	var d: Dictionary = vadeli[i]
	var t := float(d["tutar"])
	if int(d["kalan"]) > 0:
		var ceza := t * 0.03
		toplam_gider += ceza
		t -= ceza
	para += t
	vadeli.remove_at(i)
	return true


func kredi_al(p: float) -> bool:
	if kredi_kalan > 0 or p <= 0.0 or p > kredi_limiti() + 0.001:
		return false
	var faiz := p * KREDI_ORAN * float(KREDI_VADE)
	kredi_borc = p + faiz
	kredi_faiz_bakiye = faiz
	kredi_kalan = KREDI_VADE
	kredi_taksit = kredi_borc / float(KREDI_VADE)
	para += p
	haber("Banka: %d TL kredi çektin. %d gün boyunca %d TL taksit ödeyeceksin." % [int(p), KREDI_VADE, int(round(kredi_taksit))])
	return true


func kredi_erken_odeme() -> float:
	return maxf(0.0, kredi_borc - kredi_faiz_bakiye * 0.5)


func kredi_ode() -> bool:
	if kredi_kalan <= 0:
		return false
	var o := kredi_erken_odeme()
	if para < o:
		return false
	para -= o
	toplam_gider += kredi_faiz_bakiye * 0.5
	kredi_borc = 0.0
	kredi_faiz_bakiye = 0.0
	kredi_kalan = 0
	kredi_notu = mini(900, kredi_notu + 15)
	haber("Banka: Krediyi erken kapattın, faizin yarısı silindi.")
	return true


func altin_al(gr: float) -> bool:
	var maliyet := gr * altin_fiyat * 1.02
	if gr <= 0.0 or para < maliyet:
		return false
	para -= maliyet
	toplam_gider += gr * altin_fiyat * 0.02
	altin_gr += gr
	return true


func altin_sat(gr: float) -> bool:
	if gr <= 0.0 or altin_gr < gr - 0.0001:
		return false
	var gelir_ := gr * altin_fiyat * 0.98
	para += gelir_
	toplam_gider += gr * altin_fiyat * 0.02
	altin_gr -= gr
	return true
