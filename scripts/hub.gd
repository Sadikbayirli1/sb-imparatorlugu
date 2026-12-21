extends Control
## Ana sayfa (v0.7, baştan tasarım): sade ve büyük.
##  Üst: seviye rozeti, ad ve unvan, oyun günü ve saati, kasa (sayarak değişir), net değer, sıra.
##  Orta: mevsim şeridi, haber kayan yazısı, büyük dükkan satırları (parmakla kaydırılır, savurunca kayar).
##  Alt: sabit gezinme çubuğu (ÇARK, GÖREVLER, BANKA, SIRALAMA, DAHA), rozetli.
##  Arka plan: oyunun saatine göre gündüz-gece gökyüzü ve mevsim süsü (kar, yaprak, çiçek, güneş).

const UI := preload("res://scripts/ui.gd")
const KartCayS := preload("res://scripts/kart_cay.gd")
const KartManavS := preload("res://scripts/kart_manav.gd")
const KartDukkanS := preload("res://scripts/kart_dukkan.gd")
const CarkS := preload("res://scripts/cark.gd")
const DVERI := preload("res://scripts/dveri.gd")
const AnimS := preload("res://scripts/hub_anim.gd")
const IlerlemeS := preload("res://scripts/ilerleme.gd")
const SezonS := preload("res://scripts/sezon.gd")
const GunS := preload("res://scripts/gunisigi.gd")
const FxS := preload("res://scripts/fx.gd")

const LISTE_Y := 236.0
const LISTE_H := 908.0
const NAV_Y := 1150.0
const SATIR_H := 168.0

var ana
var t: float = 0.0
var kap: Control
var ic: Control
var icerik_h: float = 1000.0
var ust: Control
var rozet: Control
var ad_lbl: Label
var unvan_lbl: Label
var gun_lbl: Label
var para_lbl: Label
var net_lbl: Label
var sira_btn: Button
var sezon_lbl: Label
var haber_lbl: Label
var haber_kap: Control
var haber_x: float = 700.0
var haber_metin: String = ""
var guncel_kart: Control
var satirlar := {}          # id -> {kok, durum, kart, cip, arka}
var sira: Array = []        # satır id sırası
var nav := {}               # id -> NavIkon
var gosterilen_para: float = 0.0
var gosterilen_net: float = 0.0
var ilk: bool = true

# kaydırma
var basili: bool = false
var bas_y: float = 0.0
var bas_kaydir: float = 0.0
var suruklendi: bool = false
var kaydir: float = 0.0
var hiz: float = 0.0
var son_y: float = 0.0
var son_t: float = 0.0


# ------------------------------------------------------------------ iç çizim sınıfları
class Rozet extends Control:
	var hub = null

	func _draw() -> void:
		if hub == null:
			return
		var il = hub.ana.ilerleme
		var m := size * 0.5
		var tt: float = hub.t
		draw_circle(m, 58, Color(0.10, 0.06, 0.04, 0.9))
		draw_arc(m, 52, 0, TAU, 48, Color(0.30, 0.22, 0.14), 9)
		var o: float = il.xp_oran()
		if o > 0.005:
			draw_arc(m, 52, -PI * 0.5, -PI * 0.5 + TAU * o, 48, Color(0.50, 0.92, 0.50), 9, true)
		draw_circle(m, 44, Color(0.78, 0.55, 0.15))
		draw_circle(m, 38, Color(0.95, 0.75, 0.25))
		var parla := fmod(tt * 0.6, 3.0)
		if parla < 1.0:
			var a := parla * TAU
			draw_arc(m, 40, a, a + 0.6, 8, Color(1, 1, 1, 0.6), 4)
		var f := ThemeDB.fallback_font
		draw_string(f, m + Vector2(-44, 4), str(il.seviye), HORIZONTAL_ALIGNMENT_CENTER, 88, 38, Color(0.28, 0.14, 0.04))
		draw_string(f, m + Vector2(-44, 26), "SEVİYE", HORIZONTAL_ALIGNMENT_CENTER, 88, 13, Color(0.35, 0.18, 0.06))


class Susleme extends Control:
	var hub = null

	func _draw() -> void:
		if hub == null or hub.ana.fx.dusuk:
			return
		var tt: float = hub.t
		var tur: String = SezonS.sezon()["susu"]
		for k in range(34):
			var hizk := 28.0 + float(k % 5) * 11.0
			var x := fmod(k * 137.0 + sin(tt * 0.6 + k) * 26.0 + 720.0, 720.0)
			var y := fmod(tt * hizk + k * 97.0, 1300.0) - 20.0
			match tur:
				"kar":
					draw_circle(Vector2(x, y), 2.0 + float(k % 3), Color(1, 1, 1, 0.55))
				"yaprak":
					var r := Color(0.90, 0.45 + float(k % 3) * 0.1, 0.15, 0.55)
					var d := tt * 2.0 + k
					var v1 := Vector2(cos(d), sin(d))
					var v2 := Vector2(-sin(d), cos(d))
					var p := Vector2(x, y)
					draw_colored_polygon(PackedVector2Array([p + v1 * 7, p + v2 * 3, p - v1 * 7, p - v2 * 3]), r)
				"cicek":
					var r2 := Color(1.0, 0.70 + float(k % 2) * 0.15, 0.82, 0.5)
					draw_circle(Vector2(x, y), 3.5, r2)
					draw_circle(Vector2(x + 3, y + 2), 2.5, r2)
				_:
					if k < 12:
						var a := 0.10 + 0.10 * sin(tt * 2.0 + k)
						draw_circle(Vector2(x, fmod(k * 211.0 + tt * 12.0, 1280.0)), 3.0, Color(1, 0.95, 0.6, a * 3.0))


class NavIkon extends Control:
	var tur: String = ""
	var yazi: String = ""
	var rozet: int = 0
	var nabiz: bool = false
	var basik: float = 0.0
	var hub = null

	func _draw() -> void:
		var tt: float = hub.t if hub != null else 0.0
		var c := Vector2(size.x * 0.5, 44)
		var s := 1.0 - basik * 0.12 + (0.06 * sin(tt * 6.0) if nabiz else 0.0)
		var A := Color(0.99, 0.84, 0.42)
		draw_set_transform(c, 0.0, Vector2(s, s))
		match tur:
			"cark":
				var d := tt * (2.0 if nabiz else 0.3)
				var renk := [Color(0.85, 0.35, 0.30), Color(0.95, 0.65, 0.20), Color(0.30, 0.65, 0.35), Color(0.25, 0.50, 0.80)]
				for k in range(8):
					var a0 := d + TAU * k / 8.0
					var pts := PackedVector2Array([Vector2.ZERO])
					for j in range(5):
						var a := a0 + TAU / 8.0 * j / 4.0
						pts.append(Vector2(cos(a), sin(a)) * 26)
					draw_colored_polygon(pts, renk[k % 4])
				draw_circle(Vector2.ZERO, 7, A)
				draw_colored_polygon(PackedVector2Array([Vector2(-6, -34), Vector2(6, -34), Vector2(0, -22)]), Color.WHITE)
			"gorev":
				draw_rect(Rect2(-20, -26, 40, 52), Color(0.95, 0.90, 0.78))
				draw_rect(Rect2(-10, -30, 20, 9), Color(0.55, 0.40, 0.25))
				for k in range(3):
					draw_line(Vector2(-12, -12 + k * 13), Vector2(-7, -7 + k * 13), Color(0.25, 0.6, 0.3), 3)
					draw_line(Vector2(-7, -7 + k * 13), Vector2(-1, -16 + k * 13), Color(0.25, 0.6, 0.3), 3)
					draw_line(Vector2(3, -10 + k * 13), Vector2(15, -10 + k * 13), Color(0.5, 0.45, 0.4), 3)
			"banka":
				draw_colored_polygon(PackedVector2Array([Vector2(-28, -12), Vector2(0, -30), Vector2(28, -12)]), A)
				for k in range(4):
					draw_rect(Rect2(-22 + k * 13, -9, 7, 28), Color(0.95, 0.90, 0.75))
				draw_rect(Rect2(-30, 20, 60, 7), A)
			"sira":
				draw_rect(Rect2(-28, 0, 18, 24), Color(0.75, 0.75, 0.80))
				draw_rect(Rect2(-9, -14, 18, 38), A)
				draw_rect(Rect2(10, 8, 18, 16), Color(0.80, 0.55, 0.30))
				FxS.yildiz_ciz(self, Vector2(0, -26), 9, A, 0.0)
			"daha":
				draw_circle(Vector2(0, -8), 13, Color(0.96, 0.80, 0.62))
				draw_colored_polygon(PackedVector2Array([Vector2(-22, 26), Vector2(-16, 8), Vector2(16, 8), Vector2(22, 26)]), Color(0.30, 0.45, 0.70))
				draw_arc(Vector2(0, -12), 13, PI * 1.05, TAU - 0.15, 10, Color(0.2, 0.12, 0.08), 6)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var f := ThemeDB.fallback_font
		draw_string(f, Vector2(0, 104), yazi, HORIZONTAL_ALIGNMENT_CENTER, size.x, 18, Color(0.97, 0.92, 0.80))
		if rozet > 0:
			var rp := Vector2(size.x * 0.5 + 30, 18)
			var rs := 1.0 + 0.15 * sin(tt * 8.0)
			draw_circle(rp, 15 * rs, Color(0.90, 0.20, 0.15))
			draw_string(f, rp + Vector2(-15, 7), str(rozet) if rozet < 10 else "9+", HORIZONTAL_ALIGNMENT_CENTER, 30, 18, Color.WHITE)


class InsaatKart extends Control:
	var hub = null

	func _process(_d: float) -> void:
		if is_visible_in_tree():
			queue_redraw()

	func _draw() -> void:
		var tt: float = hub.t if hub != null else 0.0
		var w := size.x
		var h := size.y
		draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, h), Vector2(0, h)]),
			PackedColorArray([Color(0.55, 0.75, 0.95), Color(0.55, 0.75, 0.95), Color(0.85, 0.90, 0.95), Color(0.85, 0.90, 0.95)]))
		draw_rect(Rect2(0, h - 18, w, 18), Color(0.55, 0.42, 0.28))
		var kat := 4
		var yuk := fmod(tt * 0.25, 1.0)
		var bitmis := int(yuk * float(kat + 1))
		for k in range(mini(bitmis, kat)):
			draw_rect(Rect2(40, h - 18 - (k + 1) * 18, 76, 17), Color(0.92, 0.80, 0.62))
			for j in range(3):
				draw_rect(Rect2(48 + j * 24, h - 14 - (k + 1) * 18, 12, 9), Color(0.55, 0.75, 0.95))
		draw_rect(Rect2(150, 14, 6, h - 32), Color(0.95, 0.75, 0.15))
		draw_rect(Rect2(90, 14, 100, 6), Color(0.95, 0.75, 0.15))
		var kx := 100.0 + 40.0 * (0.5 + 0.5 * sin(tt * 1.2))
		var ky := 30.0 + 30.0 * (0.5 + 0.5 * cos(tt * 1.2))
		draw_line(Vector2(kx, 20), Vector2(kx, ky), Color(0.2, 0.2, 0.2), 2)
		draw_rect(Rect2(kx - 8, ky, 16, 10), Color(0.75, 0.35, 0.25))


# ------------------------------------------------------------------ kurulum
func kur(a) -> void:
	ana = a
	position = Vector2.ZERO
	size = Vector2(720, 1280)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	var sus := Susleme.new()
	sus.hub = self
	sus.size = Vector2(720, 1280)
	sus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sus)
	_ust_kur()
	_liste_kur()
	_nav_kur()


func _ust_kur() -> void:
	ust = Control.new()
	ust.size = Vector2(720, 232)
	ust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ust)
	UI.panel(ust, Rect2(10, 8, 700, 128), Color(0.08, 0.05, 0.04, 0.72), Color(0.99, 0.84, 0.42, 0.55), 30)
	rozet = Rozet.new()
	rozet.hub = self
	rozet.position = Vector2(14, 12)
	rozet.size = Vector2(120, 120)
	rozet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ust.add_child(rozet)
	ad_lbl = UI.etiket(ust, "", 28, UI.GOLD, Rect2(140, 14, 270, 40), HORIZONTAL_ALIGNMENT_LEFT)
	ad_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	ad_lbl.clip_text = true
	unvan_lbl = UI.etiket(ust, "", 18, UI.KREM, Rect2(140, 52, 270, 28), HORIZONTAL_ALIGNMENT_LEFT)
	gun_lbl = UI.etiket(ust, "", 17, UI.SARI, Rect2(140, 82, 280, 44), HORIZONTAL_ALIGNMENT_LEFT)
	para_lbl = UI.etiket(ust, "", 38, UI.GOLD, Rect2(400, 12, 296, 52), HORIZONTAL_ALIGNMENT_RIGHT)
	para_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	para_lbl.pivot_offset = Vector2(296, 26)
	net_lbl = UI.etiket(ust, "", 17, UI.SOLUK, Rect2(400, 60, 296, 26), HORIZONTAL_ALIGNMENT_RIGHT)
	var rz_btn := Button.new()
	rz_btn.flat = true
	rz_btn.focus_mode = Control.FOCUS_NONE
	rz_btn.position = Vector2(10, 8)
	rz_btn.size = Vector2(400, 128)
	rz_btn.pressed.connect(func(): ana.ekran_ac("daha"))
	ust.add_child(rz_btn)
	sira_btn = UI.buton(ust, "", Rect2(540, 88, 156, 42), Color(0.55, 0.40, 0.12), 19)
	sira_btn.pressed.connect(func(): ana.ekran_ac("liderlik"))
	# mevsim şeridi
	var sz: Dictionary = SezonS.sezon()
	UI.panel(ust, Rect2(10, 142, 700, 46), Color(sz["renk"]).darkened(0.65), Color(sz["renk"]), 23)
	sezon_lbl = UI.etiket(ust, "", 18, Color(sz["renk"]).lightened(0.4), Rect2(24, 142, 672, 46))
	sezon_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	sezon_lbl.clip_text = true
	# haber kayan yazısı
	haber_kap = Control.new()
	haber_kap.position = Vector2(10, 194)
	haber_kap.size = Vector2(700, 36)
	haber_kap.clip_contents = true
	haber_kap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ust.add_child(haber_kap)
	UI.panel(haber_kap, Rect2(0, 0, 700, 36), Color(0.06, 0.04, 0.03, 0.75), Color(0, 0, 0, 0), 18)
	haber_lbl = UI.etiket(haber_kap, "", 18, UI.KREM, Rect2(700, 0, 3000, 36), HORIZONTAL_ALIGNMENT_LEFT)
	haber_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF


func _liste_kur() -> void:
	kap = Control.new()
	kap.position = Vector2(0, LISTE_Y)
	kap.size = Vector2(720, LISTE_H)
	kap.clip_contents = true
	kap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kap)
	ic = Control.new()
	ic.size = Vector2(720, 2000)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kap.add_child(ic)
	# güncelleme kartı (yalnızca yeni sürüm varsa görünür)
	guncel_kart = Control.new()
	guncel_kart.size = Vector2(680, 104)
	guncel_kart.position = Vector2(20, 8)
	guncel_kart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	guncel_kart.visible = false
	ic.add_child(guncel_kart)
	UI.panel(guncel_kart, Rect2(0, 0, 680, 104), Color(0.35, 0.10, 0.08), Color(1.0, 0.55, 0.35), 24)
	UI.etiket(guncel_kart, "YENİ GÜNCELLEME VAR!", 26, UI.GOLD, Rect2(20, 10, 420, 40), HORIZONTAL_ALIGNMENT_LEFT)
	UI.etiket(guncel_kart, "Tek tuş: oyun kendisi indirir ve kurar.", 17, UI.KREM, Rect2(20, 52, 420, 40), HORIZONTAL_ALIGNMENT_LEFT)
	var gb := UI.buton(guncel_kart, "GÜNCELLE", Rect2(450, 16, 214, 72), Color(0.78, 0.22, 0.16), 26)
	gb.pressed.connect(_dokun.bind(func(): ana.guncelleme.uyari_goster()))
	var idler: Array = ["cay", "manav"]
	idler.append_array(DVERI.SIRA)
	idler.append("muteahhit")
	sira = idler
	for id in idler:
		_satir_kur(id)
	_yerlesim()


func _satir_kur(id: String) -> void:
	var kok := Control.new()
	kok.size = Vector2(680, SATIR_H - 12)
	kok.pivot_offset = kok.size * 0.5
	kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.add_child(kok)
	var arka := UI.panel(kok, Rect2(0, 0, 680, SATIR_H - 12), Color(0.14, 0.09, 0.07, 0.95), Color(0.55, 0.40, 0.22), 24)
	var resim: Control
	var ad := "S.B Çay Ocağı"
	match id:
		"cay":
			resim = KartCayS.new()
		"manav":
			resim = KartManavS.new()
			ad = "S.B Manav"
		"muteahhit":
			var ik := InsaatKart.new()
			ik.hub = self
			resim = ik
			ad = "S.B Müteahhitlik"
		_:
			var kd := KartDukkanS.new()
			kd.dukkan = ana.dukkanlar[id]
			resim = kd
			ad = str(DVERI.veri(id)["ad"])
	resim.position = Vector2(12, 12)
	resim.size = Vector2(200, SATIR_H - 36)
	resim.clip_contents = true
	resim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(resim)
	if id != "muteahhit":
		var isci := AnimS.new()
		isci.tur = "isci"
		isci.veri_fn = _isci_veri.bind(id)
		isci.position = resim.position
		isci.size = resim.size
		isci.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kok.add_child(isci)
	UI.etiket(kok, ad, 25, UI.GOLD, Rect2(228, 8, 400, 38), HORIZONTAL_ALIGNMENT_LEFT)
	var durum := UI.etiket(kok, "", 16, UI.KREM, Rect2(228, 44, 410, 60), HORIZONTAL_ALIGNMENT_LEFT)
	var cip := UI.etiket(kok, "", 16, UI.SARI, Rect2(228, 104, 410, 40), HORIZONTAL_ALIGNMENT_LEFT)
	UI.etiket(kok, "›", 54, Color(0.99, 0.84, 0.42, 0.7), Rect2(630, 30, 44, 90))
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.size = kok.size
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	kok.add_child(b)
	b.button_down.connect(_bas.bind(kok, true))
	b.button_up.connect(_bas.bind(kok, false))
	b.pressed.connect(_dokun.bind(_satir_ac.bind(id)))
	satirlar[id] = {"kok": kok, "durum": durum, "cip": cip, "kart": resim, "arka": arka}


func _isci_veri(id: String) -> Array:
	match id:
		"cay":
			return [ana.cay.calisan_sayisi(), ana.cay.faz == ana.cay.Faz.ACIK]
		"manav":
			return [ana.manav.calisan_sayisi(), ana.manav.faz == ana.manav.Faz.ACIK]
	var dk = ana.dukkanlar[id]
	return [dk.calisan_sayisi() if dk.isci_var() else 0, dk.faz == dk.Faz.ACIK]


func _yerlesim() -> void:
	var y := 8.0
	guncel_kart.visible = ana.guncelleme != null and ana.guncelleme.yeni_var
	if guncel_kart.visible:
		guncel_kart.position.y = y
		y += 116.0
	for id in sira:
		satirlar[id]["kok"].position = Vector2(20, y)
		y += SATIR_H
	icerik_h = y + 40.0
	ic.size.y = icerik_h
	_kaydir_ayarla(kaydir)


func _nav_kur() -> void:
	UI.panel(self, Rect2(-4, NAV_Y, 728, 134), Color(0.07, 0.04, 0.03, 0.97), Color(0.99, 0.84, 0.42, 0.5), 0)
	var tanim := [["cark", "ÇARK"], ["gorev", "GÖREVLER"], ["banka", "BANKA"], ["sira", "SIRALAMA"], ["daha", "DAHA"]]
	for i in range(tanim.size()):
		var n := NavIkon.new()
		n.tur = tanim[i][0]
		n.yazi = tanim[i][1]
		n.hub = self
		n.position = Vector2(i * 144.0, NAV_Y + 6)
		n.size = Vector2(144, 120)
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(n)
		nav[tanim[i][0]] = n
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.position = n.position
		b.size = n.size
		add_child(b)
		b.button_down.connect(_nav_basik.bind(n, 1.0))
		b.button_up.connect(_nav_basik.bind(n, 0.0))
		b.pressed.connect(_nav_bas.bind(tanim[i][0]))


func _nav_basik(n, v: float) -> void:
	n.basik = v


func _nav_bas(tur: String) -> void:
	ana.titret(15)
	match tur:
		"cark":
			ana.cark_ac()
		"gorev":
			ana.ekran_ac("gorevler")
		"banka":
			ana.ekran_ac("banka")
		"sira":
			ana.ekran_ac("liderlik")
		"daha":
			ana.ekran_ac("daha")


func _bas(kok: Control, asagi: bool) -> void:
	var tw := kok.create_tween()
	tw.tween_property(kok, "scale", Vector2(0.97, 0.97) if asagi else Vector2.ONE, 0.08 if asagi else 0.18).set_trans(Tween.TRANS_BACK)


func _dokun(cb: Callable) -> void:
	if suruklendi:
		return
	cb.call()


func _satir_ac(id: String) -> void:
	ana.titret(20)
	var s: Dictionary = satirlar[id]
	ana.fx.halka(s["kok"].global_position + Vector2(340, 78), Color(1, 0.9, 0.5), 200.0, 0.35)
	if id == "muteahhit":
		ana.ekran_ac("muteahhit")
	else:
		ana.dukkan_ac(id)


# ana sayfa açılınca: satırlar sırayla kayarak gelir
func giris_animasyonu() -> void:
	_yerlesim()
	if ana.fx.dusuk:
		return
	ust.modulate.a = 0.0
	var tw0 := create_tween()
	tw0.tween_property(ust, "modulate:a", 1.0, 0.3)
	var i := 0
	for id in sira:
		var kok: Control = satirlar[id]["kok"]
		if kok.position.y - kaydir > LISTE_H + 40.0 or kok.position.y - kaydir < -SATIR_H:
			continue
		kok.modulate.a = 0.0
		kok.position.x = 120.0
		var tw := create_tween().set_parallel(true)
		tw.tween_property(kok, "position:x", 20.0, 0.45).set_delay(0.05 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(kok, "modulate:a", 1.0, 0.3).set_delay(0.05 * i)
		i += 1


# ------------------------------------------------------------------ kaydırma (savurmalı)
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or ana.ust_katman_acik():
		basili = false
		return
	var olcek := get_viewport_transform().affine_inverse().get_scale().y
	if e is InputEventMouseButton:
		var mb := e as InputEventMouseButton
		var oy := (get_viewport_transform().affine_inverse() * mb.position).y
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if oy >= LISTE_Y and oy <= LISTE_Y + LISTE_H:
					basili = true
					suruklendi = false
					bas_y = mb.position.y
					bas_kaydir = kaydir
					son_y = mb.position.y
					son_t = Time.get_ticks_msec() / 1000.0
					hiz = 0.0
			else:
				basili = false
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_kaydir_ayarla(kaydir + 90.0)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_kaydir_ayarla(kaydir - 90.0)
	elif e is InputEventMouseMotion and basili:
		var my := (e as InputEventMouseMotion).position.y
		var fark := (bas_y - my) * olcek
		if absf(fark) > 18.0:
			suruklendi = true
		if suruklendi:
			_kaydir_ayarla(bas_kaydir + fark)
			var simdi := Time.get_ticks_msec() / 1000.0
			var dt := maxf(simdi - son_t, 0.001)
			hiz = lerpf(hiz, (son_y - my) * olcek / dt, 0.5)
			son_y = my
			son_t = simdi


func _kaydir_ayarla(v: float) -> void:
	kaydir = clampf(v, 0.0, maxf(0.0, icerik_h - LISTE_H))
	ic.position.y = -kaydir


# ------------------------------------------------------------------ her kare
func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	t += dt
	if not basili and absf(hiz) > 5.0:
		_kaydir_ayarla(kaydir + hiz * dt)
		hiz *= pow(0.05, dt)
		if kaydir <= 0.0 or kaydir >= icerik_h - LISTE_H:
			hiz = 0.0
	elif not basili:
		hiz = 0.0
		suruklendi = false
	haber_x -= dt * 90.0
	if haber_x < -haber_lbl.size.x:
		haber_x = 700.0
	haber_lbl.position.x = haber_x
	queue_redraw()
	rozet.queue_redraw()
	for k in nav.keys():
		nav[k].queue_redraw()
	para_lbl.scale = Vector2.ONE * (1.0 + ana.fx.para_nabiz * 0.15)


func _draw() -> void:
	var f: float = ana.oyun_saati() if ana != null else 0.5
	GunS.gok_ciz(self, Rect2(0, 0, 720, 420), f, t)
	# şehir silueti: akşam ve gece pencereler yanar
	var kar := GunS.karanlik(f)
	var sil := Color(0.10, 0.07, 0.08).lerp(Color(0.04, 0.03, 0.06), kar)
	for k in range(12):
		var bx := k * 64.0 - 10.0
		var bh := 90.0 + fmod(k * 53.0, 120.0)
		draw_rect(Rect2(bx, 420 - bh, 58, bh), sil)
		for j in range(int(bh / 26.0)):
			var yan := (GunS.gece_mi(f) or f > 0.85) and int(k * 7 + j * 3) % 3 != 0
			if yan:
				draw_rect(Rect2(bx + 12, 430 - bh + j * 26, 10, 12), Color(1, 0.85, 0.45, 0.85))
				draw_rect(Rect2(bx + 34, 430 - bh + j * 26, 10, 12), Color(1, 0.85, 0.45, 0.6))
	draw_polygon(PackedVector2Array([Vector2(0, 420), Vector2(720, 420), Vector2(720, 1280), Vector2(0, 1280)]),
		PackedColorArray([Color(0.16, 0.09, 0.07), Color(0.16, 0.09, 0.07), Color(0.07, 0.04, 0.03), Color(0.07, 0.04, 0.03)]))
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(720, 0), Vector2(720, 420), Vector2(0, 420)]),
		PackedColorArray([Color(0, 0, 0, 0.15), Color(0, 0, 0, 0.15), Color(0.16, 0.09, 0.07, 0.55), Color(0.16, 0.09, 0.07, 0.55)]))


func guncelle() -> void:
	var d = ana.dunya
	var il = ana.ilerleme
	var nd: float = d.net_deger()
	if ilk:
		gosterilen_para = d.para
		gosterilen_net = nd
		ilk = false
	var fp: float = d.para - gosterilen_para
	gosterilen_para = d.para if absf(fp) < 1.0 else gosterilen_para + fp * 0.12
	var fn: float = nd - gosterilen_net
	gosterilen_net = nd if absf(fn) < 1.0 else gosterilen_net + fn * 0.12
	para_lbl.text = "₺ " + ana._para_metni(gosterilen_para).trim_suffix(" TL")
	para_lbl.add_theme_color_override("font_color", UI.GOLD if d.para >= 0.0 else UI.KIRMIZI)
	net_lbl.text = "Net değer: %s" % ana._para_metni(gosterilen_net)
	sira_btn.text = "♛ #%d / %d" % [d.siram(), d.siralama().size()]
	ad_lbl.text = "Patron" if d.oyuncu_adi == "Sen" else d.oyuncu_adi
	unvan_lbl.text = IlerlemeS.unvan(il.seviye)
	gun_lbl.text = "OYUNDA %d. GÜN · %s" % [ana.oyun_gunu(), GunS.donem(ana.oyun_saati())]
	sezon_lbl.text = "%s  ·  %s" % [SezonS.ozet(), SezonS.bonus_metni()]
	var hm := ""
	for i in range(mini(d.haberler.size(), 5)):
		hm += "   ◆   " + str(d.haberler[i])
	if hm == "":
		hm = "   ◆   Mahallede sakin bir gün. Dükkanlarını aç, imparatorluğunu kur!"
	if hm != haber_metin:
		haber_metin = hm
		haber_lbl.text = hm
		haber_lbl.size.x = haber_lbl.get_minimum_size().x + 20.0
	var gv: bool = ana.guncelleme.yeni_var
	if gv != guncel_kart.visible:
		_yerlesim()
	# rozetler
	var hak: bool = CarkS.hak_var(d) or il.ekstra_cark_hak
	nav["cark"].rozet = 1 if hak else 0
	nav["cark"].nabiz = hak
	nav["gorev"].rozet = il.hazir_sayisi()
	nav["gorev"].nabiz = nav["gorev"].rozet > 0
	# dükkan satırları
	_durum_yaz("cay", ana.cay.hub_durum(), ana.cay.gun, ana.cay.bugun_gelir())
	satirlar["cay"]["kart"].acik = ana.cay.faz == ana.cay.Faz.ACIK
	_durum_yaz("manav", ana.manav.hub_durum(), ana.manav.gun, ana.manav.bugun_gelir())
	satirlar["manav"]["kart"].kilitli = false
	satirlar["manav"]["kart"].acik = ana.manav.faz == ana.manav.Faz.ACIK
	for id in DVERI.SIRA:
		_durum_yaz(id, ana.dukkanlar[id].hub_durum(), ana.dukkanlar[id].gun, ana.dukkanlar[id].bugun_gelir())
	var m: Control = ana.muteahhit
	satirlar["muteahhit"]["durum"].text = m.hub_metni()
	satirlar["muteahhit"]["cip"].text = "Endeks %.2f · inşaatlar gerçek zamanlı ilerler" % m.endeks


func _durum_yaz(id: String, dr: Array, gun: int, ciro: float = 0.0) -> void:
	var s: Dictionary = satirlar[id]
	s["durum"].text = dr[0]
	s["durum"].add_theme_color_override("font_color", dr[1])
	var b := SezonS.bonus(id)
	var cip := "Gün %d · Bugün +%s" % [gun, ana._para_metni(ciro)]
	if b > 0.0:
		cip += "  ·  %s +%%%d" % [SezonS.sezon()["ikon"], int(round(b * 100.0))]
	s["cip"].text = cip
	var arka: Panel = s["arka"]
	var sb := arka.get_theme_stylebox("panel") as StyleBoxFlat
	var renk: Color = dr[1]
	if renk == UI.KIRMIZI:
		sb.border_color = Color(0.55, 0.40, 0.22).lerp(renk, 0.5 + 0.5 * sin(t * 5.0))
	else:
		sb.border_color = Color(0.55, 0.40, 0.22).lerp(renk, 0.3)
