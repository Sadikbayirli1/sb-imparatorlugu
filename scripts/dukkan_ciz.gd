extends Control
## Yeni dükkanların sahnesi: duvar, tente, tabela, tezgah, vitrin, müşteri ve konuşma balonu.

const IK := preload("res://scripts/uikon.gd")
const GunS := preload("res://scripts/gunisigi.gd")

var dukkan = null


func _process(_d: float) -> void:
	if dukkan != null and dukkan.ekranda:
		queue_redraw()


func _draw() -> void:
	if dukkan == null:
		return
	var font := ThemeDB.fallback_font
	var t := Time.get_ticks_msec() / 1000.0
	var tm: Dictionary = IK.tema(str(dukkan.V["tema"]))
	# alt zemin
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(720, 0), Vector2(720, 1280), Vector2(0, 1280)]),
		PackedColorArray([Color(0.16, 0.10, 0.08), Color(0.16, 0.10, 0.08), Color(0.06, 0.04, 0.03), Color(0.06, 0.04, 0.03)]))
	var ust := 96.0
	var alt := 532.0
	var seyyar: bool = str(dukkan.V["tema"]) == "kafe" and dukkan.kademe == 0
	var luks: bool = str(dukkan.V["tema"]) == "kafe" and dukkan.kademe == 2
	var gf := _gun_f()
	var karanlik := GunS.karanlik(gf)
	if seyyar:
		# gökyüzü, kaldırım ve seyyar araba
		GunS.gok_ciz(self, Rect2(0, ust, 720, alt - ust), gf, t)
		for i in range(4):
			var bx := 20.0 + i * 180.0
			draw_rect(Rect2(bx, ust + 80, 150, 260), Color(0.70, 0.62, 0.58).darkened(0.1 * (i % 2)))
			for r in range(3):
				for cc in range(3):
					draw_rect(Rect2(bx + 14 + cc * 45, ust + 100 + r * 70, 28, 40), Color(0.85, 0.92, 0.98))
		draw_rect(Rect2(0, alt - 70, 720, 70), Color(0.62, 0.60, 0.58))
		draw_rect(Rect2(380, alt - 170, 240, 110), Color(0.55, 0.35, 0.18))
		draw_rect(Rect2(380, alt - 170, 240, 14), Color(0.75, 0.55, 0.30))
		draw_circle(Vector2(410, alt - 52), 18, Color(0.15, 0.15, 0.15))
		draw_circle(Vector2(590, alt - 52), 18, Color(0.15, 0.15, 0.15))
		draw_line(Vector2(500, alt - 170), Vector2(500, alt - 290), Color(0.3, 0.3, 0.3), 5)
		var sem := PackedVector2Array()
		for k in range(13):
			var a := PI + PI * k / 12.0
			sem.append(Vector2(500 + cos(a) * 140, alt - 290 + sin(a) * 50))
		draw_colored_polygon(sem, tm["tente"][0])
		draw_string(font, Vector2(380, alt - 120), "KAHVE", HORIZONTAL_ALIGNMENT_CENTER, 240, 34, Color(0.98, 0.92, 0.75))
	else:
		draw_rect(Rect2(0, ust, 720, alt - ust), tm["duvar"])
		# v0.7: pencereden gökyüzü (gündüz-gece)
		var pen := Rect2(30, ust + 160, 200, 170)
		GunS.gok_ciz(self, pen, gf, t)
		draw_rect(pen, Color(0.35, 0.22, 0.12), false, 8.0)
		draw_line(Vector2(pen.position.x + pen.size.x * 0.5, pen.position.y), Vector2(pen.position.x + pen.size.x * 0.5, pen.end.y), Color(0.35, 0.22, 0.12), 5)
		draw_line(Vector2(pen.position.x, pen.position.y + pen.size.y * 0.5), Vector2(pen.end.x, pen.position.y + pen.size.y * 0.5), Color(0.35, 0.22, 0.12), 5)
		# raflar
		for r in range(2):
			draw_rect(Rect2(40, ust + 150 + r * 90, 640, 10), Color(0.45, 0.30, 0.18))
		if luks:
			draw_rect(Rect2(0, ust, 720, alt - ust), Color(0.10, 0.08, 0.10, 0.55))
			draw_line(Vector2(360, ust), Vector2(360, ust + 40), Color(0.9, 0.75, 0.3), 3)
			for k in range(7):
				var a := PI * k / 6.0
				draw_circle(Vector2(360 + cos(a) * 50, ust + 50 + sin(a) * 16), 7, Color(1.0, 0.90, 0.50, 0.6 + 0.4 * sin(t * 2 + k)))
			draw_rect(Rect2(0, alt - 104, 720, 4), Color(0.9, 0.75, 0.3))
		# tente
		var n := 10
		var sw := 72.0
		for i in range(n):
			var renk: Color = tm["tente"][i % 2]
			draw_rect(Rect2(sw * i, ust, sw, 34), renk)
			var pts := PackedVector2Array()
			for j in range(9):
				var a2 := PI * float(j) / 8.0
				pts.append(Vector2(sw * i + sw * 0.5 + cos(a2) * sw * 0.5, ust + 34 + sin(a2) * 12))
			draw_colored_polygon(pts, renk)
		# tabela
		var tb := StyleBoxFlat.new()
		tb.bg_color = tm["tabela"]
		tb.set_corner_radius_all(10)
		tb.border_color = Color(0.95, 0.82, 0.40)
		tb.set_border_width_all(3)
		draw_style_box(tb, Rect2(180, ust + 54, 360, 50))
		draw_string(font, Vector2(180, ust + 88), str(dukkan.V["ad"]).to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 360, 24, Color(1.0, 0.93, 0.65))
		# raftaki süs ürünleri
		var l: Array = dukkan.acik_urunler()
		for k in range(mini(l.size(), 8)):
			var u: Dictionary = l[k]
			IK.ciz(self, u["sekil"], u["renk"], Vector2(80 + k * 80, ust + 138), 1.0)
	# kademe etiketi
	draw_string(font, Vector2(16, ust + 26 if seyyar else ust + 130), str(dukkan.kd()["ad"]), HORIZONTAL_ALIGNMENT_LEFT, 300, 18, Color(0.15, 0.10, 0.08) if not luks else Color(1, 0.9, 0.6))
	# itibar yıldızları
	var yildiz := int(round(dukkan.itibar / 20.0))
	for k in range(5):
		draw_string(font, Vector2(560 + k * 30, ust + 130), "★", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(1.0, 0.80, 0.20) if k < yildiz else Color(0.3, 0.3, 0.3, 0.6))

	# v0.7: işe alınan çalışanlar tezgahın arkasında görünür ve çalışır
	var roller := ["tasiyici", "uretici", "satici"]
	for k in range(3):
		var r: String = roller[k]
		if not bool(dukkan.calisan.get(r, false)):
			continue
		var wx := 470.0 + k * 82.0
		var izinde: bool = dukkan.izinli == r
		var oynak := 0.0 if izinde or dukkan.faz != dukkan.Faz.ACIK else sin(t * (5.0 + k)) * 3.0
		var wp := Vector2(wx, alt - 92 + oynak)
		IK.insan(self, wp, 3 + k, 0.55)
		# önlük ve şapka
		draw_rect(Rect2(wp + Vector2(-12, -36), Vector2(24, 34)), Color(0.97, 0.97, 0.95, 0.95))
		if r == "uretici":
			draw_rect(Rect2(wp + Vector2(-13, -84), Vector2(26, 12)), Color(1, 1, 1))
			draw_circle(wp + Vector2(0, -86), 12, Color(1, 1, 1))
		elif r == "satici":
			draw_rect(Rect2(wp + Vector2(-16, -80), Vector2(32, 6)), tm["tabela"])
		if izinde:
			draw_string(font, wp + Vector2(-40, -96), "izinli", HORIZONTAL_ALIGNMENT_CENTER, 80, 14, Color(1, 0.6, 0.5))
		elif dukkan.faz == dukkan.Faz.ACIK and fmod(t + k * 0.7, 3.0) < 0.6:
			draw_circle(wp + Vector2(18, -70), 5, Color(1, 0.9, 0.4, 0.8))

	# müşteri ve sıra (v0.7: yürüyerek gelir, tezgaha yürür, çıkarken mutlu ya da kızgın gider)
	for k in range(dukkan.kuyruk.size()):
		var q: Dictionary = dukkan.kuyruk[k]
		var gk := clampf(float(q.get("gt", 1.0)) * 1.5, 0.0, 1.0)
		var hx := lerpf(-60.0, 40.0 + k * 34.0, 1.0 - pow(1.0 - gk, 3.0))
		var adim := sin(t * 10.0 + k) * 3.0 * (1.0 - gk)
		IK.insan(self, Vector2(hx, alt - 92 + adim), int(q["tip"]), 0.45)
		if bool(q.get("ozel", false)):
			draw_string(font, Vector2(hx - 30, alt - 150), "TOPLU", HORIZONTAL_ALIGNMENT_CENTER, 60, 14, Color(0.4, 0.8, 1.0))
	for c in dukkan.cikanlar:
		var ct := float(c["t"])
		var cx := 200.0 + ct * 420.0
		var cy := alt - 92 + absf(sin(ct * 14.0)) * -6.0
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var a := clampf(1.6 - ct, 0.0, 1.0)
		IK.insan(self, Vector2(cx, cy), int(c["tip"]), 0.8)
		if bool(c["mutlu"]):
			_kalp(Vector2(cx, cy - 120 - ct * 30.0), Color(0.95, 0.25, 0.35, a))
			var u0: Dictionary = dukkan.urun(str(c["urun"]))
			if not u0.is_empty():
				IK.ciz(self, u0["sekil"], u0["renk"], Vector2(cx + 30, cy - 50), 1.2)
		else:
			draw_string(font, Vector2(cx - 30, cy - 120), "!!", HORIZONTAL_ALIGNMENT_CENTER, 60, 40, Color(0.95, 0.25, 0.20, a))
	if not dukkan.mevcut.is_empty():
		var m: Dictionary = dukkan.mevcut
		var ge: float = dukkan.gelis
		var e := 1.0 - pow(1.0 - ge, 3.0)
		var mx := lerpf(60.0, 200.0, e)
		var sallan := sin(t * 3.0) * 2.0 if ge >= 1.0 else absf(sin(t * 12.0)) * -6.0
		IK.insan(self, Vector2(mx, alt - 92 + sallan), int(m["tip"]), lerpf(0.5, 1.0, e))
		var oran := clampf(float(m["sabir"]) / float(m["sabir_max"]), 0.0, 1.0)
		# ruh hali: kafanın üstünde
		var yz := Vector2(mx + 40, alt - 230)
		var yr := Color(0.35, 0.85, 0.35).lerp(Color(0.95, 0.25, 0.15), 1.0 - oran)
		draw_circle(yz, 16, yr)
		draw_circle(yz + Vector2(-5, -3), 2.5, Color(0.1, 0.05, 0.02))
		draw_circle(yz + Vector2(5, -3), 2.5, Color(0.1, 0.05, 0.02))
		if oran > 0.5:
			draw_arc(yz + Vector2(0, 2), 7, 0.3, PI - 0.3, 8, Color(0.1, 0.05, 0.02), 2)
		else:
			draw_arc(yz + Vector2(0, 10), 7, PI + 0.3, TAU - 0.3, 8, Color(0.1, 0.05, 0.02), 2)
		if oran < 0.3:
			draw_circle(yz + Vector2(14, -14), 4, Color(0.6, 0.85, 1.0, 0.5 + 0.5 * sin(t * 8.0)))
		if ge >= 0.9:
			# balon
			var bb := StyleBoxFlat.new()
			bb.bg_color = Color(1, 0.98, 0.94)
			bb.set_corner_radius_all(18)
			if bool(m.get("ozel", false)):
				bb.border_color = Color(0.3, 0.7, 1.0)
				bb.set_border_width_all(5)
			draw_style_box(bb, Rect2(290, ust + 150, 400, 130))
			draw_colored_polygon(PackedVector2Array([Vector2(300, ust + 240), Vector2(300, ust + 270), Vector2(250, ust + 250)]), Color(1, 0.98, 0.94))
			var u2: Dictionary = dukkan.urun(m["urun"])
			IK.ciz(self, u2["sekil"], u2["renk"], Vector2(340, ust + 200), 1.8 + 0.1 * sin(t * 4.0))
			draw_string(font, Vector2(385, ust + 195), "%d × %s" % [int(m["adet"]), u2["ad"]], HORIZONTAL_ALIGNMENT_LEFT, 300, 28, Color(0.30, 0.18, 0.10))
			var var_mi: bool = int(dukkan.stok[m["urun"]]) >= int(m["adet"])
			draw_string(font, Vector2(385, ust + 228), ("TOPLU SİPARİŞ · " if bool(m.get("ozel", false)) else "") + ("Vitrinde var" if var_mi else "Vitrinde yok!"), HORIZONTAL_ALIGNMENT_LEFT, 300, 19, Color(0.2, 0.55, 0.2) if var_mi else Color(0.8, 0.2, 0.15))
			draw_rect(Rect2(310, ust + 250, 360, 14), Color(0.85, 0.80, 0.75))
			draw_rect(Rect2(310, ust + 250, 360 * oran, 14), Color(0.30, 0.75, 0.30).lerp(Color(0.85, 0.20, 0.15), 1.0 - oran))

	# v0.7: dükkana özgü günlük durum rozeti (termometre, maç, fırtına, düğün...)
	if not dukkan.ozel.is_empty():
		var oz: Dictionary = dukkan.ozel
		var rb := StyleBoxFlat.new()
		rb.bg_color = Color(0.08, 0.05, 0.04, 0.80)
		rb.set_corner_radius_all(14)
		draw_style_box(rb, Rect2(470, ust + 6, 240, 40))
		var ikon := "★"
		if oz.has("sicaklik"):
			var T := float(oz["sicaklik"])
			var tr := Color(0.3, 0.6, 1.0).lerp(Color(1.0, 0.3, 0.2), clampf((T - 5.0) / 30.0, 0.0, 1.0))
			draw_rect(Rect2(482, ust + 12, 8, 24), Color(0.9, 0.9, 0.9))
			draw_rect(Rect2(482, ust + 12 + 24 * (1.0 - clampf(T / 40.0, 0.0, 1.0)), 8, 24 * clampf(T / 40.0, 0.0, 1.0)), tr)
			draw_circle(Vector2(486, ust + 38), 7, tr)
			ikon = ""
		draw_string(font, Vector2(500 if ikon == "" else 480, ust + 34), (ikon + " " if ikon != "" else "") + str(oz["ad"]), HORIZONTAL_ALIGNMENT_LEFT, 220, 18, Color(1, 0.93, 0.7))

	# tezgah ve vitrin camı
	draw_rect(Rect2(0, alt - 92, 720, 92), tm["tezgah"])
	draw_rect(Rect2(0, alt - 92, 720, 8), Color(tm["tezgah"]).lightened(0.3))
	draw_rect(Rect2(250, alt - 82, 460, 74), Color(0.85, 0.95, 1.0, 0.35))
	var ul: Array = dukkan.acik_urunler()
	var x := 280.0
	for u3 in ul:
		var uid: String = u3["id"]
		if int(dukkan.stok[uid]) <= 0:
			continue
		if x > 690.0:
			break
		var tz := float(dukkan.taze[uid])
		var r: Color = u3["renk"]
		if tz < 35.0:
			r = r.lerp(Color(0.45, 0.42, 0.30), 0.5)
		IK.ciz(self, u3["sekil"], r, Vector2(x, alt - 52), 1.0)
		draw_string(font, Vector2(x - 20, alt - 14), str(int(dukkan.stok[uid])), HORIZONTAL_ALIGNMENT_CENTER, 40, 16, Color(0.10, 0.08, 0.06))
		x += 52.0
	if x == 280.0:
		draw_string(font, Vector2(250, alt - 38), "Vitrin boş", HORIZONTAL_ALIGNMENT_CENTER, 460, 22, Color(0.25, 0.20, 0.18))
	# v0.7: günün olayı sahnede görünür (yağmur, şenlik)
	var oid := str(dukkan.olay.get("id", ""))
	if oid == "yagmur" or str(dukkan.ozel.get("ad", "")) == "Fırtına" or str(dukkan.ozel.get("ad", "")) == "Yağmurlu gün":
		draw_rect(Rect2(0, ust, 720, alt - ust), Color(0.1, 0.12, 0.2, 0.18))
		for k in range(60):
			var rx := fmod(k * 53.0 + t * 160.0, 760.0) - 20.0
			var ry := ust + fmod(k * 97.0 + t * 700.0, alt - ust)
			draw_line(Vector2(rx, ry), Vector2(rx - 6, ry + 18), Color(0.75, 0.85, 1.0, 0.45), 2)
	elif oid == "festival" or oid == "turist" or oid == "fenomen":
		for k in range(14):
			var bx := 30.0 + k * 50.0
			var by := ust + 40 + sin(t * 2.0 + k) * 6.0
			draw_colored_polygon(PackedVector2Array([Vector2(bx, by), Vector2(bx + 30, by), Vector2(bx + 15, by + 24)]),
				[Color(0.95, 0.3, 0.3), Color(0.3, 0.7, 0.95), Color(0.98, 0.82, 0.25), Color(0.45, 0.85, 0.45)][k % 4])
	# v0.7: gece karanlığı ve sıcak lamba ışıkları
	if karanlik > 0.02:
		draw_rect(Rect2(0, ust, 720, alt - ust), Color(0.02, 0.03, 0.10, karanlik))
		for k in range(3):
			var lx := 180.0 + k * 180.0
			var la := karanlik * (0.9 + 0.1 * sin(t * 3.0 + k))
			draw_line(Vector2(lx, ust + 40), Vector2(lx, ust + 70), Color(0.2, 0.2, 0.2), 3)
			draw_circle(Vector2(lx, ust + 80), 60, Color(1.0, 0.80, 0.40, la * 0.25))
			draw_circle(Vector2(lx, ust + 78), 12, Color(1.0, 0.92, 0.6, minf(1.0, la * 2.0)))
	if dukkan.faz != dukkan.Faz.ACIK:
		draw_rect(Rect2(0, ust, 720, alt - ust), Color(0, 0, 0, 0.30))
		draw_string(font, Vector2(0, ust + 240), "KAPALI", HORIZONTAL_ALIGNMENT_CENTER, 720, 56, Color(1, 0.9, 0.7))


func _gun_f() -> float:
	match int(dukkan.faz):
		0:
			return -0.1
		2:
			return 1.12
	return clampf(float(dukkan.zaman) / float(dukkan.GUN_SURESI), 0.0, 1.1)


func _kalp(p: Vector2, r: Color) -> void:
	draw_circle(p + Vector2(-6, 0), 7, r)
	draw_circle(p + Vector2(6, 0), 7, r)
	draw_colored_polygon(PackedVector2Array([p + Vector2(-13, 2), p + Vector2(13, 2), p + Vector2(0, 16)]), r)
