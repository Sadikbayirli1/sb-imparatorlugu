extends Control
## Tek bir üretim yeri (fırın, kahve makinesi, kazan, ızgara...): aşama, ilerleme ve animasyon.

const IK := preload("res://scripts/uikon.gd")
const MiniS := preload("res://scripts/minioyun.gd")

var dukkan = null
var indeks: int = 0


func _process(_d: float) -> void:
	if dukkan != null and dukkan.ekranda and visible:
		queue_redraw()


func _draw() -> void:
	if dukkan == null or indeks >= dukkan.slotlar.size():
		return
	var font := ThemeDB.fallback_font
	var t := Time.get_ticks_msec() / 1000.0
	var w := size.x
	var h := size.y
	var kapali: bool = indeks >= dukkan.slot_sayisi()
	var s: Dictionary = dukkan.slotlar[indeks]
	var bos := str(s["urun"]) == ""
	var bitti := bool(s["bitti"])
	var yandi := bool(s["yandi"])
	var kenar := Color(0.55, 0.38, 0.20)
	if not bos and not bitti and int(s["asama"]) == 0 and (not dukkan.isci_var() or dukkan.mini_slot == indeks):
		kenar = Color(0.98, 0.80, 0.25).lerp(Color(1, 1, 1), 0.5 + 0.5 * sin(t * 8.0))
	elif bitti and not yandi:
		kenar = Color(0.35, 0.90, 0.40).lerp(Color(1, 1, 1), 0.5 + 0.5 * sin(t * 6.0))
	elif yandi:
		kenar = Color(0.9, 0.2, 0.15)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.20, 0.13, 0.09)
	sb.set_corner_radius_all(16)
	sb.border_color = kenar
	sb.set_border_width_all(4)
	draw_style_box(sb, Rect2(0, 0, w, h))
	draw_string(font, Vector2(0, 26), "%d. %s" % [indeks + 1, dukkan.V["makine"]], HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color(0.95, 0.85, 0.60))
	# makine gövdesi
	var govde := Rect2(14, 38, w - 28, 104)
	_govde(govde, s, t, bos, bitti, yandi)
	if kapali:
		draw_rect(Rect2(4, 4, w - 8, h - 8), Color(0, 0, 0, 0.6))
		draw_string(font, Vector2(0, h * 0.5), "ARIZALI", HORIZONTAL_ALIGNMENT_CENTER, w, 22, Color(1, 0.5, 0.4))
		return
	if bos:
		draw_string(font, Vector2(0, 176), "BOŞ", HORIZONTAL_ALIGNMENT_CENTER, w, 24, Color(0.7, 0.62, 0.52))
		draw_string(font, Vector2(0, 204), "ürün seç", HORIZONTAL_ALIGNMENT_CENTER, w, 16, Color(0.6, 0.54, 0.46))
		return
	var u: Dictionary = dukkan.urun(s["urun"])
	draw_string(font, Vector2(0, 164), str(u["ad"]), HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color(1, 0.95, 0.85))
	if yandi:
		draw_string(font, Vector2(0, 192), "YANDI!", HORIZONTAL_ALIGNMENT_CENTER, w, 24, Color(1, 0.35, 0.25))
		draw_string(font, Vector2(0, 216), "dokun: çöpe at", HORIZONTAL_ALIGNMENT_CENTER, w, 15, Color(0.9, 0.8, 0.7))
		return
	if bitti:
		draw_string(font, Vector2(0, 190), "HAZIR!", HORIZONTAL_ALIGNMENT_CENTER, w, 26, Color(0.45, 0.95, 0.45))
		var kl := float(s.get("kalite", -1.0))
		if kl >= 0.0:
			var yil := 1 + int(kl >= 0.55) + int(kl >= 0.9)
			draw_string(font, Vector2(0, 150), "★".repeat(yil) + "☆".repeat(3 - yil), HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color(1, 0.85, 0.25))
		var ym := float(dukkan.V["yanma"])
		if ym > 0.0:
			var kalan := clampf(1.0 - float(s["bekle"]) / ym, 0.0, 1.0)
			draw_rect(Rect2(14, 202, w - 28, 10), Color(0.15, 0.10, 0.08))
			draw_rect(Rect2(14, 202, (w - 28) * kalan, 10), Color(0.95, 0.55, 0.20).lerp(Color(0.95, 0.2, 0.15), 1.0 - kalan))
			draw_string(font, Vector2(0, 224), "yanmadan al!", HORIZONTAL_ALIGNMENT_CENTER, w, 14, Color(1, 0.7, 0.5))
		else:
			draw_string(font, Vector2(0, 216), "dokun: vitrine", HORIZONTAL_ALIGNMENT_CENTER, w, 15, Color(0.9, 0.85, 0.7))
		return
	var a := int(s["asama"])
	var asamalar: Array = dukkan.V["asamalar"]
	var elle: bool = a == 0 and (not dukkan.isci_var() or dukkan.mini_slot == indeks)
	if elle:
		var ad := str(MiniS.BILGI.get(str(dukkan.V.get("mini", "ritim")), ["", ""])[0])
		draw_string(font, Vector2(0, 190), ad, HORIZONTAL_ALIGNMENT_CENTER, w, 17, Color(1, 0.85, 0.3))
		draw_string(font, Vector2(0, 214), "▼ DOKUN ▼", HORIZONTAL_ALIGNMENT_CENTER, w, 17, Color(1, 0.95, 0.8, 0.5 + 0.5 * sin(t * 8.0)))
		# dokunma çağrısı: zıplayan el
		var zp := absf(sin(t * 5.0)) * 10.0
		draw_circle(Vector2(w - 26, 60 - zp), 10, Color(1, 0.85, 0.6))
		draw_rect(Rect2(w - 30, 64 - zp, 8, 18), Color(1, 0.85, 0.6))
	elif a == 0 and dukkan.isci_var():
		draw_string(font, Vector2(0, 188), "Çalışan yapıyor", HORIZONTAL_ALIGNMENT_CENTER, w, 16, Color(0.6, 0.9, 0.6))
		draw_string(font, Vector2(0, 210), "(dokun: sen yap)", HORIZONTAL_ALIGNMENT_CENTER, w, 14, Color(0.8, 0.75, 0.65))
	else:
		draw_string(font, Vector2(0, 188), str(asamalar[a]), HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color(0.85, 0.80, 0.70))
	var toplam := 0
	var gecen := 0.0
	for j in range(u["sure"].size()):
		if float(u["sure"][j]) > 0.0:
			toplam += 1
			if j < a:
				gecen += 1.0
			elif j == a:
				gecen += clampf(float(s["ilerleme"]), 0.0, 1.0)
	var oran := gecen / float(maxi(toplam, 1))
	draw_rect(Rect2(14, h - 18, w - 28, 10), Color(0.12, 0.08, 0.06))
	draw_rect(Rect2(14, h - 18, (w - 28) * oran, 10), Color(0.97, 0.72, 0.25))


func _govde(r: Rect2, s: Dictionary, t: float, bos: bool, bitti: bool, yandi: bool) -> void:
	var tema := str(dukkan.V["tema"])
	var u: Dictionary = {} if bos else dukkan.urun(s["urun"])
	var calis := not bos and not bitti and int(s["asama"]) > 0
	var c := r.get_center()
	match tema:
		"pastane":
			draw_rect(r, Color(0.45, 0.45, 0.48))
			var cam := Rect2(r.position + Vector2(10, 12), r.size - Vector2(20, 34))
			var isik := Color(0.25, 0.15, 0.10)
			if calis:
				isik = Color(0.95, 0.45, 0.10).lerp(Color(1.0, 0.70, 0.20), 0.5 + 0.5 * sin(t * 4.0))
			draw_rect(cam, isik)
			for k in range(4):
				draw_circle(r.position + Vector2(20 + k * 28, r.size.y - 10), 4, Color(0.2, 0.2, 0.2))
			if not bos:
				_urunler(u, cam.get_center(), bitti, yandi)
		"kafe":
			draw_rect(Rect2(r.position + Vector2(20, 0), Vector2(r.size.x - 40, r.size.y)), Color(0.70, 0.72, 0.75))
			draw_rect(Rect2(r.position + Vector2(20, 0), Vector2(r.size.x - 40, 16)), Color(0.25, 0.25, 0.28))
			draw_rect(Rect2(c.x - 8, r.position.y + 30, 16, 18), Color(0.2, 0.2, 0.22))
			if calis:
				for k in range(3):
					var yy := r.position.y + 30 - fmod(t * 30.0 + k * 10.0, 30.0)
					draw_circle(Vector2(c.x - 10 + k * 10, yy), 4, Color(1, 1, 1, 0.5))
				draw_line(Vector2(c.x, r.position.y + 48), Vector2(c.x, r.position.y + 70), Color(0.35, 0.2, 0.1), 3)
			if not bos:
				_urunler(u, Vector2(c.x, r.end.y - 22), bitti, yandi)
		"dondurma":
			draw_rect(r, Color(0.85, 0.92, 0.98))
			draw_circle(c + Vector2(0, -10), 30, Color(0.70, 0.80, 0.90))
			if calis:
				var a := t * 6.0
				draw_line(c + Vector2(0, -10), c + Vector2(cos(a), sin(a)) * 26 + Vector2(0, -10), Color(0.3, 0.4, 0.5), 4)
			if not bos:
				draw_circle(c + Vector2(0, -10), 20, u["renk"])
				if bitti:
					_urunler(u, Vector2(c.x, r.end.y - 18), bitti, yandi)
		"kuruyemis", "doner", "balik":
			draw_rect(r, Color(0.30, 0.30, 0.32))
			if calis:
				for k in range(5):
					var fx := r.position.x + 14 + k * 26
					var fy := r.end.y - 8 - (8 + 6 * sin(t * 10.0 + k))
					draw_colored_polygon(PackedVector2Array([Vector2(fx - 7, r.end.y - 6), Vector2(fx + 7, r.end.y - 6), Vector2(fx, fy)]), Color(1.0, 0.55, 0.15))
			if tema == "doner":
				draw_rect(Rect2(c.x - 4, r.position.y + 4, 8, r.size.y - 16), Color(0.6, 0.6, 0.6))
				if not bos:
					var gen := 26.0 + 4.0 * sin(t * (6.0 if calis else 0.0))
					draw_colored_polygon(PackedVector2Array([Vector2(c.x - gen, r.position.y + 14), Vector2(c.x + gen, r.position.y + 14), Vector2(c.x + 14, r.end.y - 18), Vector2(c.x - 14, r.end.y - 18)]), Color(u["renk"]).darkened(0.3 if yandi else 0.0) if not yandi else Color(0.1, 0.1, 0.1))
			elif tema == "kuruyemis":
				draw_circle(c, 34, Color(0.25, 0.25, 0.27))
				var don := t * 3.0 if calis else 0.0
				for k in range(6):
					var aa := don + TAU * k / 6.0
					draw_line(c, c + Vector2(cos(aa), sin(aa)) * 32, Color(0.5, 0.5, 0.52), 2)
				if not bos:
					_urunler(u, c, bitti, yandi)
			else:
				for k in range(6):
					draw_line(Vector2(r.position.x + 6, r.position.y + 20 + k * 12), Vector2(r.end.x - 6, r.position.y + 20 + k * 12), Color(0.55, 0.55, 0.58), 2)
				if not bos:
					_urunler(u, c + Vector2(0, -6), bitti, yandi)
		_:
			draw_rect(Rect2(r.position + Vector2(0, r.size.y - 30), Vector2(r.size.x, 30)), Color(0.60, 0.42, 0.26))
			if not bos:
				var sall := sin(t * 5.0) * 4.0 if not bitti and int(s["asama"]) == 0 else 0.0
				_urunler(u, c + Vector2(sall, -8), bitti, yandi)
	if yandi:
		for k in range(4):
			var yy := r.position.y + 20 - fmod(t * 25.0 + k * 12.0, 50.0)
			draw_circle(Vector2(c.x - 18 + k * 12, yy), 9, Color(0.15, 0.15, 0.15, 0.7))


func _urunler(u: Dictionary, p: Vector2, bitti: bool, yandi: bool) -> void:
	var renk: Color = u["renk"]
	if yandi:
		renk = Color(0.12, 0.10, 0.08)
	elif not bitti:
		renk = renk.lerp(Color(0.95, 0.92, 0.85), 0.35)
	for k in range(3):
		IK.ciz(self, u["sekil"], renk, p + Vector2(-30 + k * 30, 0), 0.9)
