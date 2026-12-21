extends Control
## Basit çizim müşteri. Görünüm "tip" ile belirlenir, ruh hali değişebilir.

enum Hal { BEKLIYOR, MUTLU, KIZGIN }

const TENLER := [Color(0.96, 0.78, 0.62), Color(0.86, 0.65, 0.48), Color(0.72, 0.52, 0.38), Color(0.98, 0.84, 0.70)]
const GOMLEKLER := [Color(0.25, 0.45, 0.70), Color(0.55, 0.25, 0.25), Color(0.30, 0.55, 0.40), Color(0.45, 0.38, 0.62), Color(0.78, 0.60, 0.22), Color(0.35, 0.35, 0.40)]
const SACLAR := [Color(0.12, 0.09, 0.07), Color(0.32, 0.20, 0.12), Color(0.55, 0.55, 0.58), Color(0.62, 0.40, 0.18)]

var ten: Color = TENLER[0]
var gomlek: Color = GOMLEKLER[0]
var sac: Color = SACLAR[0]
var sapka: int = 0       # 0 saç, 1 kasket, 2 bere, 3 kel
var biyik: bool = false
var hal: int = Hal.BEKLIYOR:
	set(v):
		hal = v
		queue_redraw()


func gorunum_uret() -> Dictionary:
	return {
		"ten": randi() % TENLER.size(), "gomlek": randi() % GOMLEKLER.size(),
		"sac": randi() % SACLAR.size(), "sapka": randi() % 4, "biyik": randf() < 0.5,
	}


func gorunum_uygula(d: Dictionary) -> void:
	ten = TENLER[d["ten"]]
	gomlek = GOMLEKLER[d["gomlek"]]
	sac = SACLAR[d["sac"]]
	sapka = d["sapka"]
	biyik = d["biyik"]
	hal = Hal.BEKLIYOR
	queue_redraw()


func rastgele_gorunum() -> void:
	ten = TENLER[randi() % TENLER.size()]
	gomlek = GOMLEKLER[randi() % GOMLEKLER.size()]
	sac = SACLAR[randi() % SACLAR.size()]
	sapka = randi() % 4
	biyik = randf() < 0.5
	hal = Hal.BEKLIYOR
	queue_redraw()


func _yarim_daire(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(21):
		var t := PI + PI * float(i) / 20.0
		pts.append(c + Vector2(cos(t) * r, sin(t) * r))
	return pts


func _draw() -> void:
	var cx := 120.0
	var hc := Vector2(cx, 120)
	# gövde
	draw_colored_polygon(PackedVector2Array([
		Vector2(18, 330), Vector2(38, 214), Vector2(cx, 196), Vector2(202, 214), Vector2(222, 330)
	]), gomlek)
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - 22, 196), Vector2(cx, 232), Vector2(cx + 22, 196)
	]), gomlek.darkened(0.35))
	# boyun
	draw_rect(Rect2(cx - 16, 160, 32, 44), ten.darkened(0.08))
	# kulaklar
	draw_circle(hc + Vector2(-56, 4), 11, ten.darkened(0.06))
	draw_circle(hc + Vector2(56, 4), 11, ten.darkened(0.06))
	# kafa
	draw_circle(hc, 56, ten)

	# saç / şapka
	match sapka:
		0:
			var pts := _yarim_daire(hc, 58.0)
			pts.append(hc + Vector2(48, -8))
			pts.append(hc + Vector2(-48, -8))
			draw_colored_polygon(pts, sac)
		1:
			var pts := _yarim_daire(hc, 58.0)
			draw_colored_polygon(pts, Color(0.28, 0.30, 0.34))
			draw_rect(Rect2(hc.x - 8, hc.y - 14, 82, 10), Color(0.20, 0.22, 0.25))
		2:
			var pts := _yarim_daire(hc + Vector2(0, 2), 58.0)
			draw_colored_polygon(pts, Color(0.75, 0.22, 0.22))
			draw_rect(Rect2(hc.x - 58, hc.y - 14, 116, 14), Color(0.60, 0.16, 0.16))
			draw_circle(hc + Vector2(0, -60), 10, Color(0.95, 0.90, 0.85))
		3:
			pass

	# yüz
	var goz_y := hc.y + 4
	for dx in [-20, 20]:
		draw_circle(Vector2(cx + dx, goz_y), 8, Color.WHITE)
		draw_circle(Vector2(cx + dx + (2 if hal != Hal.MUTLU else 0), goz_y + 1), 4, Color(0.10, 0.08, 0.07))
	if hal == Hal.KIZGIN:
		draw_line(Vector2(cx - 32, goz_y - 16), Vector2(cx - 10, goz_y - 8), Color(0.15, 0.1, 0.08), 4.0, true)
		draw_line(Vector2(cx + 32, goz_y - 16), Vector2(cx + 10, goz_y - 8), Color(0.15, 0.1, 0.08), 4.0, true)
	else:
		draw_line(Vector2(cx - 32, goz_y - 16), Vector2(cx - 10, goz_y - 17), Color(0.15, 0.1, 0.08), 3.0, true)
		draw_line(Vector2(cx + 32, goz_y - 16), Vector2(cx + 10, goz_y - 17), Color(0.15, 0.1, 0.08), 3.0, true)
	# burun
	draw_line(Vector2(cx, goz_y + 4), Vector2(cx - 5, goz_y + 22), ten.darkened(0.25), 3.0, true)
	# bıyık
	if biyik:
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx - 30, goz_y + 34), Vector2(cx - 4, goz_y + 26), Vector2(cx, goz_y + 30),
			Vector2(cx + 4, goz_y + 26), Vector2(cx + 30, goz_y + 34), Vector2(cx + 4, goz_y + 40), Vector2(cx - 4, goz_y + 40)
		]), sac.darkened(0.1))
	# ağız
	var ag := Color(0.45, 0.15, 0.12)
	match hal:
		Hal.MUTLU:
			draw_arc(Vector2(cx, goz_y + 30), 18, 0.25, PI - 0.25, 14, ag, 4.0, true)
		Hal.KIZGIN:
			draw_arc(Vector2(cx, goz_y + 52), 16, PI + 0.4, TAU - 0.4, 14, ag, 4.0, true)
		_:
			draw_line(Vector2(cx - 12, goz_y + 44), Vector2(cx + 12, goz_y + 44), ag, 4.0, true)
