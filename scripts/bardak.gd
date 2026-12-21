extends Control
## İnce belli çay bardağı. Çay ve su ayrı ayrı akar, karışım rengi canlı görünür.

# Çizgiler "çay miktarı"nı (bardağın kaçta kaçı) gösterir. Mantık da bu tabloyu kullanır.
const ZONLAR := {
	"acik": {"ad": "AÇIK", "min": 0.22, "max": 0.38},
	"orta": {"ad": "ORTA", "min": 0.42, "max": 0.60},
	"demli": {"ad": "DEMLİ", "min": 0.64, "max": 0.84},
}
const TAM_MIN := 0.92      # bu doluluktan sonra bardak "tam dolu" sayılır

const CAY_KOYU := Color(0.42, 0.10, 0.05)
const SU_RENK := Color(0.88, 0.93, 0.97, 0.55)

const CX := 110.0
const UST_Y := 22.0
const ALT_Y := 250.0
const PROFIL := [
	Vector2(22, 62), Vector2(60, 56), Vector2(105, 42), Vector2(150, 34),
	Vector2(190, 40), Vector2(228, 45), Vector2(250, 38),
]

var cay: float = 0.0:
	set(v):
		cay = v
		queue_redraw()
var su: float = 0.0:
	set(v):
		su = v
		queue_redraw()
var karisim: float = 1.0:     # 0 = katmanlı, 1 = tam karışmış
	set(v):
		karisim = v
		queue_redraw()
var ilk: String = "":          # ilk dökülen sıvı: "cay" / "su"
	set(v):
		ilk = v
		queue_redraw()
var dokuyor: String = "":      # şu an akan: "cay" / "su" / ""
	set(v):
		dokuyor = v
		queue_redraw()
var tasti: bool = false:
	set(v):
		tasti = v
		queue_redraw()


func _process(_d: float) -> void:
	if cay + su > 0.3 or dokuyor != "":
		queue_redraw()


func _hw(y: float) -> float:
	if y <= PROFIL[0].x:
		return PROFIL[0].y
	for i in range(PROFIL.size() - 1):
		var a: Vector2 = PROFIL[i]
		var b: Vector2 = PROFIL[i + 1]
		if y <= b.x:
			return lerpf(a.y, b.y, (y - a.x) / (b.x - a.x))
	return PROFIL[PROFIL.size() - 1].y


func seviye_y(s: float) -> float:
	return lerpf(ALT_Y, UST_Y, clampf(s, 0.0, 1.0))


func karisim_rengi(oran: float) -> Color:
	var t := clampf(oran / 0.85, 0.0, 1.0)
	var a := Color(0.97, 0.72, 0.28, 0.95)
	var b := Color(0.80, 0.33, 0.10, 0.97)
	var col: Color
	if t < 0.5:
		col = a.lerp(b, t / 0.5)
	else:
		col = b.lerp(CAY_KOYU, (t - 0.5) / 0.5)
	var sulu := clampf(1.0 - oran / 0.2, 0.0, 1.0)
	return col.lerp(SU_RENK, sulu * 0.6)


func _dilim(y1: float, y2: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var y := y1
	while y < y2:
		pts.append(Vector2(CX - _hw(y), y))
		y += 3.0
	pts.append(Vector2(CX - _hw(y2), y2))
	pts.append(Vector2(CX + _hw(y2), y2))
	y = y2
	while y > y1:
		pts.append(Vector2(CX + _hw(y), y))
		y -= 3.0
	pts.append(Vector2(CX + _hw(y1), y1))
	return pts


func _elips(c: Vector2, rx: float, ry: float, n: int = 28) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(n):
		var t := TAU * float(i) / float(n)
		pts.append(c + Vector2(cos(t) * rx, sin(t) * ry))
	return pts


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var toplam := cay + su
	var oran := cay / toplam if toplam > 0.005 else 0.0
	var mix := karisim_rengi(oran)

	# tabak (taşarsa ıslanır)
	draw_colored_polygon(_elips(Vector2(CX, 258), 92, 14), Color(0.55, 0.50, 0.45))
	draw_colored_polygon(_elips(Vector2(CX, 255), 92, 14), Color(0.96, 0.93, 0.86))
	if tasti:
		draw_colored_polygon(_elips(Vector2(CX, 255), 84, 11), Color(mix.r, mix.g, mix.b, 0.75))
	draw_colored_polygon(_elips(Vector2(CX, 254), 62, 8), Color(0.88, 0.84, 0.76) if not tasti else Color(mix.r, mix.g, mix.b, 0.6))
	draw_colored_polygon(_dilim(UST_Y, ALT_Y), Color(0.82, 0.92, 0.97, 0.16))

	# sıvı: iki katman, zamanla karışır
	if toplam > 0.005:
		var alt_miktar := minf(cay if ilk == "cay" else su, toplam)
		var y_top := seviye_y(toplam)
		var y_ara := seviye_y(alt_miktar)
		var alt_renk := mix
		var ust_renk := mix
		if ilk != "":
			var ilk_renk: Color = CAY_KOYU if ilk == "cay" else SU_RENK
			var ikinci: Color = SU_RENK if ilk == "cay" else CAY_KOYU
			alt_renk = ilk_renk.lerp(mix, karisim)
			ust_renk = ikinci.lerp(mix, karisim)
		if ALT_Y - y_ara > 1.0:
			draw_colored_polygon(_dilim(y_ara, ALT_Y), alt_renk)
		if y_ara - y_top > 1.0:
			draw_colored_polygon(_dilim(y_top, y_ara), ust_renk)
		draw_colored_polygon(_elips(Vector2(CX, y_top), _hw(y_top), 5.0), ust_renk.lightened(0.25))

	# çay çizgileri (çay miktarı) + TAM çizgisi
	for k in ZONLAR.keys():
		var z: Dictionary = ZONLAR[k]
		var y_ust := seviye_y(z["max"])
		var y_alt := seviye_y(z["min"])
		var icinde: bool = cay >= z["min"] and cay <= z["max"] and cay > 0.01
		var band := Color(0.25, 0.9, 0.35, 0.38) if icinde else Color(1, 1, 1, 0.10)
		draw_colored_polygon(_dilim(y_ust, y_alt), band)
		var cizgi := Color(0.35, 1.0, 0.45) if icinde else Color(1, 1, 1, 0.55)
		for yy in [y_ust, y_alt]:
			draw_line(Vector2(CX - _hw(yy), yy), Vector2(CX + _hw(yy), yy), cizgi, 2.0)
		var ym := (y_ust + y_alt) * 0.5
		var xr := CX + _hw(ym) + 8.0
		draw_line(Vector2(xr - 4.0, ym), Vector2(xr + 14.0, ym), cizgi, 3.0)
		var yazi := Color(0.45, 1.0, 0.55) if icinde else Color(1, 1, 1, 0.85)
		draw_string(font, Vector2(xr + 20.0, ym + 7.0), z["ad"], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, yazi)

	var y_tam := seviye_y(TAM_MIN)
	var tam_ok := toplam >= TAM_MIN and not tasti
	var tam_renk := Color(0.45, 1.0, 0.55) if tam_ok else Color(1.0, 0.85, 0.40, 0.9)
	draw_line(Vector2(CX - _hw(y_tam), y_tam), Vector2(CX + _hw(y_tam), y_tam), tam_renk, 3.0)
	var xt := CX + _hw(y_tam) + 8.0
	draw_line(Vector2(xt - 4.0, y_tam), Vector2(xt + 14.0, y_tam), tam_renk, 3.0)
	draw_string(font, Vector2(xt + 20.0, y_tam + 7.0), "TAM", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, tam_renk)

	# akan çay / su
	if dokuyor != "":
		var renk: Color = CAY_KOYU if dokuyor == "cay" else Color(0.72, 0.88, 1.0, 0.9)
		var y_son := seviye_y(minf(toplam, 1.0)) if toplam > 0.01 else ALT_Y
		var t := Time.get_ticks_msec() / 1000.0
		var pts := PackedVector2Array()
		for i in range(9):
			var f := float(i) / 8.0
			pts.append(Vector2(CX + sin(t * 16.0 + f * 6.0) * 2.0, lerpf(2.0, y_son, f)))
		draw_polyline(pts, renk, 9.0, true)
		draw_circle(Vector2(CX, y_son), 6.0, renk)
	# taşan sıvı
	if tasti:
		for yon in [-1.0, 1.0]:
			var pts2 := PackedVector2Array()
			var y := UST_Y
			while y <= 248.0:
				pts2.append(Vector2(CX + yon * (_hw(y) + 4.0), y))
				y += 6.0
			draw_polyline(pts2, Color(mix.r, mix.g, mix.b, 0.55), 4.0, true)

	# cam kenarı
	var sol := PackedVector2Array()
	var sag := PackedVector2Array()
	var y2 := UST_Y
	while y2 <= ALT_Y:
		sol.append(Vector2(CX - _hw(y2), y2))
		sag.append(Vector2(CX + _hw(y2), y2))
		y2 += 3.0
	var cam := Color(0.90, 0.97, 1.0, 0.95)
	draw_polyline(sol, cam, 3.0, true)
	draw_polyline(sag, cam, 3.0, true)
	draw_line(Vector2(CX - _hw(ALT_Y), ALT_Y), Vector2(CX + _hw(ALT_Y), ALT_Y), cam, 3.0)
	var ag := _elips(Vector2(CX, UST_Y), _hw(UST_Y), 8.0, 32)
	ag.append(ag[0])
	draw_polyline(ag, cam, 3.0, true)
	var yans := PackedVector2Array()
	y2 = 40.0
	while y2 <= 200.0:
		yans.append(Vector2(CX - _hw(y2) + 9.0, y2))
		y2 += 6.0
	draw_polyline(yans, Color(1, 1, 1, 0.45), 4.0, true)

	# buhar
	if toplam > 0.3 and dokuyor == "":
		var t2 := Time.get_ticks_msec() / 1000.0
		for i in range(3):
			var bx := CX - 22.0 + 22.0 * i
			var pts3 := PackedVector2Array()
			for j in range(10):
				var f2 := float(j) / 9.0
				pts3.append(Vector2(bx + sin(t2 * 2.0 + f2 * 5.0 + i) * 6.0, seviye_y(toplam) - 6.0 - f2 * 34.0))
			draw_polyline(pts3, Color(1, 1, 1, 0.28), 3.0, true)
