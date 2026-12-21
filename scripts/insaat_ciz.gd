extends Control
## Müteahhitlik inşaat animasyonu: hafriyat -> temel -> kaba inşaat -> çatı -> ince işler -> peyzaj.

const ASAMALAR := [
	["Hafriyat", 0.10], ["Temel", 0.15], ["Kaba İnşaat", 0.40], ["Çatı", 0.10], ["İnce İşler", 0.20], ["Peyzaj", 0.05],
]

var ilerleme: float = 0.0     # 0..1
var kat: int = 2
var catili: bool = true
var renk: Color = Color(0.92, 0.80, 0.62)
var baslik: String = ""
var alt_yazi: String = ""
var bitti: bool = false
var tabela: String = ""
var bos: bool = false


static func asama_adi(o: float) -> String:
	var t := 0.0
	for a in ASAMALAR:
		t += float(a[1])
		if o < t:
			return str(a[0])
	return "Tamamlandı"


static func asama_orani(o: float) -> float:
	var t := 0.0
	for a in ASAMALAR:
		var p := float(a[1])
		if o < t + p:
			return (o - t) / p
		t += p
	return 1.0


func _process(_d: float) -> void:
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var t := Time.get_ticks_msec() / 1000.0
	var w := size.x
	var h := size.y
	var zemin := h - 50.0
	# gökyüzü ve zemin
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, zemin), Vector2(0, zemin)]),
		PackedColorArray([Color(0.45, 0.70, 0.95), Color(0.45, 0.70, 0.95), Color(0.80, 0.90, 0.98), Color(0.80, 0.90, 0.98)]))
	draw_circle(Vector2(w - 60, 50), 26, Color(1, 0.92, 0.5))
	for k in range(3):
		var bx := fmod(t * 12.0 + k * 220.0, w + 160.0) - 80.0
		draw_circle(Vector2(bx, 40 + k * 18), 18, Color(1, 1, 1, 0.85))
		draw_circle(Vector2(bx + 22, 44 + k * 18), 14, Color(1, 1, 1, 0.85))
	draw_rect(Rect2(0, zemin, w, h - zemin), Color(0.45, 0.62, 0.30))
	var cx := w * 0.5
	var bw := minf(w * 0.5, 120.0 + kat * 6.0)
	var kat_h := minf(34.0, (zemin - 70.0) / float(maxi(kat, 1)) - 2.0)
	if bos:
		draw_rect(Rect2(cx - bw * 0.6, zemin - 4, bw * 1.2, 8), Color(0.55, 0.42, 0.28))
		for k in range(4):
			draw_line(Vector2(cx - bw * 0.6 + k * bw * 0.4, zemin), Vector2(cx - bw * 0.6 + k * bw * 0.4, zemin - 30), Color(0.6, 0.5, 0.3), 3)
		draw_line(Vector2(cx - bw * 0.6, zemin - 22), Vector2(cx + bw * 0.6, zemin - 22), Color(0.9, 0.2, 0.2), 2)
		draw_string(font, Vector2(0, zemin - 60), tabela, HORIZONTAL_ALIGNMENT_CENTER, w, 26, Color(0.15, 0.12, 0.10))
		_yazilar(font)
		return
	var o := clampf(ilerleme, 0.0, 1.0)
	var calisiyor := o < 1.0
	# hafriyat
	var p1 := clampf(o / 0.10, 0.0, 1.0)
	if o < 0.25:
		var derin := 30.0 * p1
		draw_rect(Rect2(cx - bw * 0.6, zemin, bw * 1.2, derin), Color(0.42, 0.30, 0.18))
	if o < 0.12:
		# kepçe
		var kx := cx + bw * 0.75
		draw_rect(Rect2(kx, zemin - 34, 70, 26), Color(0.95, 0.75, 0.15))
		draw_circle(Vector2(kx + 14, zemin - 6), 9, Color(0.15, 0.15, 0.15))
		draw_circle(Vector2(kx + 56, zemin - 6), 9, Color(0.15, 0.15, 0.15))
		var kol := sin(t * 3.0) * 0.5
		var omuz := Vector2(kx + 6, zemin - 30)
		var dirsek := omuz + Vector2(-50, -30).rotated(kol * 0.5)
		var uc := dirsek + Vector2(-30, 40).rotated(kol)
		draw_line(omuz, dirsek, Color(0.85, 0.65, 0.10), 7)
		draw_line(dirsek, uc, Color(0.85, 0.65, 0.10), 6)
		draw_circle(uc, 8, Color(0.3, 0.3, 0.3))
	# temel
	var p2 := clampf((o - 0.10) / 0.15, 0.0, 1.0)
	if o >= 0.10:
		draw_rect(Rect2(cx - bw * 0.55, zemin - 12 * p2, bw * 1.1, 12 * p2), Color(0.62, 0.62, 0.64))
		if o < 0.27:
			var mx := cx - bw * 0.6 - 110
			draw_rect(Rect2(mx, zemin - 40, 46, 30), Color(0.85, 0.20, 0.15))
			draw_rect(Rect2(mx + 46, zemin - 30, 60, 20), Color(0.35, 0.35, 0.38))
			var dr := t * 4.0
			draw_circle(Vector2(mx + 78, zemin - 46), 22, Color(0.80, 0.80, 0.82))
			draw_line(Vector2(mx + 78, zemin - 46) + Vector2(cos(dr), sin(dr)) * 20, Vector2(mx + 78, zemin - 46) - Vector2(cos(dr), sin(dr)) * 20, Color(0.5, 0.5, 0.52), 4)
			draw_circle(Vector2(mx + 12, zemin - 8), 9, Color(0.15, 0.15, 0.15))
			draw_circle(Vector2(mx + 90, zemin - 8), 9, Color(0.15, 0.15, 0.15))
	# kaba inşaat: katlar yükselir
	var taban := zemin - 12.0
	var p3 := clampf((o - 0.25) / 0.40, 0.0, 1.0)
	var yapilan := p3 * float(kat)
	var ust := taban
	if o >= 0.25:
		for k in range(kat):
			var dolu := clampf(yapilan - float(k), 0.0, 1.0)
			if dolu <= 0.0:
				break
			var y0 := taban - float(k + 1) * kat_h
			var duvar := Color(0.70, 0.70, 0.72)
			if o >= 0.75:
				duvar = duvar.lerp(renk, clampf((o - 0.75) / 0.20, 0.0, 1.0))
			draw_rect(Rect2(cx - bw * 0.5, y0 + kat_h * (1.0 - dolu), bw, kat_h * dolu), duvar)
			draw_rect(Rect2(cx - bw * 0.5, y0, bw, 3), Color(0.5, 0.5, 0.52))
			for c in range(5):
				draw_rect(Rect2(cx - bw * 0.5 + c * (bw - 6) / 4.0, y0 + kat_h * (1.0 - dolu), 6, kat_h * dolu), Color(0.50, 0.50, 0.52))
			# pencereler (ince işlerde)
			if o >= 0.80 and dolu >= 1.0:
				for c2 in range(4):
					var px := cx - bw * 0.5 + 10 + c2 * (bw - 20) / 4.0
					var yanik := bitti and int(t + k + c2) % 3 == 0
					draw_rect(Rect2(px + 4, y0 + 7, (bw - 20) / 4.0 - 10, kat_h - 14), Color(1.0, 0.92, 0.55) if yanik else Color(0.55, 0.75, 0.92))
			ust = y0
	# iskele
	if o >= 0.25 and o < 0.90:
		for k in range(int(ceil(yapilan)) + 1):
			var yy := taban - float(k) * kat_h
			draw_line(Vector2(cx - bw * 0.5 - 12, yy), Vector2(cx + bw * 0.5 + 12, yy), Color(0.85, 0.55, 0.15), 2)
		draw_line(Vector2(cx - bw * 0.5 - 12, taban), Vector2(cx - bw * 0.5 - 12, ust - 6), Color(0.85, 0.55, 0.15), 3)
		draw_line(Vector2(cx + bw * 0.5 + 12, taban), Vector2(cx + bw * 0.5 + 12, ust - 6), Color(0.85, 0.55, 0.15), 3)
	# vinç
	if o >= 0.22 and o < 0.78:
		var vx := cx + bw * 0.5 + 60
		var vy := 40.0
		draw_line(Vector2(vx, zemin), Vector2(vx, vy), Color(0.95, 0.75, 0.10), 6)
		var kol_u := 150.0 + 30.0 * sin(t * 0.6)
		draw_line(Vector2(vx + 30, vy), Vector2(vx - kol_u, vy), Color(0.95, 0.75, 0.10), 5)
		var kanca_x := vx - kol_u * (0.5 + 0.4 * sin(t * 0.8))
		var kanca_y := vy + 40 + 30 * (0.5 + 0.5 * sin(t * 1.3))
		draw_line(Vector2(kanca_x, vy), Vector2(kanca_x, kanca_y), Color(0.2, 0.2, 0.2), 2)
		draw_rect(Rect2(kanca_x - 14, kanca_y, 28, 12), Color(0.65, 0.40, 0.25))
	# çatı
	var p4 := clampf((o - 0.65) / 0.10, 0.0, 1.0)
	if o >= 0.65 and ust < taban:
		if catili:
			var tepe := ust - 40.0 * p4
			draw_colored_polygon(PackedVector2Array([Vector2(cx - bw * 0.6, ust), Vector2(cx + bw * 0.6, ust), Vector2(cx, tepe)]), Color(0.70, 0.25, 0.18))
		else:
			draw_rect(Rect2(cx - bw * 0.52, ust - 8 * p4, bw * 1.04, 8 * p4), Color(0.45, 0.45, 0.48))
	# peyzaj
	var p6 := clampf((o - 0.95) / 0.05, 0.0, 1.0)
	if o >= 0.95:
		for k in range(4):
			var ax := (cx - bw * 0.5 - 50) if k < 2 else (cx + bw * 0.5 + 30)
			ax += float(k % 2) * 24.0
			draw_rect(Rect2(ax, zemin - 24 * p6, 6, 24 * p6), Color(0.45, 0.30, 0.15))
			draw_circle(Vector2(ax + 3, zemin - 30 * p6), 16 * p6, Color(0.20, 0.55, 0.22))
		draw_line(Vector2(0, zemin - 6), Vector2(w, zemin - 6), Color(0.95, 0.95, 0.92, p6), 2)
	# işçiler
	if calisiyor:
		for k in range(4):
			var ix := cx - bw * 0.6 + fmod(t * (30.0 + k * 9.0) + k * 70.0, bw * 1.2)
			var iy := zemin - 2
			draw_line(Vector2(ix, iy), Vector2(ix, iy - 16), Color(0.2, 0.3, 0.6), 4)
			draw_circle(Vector2(ix, iy - 22), 5, Color(0.95, 0.78, 0.60))
			draw_arc(Vector2(ix, iy - 24), 6, PI, TAU, 8, Color(1.0, 0.85, 0.1), 4)
	if bitti and tabela != "":
		var tb := StyleBoxFlat.new()
		tb.bg_color = Color(0.85, 0.15, 0.12)
		tb.set_corner_radius_all(6)
		draw_style_box(tb, Rect2(cx + bw * 0.5 + 16, zemin - 60, 110, 34))
		draw_string(font, Vector2(cx + bw * 0.5 + 16, zemin - 36), tabela, HORIZONTAL_ALIGNMENT_CENTER, 110, 18, Color.WHITE)
	_yazilar(font)


func _yazilar(font: Font) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.55)
	sb.set_corner_radius_all(10)
	draw_style_box(sb, Rect2(8, 8, size.x - 16, 58))
	draw_string(font, Vector2(18, 34), baslik, HORIZONTAL_ALIGNMENT_LEFT, size.x - 36, 22, Color(1, 0.88, 0.45))
	draw_string(font, Vector2(18, 58), alt_yazi, HORIZONTAL_ALIGNMENT_LEFT, size.x - 36, 17, Color(1, 1, 1))
	if not bos and not bitti:
		draw_rect(Rect2(8, size.y - 18, size.x - 16, 12), Color(0.1, 0.1, 0.1, 0.7))
		draw_rect(Rect2(8, size.y - 18, (size.x - 16) * clampf(ilerleme, 0.0, 1.0), 12), Color(0.98, 0.75, 0.20))
