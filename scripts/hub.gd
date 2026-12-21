extends Control
## Ana sayfa (v0.6): güncelleme şeridi, genel durum, günlük çark, bütün dükkanlar, iş dünyası, haberler.
## Sayfa parmakla kaydırılır. Bütün dükkanlar baştan açıktır.

const UI := preload("res://scripts/ui.gd")
const KartCayS := preload("res://scripts/kart_cay.gd")
const KartManavS := preload("res://scripts/kart_manav.gd")
const KartDukkanS := preload("res://scripts/kart_dukkan.gd")
const IkonS := preload("res://scripts/ikon.gd")
const CarkS := preload("res://scripts/cark.gd")
const DVERI := preload("res://scripts/dveri.gd")
const AnimS := preload("res://scripts/hub_anim.gd")

const ICERIK_H := 1940.0

var ana
var ic: Control
var para_lbl: Label
var gelir_lbl: Label
var gider_lbl: Label
var net_lbl: Label
var sira_lbl: Label
var surum_lbl: Label
var surum_btn: Button
var cark_lbl: Label
var cark_btn: Button
var durum_lbl := {}        # id -> Label
var kartlar := {}          # id -> Control (kart resmi)
var haber_lbl: Array = []
var gosterilen := {"para": 0.0, "gelir": 0.0, "gider": 0.0, "net": 0.0}
var ilk: bool = true
var cark_tween: Tween

# elle kaydırma
var basili: bool = false
var bas_y: float = 0.0
var bas_kaydir: float = 0.0
var suruklendi: bool = false
var kaydir: float = 0.0


func _draw() -> void:
	draw_polygon(
		PackedVector2Array([Vector2(0, 0), Vector2(720, 0), Vector2(720, 1280), Vector2(0, 1280)]),
		PackedColorArray([Color(0.18, 0.10, 0.08), Color(0.18, 0.10, 0.08), Color(0.08, 0.05, 0.04), Color(0.08, 0.05, 0.04)]))
	var y := 0.0
	while y < 1280.0:
		draw_line(Vector2(0, y), Vector2(720, y), Color(1, 1, 1, 0.025), 2.0)
		y += 48.0


func _kart_btn(rect: Rect2, cb: Callable) -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.position = rect.position
	b.size = rect.size
	b.pressed.connect(_dokun.bind(cb))
	ic.add_child(b)
	return b


func _dokun(cb: Callable) -> void:
	if suruklendi:
		return
	cb.call()


func kur(a) -> void:
	ana = a
	position = Vector2.ZERO
	size = Vector2(720, 1280)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	ic = Control.new()
	ic.size = Vector2(720, ICERIK_H)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ic)

	var par := AnimS.new()
	par.tur = "parilti"
	par.position = Vector2(0, 6)
	par.size = Vector2(720, 66)
	par.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.add_child(par)
	UI.etiket(ic, "S.B İMPARATORLUĞU", 42, UI.GOLD, Rect2(0, 6, 720, 56))
	UI.etiket(ic, "v0.6.2 test sürümü", 15, UI.YESIL, Rect2(0, 58, 720, 18))

	# güncelleme şeridi
	UI.panel(ic, Rect2(30, 76, 660, 60), Color(0.10, 0.07, 0.05, 0.92), Color(0.50, 0.38, 0.22), 16)
	surum_lbl = UI.etiket(ic, "", 18, UI.SOLUK, Rect2(46, 76, 420, 60), HORIZONTAL_ALIGNMENT_LEFT)
	surum_btn = UI.buton(ic, "KONTROL ET", Rect2(476, 82, 206, 48), Color(0.30, 0.45, 0.65), 19)
	surum_btn.pressed.connect(_dokun.bind(_surum_dokun))

	UI.panel(ic, Rect2(30, 146, 660, 226), Color(0.10, 0.06, 0.04, 0.92), UI.GOLD, 26)
	UI.etiket(ic, "GENEL DURUM", 20, UI.SARI, Rect2(50, 152, 300, 30), HORIZONTAL_ALIGNMENT_LEFT)
	sira_lbl = UI.etiket(ic, "", 20, UI.GOLD, Rect2(380, 152, 290, 30), HORIZONTAL_ALIGNMENT_RIGHT)
	var satirlar := [["TOPLAM PARA", 180.0], ["TOPLAM GELİR", 220.0], ["TOPLAM GİDER", 260.0]]
	var lbls: Array = []
	for s in satirlar:
		UI.etiket(ic, s[0], 22, UI.KREM, Rect2(50, s[1], 300, 38), HORIZONTAL_ALIGNMENT_LEFT)
		lbls.append(UI.etiket(ic, "", 30, UI.GOLD, Rect2(330, s[1], 340, 38), HORIZONTAL_ALIGNMENT_RIGHT))
	para_lbl = lbls[0]
	gelir_lbl = lbls[1]
	gider_lbl = lbls[2]
	UI.panel(ic, Rect2(50, 304, 620, 2), Color(0.91, 0.69, 0.29), Color(0, 0, 0, 0), 1)
	UI.etiket(ic, "NET DEĞER (tüm varlıklar)", 20, UI.SOLUK, Rect2(50, 316, 330, 44), HORIZONTAL_ALIGNMENT_LEFT)
	net_lbl = UI.etiket(ic, "", 30, UI.YESIL, Rect2(380, 316, 290, 44), HORIZONTAL_ALIGNMENT_RIGHT)

	# günlük çark
	UI.panel(ic, Rect2(30, 384, 660, 92), Color(0.22, 0.10, 0.18), Color(0.95, 0.70, 0.30), 22)
	UI.etiket(ic, "GÜNLÜK ÇARK", 24, UI.GOLD, Rect2(50, 388, 360, 40), HORIZONTAL_ALIGNMENT_LEFT)
	cark_lbl = UI.etiket(ic, "", 18, UI.KREM, Rect2(50, 428, 420, 40), HORIZONTAL_ALIGNMENT_LEFT)
	cark_btn = UI.buton(ic, "ÇEVİR", Rect2(476, 398, 200, 64), Color(0.78, 0.22, 0.16), 26)
	cark_btn.pressed.connect(_dokun.bind(ana.cark_ac))

	# dükkanlar
	UI.etiket(ic, "DÜKKANLARIM · hepsi açık, istediğini oyna", 22, UI.GOLD, Rect2(34, 488, 660, 30), HORIZONTAL_ALIGNMENT_LEFT)
	var idler: Array = ["cay", "manav"]
	idler.append_array(DVERI.SIRA)
	for i in range(idler.size()):
		var id: String = idler[i]
		var kx := 24.0 + float(i % 3) * 226.0
		var ky := 522.0 + float(i / 3) * 262.0
		UI.panel(ic, Rect2(kx, ky, 212, 250), Color(0.14, 0.09, 0.07), UI.GOLD, 20)
		var resim: Control
		var veri: Callable
		match id:
			"cay":
				resim = KartCayS.new()
				veri = func(): return [ana.cay.calisan_sayisi(), ana.cay.faz == ana.cay.Faz.ACIK]
			"manav":
				resim = KartManavS.new()
				veri = func(): return [ana.manav.calisan_sayisi(), ana.manav.faz == ana.manav.Faz.ACIK]
			_:
				var kd := KartDukkanS.new()
				kd.dukkan = ana.dukkanlar[id]
				resim = kd
				var dk = ana.dukkanlar[id]
				veri = func(): return [dk.calisan_sayisi() if dk.isci_var() else 0, dk.faz == dk.Faz.ACIK]
		resim.position = Vector2(kx + 6, ky + 6)
		resim.size = Vector2(200, 118)
		resim.clip_contents = true
		resim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.add_child(resim)
		kartlar[id] = resim
		var isci := AnimS.new()
		isci.tur = "isci"
		isci.veri_fn = veri
		isci.position = resim.position
		isci.size = resim.size
		isci.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.add_child(isci)
		var ad := "S.B Çay Ocağı"
		if id == "manav":
			ad = "S.B Manav"
		elif id != "cay":
			ad = str(DVERI.veri(id)["ad"])
		UI.etiket(ic, ad, 19 if ad.length() < 16 else 16, UI.GOLD, Rect2(kx, ky + 126, 212, 30))
		durum_lbl[id] = UI.etiket(ic, "", 14, UI.KREM, Rect2(kx + 6, ky + 156, 200, 90))
		_kart_btn(Rect2(kx, ky, 212, 250), ana.dukkan_ac.bind(id))

	var y0 := 522.0 + 3.0 * 262.0 + 4.0
	UI.etiket(ic, "İŞ DÜNYASI", 22, UI.GOLD, Rect2(34, y0, 400, 30), HORIZONTAL_ALIGNMENT_LEFT)
	var tanim := [["banka", "BANKA", 30.0], ["liderlik", "LİDERLİK", 255.0], ["rakipler", "RAKİPLER", 480.0]]
	for t in tanim:
		UI.panel(ic, Rect2(t[2], y0 + 36, 210, 150), Color(0.14, 0.09, 0.07), UI.GOLD, 20)
		var ik := IkonS.new()
		ik.tur = t[0]
		ik.position = Vector2(t[2], y0 + 42)
		ik.size = Vector2(210, 100)
		ik.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.add_child(ik)
		UI.etiket(ic, t[1], 22, UI.GOLD, Rect2(t[2], y0 + 144, 210, 34))
		_kart_btn(Rect2(t[2], y0 + 36, 210, 150), ana.ekran_ac.bind(t[0]))

	var y1 := y0 + 200.0
	UI.etiket(ic, "SON HABERLER", 22, UI.GOLD, Rect2(34, y1, 400, 30), HORIZONTAL_ALIGNMENT_LEFT)
	UI.panel(ic, Rect2(30, y1 + 36, 660, 250), Color(0.10, 0.06, 0.04, 0.9), Color(0.50, 0.38, 0.22), 20)
	for i in range(4):
		haber_lbl.append(UI.etiket(ic, "", 17, UI.KREM, Rect2(48, y1 + 46 + i * 58, 624, 54), HORIZONTAL_ALIGNMENT_LEFT))
	UI.etiket(ic, "Sayfayı parmağınla kaydır · Dükkana dokun: kaldığın yerden devam.", 16, UI.SOLUK, Rect2(30, y1 + 296, 660, 26))


# ana sayfa açılınca yumuşak geliş
func giris_animasyonu() -> void:
	ic.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(ic, "modulate:a", 1.0, 0.25)


func _surum_dokun() -> void:
	var g = ana.guncelleme
	if g.yeni_var:
		g.uyari_goster()
	else:
		g.kontrol_et()


# ------------------------------------------------------------ kaydırma
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or ana.ust_katman_acik():
		basili = false
		return
	if e is InputEventMouseButton:
		var mb := e as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				basili = true
				suruklendi = false
				bas_y = mb.position.y
				bas_kaydir = kaydir
			else:
				basili = false
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_kaydir_ayarla(kaydir + 80.0)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_kaydir_ayarla(kaydir - 80.0)
	elif e is InputEventMouseMotion and basili:
		var my := (e as InputEventMouseMotion).position.y
		# pencere ölçeği farklı olabilir: oyun koordinatına çevir
		var fark := (bas_y - my) * get_viewport_transform().affine_inverse().get_scale().y
		if absf(fark) > 18.0:
			suruklendi = true
		if suruklendi:
			_kaydir_ayarla(bas_kaydir + fark)


func _kaydir_ayarla(v: float) -> void:
	kaydir = clampf(v, 0.0, ICERIK_H - 1280.0)
	ic.position.y = -kaydir


# ------------------------------------------------------------ güncelleme
func guncelle() -> void:
	var d = ana.dunya
	var nd: float = d.net_deger()
	var hedef := {"para": d.para, "gelir": d.toplam_gelir, "gider": d.toplam_gider, "net": nd}
	for k in hedef.keys():
		if ilk:
			gosterilen[k] = float(hedef[k])
		else:
			var fark: float = float(hedef[k]) - float(gosterilen[k])
			gosterilen[k] = float(hedef[k]) if absf(fark) < 1.0 else float(gosterilen[k]) + fark * 0.12
	ilk = false
	para_lbl.text = ana._para_metni(gosterilen["para"])
	para_lbl.add_theme_color_override("font_color", UI.GOLD if d.para >= 0.0 else UI.KIRMIZI)
	gelir_lbl.text = ana._para_metni(gosterilen["gelir"])
	gelir_lbl.add_theme_color_override("font_color", UI.YESIL)
	gider_lbl.text = ana._para_metni(gosterilen["gider"])
	gider_lbl.add_theme_color_override("font_color", UI.KIRMIZI)
	net_lbl.text = ana._para_metni(gosterilen["net"])
	net_lbl.add_theme_color_override("font_color", UI.YESIL if nd >= 0.0 else UI.KIRMIZI)
	sira_lbl.text = "Sıran: #%d / %d" % [d.siram(), d.siralama().size()]

	var g = ana.guncelleme
	surum_lbl.text = g.durum
	surum_lbl.add_theme_color_override("font_color", UI.YESIL if g.yeni_var else UI.SOLUK)
	surum_btn.text = "GÜNCELLE" if g.yeni_var else "KONTROL ET"
	UI.renk_ayarla(surum_btn, Color(0.78, 0.22, 0.16) if g.yeni_var else Color(0.30, 0.45, 0.65))

	var hak := CarkS.hak_var(d)
	cark_btn.disabled = not hak
	cark_btn.text = "ÇEVİR" if hak else "YARIN"
	if hak and cark_tween == null:
		cark_btn.pivot_offset = cark_btn.size * 0.5
		cark_tween = create_tween().set_loops()
		cark_tween.tween_property(cark_btn, "scale", Vector2(1.08, 1.08), 0.5).set_trans(Tween.TRANS_SINE)
		cark_tween.tween_property(cark_btn, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_SINE)
	elif not hak and cark_tween != null:
		cark_tween.kill()
		cark_tween = null
		cark_btn.scale = Vector2.ONE
	var ek := ""
	if d.cark_talep_gun > 0:
		ek = " · Müşteri bonusu: %d gün" % d.cark_talep_gun
	cark_lbl.text = ("Bugünkü hakkın seni bekliyor!" if hak else "Bugün çevirdin, yarın yeni hak.") + ek

	_durum_yaz("cay", ana.cay.hub_durum())
	kartlar["cay"].acik = ana.cay.faz == ana.cay.Faz.ACIK
	_durum_yaz("manav", ana.manav.hub_durum())
	kartlar["manav"].kilitli = false
	kartlar["manav"].acik = ana.manav.faz == ana.manav.Faz.ACIK
	for id in DVERI.SIRA:
		_durum_yaz(id, ana.dukkanlar[id].hub_durum())
	for i in range(haber_lbl.size()):
		haber_lbl[i].text = ("• " + String(d.haberler[i])) if i < d.haberler.size() else ""


func _durum_yaz(id: String, dr: Array) -> void:
	durum_lbl[id].text = dr[0]
	durum_lbl[id].add_theme_color_override("font_color", dr[1])
