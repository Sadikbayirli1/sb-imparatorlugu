extends Control
## Yeni dükkanların sahnesi: duvar, tente, tabela, tezgah, vitrin, müşteri ve konuşma balonu.

const IK := preload("res://scripts/uikon.gd")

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
	if seyyar:
		# gökyüzü, kaldırım ve seyyar araba
		draw_rect(Rect2(0, ust, 720, alt - ust), Color(0.55, 0.78, 0.95))
		draw_circle(Vector2(620, ust + 50), 30, Color(1.0, 0.92, 0.45))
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

	# müşteri ve sıra
	for k in range(dukkan.kuyruk.size()):
		var q: Dictionary = dukkan.kuyruk[k]
		IK.insan(self, Vector2(40 + k * 34, alt - 92), int(q["tip"]), 0.45)
	if not dukkan.mevcut.is_empty():
		var m: Dictionary = dukkan.mevcut
		var sallan := sin(t * 3.0) * 2.0
		IK.insan(self, Vector2(200, alt - 92 + sallan), int(m["tip"]), 1.0)
		# balon
		var bb := StyleBoxFlat.new()
		bb.bg_color = Color(1, 0.98, 0.94)
		bb.set_corner_radius_all(18)
		draw_style_box(bb, Rect2(290, ust + 150, 400, 130))
		draw_colored_polygon(PackedVector2Array([Vector2(300, ust + 240), Vector2(300, ust + 270), Vector2(250, ust + 250)]), Color(1, 0.98, 0.94))
		var u2: Dictionary = dukkan.urun(m["urun"])
		IK.ciz(self, u2["sekil"], u2["renk"], Vector2(340, ust + 200), 1.8)
		draw_string(font, Vector2(385, ust + 195), "%d × %s" % [int(m["adet"]), u2["ad"]], HORIZONTAL_ALIGNMENT_LEFT, 300, 28, Color(0.30, 0.18, 0.10))
		var var_mi: bool = int(dukkan.stok[m["urun"]]) >= int(m["adet"])
		draw_string(font, Vector2(385, ust + 228), "Vitrinde var" if var_mi else "Vitrinde yok!", HORIZONTAL_ALIGNMENT_LEFT, 300, 19, Color(0.2, 0.55, 0.2) if var_mi else Color(0.8, 0.2, 0.15))
		var oran := clampf(float(m["sabir"]) / float(m["sabir_max"]), 0.0, 1.0)
		draw_rect(Rect2(310, ust + 250, 360, 14), Color(0.85, 0.80, 0.75))
		draw_rect(Rect2(310, ust + 250, 360 * oran, 14), Color(0.30, 0.75, 0.30).lerp(Color(0.85, 0.20, 0.15), 1.0 - oran))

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
	if dukkan.faz != dukkan.Faz.ACIK:
		draw_rect(Rect2(0, ust, 720, alt - ust), Color(0, 0, 0, 0.45))
		draw_string(font, Vector2(0, ust + 240), "KAPALI", HORIZONTAL_ALIGNMENT_CENTER, 720, 56, Color(1, 0.9, 0.7))
