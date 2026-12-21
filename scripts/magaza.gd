extends Control
## Mağaza (ortak): demlik, dükkan yükseltmeleri ve çalışanlar. İçeriği dükkanın kancaları belirler.

const UI := preload("res://scripts/ui.gd")
const VERI := preload("res://scripts/veri.gd")

var main
var sekme: String = "dukkan"
var kasa_lbl: Label
var bilgi_lbl: Label
var liste: VBoxContainer
var scroll: ScrollContainer
var sekme_btn := {}


func _draw() -> void:
	draw_polygon(
		PackedVector2Array([Vector2(0, 0), Vector2(720, 0), Vector2(720, 1280), Vector2(0, 1280)]),
		PackedColorArray([Color(0.16, 0.09, 0.07), Color(0.16, 0.09, 0.07), Color(0.07, 0.04, 0.03), Color(0.07, 0.04, 0.03)]))


func kur(m) -> void:
	main = m
	position = Vector2.ZERO
	size = Vector2(720, 1280)
	mouse_filter = Control.MOUSE_FILTER_STOP
	UI.etiket(self, "MAĞAZA", 46, UI.GOLD, Rect2(0, 22, 720, 60))
	kasa_lbl = UI.etiket(self, "", 28, UI.KREM, Rect2(0, 82, 720, 38))
	var sekmeler: Array = main.magaza_sekmeleri()
	var w := 670.0 / float(sekmeler.size())
	for i in range(sekmeler.size()):
		var k: String = sekmeler[i][0]
		var b := UI.buton(self, sekmeler[i][1], Rect2(25.0 + w * i, 130, w - 10.0, 56), Color(0.30, 0.22, 0.16), 24)
		b.pressed.connect(sekme_sec.bind(k))
		sekme_btn[k] = b
	bilgi_lbl = UI.etiket(self, "", 20, UI.SARI, Rect2(25, 192, 670, 36))
	scroll = ScrollContainer.new()
	scroll.position = Vector2(20, 236)
	scroll.size = Vector2(680, 890)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	liste = VBoxContainer.new()
	liste.add_theme_constant_override("separation", 12)
	liste.custom_minimum_size = Vector2(650, 0)
	scroll.add_child(liste)
	var geri := UI.buton(self, "GERİ DÖN", Rect2(110, 1152, 500, 94), Color(0.55, 0.33, 0.18), 34)
	geri.pressed.connect(main._magaza_kapat)
	visible = false


func ac(s: String = "") -> void:
	visible = true
	scroll.scroll_vertical = 0
	var sekmeler: Array = main.magaza_sekmeleri()
	sekme_sec(s if sekme_btn.has(s) else sekmeler[0][0])


func sekme_sec(s: String) -> void:
	sekme = s
	yenile()


func _kart(baslik: String, aciklama: String, ek: String, ek_renk: Color) -> Panel:
	var k := UI.panel(liste, Rect2(0, 0, 650, 156), Color(0.20, 0.12, 0.08, 0.96), Color(0.55, 0.38, 0.20), 18)
	k.custom_minimum_size = Vector2(650, 156)
	UI.etiket(k, baslik, 26, UI.GOLD, Rect2(16, 8, 420, 36), HORIZONTAL_ALIGNMENT_LEFT)
	UI.etiket(k, aciklama, 18, UI.KREM, Rect2(16, 46, 420, 56), HORIZONTAL_ALIGNMENT_LEFT)
	UI.etiket(k, ek, 18, ek_renk, Rect2(16, 106, 420, 42), HORIZONTAL_ALIGNMENT_LEFT)
	return k


func yenile() -> void:
	for c in liste.get_children():
		liste.remove_child(c)
		c.queue_free()
	kasa_lbl.text = "Kasa: %s" % main._para_metni(main.para)
	kasa_lbl.add_theme_color_override("font_color", UI.KREM if main.para >= 0.0 else UI.KIRMIZI)
	for k in sekme_btn.keys():
		UI.renk_ayarla(sekme_btn[k], Color(0.78, 0.55, 0.15) if k == sekme else Color(0.30, 0.22, 0.16))
	match sekme:
		"demlik":
			_demlikler()
		"dukkan":
			_yukseltmeler()
		"calisan":
			_calisanlar()


func _demlikler() -> void:
	bilgi_lbl.text = "Yeni demlik eskisinin yerini alır. Kapasite sınırlıdır."
	for i in range(VERI.DEMLIKLER.size()):
		var d: Dictionary = VERI.DEMLIKLER[i]
		var bardak := int(round(float(d["kap"]) / VERI.CAY_U_BARDAK))
		var ek := "Tam demleme: %d çay stoğu · %s sn" % [int(ceil(float(d["kap"]) / VERI.CAY_U_STOK)), str(d["sure"])]
		var k := _kart("%s  ≈ %d bardak" % [d["ad"], bardak], d["aciklama"], ek, UI.SARI)
		var btn: Button
		if i < main.demlik_tier:
			btn = UI.buton(k, "SAHİPTİN", Rect2(446, 40, 190, 74), Color(0.30, 0.25, 0.22), 20)
			btn.disabled = true
		elif i == main.demlik_tier:
			btn = UI.buton(k, "KULLANIMDA", Rect2(446, 40, 190, 74), Color(0.30, 0.55, 0.30), 20)
			btn.disabled = true
		elif i == main.demlik_tier + 1:
			btn = UI.buton(k, "SATIN AL\n%d TL" % int(d["fiyat"]), Rect2(446, 40, 190, 74), Color(0.78, 0.22, 0.16), 22)
			btn.disabled = main.para < float(d["fiyat"])
			btn.pressed.connect(_al.bind("demlik", i))
		else:
			btn = UI.buton(k, "ÖNCEKİNİ AL\n%d TL" % int(d["fiyat"]), Rect2(446, 40, 190, 74), Color(0.30, 0.25, 0.22), 18)
			btn.disabled = true


func _yukseltmeler() -> void:
	bilgi_lbl.text = main.magaza_bilgi_dukkan()
	for y in main.yuk_liste():
		var k := _kart(y["ad"], y["aciklama"], main.yuk_etki_metni(y), UI.YESIL)
		var btn: Button
		if main.yukseltmeler.has(y["id"]):
			btn = UI.buton(k, "SAHİPSİN", Rect2(446, 40, 190, 74), Color(0.30, 0.55, 0.30), 22)
			btn.disabled = true
		else:
			var gerek: String = main.yuk_gerek(y)
			btn = UI.buton(k, "SATIN AL\n%d TL%s" % [int(y["fiyat"]), ("\n" + gerek) if gerek != "" else ""], Rect2(446, 40, 190, 74), Color(0.78, 0.22, 0.16), 20)
			btn.disabled = gerek != "" or main.para < float(y["fiyat"])
			btn.pressed.connect(_al.bind("yukseltme", y["id"]))


func _calisanlar() -> void:
	var toplam: int = main.calisan_sayisi()
	bilgi_lbl.text = "Çalışan %d/%d · Maaşlar: %d TL/gün · Asgari ücret: %d TL" % [toplam, VERI.MAX_CALISAN, int(main.maas_toplam()), int(VERI.ASGARI_UCRET)]
	for c in VERI.CALISANLAR:
		var maas := VERI.maas(c["id"])
		var sayi: int = main.calisan[c["id"]]
		var bedel: float = main.ise_alim_bedeli(c)
		var ek := "Maaş %d TL/gün (asgari %%%d) · %s" % [int(maas), int(round(float(c["kat"]) * 100.0)), main.calisan_sure_metni(c)]
		var k := _kart("%s  (çalışan: %d)" % [c["ad"], sayi], c["aciklama"], ek, UI.SARI)
		var al := UI.buton(k, "İŞE AL • %d TL" % int(bedel), Rect2(446, 18, 190, 58), Color(0.78, 0.22, 0.16), 20)
		al.disabled = toplam >= VERI.MAX_CALISAN or main.para < bedel
		al.pressed.connect(_al.bind("calisan", c["id"]))
		var cik := UI.buton(k, "İŞTEN ÇIKAR", Rect2(446, 86, 190, 52), Color(0.45, 0.38, 0.40), 18)
		cik.disabled = sayi <= 0
		cik.pressed.connect(_al.bind("cikar", c["id"]))
	var not_k := UI.panel(liste, Rect2(0, 0, 650, 90), Color(0.12, 0.08, 0.06, 0.9), Color(0.40, 0.30, 0.18), 16)
	not_k.custom_minimum_size = Vector2(650, 90)
	UI.etiket(not_k, "Çalışanlar tezgahın üstünde görünür. Çalışan yoksa sen ayrılınca dükkan kapalı sayılır; varsa kendi kendine çalışır.", 18, UI.SOLUK, Rect2(16, 6, 620, 78), HORIZONTAL_ALIGNMENT_LEFT)


func _al(tur: String, kimlik) -> void:
	match tur:
		"demlik":
			main.demlik_satin_al(int(kimlik))
		"yukseltme":
			main.yukseltme_al(str(kimlik))
		"calisan":
			main.calisan_al(str(kimlik))
		"cikar":
			main.calisan_cikar(str(kimlik))
	yenile()
