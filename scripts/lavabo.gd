extends Control
## Lavabo: kirli bardaklar havuzda, temizler rafta. Yıkarken musluk akar.

var kirli: int = 0:
	set(v):
		kirli = v
		queue_redraw()
var temiz: int = 0:
	set(v):
		temiz = v
		queue_redraw()
var yikaniyor: bool = false:
	set(v):
		yikaniyor = v
		queue_redraw()
var ilerleme: float = 0.0:
	set(v):
		ilerleme = v
		queue_redraw()


func _process(_d: float) -> void:
	if yikaniyor:
		queue_redraw()


func _mini_bardak(p: Vector2, olcek: float, kirli_mi: bool) -> void:
	var s := olcek
	var dis := PackedVector2Array([
		p + Vector2(-13, 0) * s, p + Vector2(13, 0) * s, p + Vector2(9, 16) * s, p + Vector2(6, 24) * s,
		p + Vector2(10, 36) * s, p + Vector2(7, 42) * s, p + Vector2(-7, 42) * s, p + Vector2(-10, 36) * s,
		p + Vector2(-6, 24) * s, p + Vector2(-9, 16) * s])
	draw_colored_polygon(dis, Color(0.88, 0.95, 1.0, 0.30))
	if kirli_mi:
		draw_colored_polygon(PackedVector2Array([
			p + Vector2(-8, 26) * s, p + Vector2(8, 26) * s, p + Vector2(10, 36) * s,
			p + Vector2(7, 42) * s, p + Vector2(-7, 42) * s, p + Vector2(-10, 36) * s]), Color(0.45, 0.20, 0.08, 0.85))
	var kenar := dis.duplicate()
	kenar.append(dis[0])
	draw_polyline(kenar, Color(0.92, 0.98, 1.0, 0.95), 2.0, true)


func _draw() -> void:
	var font := ThemeDB.fallback_font
	# lavabo gövdesi
	var govde := StyleBoxFlat.new()
	govde.bg_color = Color(0.72, 0.76, 0.80)
	govde.set_corner_radius_all(26)
	govde.border_color = Color(0.45, 0.50, 0.56)
	govde.set_border_width_all(4)
	govde.shadow_color = Color(0, 0, 0, 0.35)
	govde.shadow_size = 8
	govde.shadow_offset = Vector2(0, 5)
	draw_style_box(govde, Rect2(0, 30, 340, 270))
	# havuz
	var havuz := StyleBoxFlat.new()
	havuz.bg_color = Color(0.40, 0.46, 0.52)
	havuz.set_corner_radius_all(18)
	draw_style_box(havuz, Rect2(14, 92, 312, 196))
	# su
	var su := StyleBoxFlat.new()
	su.bg_color = Color(0.42, 0.70, 0.92, 0.55)
	su.set_corner_radius_all(14)
	draw_style_box(su, Rect2(18, 140, 304, 144))

	# musluk
	var cel := Color(0.88, 0.91, 0.94)
	draw_line(Vector2(170, 92), Vector2(170, 34), cel, 12.0, true)
	draw_arc(Vector2(200, 34), 30.0, PI, TAU, 16, cel, 12.0, true)
	draw_line(Vector2(230, 34), Vector2(230, 62), cel, 12.0, true)
	draw_circle(Vector2(170, 30), 9, Color(0.85, 0.2, 0.15))
	if yikaniyor:
		var t := Time.get_ticks_msec() / 1000.0
		var akis := PackedVector2Array()
		for i in range(9):
			var f := float(i) / 8.0
			akis.append(Vector2(230 + sin(t * 18.0 + f * 5.0) * 2.0, lerpf(66.0, 160.0, f)))
		draw_polyline(akis, Color(0.65, 0.85, 1.0, 0.9), 7.0, true)
		for i in range(10):
			var bx := 40.0 + fposmod(float(i) * 61.0 + t * 30.0, 260.0)
			var by := 150.0 + sin(t * 3.0 + i) * 8.0 + float(i % 3) * 22.0
			draw_circle(Vector2(bx, by), 5.0 + float(i % 3) * 2.0, Color(1, 1, 1, 0.55))

	# kirli bardaklar
	draw_string(font, Vector2(20, 72), "KİRLİ  %d" % kirli, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.15, 0.10, 0.08))
	var goster := mini(kirli, 12)
	for i in range(goster):
		var kol := i % 6
		var sira := i / 6
		var p := Vector2(46.0 + kol * 48.0 + float((i * 7) % 5), 170.0 + sira * 34.0 + float((i * 3) % 4))
		_mini_bardak(p, 0.9, true)
	if kirli > 12:
		draw_string(font, Vector2(260, 130), "+%d" % (kirli - 12), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(0.12, 0.08, 0.06))

	# yıkama ilerlemesi
	var arka := StyleBoxFlat.new()
	arka.bg_color = Color(0.10, 0.12, 0.16, 0.7)
	arka.set_corner_radius_all(6)
	draw_style_box(arka, Rect2(28, 262, 284, 12))
	if ilerleme > 0.01:
		var dolgu := StyleBoxFlat.new()
		dolgu.bg_color = Color(0.45, 0.85, 1.0)
		dolgu.set_corner_radius_all(6)
		draw_style_box(dolgu, Rect2(28, 262, maxf(12.0, 284.0 * ilerleme), 12))

	# temiz raf
	var raf := StyleBoxFlat.new()
	raf.bg_color = Color(0.55, 0.38, 0.20)
	raf.set_corner_radius_all(20)
	raf.border_color = Color(0.35, 0.22, 0.10)
	raf.set_border_width_all(4)
	draw_style_box(raf, Rect2(356, 30, 144, 270))
	draw_string(font, Vector2(356, 62), "TEMİZ  %d" % temiz, HORIZONTAL_ALIGNMENT_CENTER, 144, 24, Color(0.98, 0.93, 0.80))
	var gt := mini(temiz, 12)
	for i in range(gt):
		var kol2 := i % 3
		var sira2 := i / 3
		_mini_bardak(Vector2(386.0 + kol2 * 44.0, 82.0 + sira2 * 54.0), 1.0, false)
	if temiz > 12:
		draw_string(font, Vector2(356, 292), "+%d" % (temiz - 12), HORIZONTAL_ALIGNMENT_CENTER, 144, 22, Color(0.98, 0.93, 0.80))
