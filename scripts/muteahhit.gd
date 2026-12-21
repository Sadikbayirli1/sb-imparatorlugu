extends "res://scripts/ekran.gd"
## Müteahhitlik: arsa al, proje ve ekip seç, inşaatı izle, bitince sat ya da kirala.
## İnşaat süresi gerçek zamandır (oyun açıkken hangi ekranda olursan ol ilerler).
## Konut fiyat endeksi ve kiralar dünya günüyle ilerler.

const InsaatS := preload("res://scripts/insaat_ciz.gd")
const GrafikS := preload("res://scripts/grafik.gd")

const KAYIT_YOLU := "user://sb_muteahhit.json"
const SATIS_KESINTI := 0.04       # vergi + emlakçı
const ARSA_SATIS := 0.92          # boş arsayı satarken alınan oran
const KIRA_ORAN := 0.008          # değerin günlük yüzdesi

const ARSALAR := [
	{"id": "koy", "ad": "Köy Kenarı Arsası", "m2": 300, "fiyat": 6000.0, "prim": 0.96, "izin": ["mustakil", "dubleks"]},
	{"id": "mahalle", "ad": "Mahalle İçi Arsa", "m2": 400, "fiyat": 12000.0, "prim": 1.0, "izin": ["mustakil", "dubleks", "apartman"]},
	{"id": "cadde", "ad": "Ana Cadde Köşesi", "m2": 500, "fiyat": 22000.0, "prim": 1.03, "izin": ["apartman", "isyeri"]},
	{"id": "sahil", "ad": "Sahil Arsası", "m2": 600, "fiyat": 35000.0, "prim": 1.05, "izin": ["dubleks", "rezidans"]},
	{"id": "merkez", "ad": "Şehir Merkezi Arsası", "m2": 900, "fiyat": 60000.0, "prim": 1.06, "izin": ["apartman", "isyeri", "rezidans"]},
	{"id": "tepe", "ad": "Manzaralı Tepe Arsası", "m2": 1200, "fiyat": 90000.0, "prim": 1.08, "izin": ["dubleks", "rezidans"]},
]

const PROJELER := {
	"mustakil": {"ad": "Müstakil Ev", "malzeme": 9000.0, "iscilik": 4000.0, "sure": 360.0, "kar": 1.20, "kat": 2, "catili": true, "renk": Color(0.95, 0.85, 0.65)},
	"dubleks": {"ad": "Dubleks Villa", "malzeme": 20000.0, "iscilik": 9000.0, "sure": 540.0, "kar": 1.22, "kat": 2, "catili": true, "renk": Color(0.98, 0.95, 0.90)},
	"apartman": {"ad": "4 Katlı Apartman (8 daire)", "malzeme": 45000.0, "iscilik": 20000.0, "sure": 900.0, "kar": 1.25, "kat": 4, "catili": true, "renk": Color(0.90, 0.75, 0.60)},
	"isyeri": {"ad": "Dükkanlı İş Merkezi", "malzeme": 60000.0, "iscilik": 25000.0, "sure": 780.0, "kar": 1.24, "kat": 3, "catili": false, "renk": Color(0.70, 0.80, 0.90)},
	"rezidans": {"ad": "Rezidans Kulesi", "malzeme": 150000.0, "iscilik": 60000.0, "sure": 1500.0, "kar": 1.30, "kat": 10, "catili": false, "renk": Color(0.75, 0.85, 0.95)},
}

const MALZEME_PAY := [["Beton", 0.35], ["Demir", 0.30], ["Tuğla", 0.15], ["İnce işler (sıva, boya, seramik)", 0.20]]

const EKIPLER := {
	"kucuk": {"ad": "Küçük Ekip (6 işçi)", "iscilik": 0.7, "sure": 1.5},
	"normal": {"ad": "Normal Ekip (12 işçi)", "iscilik": 1.0, "sure": 1.0},
	"buyuk": {"ad": "Büyük Ekip (24 işçi)", "iscilik": 1.6, "sure": 0.6},
}

var arsa := {}          # id -> {durum, proje, ekip, gecen, sure, maliyet, alis, deger}
var endeks: float = 1.0
var endeks_gecmis: Array = [1.0]
var toplam_kar: float = 0.0
var secili: String = ""
var kayit_sn: float = 0.0
var ciz: Control = null


func kur(a) -> void:
	kur_ekran(a, "MÜTEAHHİTLİK", 130)
	for x in ARSALAR:
		arsa[x["id"]] = _bos_kayit()
	_yukle()


func _bos_kayit() -> Dictionary:
	return {"durum": "satilik", "proje": "", "ekip": "normal", "gecen": 0.0, "sure": 1.0, "maliyet": 0.0, "alis": 0.0, "deger": 0.0}


func ac() -> void:
	visible = true
	secili = ""
	scroll.scroll_vertical = 0
	yenile()


func _a(id: String) -> Dictionary:
	for x in ARSALAR:
		if x["id"] == id:
			return x
	return {}


func arsa_fiyati(id: String) -> float:
	return roundf(float(_a(id)["fiyat"]) * endeks)


func maliyet(pid: String, ekip: String) -> Dictionary:
	var p: Dictionary = PROJELER[pid]
	var e: Dictionary = EKIPLER[ekip]
	var malz := float(p["malzeme"]) * endeks
	var isc := float(p["iscilik"]) * float(e["iscilik"])
	return {"malzeme": roundf(malz), "iscilik": roundf(isc), "toplam": roundf(malz + isc), "sure": float(p["sure"]) * float(e["sure"])}


func tahmini_deger(id: String, pid: String, toplam: float, alis: float) -> float:
	var p: Dictionary = PROJELER[pid]
	return roundf((alis + toplam) * float(p["kar"]) * float(_a(id)["prim"]) * endeks / maxf(_endeks_alis(id), 0.5))


# inşaat değeri endeksle oynar: başladığın günkü endekse göre bugünkü fark
func _endeks_alis(id: String) -> float:
	return float(arsa[id].get("endeks0", endeks))


func guncel_deger(id: String) -> float:
	var k: Dictionary = arsa[id]
	return roundf(float(k["deger"]) * endeks / maxf(float(k.get("endeks0", endeks)), 0.5))


func varlik_degeri() -> float:
	var v := 0.0
	for x in ARSALAR:
		var k: Dictionary = arsa[x["id"]]
		match str(k["durum"]):
			"bos":
				v += float(k["alis"]) * endeks / maxf(float(k.get("endeks_arsa", 1.0)), 0.5) * ARSA_SATIS
			"insaat":
				v += (float(k["alis"]) + float(k["maliyet"])) * 0.9
			"hazir", "kirada":
				v += guncel_deger(x["id"]) * (1.0 - SATIS_KESINTI)
	return v


func aktif_insaat() -> int:
	var n := 0
	for x in ARSALAR:
		if str(arsa[x["id"]]["durum"]) == "insaat":
			n += 1
	return n


func hub_metni() -> String:
	var n := 0
	var hazir := 0
	var kira := 0
	for x in ARSALAR:
		var d := str(arsa[x["id"]]["durum"])
		if d != "satilik":
			n += 1
		if d == "hazir":
			hazir += 1
		if d == "kirada":
			kira += 1
	if n == 0:
		return "Arsa al, ev yap, sat ya da kirala. Endeks: %.2f" % endeks
	var s := "%d arsa · %d inşaat · %d kirada" % [n, aktif_insaat(), kira]
	if hazir > 0:
		s += " · %d SATIŞA HAZIR!" % hazir
	return s


# ------------------------------------------------------------ zaman
func _process(delta: float) -> void:
	var bitti_biri := false
	for x in ARSALAR:
		var k: Dictionary = arsa[x["id"]]
		if str(k["durum"]) == "insaat":
			k["gecen"] = float(k["gecen"]) + delta
			if float(k["gecen"]) >= float(k["sure"]):
				k["durum"] = "hazir"
				bitti_biri = true
				ana.dunya.haber("İnşaat bitti: %s (%s). Satabilir ya da kiralayabilirsin." % [PROJELER[k["proje"]]["ad"], x["ad"]])
				ana.ilerleme.olay("insaat")
				if ana.fx != null:
					ana.fx.toast("İNŞAAT BİTTİ!", "%s hazır: sat ya da kirala." % PROJELER[k["proje"]]["ad"], Color(0.55, 0.80, 1.0), "▣")
	if ciz != null and secili != "":
		_ciz_guncelle()
	if bitti_biri:
		kaydet()
		if visible:
			yenile()
	kayit_sn += delta
	if kayit_sn >= 15.0:
		kayit_sn = 0.0
		if aktif_insaat() > 0:
			kaydet()


# dünya günü ilerleyince: endeks oynar, kiralar gelir
func gun_gecti() -> void:
	var degisim := randf_range(-0.03, 0.035) + (1.0 - endeks) * 0.03
	endeks = clampf(endeks * (1.0 + degisim), 0.75, 1.40)
	endeks_gecmis.append(endeks)
	while endeks_gecmis.size() > 14:
		endeks_gecmis.pop_front()
	var kira := 0.0
	for x in ARSALAR:
		var k: Dictionary = arsa[x["id"]]
		if str(k["durum"]) == "kirada":
			kira += roundf(guncel_deger(x["id"]) * KIRA_ORAN)
	if kira > 0.0:
		ana.dunya.gelir(kira)
		ana.dunya.haber("Kira geliri: %s yattı." % ana._para_metni(kira))
	kaydet()


# ------------------------------------------------------------ işlemler
func arsa_al(id: String) -> void:
	var k: Dictionary = arsa[id]
	var f := arsa_fiyati(id)
	if str(k["durum"]) != "satilik" or ana.dunya.para < f:
		return
	ana.dunya.gider(f)
	k["durum"] = "bos"
	k["alis"] = f
	k["endeks_arsa"] = endeks
	ana.dunya.haber("%s satın alındı (%s)." % [_a(id)["ad"], ana._para_metni(f)])
	secili = id
	_bitti_islem()


func arsa_sat(id: String) -> void:
	var k: Dictionary = arsa[id]
	if str(k["durum"]) != "bos":
		return
	var f := roundf(float(k["alis"]) * endeks / maxf(float(k.get("endeks_arsa", 1.0)), 0.5) * ARSA_SATIS)
	ana.dunya.gelir(f)
	toplam_kar += f - float(k["alis"])
	arsa[id] = _bos_kayit()
	secili = ""
	_bitti_islem()


func insaat_basla(id: String, pid: String, ekip: String) -> void:
	var k: Dictionary = arsa[id]
	if str(k["durum"]) != "bos" or not (_a(id)["izin"] as Array).has(pid):
		return
	var m := maliyet(pid, ekip)
	if ana.dunya.para < float(m["toplam"]):
		return
	ana.dunya.gider(float(m["toplam"]))
	k["durum"] = "insaat"
	k["proje"] = pid
	k["ekip"] = ekip
	k["gecen"] = 0.0
	k["sure"] = float(m["sure"])
	k["maliyet"] = float(m["toplam"])
	k["endeks0"] = endeks
	k["deger"] = roundf((float(k["alis"]) + float(m["toplam"])) * float(PROJELER[pid]["kar"]) * float(_a(id)["prim"]))
	ana.dunya.haber("İnşaat başladı: %s, %s." % [PROJELER[pid]["ad"], _a(id)["ad"]])
	ana.fx.sars(5.0)
	ana.fx.duman(Vector2(360, 420), 14)
	_bitti_islem()


func bina_sat(id: String) -> void:
	var k: Dictionary = arsa[id]
	if str(k["durum"]) != "hazir" and str(k["durum"]) != "kirada":
		return
	var v := roundf(guncel_deger(id) * (1.0 - SATIS_KESINTI))
	ana.dunya.gelir(v)
	var kar := v - float(k["alis"]) - float(k["maliyet"])
	toplam_kar += kar
	ana.dunya.haber("%s satıldı: %s (kâr %s)." % [PROJELER[k["proje"]]["ad"], ana._para_metni(v), ana._para_metni(kar)])
	ana.fx.para_uc(Vector2(360, 500), 14, Vector2(360, 90))
	ana.fx.yazi(Vector2(360, 460), "+" + ana._para_metni(v), Color(0.5, 1.0, 0.5), 46)
	ana.fx.konfeti(Vector2(360, 400), 80)
	ana.titret(60)
	arsa[id] = _bos_kayit()
	secili = ""
	_bitti_islem()


func kirala(id: String, ac_: bool) -> void:
	var k: Dictionary = arsa[id]
	if ac_ and str(k["durum"]) == "hazir":
		k["durum"] = "kirada"
	elif not ac_ and str(k["durum"]) == "kirada":
		k["durum"] = "hazir"
	_bitti_islem()


func _bitti_islem() -> void:
	kaydet()
	ana.kaydet_hepsi()
	yenile()


func sec(id: String) -> void:
	secili = id
	scroll.scroll_vertical = 0
	yenile()


# ------------------------------------------------------------ arayüz
func yenile() -> void:
	temizle()
	ciz = null
	var d = ana.dunya
	alt_lbl.text = "Nakit: %s · Toplam müteahhitlik kârı: %s" % [ana._para_metni(d.para), ana._para_metni(toplam_kar)]
	if secili == "":
		_liste()
	else:
		_detay(secili)


func _liste() -> void:
	var k := kart(250, "Konut Fiyat Endeksi: %.2f" % endeks, "", "", UI.SARI)
	UI.etiket(k, "Her gün oynar. Endeks yüksekken sat, düşükken arsa al. Kira: değerin günde %%%.1f'i." % (KIRA_ORAN * 100.0), 17, UI.KREM, Rect2(16, 40, 618, 50), HORIZONTAL_ALIGNMENT_LEFT)
	var g := GrafikS.new()
	g.position = Vector2(16, 96)
	g.size = Vector2(618, 140)
	g.veri = endeks_gecmis.duplicate()
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.add_child(g)
	for x in ARSALAR:
		var id: String = x["id"]
		var a: Dictionary = arsa[id]
		var izinler: Array = []
		for p in x["izin"]:
			izinler.append(PROJELER[p]["ad"])
		var durum := str(a["durum"])
		var ek := ""
		var renk := UI.SARI
		match durum:
			"satilik":
				ek = "Satılık: %s" % ana._para_metni(arsa_fiyati(id))
			"bos":
				ek = "SENİN · boş arsa, proje bekliyor"
				renk = UI.YESIL
			"insaat":
				var kalan := maxf(0.0, float(a["sure"]) - float(a["gecen"]))
				ek = "İNŞAAT %%%d · %s · %s kaldı" % [int(float(a["gecen"]) / float(a["sure"]) * 100.0), InsaatS.asama_adi(float(a["gecen"]) / float(a["sure"])), _sure_metni(kalan)]
				renk = UI.GOLD
			"hazir":
				ek = "BİTTİ · değeri %s · sat ya da kirala!" % ana._para_metni(guncel_deger(id))
				renk = UI.YESIL
			"kirada":
				ek = "KİRADA · günlük %s kira" % ana._para_metni(roundf(guncel_deger(id) * KIRA_ORAN))
				renk = UI.YESIL
		var c := kart(160, x["ad"], "%d m² · İzin: %s" % [int(x["m2"]), ", ".join(izinler)], ek, renk)
		if durum == "satilik":
			dugme(c, "SATIN AL", Rect2(470, 8, 166, 48), Color(0.78, 0.22, 0.16), arsa_al.bind(id), ana.dunya.para < arsa_fiyati(id))
		else:
			dugme(c, "AÇ ▶", Rect2(470, 8, 166, 48), Color(0.30, 0.50, 0.30), sec.bind(id))


func _sure_metni(sn: float) -> String:
	var s := int(ceil(sn))
	if s >= 60:
		return "%d dk %d sn" % [s / 60, s % 60]
	return "%d sn" % s


func _detay(id: String) -> void:
	var x: Dictionary = _a(id)
	var a: Dictionary = arsa[id]
	var geri := kart(70, "", "", "")
	dugme(geri, "◀ ARSALARA DÖN", Rect2(16, 10, 300, 50), Color(0.45, 0.30, 0.18), sec.bind(""))
	UI.etiket(geri, x["ad"], 20, UI.GOLD, Rect2(330, 10, 310, 50), HORIZONTAL_ALIGNMENT_RIGHT)
	# animasyon
	var kap := UI.panel(liste, Rect2(0, 0, 650, 400), Color(0.1, 0.08, 0.06), UI.GOLD, 18)
	kap.custom_minimum_size = Vector2(650, 400)
	kap.clip_contents = true
	ciz = InsaatS.new()
	ciz.position = Vector2(6, 6)
	ciz.size = Vector2(638, 388)
	ciz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kap.add_child(ciz)
	_ciz_guncelle()
	var durum := str(a["durum"])
	match durum:
		"bos":
			var sat_f := roundf(float(a["alis"]) * endeks / maxf(float(a.get("endeks_arsa", 1.0)), 0.5) * ARSA_SATIS)
			var c := kart(110, "Boş arsa", "Alış: %s. Şimdi satarsan %s alırsın." % [ana._para_metni(float(a["alis"])), ana._para_metni(sat_f)], "")
			dugme(c, "ARSAYI SAT", Rect2(450, 30, 186, 50), Color(0.55, 0.33, 0.18), arsa_sat.bind(id))
			UI.etiket(liste, "PROJE SEÇ (fiyatlar bugünkü endeksle)", 20, UI.GOLD, Rect2(0, 0, 650, 34), HORIZONTAL_ALIGNMENT_LEFT)
			for pid in x["izin"]:
				_proje_karti(id, pid, float(a["alis"]))
		"insaat":
			var p: Dictionary = PROJELER[a["proje"]]
			var o := float(a["gecen"]) / float(a["sure"])
			var satir := ""
			var top := 0.0
			for s in InsaatS.ASAMALAR:
				var bas := top
				top += float(s[1])
				var isaret := "✓" if o >= top else ("▶" if o >= bas else "○")
				satir += "%s %s   " % [isaret, s[0]]
			kart(150, p["ad"], satir, "Kalan süre: %s · %s" % [_sure_metni(float(a["sure"]) - float(a["gecen"])), EKIPLER[a["ekip"]]["ad"]], UI.GOLD)
			kart(110, "Harcanan", "Arsa %s + inşaat %s = %s" % [ana._para_metni(float(a["alis"])), ana._para_metni(float(a["maliyet"])), ana._para_metni(float(a["alis"]) + float(a["maliyet"]))], "Bugünkü tahmini değer: %s" % ana._para_metni(guncel_deger(id)), UI.YESIL)
		"hazir", "kirada":
			var p2: Dictionary = PROJELER[a["proje"]]
			var deger := guncel_deger(id)
			var net := roundf(deger * (1.0 - SATIS_KESINTI))
			var kar := net - float(a["alis"]) - float(a["maliyet"])
			var c2 := kart(200, p2["ad"], "Değer: %s (endeks %.2f)\nSatarsan eline geçen: %s (vergi+emlakçı %%%d)\nToplam maliyet: %s" % [
				ana._para_metni(deger), endeks, ana._para_metni(net), int(SATIS_KESINTI * 100.0), ana._para_metni(float(a["alis"]) + float(a["maliyet"]))],
				"Satış kârı: %s" % ana._para_metni(kar), UI.YESIL if kar >= 0.0 else UI.KIRMIZI)
			c2.custom_minimum_size.y = 200
			var k2 := kart(150, "Kira", "Kiraya verirsen her gün %s kira gelir. Kiradayken de satabilirsin." % ana._para_metni(roundf(deger * KIRA_ORAN)), "Durum: %s" % ("KİRADA" if durum == "kirada" else "boş, satışta"))
			dugme(k2, "SAT\n%s" % ana._para_metni(net), Rect2(450, 6, 186, 66), Color(0.78, 0.22, 0.16), bina_sat.bind(id))
			if durum == "hazir":
				dugme(k2, "KİRAYA VER", Rect2(450, 78, 186, 50), Color(0.25, 0.55, 0.30), kirala.bind(id, true))
			else:
				dugme(k2, "KİRAYI BİTİR", Rect2(450, 78, 186, 50), Color(0.45, 0.38, 0.40), kirala.bind(id, false))
		_:
			var c3 := kart(110, "Satılık arsa", "Fiyat: %s" % ana._para_metni(arsa_fiyati(id)), "")
			dugme(c3, "SATIN AL", Rect2(450, 30, 186, 50), Color(0.78, 0.22, 0.16), arsa_al.bind(id), ana.dunya.para < arsa_fiyati(id))


func _proje_karti(id: String, pid: String, alis: float) -> void:
	var p: Dictionary = PROJELER[pid]
	var m := maliyet(pid, "normal")
	var parcalar: Array = []
	for mp in MALZEME_PAY:
		parcalar.append("%s %s" % [mp[0], ana._para_metni(roundf(float(m["malzeme"]) * float(mp[1])))])
	var deger := roundf((alis + float(m["toplam"])) * float(p["kar"]) * float(_a(id)["prim"]))
	var net := roundf(deger * (1.0 - SATIS_KESINTI))
	var aciklama := "Malzeme %s: %s\nİşçilik (normal ekip): %s · %d kat\nTahmini satış: %s · Kira: %s/gün" % [
		ana._para_metni(float(m["malzeme"])), ", ".join(parcalar), ana._para_metni(float(m["iscilik"])), int(p["kat"]),
		ana._para_metni(net), ana._para_metni(roundf(deger * KIRA_ORAN))]
	var k := UI.panel(liste, Rect2(0, 0, 650, 300), Color(0.20, 0.12, 0.08, 0.96), Color(0.55, 0.38, 0.20), 18)
	k.custom_minimum_size = Vector2(650, 300)
	UI.etiket(k, p["ad"], 26, UI.GOLD, Rect2(16, 8, 618, 36), HORIZONTAL_ALIGNMENT_LEFT)
	UI.etiket(k, aciklama, 17, UI.KREM, Rect2(16, 44, 618, 120), HORIZONTAL_ALIGNMENT_LEFT)
	var i := 0
	for e in ["kucuk", "normal", "buyuk"]:
		var me := maliyet(pid, e)
		var net_e := roundf((alis + float(me["toplam"])) * float(p["kar"]) * float(_a(id)["prim"]) * (1.0 - SATIS_KESINTI))
		var kar := net_e - alis - float(me["toplam"])
		var metin := "%s\n%s · %s\nkâr ≈ %s" % [str(EKIPLER[e]["ad"]).split(" (")[0], ana._para_metni(float(me["toplam"])), _sure_metni(float(me["sure"])), ana._para_metni(kar)]
		dugme(k, metin, Rect2(16 + i * 208, 170, 200, 116), Color(0.30, 0.45, 0.65) if e == "normal" else Color(0.40, 0.30, 0.22), insaat_basla.bind(id, pid, e), ana.dunya.para < float(me["toplam"]))
		i += 1


func _ciz_guncelle() -> void:
	if ciz == null or secili == "":
		return
	var a: Dictionary = arsa[secili]
	var durum := str(a["durum"])
	ciz.bos = durum == "bos" or durum == "satilik"
	ciz.tabela = "SATILIK ARSA" if durum == "satilik" else "ARSA HAZIR · PROJE SEÇ"
	ciz.baslik = _a(secili)["ad"]
	if ciz.bos:
		ciz.alt_yazi = "%d m²" % int(_a(secili)["m2"])
		return
	var p: Dictionary = PROJELER[a["proje"]]
	ciz.kat = int(p["kat"])
	ciz.catili = bool(p["catili"])
	ciz.renk = p["renk"]
	var o := clampf(float(a["gecen"]) / maxf(float(a["sure"]), 1.0), 0.0, 1.0)
	ciz.ilerleme = 1.0 if durum != "insaat" else o
	ciz.bitti = durum != "insaat"
	ciz.tabela = "KİRADA" if durum == "kirada" else "SATILIK"
	if durum == "insaat":
		ciz.baslik = "%s · %s" % [p["ad"], InsaatS.asama_adi(o)]
		ciz.alt_yazi = "%%%d tamamlandı · %s kaldı" % [int(o * 100.0), _sure_metni(float(a["sure"]) - float(a["gecen"]))]
	else:
		ciz.baslik = p["ad"]
		ciz.alt_yazi = "Değer: %s" % ana._para_metni(guncel_deger(secili))


# ------------------------------------------------------------ kayıt
func kaydet() -> void:
	if not ana.kayit_aktif:
		return
	var d := {"arsa": arsa, "endeks": endeks, "endeks_gecmis": endeks_gecmis, "toplam_kar": toplam_kar}
	var f := FileAccess.open(KAYIT_YOLU, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))
		f.close()


func _yukle() -> void:
	if not ana.kayit_aktif or not FileAccess.file_exists(KAYIT_YOLU):
		return
	var f := FileAccess.open(KAYIT_YOLU, FileAccess.READ)
	if not f:
		return
	var d = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(d) != TYPE_DICTIONARY:
		return
	endeks = clampf(float(d.get("endeks", 1.0)), 0.75, 1.40)
	endeks_gecmis = []
	for e in d.get("endeks_gecmis", [1.0]):
		endeks_gecmis.append(float(e))
	toplam_kar = float(d.get("toplam_kar", 0.0))
	var ar = d.get("arsa", {})
	if typeof(ar) != TYPE_DICTIONARY:
		return
	for x in ARSALAR:
		var id: String = x["id"]
		if not ar.has(id) or typeof(ar[id]) != TYPE_DICTIONARY:
			continue
		var k := _bos_kayit()
		for anahtar in ar[id].keys():
			k[anahtar] = ar[id][anahtar]
		var dr := str(k["durum"])
		if not ["satilik", "bos", "insaat", "hazir", "kirada"].has(dr):
			k = _bos_kayit()
		elif dr != "satilik" and dr != "bos" and not PROJELER.has(str(k["proje"])):
			k = _bos_kayit()
		arsa[id] = k
