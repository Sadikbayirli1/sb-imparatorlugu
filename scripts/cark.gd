extends Control
## Günlük çark: gerçek takvim gününe göre günde 1 hak. Ödül çevirince hemen kasaya yazılır.

const UI := preload("res://scripts/ui.gd")

const ODULLER := [
	{"ad": "50 TL", "tur": "para", "deger": 50.0, "agirlik": 20, "renk": Color(0.85, 0.35, 0.30)},
	{"ad": "100 TL", "tur": "para", "deger": 100.0, "agirlik": 20, "renk": Color(0.95, 0.65, 0.20)},
	{"ad": "MÜŞTERİ\n+%25", "tur": "talep", "deger": 2.0, "agirlik": 14, "renk": Color(0.30, 0.65, 0.35)},
	{"ad": "250 TL", "tur": "para", "deger": 250.0, "agirlik": 14, "renk": Color(0.25, 0.50, 0.80)},
	{"ad": "1 gr\nALTIN", "tur": "altin", "deger": 1.0, "agirlik": 12, "renk": Color(0.85, 0.70, 0.20)},
	{"ad": "500 TL", "tur": "para", "deger": 500.0, "agirlik": 9, "renk": Color(0.60, 0.35, 0.70)},
	{"ad": "2 gr\nALTIN", "tur": "altin", "deger": 2.0, "agirlik": 6, "renk": Color(0.95, 0.80, 0.30)},
	{"ad": "1000 TL", "tur": "para", "deger": 1000.0, "agirlik": 5, "renk": Color(0.90, 0.20, 0.45)},
]

var ana = null
var aci: float = 0.0:
	set(v):
		aci = v
		queue_redraw()
var donuyor: bool = false
var sonuc_lbl: Label
var cevir_btn: Button
var kapat_btn: Button
var kazanilan: int = -1
var reklam_btn: Button
var son_dilim: int = -1


func kur(a) -> void:
	ana = a
	size = Vector2(720, 1280)
	mouse_filter = Control.MOUSE_FILTER_STOP
	UI.etiket(self, "GÜNLÜK ÇARK", 46, UI.GOLD, Rect2(0, 90, 720, 60))
	UI.etiket(self, "Her gün 1 hak. Yarın yeni hakkın gelir.", 22, UI.KREM, Rect2(0, 150, 720, 36))
	sonuc_lbl = UI.etiket(self, "", 30, UI.YESIL, Rect2(40, 930, 640, 80))
	cevir_btn = UI.buton(self, "ÇEVİR!", Rect2(160, 1020, 400, 110), Color(0.78, 0.22, 0.16), 40)
	cevir_btn.pressed.connect(cevir)
	kapat_btn = UI.buton(self, "◀ ANA MENÜ", Rect2(160, 1146, 400, 100), Color(0.45, 0.30, 0.18), 30)
	kapat_btn.pressed.connect(_kapat)
	reklam_btn = UI.buton(self, "▶ REKLAM İZLE: EK ÇEVİRME", Rect2(110, 1020, 500, 110), Color(0.25, 0.45, 0.75), 28)
	reklam_btn.pressed.connect(_reklam)
	visible = false


func _hak() -> bool:
	return hak_var(ana.dunya) or ana.ilerleme.ekstra_cark_hak


func _reklam() -> void:
	ana.reklam.odullu_goster("cark", func(ok):
		if ok:
			ana.ilerleme.ekstra_cark = Time.get_date_string_from_system()
			ana.ilerleme.ekstra_cark_hak = true
			ana.ilerleme.kaydet()
			kazanilan = -1
		_durum())


static func hak_var(dunya) -> bool:
	return dunya.cark_son != Time.get_date_string_from_system()


func ac() -> void:
	visible = true
	move_to_front()
	kazanilan = -1
	donuyor = false
	_durum()


func _durum() -> void:
	var hak := _hak()
	cevir_btn.disabled = not hak or donuyor
	cevir_btn.visible = hak or donuyor or not ana.ilerleme.ekstra_cark_alinabilir() or not ana.reklam.hazir()
	reklam_btn.visible = not cevir_btn.visible
	kapat_btn.disabled = donuyor
	if kazanilan < 0:
		sonuc_lbl.text = "Çevirmeye hazır!" if hak else ("Bugünkü hakkını kullandın. Reklamla bir hak daha alabilirsin!" if reklam_btn.visible else "Bugünkü hakkını kullandın. Yarın gel!")
		sonuc_lbl.add_theme_color_override("font_color", UI.SARI if hak else UI.SOLUK)


func cevir() -> void:
	var d = ana.dunya
	if donuyor or not _hak():
		return
	var ekstra := not hak_var(d)
	var top := 0
	for o in ODULLER:
		top += int(o["agirlik"])
	var r := randi() % top
	kazanilan = 0
	for i in range(ODULLER.size()):
		r -= int(ODULLER[i]["agirlik"])
		if r < 0:
			kazanilan = i
			break
	# ödül hemen yazılır: uygulama kapansa bile kaybolmaz
	if ekstra:
		ana.ilerleme.ekstra_cark_hak = false
	else:
		d.cark_son = Time.get_date_string_from_system()
	ana.ilerleme.olay("cark")
	var o: Dictionary = ODULLER[kazanilan]
	match str(o["tur"]):
		"para":
			d.gelir(float(o["deger"]))
		"altin":
			d.altin_gr += float(o["deger"])
		"talep":
			d.cark_talep_gun = int(o["deger"])
	d.haber("Günlük çark: %s kazandın!" % str(o["ad"]).replace("\n", " "))
	ana.kaydet_hepsi()
	donuyor = true
	sonuc_lbl.text = "Dönüyor..."
	sonuc_lbl.add_theme_color_override("font_color", UI.KREM)
	_durum()
	var dilim := TAU / float(ODULLER.size())
	var hedef := -(float(kazanilan) + 0.5 + randf_range(-0.3, 0.3)) * dilim
	var simdi := fmod(aci, TAU)
	aci = simdi
	hedef = hedef - TAU * 6.0
	while hedef > simdi - TAU * 5.0:
		hedef -= TAU
	var tw := create_tween()
	tw.tween_property(self, "aci", hedef, 4.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.finished.connect(_bitti)


func _bitti() -> void:
	donuyor = false
	var o: Dictionary = ODULLER[kazanilan]
	var ek := ""
	if str(o["tur"]) == "talep":
		ek = " (2 gün bütün dükkanlarda)"
	sonuc_lbl.text = "KAZANDIN: %s%s" % [str(o["ad"]).replace("\n", " "), ek]
	sonuc_lbl.add_theme_color_override("font_color", UI.YESIL)
	ana.fx.konfeti(Vector2(360, 560), 120)
	ana.fx.halka(Vector2(360, 560), Color(1, 0.9, 0.5), 320.0, 0.7)
	ana.fx.parla(Color(1, 0.95, 0.7), 0.3)
	ana.titret(90)
	if str(o["tur"]) == "para":
		ana.fx.para_uc(Vector2(360, 560), 12, Vector2(360, 60))
	_durum()


func _kapat() -> void:
	if donuyor:
		return
	visible = false
	ana.hub_goster()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 720, 1280), Color(0.05, 0.03, 0.03, 0.94))
	var font := ThemeDB.fallback_font
	var m := Vector2(360, 560)
	var R := 300.0
	var n := ODULLER.size()
	var dilim := TAU / float(n)
	draw_circle(m, R + 16, Color(0.55, 0.35, 0.12))
	for i in range(n):
		var a0 := aci + float(i) * dilim - PI * 0.5
		var pts := PackedVector2Array([m])
		for k in range(13):
			var a := a0 + dilim * float(k) / 12.0
			pts.append(m + Vector2(cos(a), sin(a)) * R)
		draw_colored_polygon(pts, ODULLER[i]["renk"])
		var orta := a0 + dilim * 0.5
		var p := m + Vector2(cos(orta), sin(orta)) * R * 0.64
		var satirlar: PackedStringArray = str(ODULLER[i]["ad"]).split("\n")
		for s in range(satirlar.size()):
			draw_string(font, p + Vector2(-70, 8 + (s - (satirlar.size() - 1) * 0.5) * 30), satirlar[s], HORIZONTAL_ALIGNMENT_CENTER, 140, 26, Color.WHITE)
	for i in range(n):
		var a1 := aci + float(i) * dilim - PI * 0.5
		draw_line(m, m + Vector2(cos(a1), sin(a1)) * R, Color(1, 1, 1, 0.6), 3)
	# kenar ışıkları
	var t := Time.get_ticks_msec() / 1000.0
	for k in range(24):
		var a2 := TAU * k / 24.0
		var yan := (int(t * 4.0) + k) % 2 == 0
		draw_circle(m + Vector2(cos(a2), sin(a2)) * (R + 8), 6, Color(1, 0.95, 0.6) if yan else Color(0.6, 0.45, 0.2))
	draw_circle(m, 46, Color(0.95, 0.80, 0.35))
	draw_circle(m, 38, Color(0.55, 0.20, 0.15))
	draw_string(font, m + Vector2(-40, 10), "S.B", HORIZONTAL_ALIGNMENT_CENTER, 80, 26, Color(1, 0.92, 0.6))
	# ok
	draw_colored_polygon(PackedVector2Array([m + Vector2(-26, -R - 40), m + Vector2(26, -R - 40), m + Vector2(0, -R + 20)]), Color(0.98, 0.98, 0.98))
	draw_polyline(PackedVector2Array([m + Vector2(-26, -R - 40), m + Vector2(26, -R - 40), m + Vector2(0, -R + 20), m + Vector2(-26, -R - 40)]), Color(0.3, 0.2, 0.1), 3)


func _process(_d: float) -> void:
	if visible:
		queue_redraw()
		if donuyor:
			var dilim := int(floor(fposmod(-aci, TAU) / (TAU / float(ODULLER.size()))))
			if dilim != son_dilim:
				son_dilim = dilim
				ana.titret(8)
				ana.ses.cal("tik")
