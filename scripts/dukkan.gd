extends Control
## v0.6 ortak dükkan tabanı: pastane, kafe ve diğer yeni dükkanlar bu dosyayla çalışır.
## Akış: ürüne dokun (malzeme alınır) -> makinede ilk aşamayı elle yap (dokun) -> diğer aşamalar
## kendiliğinden ilerler -> biten tepsiye dokun, vitrine al -> müşteri gelince VER.

const UI := preload("res://scripts/ui.gd")
const DVERI := preload("res://scripts/dveri.gd")
const OlaylarS := preload("res://scripts/olaylar.gd")
const SahneS := preload("res://scripts/dukkan_ciz.gd")
const MakineS := preload("res://scripts/makine_ciz.gd")
const MiniS := preload("res://scripts/minioyun.gd")
const SezonS := preload("res://scripts/sezon.gd")

const GUN_SURESI := 210.0
const KAPANIS_TOLERANS := 15.0
const KUYRUK_MAX := 4
const ALTIN := Color(0.91, 0.69, 0.29)

enum Faz { HAZIRLIK, ACIK, GUN_SONU }

var id: String = ""
var V: Dictionary = {}
var ana = null
var dunya = null
var kayit_aktif: bool = true
var ekranda: bool = false

var faz: int = Faz.HAZIRLIK
var gun: int = 1
var zaman: float = 0.0
var kapanis: bool = false
var kademe: int = 0
var itibar: float = 50.0
var yukseltmeler := {}
var calisan := {"tasiyici": false, "uretici": false, "satici": false}
var fiyat := {}
var stok := {}
var taze := {}
var slotlar: Array = []
var kuyruk: Array = []
var mevcut: Dictionary = {}
var olay: Dictionary = {}
var izinli: String = ""
var kalite := {}                  # v0.7: vitrindeki ürünlerin ortalama kalitesi (mini oyundan)
var ozel: Dictionary = {}         # v0.7: dükkana özgü günlük durum (sıcaklık, maç, hava, toplu sipariş...)
var cikanlar: Array = []          # v0.7: dükkandan çıkan müşteriler (animasyon)
var gelis: float = 1.0            # v0.7: sıradaki müşterinin tezgaha yürüyüşü (0..1)
var mini: Control
var mini_slot: int = -1
var satici_yapti: bool = false
var _yogun_ort: float = -1.0

var varis_sayac: float = 3.0
var is_sn := {"tasiyici": 0.0, "uretici": 0.0, "satici": 0.0}
var mesaj_sn: float = 0.0
var kayit_sn: float = 0.0
var ui_sn: float = 0.0

# gün istatistikleri
var g := {}

# arayüz
var oyun: Control
var sahne: Control
var para_lbl: Label
var gun_lbl: Label
var saat_lbl: Label
var saat_bar: Control
var mesaj_lbl: Label
var ozet_lbl: Label
var ver_btn: Button
var kapat_btn: Button
var urun_btn := {}
var makineler: Array = []
var slot_btn: Array = []

var modal: Control
var modal_mod: String = ""        # "sabah", "menu", "rapor", "onay"
var modal_sekme: String = "fiyat"
var m_baslik: Label
var m_alt: Label
var m_olay: Label
var m_liste: VBoxContainer
var m_scroll: ScrollContainer
var m_sekme_btn := {}
var m_ana_btn: Button
var m_ana_btn2: Button


func kur_veri(dukkan_id: String) -> void:
	id = dukkan_id
	V = DVERI.veri(id)
	for u in V["urunler"]:
		fiyat[u["id"]] = float(u["fiyat"])
		stok[u["id"]] = 0
		taze[u["id"]] = 100.0
		kalite[u["id"]] = 0.6
	_gun_sifirla()


func _ready() -> void:
	randomize()
	size = Vector2(720, 1280)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arayuz_kur()
	if kayit_aktif:
		_yukle()
	_slot_duzelt()
	oyun.visible = false
	modal.visible = false


func _kayit_yolu() -> String:
	return "user://sb_%s.json" % id


func _gun_sifirla() -> void:
	g = {"gelir": 0.0, "bahsis": 0.0, "satis": 0, "musteri": 0, "malzeme": 0.0, "atilan": 0.0,
		"yanan": 0.0, "kacan": 0, "red": 0, "kira": 0.0, "maas": 0.0, "ceza": 0.0, "ekstra": 0.0, "basi_para": 0.0}


func kurulus() -> void:
	gun = 1
	zaman = 0.0
	faz = Faz.HAZIRLIK
	kapanis = false
	_gun_sifirla()
	g["basi_para"] = dunya.para
	olay = {}
	_ozel_kur()
	_slot_duzelt()
	_kaydet()


# =====================================================================
#  HESAPLAR
# =====================================================================
func kd() -> Dictionary:
	return V["kademeler"][clampi(kademe, 0, V["kademeler"].size() - 1)]


func _etki_topla(anahtar: String) -> float:
	var t := 0.0
	for y in V["yukseltmeler"]:
		if yukseltmeler.has(y["id"]):
			t += float((y["etki"] as Dictionary).get(anahtar, 0.0))
	return t


func olay_etki(anahtar: String, varsayilan = null):
	if olay.is_empty():
		return varsayilan
	return (olay["etki"] as Dictionary).get(anahtar, varsayilan)


func slot_sayisi() -> int:
	var s := int(kd()["slot"]) + int(_etki_topla("slot")) - int(olay_etki("slot_kayip", 0))
	return clampi(s, 1, 4)


func slot_maks() -> int:
	return clampi(int(kd()["slot"]) + int(_etki_topla("slot")), 1, 4)


func hiz() -> float:
	return 1.0 + _etki_topla("hiz")


func el_tik() -> int:
	return maxi(1, int(V["el_tik"]) - int(_etki_topla("el")))


func kapasite() -> int:
	return int(V["vitrin"]) + int(_etki_topla("kap"))


func bayatlama() -> float:
	var c := 1.0
	for y in V["yukseltmeler"]:
		if yukseltmeler.has(y["id"]) and (y["etki"] as Dictionary).has("taze"):
			c *= float(y["etki"]["taze"])
	return c


func tolerans() -> float:
	return _etki_topla("tolerans")


func talep() -> float:
	var t: float = float(kd()["talep"]) * (1.0 + _etki_topla("talep") + dunya.cark_talep())
	t *= float(olay_etki("talep", 1.0))
	t *= 0.75 + itibar / 200.0
	t *= dunya.rakip_etkisi(id)
	t *= 1.0 + SezonS.bonus(id)
	t *= float(ozel.get("talep", 1.0))
	return t


# v0.7: günün saatine göre kalabalık (her dükkanın kendi yoğun saatleri; gün toplamı aynı kalır)
func saat() -> float:
	return 8.0 + 12.0 * clampf(zaman / GUN_SURESI, 0.0, 1.0)


func _yogun_ham(h: float) -> float:
	var m := 1.0
	for y in V.get("yogun", []):
		if h >= float(y[0]) and h <= float(y[1]):
			var orta := (float(y[0]) + float(y[1])) * 0.5
			var yari := maxf((float(y[1]) - float(y[0])) * 0.5, 0.1)
			var k := 1.0 - absf(h - orta) / yari
			m = maxf(m, 1.0 + (float(y[2]) * float(ozel.get("aksam", 1.0) if float(y[0]) >= 16.0 else 1.0) - 1.0) * clampf(k * 1.6, 0.0, 1.0))
	return m


func yogunluk() -> float:
	if _yogun_ort < 0.0:
		var top := 0.0
		for i in range(48):
			top += _yogun_ham(8.0 + 12.0 * float(i) / 47.0)
		_yogun_ort = top / 48.0
	return _yogun_ham(saat()) / maxf(_yogun_ort, 0.1)


func ref_fiyat(u: Dictionary) -> float:
	return float(u["fiyat"]) * float(kd()["fiyat"])


func urun(uid: String) -> Dictionary:
	for u in V["urunler"]:
		if u["id"] == uid:
			return u
	return {}


func acik_mi(u: Dictionary) -> bool:
	if int(u.get("kademe", 0)) > kademe:
		return false
	var gr := str(u.get("gerek", ""))
	return gr == "" or yukseltmeler.has(gr)


func acik_urunler() -> Array:
	var l: Array = []
	for u in V["urunler"]:
		if acik_mi(u):
			l.append(u)
	return l


func calisiyor(rol: String) -> bool:
	return bool(calisan.get(rol, false)) and izinli != rol


# v0.6.1: her çalışan her işi yapar; kendi işinde hızlı, başka işte yarı hızda
func isci_var() -> bool:
	for r in calisan.keys():
		if calisiyor(r):
			return true
	return false


func is_araligi(rol: String, temel: float) -> float:
	if calisiyor(rol):
		return temel
	if isci_var():
		return temel * 2.0
	return -1.0


# çalışanlar kasada bir günlük gider + biraz malzeme parası yoksa yeni güne başlamaz
func para_yeter() -> bool:
	return dunya.para >= float(kd()["kira"]) + float(kd()["fatura"]) + maas_toplam() + 100.0


func calisan_sayisi() -> int:
	var n := 0
	for r in calisan.keys():
		if calisan[r]:
			n += 1
	return n


func maas(rol: String) -> float:
	return float(V["calisanlar"][rol][1])


func maas_toplam() -> float:
	var t := 0.0
	for r in calisan.keys():
		if calisan[r]:
			t += maas(r)
	return t


func ise_alim_bedeli(rol: String) -> float:
	return maas(rol) * 8.0


func malzeme_bedeli(u: Dictionary) -> float:
	return float(u["malzeme"]) * float(olay_etki("alis", 1.0)) * float(ozel.get("alis", 1.0))


func stok_degeri() -> float:
	var v := 0.0
	for u in V["urunler"]:
		v += float(stok[u["id"]]) * float(u["malzeme"]) / float(u["adet"]) * float(taze[u["id"]]) / 100.0
	for y in V["yukseltmeler"]:
		if yukseltmeler.has(y["id"]):
			v += float(y["fiyat"]) * 0.5
	for i in range(1, kademe + 1):
		v += float(V["kademeler"][i]["bedel"]) * 0.5
	return v


func saat_metni() -> String:
	var dk := int(clampf(zaman / GUN_SURESI, 0.0, 1.0) * 720.0)
	return "%02d:%02d" % [8 + dk / 60, dk % 60]


func _para(x: float) -> String:
	return ana._para_metni(x)


# =====================================================================
#  ANA DÖNGÜ
# =====================================================================
func _process(delta: float) -> void:
	if faz == Faz.ACIK and (ekranda or isci_var()):
		_tik(delta)
	elif not ekranda and isci_var():
		if faz == Faz.GUN_SONU and para_yeter():
			gun_basla(true)
		elif faz == Faz.HAZIRLIK:
			dukkani_ac()
	if mesaj_sn > 0.0:
		mesaj_sn -= delta
	if ekranda:
		ui_sn -= delta
		if ui_sn <= 0.0:
			ui_sn = 0.2
			_guncelle()


func _tik(dt: float) -> void:
	if faz != Faz.ACIK:
		return
	zaman += dt
	if zaman >= GUN_SURESI and not kapanis:
		kapanis = true
		bilgi("Kapanış saati! Yeni müşteri gelmiyor.")
	if not kapanis:
		varis_sayac -= dt
		if varis_sayac <= 0.0:
			var yg := yogunluk()
			varis_sayac = float(V["aralik"]) / maxf(talep() * yg, 0.2) * randf_range(0.7, 1.3)
			var grup := 1
			if str(V.get("ozel", "")) == "ogle" and yg > 1.5:
				grup = randi_range(2, 3)          # döner: öğle saatinde grup grup gelirler
				varis_sayac *= float(grup) * 0.9
			for _k in range(grup):
				if kuyruk.size() < KUYRUK_MAX:
					_musteri_gelsin()
		_ozel_musteri()
	# sıradakiler
	if mevcut.is_empty() and not kuyruk.is_empty():
		_siradaki()
	if not mevcut.is_empty():
		mevcut["sabir"] = float(mevcut["sabir"]) - dt
		if float(mevcut["sabir"]) <= 0.0:
			g["kacan"] = int(g["kacan"]) + 1
			itibar = clampf(itibar - 2.0, 0.0, 100.0)
			bilgi("Müşteri beklemekten sıkıldı ve gitti!")
			_cik(mevcut, false)
			if ekranda and ana != null:
				ana.fx.yazi(Vector2(200, 300), "Hıh!", Color(1, 0.45, 0.35), 40)
			mevcut = {}
	for k in kuyruk:
		k["sabir"] = float(k["sabir"]) - dt * 0.4
		k["gt"] = float(k.get("gt", 0.0)) + dt
	gelis = minf(1.0, gelis + dt * 2.2)
	var j := cikanlar.size() - 1
	while j >= 0:
		cikanlar[j]["t"] = float(cikanlar[j]["t"]) + dt
		if float(cikanlar[j]["t"]) > 1.6:
			cikanlar.remove_at(j)
		j -= 1
	# makineler
	var otomatik := isci_var()
	for i in range(slotlar.size()):
		var s: Dictionary = slotlar[i]
		if str(s["urun"]) == "" or i >= slot_sayisi():
			continue
		if bool(s["bitti"]):
			s["bekle"] = float(s["bekle"]) + dt
			if float(V["yanma"]) > 0.0 and not bool(s["yandi"]) and float(s["bekle"]) > float(V["yanma"]):
				s["yandi"] = true
				bilgi("%s yandı! Tepsiye dokun, çöpe at." % urun(s["urun"])["ad"])
				if ekranda and ana != null:
					ana.fx.sars(9.0)
					ana.fx.duman(_makine_poz(i), 12)
					ana.ses.cal("yanik")
					ana.titret(70)
			continue
		var u := urun(s["urun"])
		var sure: Array = u["sure"]
		var a := int(s["asama"])
		if a == 0 and (not otomatik or i == mini_slot):
			continue                     # elle yapılacak aşama (ya da oyuncu mini oyunda)
		var sn := float(sure[a])
		if a == 0:
			sn = maxf(2.0, sn * (0.8 if calisiyor("uretici") else 1.6))
		s["ilerleme"] = float(s["ilerleme"]) + dt * hiz() / maxf(sn, 0.5)
		if float(s["ilerleme"]) >= 1.0:
			if a == 0 and float(s.get("kalite", -1.0)) < 0.0:
				s["kalite"] = 0.65 if calisiyor("uretici") else 0.5
			_asama_ilerle(s)
		elif ekranda and a > 0 and ana != null and randf() < dt * 2.0:
			ana.fx.buhar(_makine_poz(i) + Vector2(0, -60), 1)
	# bayatlama
	var c := bayatlama()
	for u in V["urunler"]:
		var uid: String = u["id"]
		if int(stok[uid]) > 0:
			taze[uid] = float(taze[uid]) - 100.0 / (float(u["raf"]) * GUN_SURESI) * c * dt
			if float(taze[uid]) <= 0.0:
				_bayat_at(u)
	# çalışanlar
	for r in is_sn.keys():
		is_sn[r] = float(is_sn[r]) - dt
	var ara := is_araligi("tasiyici", 1.2)
	if ara > 0.0 and float(is_sn["tasiyici"]) <= 0.0:
		is_sn["tasiyici"] = ara
		for i in range(mini(slotlar.size(), slot_sayisi())):
			if bool(slotlar[i]["bitti"]):
				_slot_bosalt(i, true)
				break
	ara = is_araligi("uretici", 2.0)
	if ara > 0.0 and float(is_sn["uretici"]) <= 0.0:
		is_sn["uretici"] = ara
		_usta_uretsin()
	ara = is_araligi("satici", 2.2)
	if ara > 0.0 and float(is_sn["satici"]) <= 0.0 and not mevcut.is_empty():
		is_sn["satici"] = ara
		if int(stok[mevcut["urun"]]) >= int(mevcut["adet"]):
			satici_yapti = true
			ver()
	# kapanış
	if kapanis and (zaman >= GUN_SURESI + KAPANIS_TOLERANS or (mevcut.is_empty() and kuyruk.is_empty())):
		kuyruk.clear()
		mevcut = {}
		gun_bitir()
	kayit_sn += dt
	if kayit_sn >= 20.0:
		kayit_sn = 0.0
		_kaydet()


func _bayat_at(u: Dictionary) -> void:
	var uid: String = u["id"]
	var kayip := float(stok[uid]) * float(u["malzeme"]) / float(u["adet"])
	g["atilan"] = float(g["atilan"]) + kayip
	if ekranda:
		bilgi("%d %s bayatladı, çöpe gitti (-%d TL)." % [int(stok[uid]), u["ad"], int(kayip)])
	stok[uid] = 0
	taze[uid] = 100.0
	kalite[uid] = 0.6


func _musteri_gelsin() -> void:
	var l := acik_urunler()
	if l.is_empty():
		return
	var top := 0
	var popek: Dictionary = ozel.get("pop", {})
	for u in l:
		top += int(u["pop"]) * int(popek.get(u["id"], 1))
	var r := randi() % top
	var sec: Dictionary = l[0]
	for u in l:
		r -= int(u["pop"]) * int(popek.get(u["id"], 1))
		if r < 0:
			sec = u
			break
	var smax := float(V["sabir"]) * (1.0 + _etki_topla("sabir")) * randf_range(0.85, 1.15)
	kuyruk.append({"urun": sec["id"], "adet": randi_range(1, int(V["adet_max"])), "sabir": smax, "sabir_max": smax, "tip": randi() % 6, "gt": 0.0})
	g["musteri"] = int(g["musteri"]) + 1


func _siradaki() -> void:
	while not kuyruk.is_empty():
		var m: Dictionary = kuyruk.pop_front()
		m["sabir"] = maxf(float(m["sabir"]), float(m["sabir_max"]) * 0.6)
		var u := urun(m["urun"])
		var oran := float(fiyat[m["urun"]]) / maxf(ref_fiyat(u), 0.01)
		var esik := 1.0 + tolerans()
		if oran > esik and randf() < clampf((oran - esik) * 2.5, 0.0, 1.0):
			g["red"] = int(g["red"]) + 1
			itibar = clampf(itibar - 1.0, 0.0, 100.0)
			bilgi("“%s çok pahalı!” deyip gitti." % u["ad"])
			_cik(m, false)
			continue
		mevcut = m
		gelis = 0.0
		if ekranda and ana != null:
			ana.ses.cal("kapi")
		if bool(m.get("ozel", false)) and ekranda:
			bilgi("TOPLU SİPARİŞ geldi: %d %s! Bahşişi büyük." % [int(m["adet"]), u["ad"]])
		return


func _asama_ilerle(s: Dictionary) -> void:
	var u := urun(s["urun"])
	var sure: Array = u["sure"]
	var a := int(s["asama"]) + 1
	while a < sure.size() and float(sure[a]) <= 0.0:
		a += 1
	s["ilerleme"] = 0.0
	s["tik"] = 0
	if a >= sure.size():
		s["bitti"] = true
		s["bekle"] = 0.0
		if ekranda and not calisiyor("tasiyici"):
			bilgi("%s hazır! Tepsiye dokun, vitrine al." % u["ad"])
	else:
		s["asama"] = a


func _usta_uretsin() -> void:
	var bos := -1
	for i in range(slot_sayisi()):
		if str(slotlar[i]["urun"]) == "":
			bos = i
			break
	if bos < 0:
		return
	# önce müşterinin isteyip vitrinde olmayanı yap, sonra popülerliğe göre küçük bir stok tut
	var istenen: Array = []
	if not mevcut.is_empty():
		istenen.append(mevcut)
	istenen.append_array(kuyruk)
	for m in istenen:
		var uid: String = m["urun"]
		if int(stok[uid]) + _yolda(uid) < int(m["adet"]):
			var u0 := urun(uid)
			if dunya.para >= malzeme_bedeli(u0) and int(stok[uid]) + int(u0["adet"]) <= kapasite():
				uret(uid, true)
				return
	var en: Dictionary = {}
	var en_oran := 1.0
	for u in acik_urunler():
		var hedef := maxf(1.0, float(u["adet"]) * 0.3 * float(u["pop"]))
		var oran := float(int(stok[u["id"]]) + _yolda(u["id"])) / hedef
		if oran < en_oran and int(stok[u["id"]]) + int(u["adet"]) <= kapasite() and dunya.para >= malzeme_bedeli(u):
			en_oran = oran
			en = u
	if not en.is_empty():
		uret(en["id"], true)


func _yolda(uid: String) -> int:
	var n := 0
	for s in slotlar:
		if s["urun"] == uid and not bool(s["yandi"]):
			n += int(urun(uid)["adet"])
	return n


# =====================================================================
#  OYUNCU EYLEMLERİ
# =====================================================================
func uret(uid: String, usta: bool = false) -> void:
	if faz != Faz.ACIK:
		return
	var u := urun(uid)
	if u.is_empty() or not acik_mi(u):
		return
	var bos := -1
	for i in range(slot_sayisi()):
		if str(slotlar[i]["urun"]) == "":
			bos = i
			break
	if bos < 0:
		if not usta:
			bilgi("Bütün %s dolu. Biten tepsiyi boşalt ya da yükseltme al." % str(V["makine"]).to_lower())
		return
	var b := malzeme_bedeli(u)
	if dunya.para < b:
		if not usta:
			bilgi("Malzeme için %s lazım." % _para(b))
		return
	dunya.gider(b)
	g["malzeme"] = float(g["malzeme"]) + b
	slotlar[bos] = {"urun": uid, "asama": 0, "ilerleme": 0.0, "tik": 0, "bitti": false, "bekle": 0.0, "yandi": false, "kalite": -1.0}
	if not usta and ekranda and ana != null:
		ana.fx.ikon_uc(urun_btn[uid].global_position + urun_btn[uid].size * 0.5, _makine_poz(bos), u["sekil"], u["renk"], 0.4)
	if not usta:
		bilgi("%s başladı: %s" % [u["ad"], ("makineye dokun: " + str(MiniS.BILGI[str(V["mini"])][0]).to_lower() + "!") if not isci_var() else "çalışanın hallediyor (dokunup kendin de yapabilirsin)."])
	_guncelle()


func slot_dokun(i: int) -> void:
	if i >= slotlar.size() or i >= slot_sayisi() or faz != Faz.ACIK:
		return
	var s: Dictionary = slotlar[i]
	if str(s["urun"]) == "":
		bilgi("Boş. Üretmek için yukarıdan bir ürüne dokun.")
		return
	if bool(s["bitti"]):
		_slot_bosalt(i, false)
	elif int(s["asama"]) == 0:
		_mini_ac(i)
	else:
		bilgi("%s sürüyor, bekle..." % V["asamalar"][int(s["asama"])])
	_guncelle()


func _slot_bosalt(i: int, isci: bool) -> void:
	var s: Dictionary = slotlar[i]
	var u := urun(s["urun"])
	if bool(s["yandi"]):
		g["yanan"] = float(g["yanan"]) + float(u["malzeme"])
		bilgi("Yanan %s çöpe atıldı." % u["ad"])
		if ekranda and ana != null:
			ana.fx.duman(_makine_poz(i), 6)
	else:
		var uid: String = u["id"]
		var n := int(u["adet"])
		if int(stok[uid]) + n > kapasite():
			if not isci:
				bilgi("Vitrinde %s için yer yok! Önce sat." % u["ad"])
			return
		var kl := float(s.get("kalite", -1.0))
		if kl < 0.0:
			kl = 0.55
		taze[uid] = (float(stok[uid]) * float(taze[uid]) + float(n) * 100.0) / float(int(stok[uid]) + n)
		kalite[uid] = (float(stok[uid]) * float(kalite.get(uid, 0.6)) + float(n) * kl) / float(int(stok[uid]) + n)
		stok[uid] = int(stok[uid]) + n
		if not isci:
			bilgi("%d %s vitrine kondu%s" % [n, u["ad"], " · kalite: MÜKEMMEL!" if kl >= 0.9 else "."])
		if ekranda and ana != null:
			ana.fx.ikon_uc(_makine_poz(i), Vector2(380 + randf_range(0, 260), 470), u["sekil"], u["renk"], 0.5)
	slotlar[i] = _bos_slot()


func ver() -> void:
	if mevcut.is_empty() or faz != Faz.ACIK:
		return
	var uid: String = mevcut["urun"]
	var u := urun(uid)
	var n := int(mevcut["adet"])
	if int(stok[uid]) < n:
		bilgi("Vitrinde %d %s yok! Üretmen lazım." % [n, u["ad"]])
		return
	var tz := float(taze[uid])
	var kl := float(kalite.get(uid, 0.6))
	var tutar := float(n) * float(fiyat[uid])
	stok[uid] = int(stok[uid]) - n
	if int(stok[uid]) <= 0:
		taze[uid] = 100.0
		kalite[uid] = 0.6
	dunya.gelir(tutar)
	g["gelir"] = float(g["gelir"]) + tutar
	g["satis"] = int(g["satis"]) + n
	var soz := "Afiyet olsun!"
	var mutlu := true
	var bahsis := 0.0
	# v0.7: tazelik + mini oyun kalitesi bahşişi ve itibarı belirler (kafede kalite iki kat önemli)
	var kk := 2.0 if id == "kafe" else 1.0
	if bool(mevcut.get("ozel", false)):
		bahsis = maxf(1.0, roundf(tutar * (0.15 + 0.15 * kl)))
		itibar = clampf(itibar + 4.0, 0.0, 100.0)
		soz = "Toplu sipariş tamam! %d TL bahşiş." % int(bahsis)
	elif tz >= 75.0:
		itibar = clampf(itibar + 0.5 + kl, 0.0, 100.0)
		if randf() < clampf(0.08 + 0.32 * kl * kk, 0.0, 0.8):
			bahsis = maxf(1.0, roundf(tutar * (0.05 + 0.10 * kl)))
			soz = ("Muhteşem olmuş! " if kl >= 0.9 else "Taptaze! ") + "%d TL bahşiş bıraktı." % int(bahsis)
		elif kl >= 0.9:
			soz = "Ellerine sağlık, mükemmel!"
	elif tz < 35.0 or kl < 0.3:
		itibar = clampf(itibar - 1.5, 0.0, 100.0)
		soz = "Bu biraz bayat olmuş..." if tz < 35.0 else "Pek beğenmedim..."
		mutlu = false
	if bahsis > 0.0:
		dunya.gelir(bahsis)
		g["bahsis"] = float(g["bahsis"]) + bahsis
		if ana != null:
			ana.ilerleme.olay("bahsis")
	bilgi("+%s · %s" % [_para(tutar), soz])
	_cik(mevcut, mutlu)
	if ana != null:
		var oyuncu := ekranda and not satici_yapti
		ana.satis_bildir(id, n, tutar, oyuncu, Vector2(200, 420) if ekranda else Vector2(-1, -1))
		if ekranda:
			if not oyuncu:
				ana.fx.para_uc(Vector2(200, 420), 3)
			if bahsis > 0.0:
				ana.fx.yazi(Vector2(200, 330), "+%d bahşiş" % int(bahsis), Color(0.5, 1, 0.5), 28)
				ana.fx.patlat(Vector2(200, 380), Color(1, 0.9, 0.4), 12, "yildiz", 220.0, 8.0)
	satici_yapti = false
	mevcut = {}
	dunya.rekor("toplam_musteri", float(dunya.rekorlar.get("toplam_musteri", 0.0)) + 1.0)
	_guncelle()


func bilgi(m: String) -> void:
	if mesaj_lbl != null:
		mesaj_lbl.text = m
	mesaj_sn = 4.0



# =====================================================================
#  v0.7 DÜKKANA ÖZGÜ GÜNLÜK DURUM, TOPLU SİPARİŞ, MİNİ OYUN
# =====================================================================
func _ozel_kur() -> void:
	ozel = {}
	_yogun_ort = -1.0
	var sz := SezonS.sezon_id()
	match str(V.get("ozel", "")):
		"toplu":
			if randf() < 0.6:
				ozel = {"ad": "Toplu sipariş var", "aciklama": "Bugün bir ofis toplu sipariş verecek. Yetiştirirsen büyük bahşiş!", "toplu": _toplu_kur(10.0, 15.0, 8, 12, "")}
		"ogle":
			ozel = {"ad": "Öğle kalabalığı", "aciklama": "11:30-14:00 arası müşteriler grup grup gelir, sabırları azdır."}
			if randf() < 0.35:
				ozel["ad"] = "İnşaat ekibi sipariş verdi"
				ozel["aciklama"] = "Öğlen bir inşaat ekibi toplu dürüm isteyecek!"
				ozel["toplu"] = _toplu_kur(12.0, 13.5, 6, 10, "tavukdurum")
		"kafe":
			var r := randf()
			if r < 0.2:
				ozel = {"ad": "Kahve Festivali", "aciklama": "Mahallede kahve festivali: müşteri +%30.", "talep": 1.3}
			elif r < 0.4:
				ozel = {"ad": "Yağmurlu gün", "aciklama": "Herkes içeride sıcak bir kahve içmek istiyor: müşteri +%15.", "talep": 1.15}
		"sicaklik":
			var taban: float = {"kis": 7.0, "bahar": 18.0, "yaz": 31.0, "guz": 17.0}[sz]
			var T := roundf(taban + randf_range(-5.0, 5.0))
			var tl := clampf(0.95 + (T - 16.0) * 0.015, 0.75, 1.35)
			ozel = {"ad": "Hava %d°C" % int(T), "aciklama": ("Sıcak gün! Dondurma kuyruğu uzun." if T >= 26.0 else ("Serin gün, müşteri az." if T <= 10.0 else "Ilık bir gün.")), "talep": tl, "sicaklik": T}
		"mac":
			if randf() < 0.25:
				ozel = {"ad": "Akşam derbi var!", "aciklama": "17:00'den sonra çekirdek ve leblebi kapış kapış gider.", "aksam": 1.6, "pop": {"cekirdek": 3, "leblebi": 3}}
		"ozelgun":
			var og := SezonS.ozel_gun()
			if not og.is_empty() and float((og["bonus"] as Dictionary).get("cicek", 0.0)) > 0.0:
				ozel = {"ad": str(og["ad"]), "aciklama": "Bugün herkes buket ve aranjman alıyor!", "pop": {"buket": 3, "aranjman": 3, "gul": 2}}
			elif randf() < 0.18:
				ozel = {"ad": "Mahallede düğün var", "aciklama": "Düğün evi buket siparişi verecek, müşteri +%40.", "talep": 1.4, "pop": {"buket": 3, "aranjman": 3},
					"toplu": _toplu_kur(11.0, 16.0, 4, 6, "buket")}
		"hava":
			var r2 := randf()
			if r2 < 0.12:
				ozel = {"ad": "Fırtına", "aciklama": "Balıkçılar denize çıkamadı: malzeme %40 pahalı, müşteri az.", "alis": 1.4, "talep": 0.85}
			elif r2 < 0.30:
				ozel = {"ad": "Bereketli av", "aciklama": "Balık bol: malzeme %25 ucuz!", "alis": 0.75, "talep": 1.05}


func _toplu_kur(h1: float, h2: float, a1: int, a2: int, uid: String) -> Dictionary:
	if uid == "" or not acik_mi(urun(uid)):
		var en: Dictionary = {}
		for u in acik_urunler():
			if en.is_empty() or int(u["pop"]) > int(en["pop"]):
				en = u
		uid = str(en.get("id", ""))
	return {"saat": randf_range(h1, h2), "adet": randi_range(a1, a2), "urun": uid, "geldi": false}


func _ozel_musteri() -> void:
	if not ozel.has("toplu"):
		return
	var tp: Dictionary = ozel["toplu"]
	if bool(tp["geldi"]) or saat() < float(tp["saat"]) or str(tp["urun"]) == "" or kapanis:
		return
	tp["geldi"] = true
	var smax := float(V["sabir"]) * 3.0
	kuyruk.push_front({"urun": str(tp["urun"]), "adet": int(tp["adet"]), "sabir": smax, "sabir_max": smax, "tip": randi() % 6, "gt": 0.0, "ozel": true})
	if ekranda and ana != null:
		ana.fx.toast("TOPLU SİPARİŞ!", "%d %s isteniyor. Bahşişi büyük!" % [int(tp["adet"]), urun(str(tp["urun"]))["ad"]], Color(0.55, 0.85, 1.0), "★")


func _cik(m: Dictionary, mutlu: bool) -> void:
	if m.is_empty():
		return
	cikanlar.append({"tip": int(m.get("tip", 0)), "mutlu": mutlu, "t": 0.0, "urun": str(m.get("urun", ""))})
	while cikanlar.size() > 6:
		cikanlar.pop_front()


func _makine_poz(i: int) -> Vector2:
	return Vector2(12.0 + i * 176.0 + 84.0, 880.0)


func _mini_ac(i: int) -> void:
	if mini == null or mini.visible or ana == null:
		return
	mini_slot = i
	var u := urun(str(slotlar[i]["urun"]))
	mini.baslat(str(V.get("mini", "ritim")), u, el_tik())
	ana.titret(15)


func _mini_bitti(k: float) -> void:
	var i := mini_slot
	mini_slot = -1
	if i < 0 or i >= slotlar.size():
		return
	var s: Dictionary = slotlar[i]
	if str(s["urun"]) == "" or bool(s["bitti"]) or int(s["asama"]) != 0:
		return
	s["kalite"] = k
	_asama_ilerle(s)
	if ana != null:
		ana.ilerleme.olay("mini", {"dukkan": id, "kalite": k})
	_guncelle()


func _mini_vazgec() -> void:
	mini_slot = -1


func _mini_kapat() -> void:
	if mini != null and mini.visible:
		mini.visible = false
	mini_slot = -1


# =====================================================================
#  GÜN AKIŞI
# =====================================================================
func gun_bitir() -> void:
	_mini_kapat()
	faz = Faz.GUN_SONU
	kapanis = false
	var kira := float(kd()["kira"]) + float(kd()["fatura"])
	dunya.gider(kira)
	g["kira"] = kira
	var m := maas_toplam()
	dunya.gider(m)
	g["maas"] = m
	# gece bayatlaması (yarım gün)
	var c := bayatlama()
	for u in V["urunler"]:
		var uid: String = u["id"]
		if int(stok[uid]) > 0:
			taze[uid] = float(taze[uid]) - 50.0 / float(u["raf"]) * c
			if float(taze[uid]) <= 0.0:
				_bayat_at(u)
	var net := float(g["gelir"]) + float(g["bahsis"]) + float(g["ekstra"]) - float(g["malzeme"]) - kira - m - float(g["ceza"])
	dunya.rekor("en_iyi_gun", net)
	dunya.rekor("en_cok_satis", float(g["satis"]))
	if ana != null:
		ana.gun_gecti(id)
	if not ekranda and isci_var() and para_yeter():
		gun_basla(true)
	elif ekranda:
		_modal_ac("rapor")
	_kaydet()


func gun_basla(otomatik: bool = false) -> void:
	gun += 1
	zaman = 0.0
	kapanis = false
	_gun_sifirla()
	g["basi_para"] = dunya.para
	izinli = ""
	cikanlar.clear()
	_ozel_kur()
	olay = ana.olay_cek(id) if ana != null else {}
	if not olay.is_empty():
		var e: Dictionary = olay["etki"]
		if e.has("para_kayip"):
			g["ceza"] = dunya.gider_sinirli(float(e["para_kayip"]))
		if e.has("para_kazanc"):
			dunya.gelir(float(e["para_kazanc"]))
			g["ekstra"] = float(e["para_kazanc"])
		if e.has("itibar"):
			itibar = clampf(itibar + float(e["itibar"]), 0.0, 100.0)
		if e.has("calisan_yok"):
			var l: Array = []
			for r in calisan.keys():
				if calisan[r]:
					l.append(r)
			if l.size() >= 2:           # tek çalışan izne çıkmaz, dükkan durmasın
				izinli = l.pick_random()
	varis_sayac = 3.0
	if otomatik:
		faz = Faz.ACIK
	else:
		faz = Faz.HAZIRLIK
		_modal_ac("sabah")
	_kaydet()


func dukkani_ac() -> void:
	if faz == Faz.HAZIRLIK:
		faz = Faz.ACIK
		varis_sayac = 2.0
		bilgi("Dükkan açıldı! Bir ürüne dokunup üretime başla.")
	_modal_kapat()


func hub_durum() -> Array:
	match faz:
		Faz.HAZIRLIK:
			return ["Gün %d · Sabah hazırlığı\nDükkan henüz açılmadı" % gun, UI.SARI]
		Faz.GUN_SONU:
			if isci_var() and not para_yeter():
				return ["Gün %d bitti · Kasada para az\nÇalışanlar yeni güne başlamadı" % gun, UI.KIRMIZI]
			return ["Gün %d bitti · Rapor seni bekliyor" % gun, UI.SARI]
	var s := "Gün %d · %s · %s" % [gun, saat_metni(), str(kd()["ad"])]
	if isci_var():
		return [s + "\n%d çalışan işbaşında, para geliyor" % calisan_sayisi(), UI.YESIL]
	return [s + "\nÇalışan yok: sen yokken dükkan durur", UI.SARI]


# =====================================================================
#  GEZİNME
# =====================================================================
func _dukkana_gir() -> void:
	ekranda = true
	oyun.visible = true
	_slot_duzelt()
	if faz == Faz.HAZIRLIK:
		_modal_ac("sabah")
	elif faz == Faz.GUN_SONU:
		_modal_ac("rapor")
	else:
		_modal_kapat()
	_guncelle()


func _ana_sayfaya_don() -> void:
	_mini_kapat()
	ekranda = false
	oyun.visible = false
	modal.visible = false
	_kaydet()
	if ana != null:
		ana.hub_goster()


# =====================================================================
#  ARAYÜZ
# =====================================================================
func _arayuz_kur() -> void:
	oyun = Control.new()
	oyun.size = Vector2(720, 1280)
	oyun.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(oyun)

	sahne = SahneS.new()
	sahne.dukkan = self
	sahne.position = Vector2.ZERO
	sahne.size = Vector2(720, 1280)
	sahne.mouse_filter = Control.MOUSE_FILTER_IGNORE
	oyun.add_child(sahne)

	var ab := UI.buton(oyun, "◀ ANA\nMENÜ", Rect2(12, 12, 168, 76), Color(0.45, 0.30, 0.18), 22)
	ab.pressed.connect(_ana_sayfaya_don)
	UI.panel(oyun, Rect2(186, 14, 140, 72), Color(0.07, 0.04, 0.03), ALTIN)
	para_lbl = UI.etiket(oyun, "", 22, UI.GOLD, Rect2(186, 14, 140, 72))
	UI.panel(oyun, Rect2(332, 14, 148, 72), Color(0.07, 0.04, 0.03), ALTIN)
	gun_lbl = UI.etiket(oyun, "", 16, Color(0.80, 0.72, 0.60), Rect2(332, 17, 148, 22))
	saat_lbl = UI.etiket(oyun, "", 30, UI.GOLD, Rect2(332, 34, 148, 38))
	saat_bar = UI.bar(oyun, Rect2(344, 74, 124, 7), Color(0.97, 0.72, 0.25))
	var mb := UI.buton(oyun, "MENÜ\nfiyat · mağaza", Rect2(486, 12, 222, 76), Color(0.30, 0.50, 0.30), 20)
	mb.pressed.connect(_modal_ac.bind("menu"))

	# ürün düğmeleri (4 sütun x 3 satır)
	UI.etiket(oyun, "ÜRET: ürüne dokun, malzemesi alınır", 17, UI.SOLUK, Rect2(12, 538, 696, 24), HORIZONTAL_ALIGNMENT_LEFT)
	var i := 0
	for u in V["urunler"]:
		var x := 12.0 + float(i % 4) * 176.0
		var y := 564.0 + float(i / 4) * 74.0
		var b := UI.buton(oyun, "", Rect2(x, y, 168, 68), Color(0.42, 0.28, 0.18), 15)
		b.pressed.connect(uret.bind(u["id"]))
		urun_btn[u["id"]] = b
		i += 1

	# makineler
	for k in range(4):
		var m := MakineS.new()
		m.dukkan = self
		m.indeks = k
		m.position = Vector2(12.0 + k * 176.0, 790)
		m.size = Vector2(168, 226)
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		oyun.add_child(m)
		makineler.append(m)
		var sb := Button.new()
		sb.flat = true
		sb.focus_mode = Control.FOCUS_NONE
		sb.position = m.position
		sb.size = m.size
		sb.pressed.connect(slot_dokun.bind(k))
		oyun.add_child(sb)
		slot_btn.append(sb)

	UI.panel(oyun, Rect2(12, 1024, 696, 118), Color(0.08, 0.05, 0.04, 0.88), Color(0.50, 0.38, 0.22), 18)
	mesaj_lbl = UI.etiket(oyun, "", 22, UI.KREM, Rect2(24, 1028, 672, 62))
	ozet_lbl = UI.etiket(oyun, "", 17, UI.SOLUK, Rect2(24, 1090, 672, 46))
	ver_btn = UI.buton(oyun, "VER", Rect2(12, 1152, 520, 104), Color(0.25, 0.62, 0.30), 34)
	ver_btn.pressed.connect(ver)
	kapat_btn = UI.buton(oyun, "GÜNÜ\nBİTİR", Rect2(542, 1152, 166, 104), Color(0.55, 0.20, 0.18), 20)
	kapat_btn.pressed.connect(_modal_ac.bind("onay"))

	mini = MiniS.new()
	mini.position = Vector2(0, 536)
	oyun.add_child(mini)
	mini.kur(ana)
	mini.bitti.connect(_mini_bitti)
	mini.vazgecti.connect(_mini_vazgec)

	_modal_kur()


func _modal_kur() -> void:
	modal = Control.new()
	modal.size = Vector2(720, 1280)
	modal.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(modal)
	var kr := ColorRect.new()
	kr.color = Color(0.04, 0.02, 0.02, 0.85)
	kr.size = Vector2(720, 1280)
	kr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modal.add_child(kr)
	UI.panel(modal, Rect2(20, 40, 680, 1220), Color(0.13, 0.08, 0.06), UI.GOLD, 28)
	m_baslik = UI.etiket(modal, "", 34, UI.GOLD, Rect2(30, 50, 660, 50))
	m_alt = UI.etiket(modal, "", 22, UI.KREM, Rect2(30, 100, 660, 34))
	var sek := [["fiyat", "FİYAT"], ["magaza", "MAĞAZA"], ["calisan", "ÇALIŞAN"]]
	for j in range(3):
		var b := UI.buton(modal, sek[j][1], Rect2(40 + j * 216, 142, 204, 54), Color(0.30, 0.22, 0.16), 22)
		b.pressed.connect(_sekme.bind(sek[j][0]))
		m_sekme_btn[sek[j][0]] = b
	m_olay = UI.etiket(modal, "", 19, UI.SARI, Rect2(40, 202, 640, 58))
	m_scroll = ScrollContainer.new()
	m_scroll.position = Vector2(36, 264)
	m_scroll.size = Vector2(648, 846)
	m_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	modal.add_child(m_scroll)
	m_liste = VBoxContainer.new()
	m_liste.add_theme_constant_override("separation", 10)
	m_liste.custom_minimum_size = Vector2(640, 0)
	m_scroll.add_child(m_liste)
	m_ana_btn = UI.buton(modal, "◀ ANA MENÜ", Rect2(36, 1124, 260, 112), Color(0.45, 0.30, 0.18), 26)
	m_ana_btn.pressed.connect(_ana_sayfaya_don)
	m_ana_btn2 = UI.buton(modal, "", Rect2(308, 1124, 376, 112), Color(0.78, 0.22, 0.16), 28)
	m_ana_btn2.pressed.connect(_modal_ana)


func _modal_ac(mod: String) -> void:
	if mod == "onay" and (faz != Faz.ACIK or kapanis):
		return
	modal_mod = mod
	modal.visible = true
	m_scroll.scroll_vertical = 0
	_modal_yenile()


func _modal_kapat() -> void:
	modal_mod = ""
	modal.visible = false


func _sekme(s: String) -> void:
	modal_sekme = s
	_modal_yenile()


func _modal_ana() -> void:
	match modal_mod:
		"sabah":
			dukkani_ac()
		"menu":
			_modal_kapat()
		"rapor":
			gun_basla(false)
		"onay":
			kapanis = true
			zaman = maxf(zaman, GUN_SURESI)
			kuyruk.clear()
			mevcut = {}
			_modal_kapat()
			gun_bitir()


func _modal_yenile() -> void:
	for c in m_liste.get_children():
		m_liste.remove_child(c)
		c.queue_free()
	var sekmeli := modal_mod == "sabah" or modal_mod == "menu"
	for k in m_sekme_btn.keys():
		m_sekme_btn[k].visible = sekmeli
		UI.renk_ayarla(m_sekme_btn[k], Color(0.78, 0.55, 0.15) if k == modal_sekme else Color(0.30, 0.22, 0.16))
	m_alt.text = "Kasa: %s · İtibar: %d/100" % [_para(dunya.para), int(itibar)]
	m_olay.text = ""
	match modal_mod:
		"sabah":
			m_baslik.text = "%s · GÜN %d" % [str(V["kisa"]).to_upper(), gun]
			m_ana_btn2.text = "DÜKKANI AÇ"
			if not olay.is_empty():
				m_olay.text = "BUGÜN: %s — %s" % [olay["ad"], olay["aciklama"]]
			elif not ozel.is_empty():
				m_olay.text = "BUGÜN: %s — %s" % [ozel["ad"], ozel.get("aciklama", "")]
			else:
				m_olay.text = str(V.get("oynanis", V["aciklama"]))
			_sekme_icerik()
		"menu":
			m_baslik.text = str(V["ad"]).to_upper()
			m_ana_btn2.text = "DEVAM ET"
			m_olay.text = str(kd()["ad"]) + (" · Bugün: " + str(olay["ad"]) if not olay.is_empty() else "") + (" · " + str(ozel["ad"]) if not ozel.is_empty() else "")
			_sekme_icerik()
		"rapor":
			m_baslik.text = "GÜN %d BİTTİ" % gun
			m_ana_btn2.text = "YENİ GÜN"
			_rapor()
		"onay":
			m_baslik.text = "GÜNÜ BİTİR?"
			m_ana_btn2.text = "EVET, KAPAT"
			m_olay.text = "Dükkanı erken kapatırsan sıradaki müşteriler gider, gün raporu açılır."
			var k := _kart(120, "Emin misin?", "Vazgeçmek için ANA MENÜ'ye değil, aşağıdaki VAZGEÇ'e dokun.", "")
			var vz := UI.buton(k, "VAZGEÇ", Rect2(420, 30, 200, 70), Color(0.30, 0.45, 0.30), 22)
			vz.pressed.connect(_modal_kapat)


func _kart(h: float, baslik: String, aciklama: String, ek: String, ek_renk: Color = UI.SARI) -> Panel:
	var k := UI.panel(m_liste, Rect2(0, 0, 640, h), Color(0.20, 0.12, 0.08, 0.96), Color(0.55, 0.38, 0.20), 18)
	k.custom_minimum_size = Vector2(640, h)
	UI.etiket(k, baslik, 24, UI.GOLD, Rect2(14, 6, 400, 34), HORIZONTAL_ALIGNMENT_LEFT)
	if aciklama != "":
		UI.etiket(k, aciklama, 17, UI.KREM, Rect2(14, 40, 400, h - 76), HORIZONTAL_ALIGNMENT_LEFT)
	if ek != "":
		UI.etiket(k, ek, 18, ek_renk, Rect2(14, h - 38, 610, 32), HORIZONTAL_ALIGNMENT_LEFT)
	return k


func _sekme_icerik() -> void:
	match modal_sekme:
		"fiyat":
			_fiyat_sekmesi()
		"magaza":
			_magaza_sekmesi()
		"calisan":
			_calisan_sekmesi()


func _fiyat_sekmesi() -> void:
	for u in V["urunler"]:
		var uid: String = u["id"]
		var acik := acik_mi(u)
		var birim := float(u["malzeme"]) / float(u["adet"])
		var ref := ref_fiyat(u)
		var asm: Array = []
		for j in range(u["sure"].size()):
			if float(u["sure"][j]) > 0.0:
				asm.append(V["asamalar"][j])
		var acik_metin := "Maliyet %s/adet · Önerilen %s\n%s · %d adet/parti · Raf ömrü %s" % [
			_para(birim), _para(ref), " → ".join(asm), int(u["adet"]), _raf_metni(float(u["raf"]))]
		var ek := "Vitrin: %d (tazelik %%%d)" % [int(stok[uid]), int(taze[uid])]
		if not acik:
			ek = "KİLİTLİ: " + (("%s gerekir" % V["kademeler"][int(u.get("kademe", 0))]["ad"]) if int(u.get("kademe", 0)) > kademe else "Mağazadan açılır")
		var k := _kart(150, "%s · %s" % [u["ad"], _para(float(fiyat[uid]))], acik_metin, ek, UI.YESIL if acik else UI.SOLUK)
		var adim := maxf(1.0, round(ref * 0.05))
		var e := UI.buton(k, "−", Rect2(430, 34, 90, 64), Color(0.55, 0.25, 0.20), 34)
		e.pressed.connect(_fiyat_degis.bind(uid, -adim))
		var a := UI.buton(k, "+", Rect2(530, 34, 90, 64), Color(0.30, 0.55, 0.30), 34)
		a.pressed.connect(_fiyat_degis.bind(uid, adim))
	_kart(96, "Fiyat ipucu", "Önerilenin üstüne çıkarsan bazı müşteriler “çok pahalı” deyip gider. Yükseltmeler toleransı artırır.", "")


func _raf_metni(r: float) -> String:
	if r < 1.0:
		return "gün içinde (%d sa)" % int(round(r * 12.0))
	return "%d gün" % int(r)


func _fiyat_degis(uid: String, d: float) -> void:
	var u := urun(uid)
	fiyat[uid] = clampf(float(fiyat[uid]) + d, 1.0, ref_fiyat(u) * 3.0)
	_modal_yenile()


func _magaza_sekmesi() -> void:
	var kl: Array = V["kademeler"]
	if kl.size() > 1:
		for j in range(kl.size()):
			var kk: Dictionary = kl[j]
			var aciklama := "%d makine · müşteri x%.2f · fiyatlar x%.2f · günlük kira+fatura %s" % [int(kk["slot"]), float(kk["talep"]), float(kk["fiyat"]), _para(float(kk["kira"]) + float(kk["fatura"]))]
			var k := _kart(140, "%d. %s" % [j + 1, kk["ad"]], aciklama, "", UI.SARI)
			if j <= kademe:
				UI.etiket(k, "SAHİPSİN" if j < kademe else "ŞU AN BURADASIN", 20, UI.YESIL, Rect2(430, 40, 190, 60))
			elif j == kademe + 1:
				var b := UI.buton(k, "BÜYÜT\n%s" % _para(float(kk["bedel"])), Rect2(430, 30, 190, 80), Color(0.78, 0.22, 0.16), 22)
				b.disabled = dunya.para < float(kk["bedel"])
				b.pressed.connect(_kademe_al)
			else:
				UI.etiket(k, "Önce bir önceki", 18, UI.SOLUK, Rect2(430, 40, 190, 60))
	for y in V["yukseltmeler"]:
		var k2 := _kart(130, y["ad"], y["aciklama"], "")
		if yukseltmeler.has(y["id"]):
			UI.etiket(k2, "SAHİPSİN", 22, UI.YESIL, Rect2(430, 30, 190, 70))
		elif int(y.get("kademe", 0)) > kademe:
			UI.etiket(k2, "%s gerekir" % V["kademeler"][int(y["kademe"])]["ad"], 17, UI.SOLUK, Rect2(430, 20, 190, 90))
		else:
			var b2 := UI.buton(k2, "SATIN AL\n%s" % _para(float(y["fiyat"])), Rect2(430, 26, 190, 78), Color(0.78, 0.22, 0.16), 21)
			b2.disabled = dunya.para < float(y["fiyat"])
			b2.pressed.connect(_yukseltme_al.bind(y["id"]))


func _kademe_al() -> void:
	if kademe + 1 >= V["kademeler"].size():
		return
	var kk: Dictionary = V["kademeler"][kademe + 1]
	if dunya.para < float(kk["bedel"]):
		return
	dunya.gider(float(kk["bedel"]))
	kademe += 1
	_slot_duzelt()
	dunya.haber("%s büyüdü: artık %s!" % [V["ad"], kk["ad"]])
	_kaydet()
	_modal_yenile()


func _yukseltme_al(yid: String) -> void:
	for y in V["yukseltmeler"]:
		if y["id"] == yid and not yukseltmeler.has(yid) and dunya.para >= float(y["fiyat"]):
			dunya.gider(float(y["fiyat"]))
			yukseltmeler[yid] = true
			_slot_duzelt()
			_kaydet()
	_modal_yenile()


func _calisan_sekmesi() -> void:
	for r in ["tasiyici", "uretici", "satici"]:
		var ad: String = V["calisanlar"][r][0]
		var k := _kart(140, ad, DVERI.ROL_ACIKLAMA[r], "Maaş: %s / gün%s" % [_para(maas(r)), " · bugün izinli" if izinli == r else ""])
		if calisan[r]:
			var b := UI.buton(k, "İŞTEN ÇIKAR", Rect2(430, 34, 190, 66), Color(0.45, 0.38, 0.40), 19)
			b.pressed.connect(_calisan_islem.bind(r, false))
		else:
			var b2 := UI.buton(k, "İŞE AL\n%s" % _para(ise_alim_bedeli(r)), Rect2(430, 30, 190, 74), Color(0.78, 0.22, 0.16), 20)
			b2.disabled = dunya.para < ise_alim_bedeli(r)
			b2.pressed.connect(_calisan_islem.bind(r, true))
	_kart(110, "Dükkanı çalışanlara bırak", "Tek bir çalışan bile her işi yapar (kendi işinde hızlı, diğerlerinde yarı hızda). Çalışanın varsa sen ana menüdeyken dükkan gün gün çalışır, para getirir.", "")


func _calisan_islem(r: String, al: bool) -> void:
	if al:
		var b := ise_alim_bedeli(r)
		if calisan[r] or dunya.para < b:
			return
		dunya.gider(b)
		calisan[r] = true
	else:
		calisan[r] = false
	_kaydet()
	_modal_yenile()


func _rapor() -> void:
	var gelir := float(g["gelir"]) + float(g["bahsis"]) + float(g["ekstra"])
	var gider := float(g["malzeme"]) + float(g["kira"]) + float(g["maas"]) + float(g["ceza"])
	var net := gelir - gider
	_kart(180, "Gelir: %s" % _para(gelir), "Satış %s · Bahşiş %s · Diğer %s\n%d ürün satıldı · %d müşteri geldi" % [
		_para(float(g["gelir"])), _para(float(g["bahsis"])), _para(float(g["ekstra"])), int(g["satis"]), int(g["musteri"])], "", UI.YESIL)
	_kart(180, "Gider: %s" % _para(gider), "Malzeme %s · Kira+fatura %s\nMaaşlar %s · Ceza %s" % [
		_para(float(g["malzeme"])), _para(float(g["kira"])), _para(float(g["maas"])), _para(float(g["ceza"]))], "", UI.KIRMIZI)
	var nk := _kart(150, "", "Kasa şimdi %s" % _para(dunya.para), "", UI.YESIL if net >= 0.0 else UI.KIRMIZI)
	var net_lbl := UI.etiket(nk, "NET: 0 TL", 34, UI.YESIL if net >= 0.0 else UI.KIRMIZI, Rect2(14, 4, 420, 44), HORIZONTAL_ALIGNMENT_LEFT)
	var yil := 1 + int(net > 0.0) + int(int(g["kacan"]) <= 2) + int(float(g["bahsis"]) > 0.0) + int(int(g["satis"]) >= 20)
	var yl := UI.etiket(nk, "", 44, Color(1, 0.85, 0.25), Rect2(380, 40, 250, 60), HORIZONTAL_ALIGNMENT_RIGHT)
	var tw := nk.create_tween()
	tw.tween_method(func(v: float): net_lbl.text = "NET: %s" % _para(v), 0.0, net, 1.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for k in range(yil):
		tw.tween_callback(func():
			yl.text = "★".repeat(k + 1) + "☆".repeat(5 - k - 1)
			if ana != null:
				ana.fx.patlat(Vector2(560 - (4 - k) * 30, 560), Color(1, 0.85, 0.25), 10, "yildiz", 200.0, 8.0))
		tw.tween_interval(0.15)
	if ana != null and net > 0.0 and yil >= 4:
		tw.tween_callback(func(): ana.fx.konfeti(Vector2(360, 500), 90))
	var kayip := "Bayatlayıp atılan: %s · Yanan: %s" % [_para(float(g["atilan"])), _para(float(g["yanan"]))]
	_kart(150, "Kayıplar", "%s\nBeklemekten kaçan: %d · Pahalı bulan: %d" % [kayip, int(g["kacan"]), int(g["red"])], "İtibar: %d/100" % int(itibar), UI.SARI)


func _bos_slot() -> Dictionary:
	return {"urun": "", "asama": 0, "ilerleme": 0.0, "tik": 0, "bitti": false, "bekle": 0.0, "yandi": false, "kalite": -1.0}


func _slot_duzelt() -> void:
	while slotlar.size() < 4:
		slotlar.append(_bos_slot())


func _guncelle() -> void:
	if oyun == null:
		return
	para_lbl.text = _para(dunya.para)
	para_lbl.add_theme_color_override("font_color", UI.GOLD if dunya.para >= 0.0 else UI.KIRMIZI)
	gun_lbl.text = "GÜN %d" % gun
	saat_lbl.text = saat_metni()
	saat_bar.value = clampf(zaman / GUN_SURESI, 0.0, 1.0) * 100.0
	var acik := faz == Faz.ACIK
	for u in V["urunler"]:
		var b: Button = urun_btn[u["id"]]
		var ok := acik_mi(u)
		b.visible = ok
		if ok:
			var uid: String = u["id"]
			b.text = "%s\n%s · V:%d %%%d" % [u["ad"], _para(malzeme_bedeli(u)), int(stok[uid]), int(taze[uid])]
			b.disabled = not acik or dunya.para < malzeme_bedeli(u)
	for k in range(4):
		slot_btn[k].visible = k < slot_maks()
		makineler[k].visible = k < slot_maks()
	if mevcut.is_empty():
		ver_btn.text = "MÜŞTERİ BEKLENİYOR" if acik else "DÜKKAN KAPALI"
		ver_btn.disabled = true
	else:
		var u2 := urun(mevcut["urun"])
		ver_btn.text = "VER: %d %s" % [int(mevcut["adet"]), u2["ad"]]
		ver_btn.disabled = int(stok[mevcut["urun"]]) < int(mevcut["adet"])
	kapat_btn.disabled = not acik or kapanis
	if mesaj_sn <= 0.0:
		mesaj_lbl.text = _ipucu()
	ozet_lbl.text = "Bugün: %s satış · %d ürün · sırada %d · itibar %d" % [_para(float(g["gelir"])), int(g["satis"]), kuyruk.size(), int(itibar)]


func _ipucu() -> String:
	if faz != Faz.ACIK:
		return "Dükkan kapalı."
	for i in range(mini(slotlar.size(), slot_sayisi())):
		var s: Dictionary = slotlar[i]
		if str(s["urun"]) != "" and not bool(s["bitti"]) and int(s["asama"]) == 0 and not isci_var():
			return "%d. %s: dokun, %s!" % [i + 1, str(V["makine"]).to_lower(), str(MiniS.BILGI[str(V.get("mini", "ritim"))][0]).to_lower()]
		if bool(s["bitti"]) and not bool(s["yandi"]):
			return "%d. %s hazır: dokun, vitrine al!" % [i + 1, str(V["makine"]).to_lower()]
	if not mevcut.is_empty():
		var u := urun(mevcut["urun"])
		if int(stok[mevcut["urun"]]) < int(mevcut["adet"]):
			return "Müşteri %d %s istiyor. Vitrinde yok, hemen üret!" % [int(mevcut["adet"]), u["ad"]]
		return "Müşteri %d %s istiyor. VER'e bas!" % [int(mevcut["adet"]), u["ad"]]
	return "Vitrini dolu tut: müşteriler gelecek."


# =====================================================================
#  KAYIT
# =====================================================================
func _kaydet() -> void:
	if not kayit_aktif or id == "":
		return
	var d := {
		"surum": 1, "gun": gun, "zaman": zaman, "faz": faz, "kapanis": kapanis, "kademe": kademe,
		"itibar": itibar, "yukseltmeler": yukseltmeler.keys(), "calisan": calisan, "fiyat": fiyat,
		"stok": stok, "taze": taze, "slotlar": slotlar, "olay": olay.get("id", ""), "izinli": izinli, "g": g,
		"kalite": kalite, "ozel": ozel,
	}
	var f := FileAccess.open(_kayit_yolu(), FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))
		f.close()


func _yukle() -> void:
	if not FileAccess.file_exists(_kayit_yolu()):
		return
	var f := FileAccess.open(_kayit_yolu(), FileAccess.READ)
	if not f:
		return
	var d = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(d) != TYPE_DICTIONARY:
		return
	gun = int(d.get("gun", 1))
	zaman = float(d.get("zaman", 0.0))
	faz = clampi(int(d.get("faz", Faz.HAZIRLIK)), 0, 2)
	kapanis = bool(d.get("kapanis", false))
	kademe = clampi(int(d.get("kademe", 0)), 0, V["kademeler"].size() - 1)
	itibar = clampf(float(d.get("itibar", 50.0)), 0.0, 100.0)
	yukseltmeler.clear()
	for y in d.get("yukseltmeler", []):
		yukseltmeler[str(y)] = true
	var cl = d.get("calisan", {})
	if typeof(cl) == TYPE_DICTIONARY:
		for r in calisan.keys():
			calisan[r] = bool(cl.get(r, false))
	for anahtar in ["fiyat", "stok", "taze", "kalite"]:
		var src = d.get(anahtar, {})
		if typeof(src) != TYPE_DICTIONARY:
			continue
		for u in V["urunler"]:
			var uid: String = u["id"]
			if src.has(uid):
				match anahtar:
					"fiyat":
						fiyat[uid] = maxf(1.0, float(src[uid]))
					"stok":
						stok[uid] = maxi(0, int(src[uid]))
					"taze":
						taze[uid] = clampf(float(src[uid]), 0.0, 100.0)
					"kalite":
						kalite[uid] = clampf(float(src[uid]), 0.0, 1.0)
	slotlar = []
	var sl = d.get("slotlar", [])
	if typeof(sl) == TYPE_ARRAY:
		for s in sl:
			if typeof(s) != TYPE_DICTIONARY or slotlar.size() >= 4:
				continue
			var yeni := _bos_slot()
			for k in yeni.keys():
				if s.has(k):
					yeni[k] = s[k]
			yeni["asama"] = int(yeni["asama"])
			yeni["tik"] = int(yeni["tik"])
			yeni["kalite"] = float(s.get("kalite", -1.0))
			if str(yeni["urun"]) != "" and urun(str(yeni["urun"])).is_empty():
				yeni = _bos_slot()
			slotlar.append(yeni)
	_slot_duzelt()
	olay = OlaylarS.bul(str(d.get("olay", "")))
	var oz = d.get("ozel", null)
	if typeof(oz) == TYPE_DICTIONARY:
		ozel = oz
		if ozel.has("toplu") and typeof(ozel["toplu"]) != TYPE_DICTIONARY:
			ozel.erase("toplu")
	else:
		_ozel_kur()                     # eski kayıt: bugünün durumunu üret
	izinli = str(d.get("izinli", ""))
	var gg = d.get("g", {})
	if typeof(gg) == TYPE_DICTIONARY:
		for k in g.keys():
			if gg.has(k):
				g[k] = gg[k]


# v0.7: ana sayfa için bugünkü ciro
func bugun_gelir() -> float:
	return float(g["gelir"]) + float(g["bahsis"])
