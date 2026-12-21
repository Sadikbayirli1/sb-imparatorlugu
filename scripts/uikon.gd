extends RefCounted
## Yeni dükkanların ürün simgeleri ve tema renkleri (hepsi kodla çizilir).

const TEMA := {
	"pastane": {"duvar": Color(0.98, 0.88, 0.86), "tente": [Color(0.92, 0.45, 0.58), Color(1, 1, 1)], "tabela": Color(0.55, 0.18, 0.30), "tezgah": Color(0.78, 0.60, 0.48)},
	"kafe": {"duvar": Color(0.55, 0.40, 0.30), "tente": [Color(0.20, 0.35, 0.25), Color(0.92, 0.88, 0.78)], "tabela": Color(0.15, 0.12, 0.10), "tezgah": Color(0.40, 0.26, 0.16)},
	"dondurma": {"duvar": Color(0.80, 0.94, 0.98), "tente": [Color(0.30, 0.70, 0.90), Color(1, 0.85, 0.90)], "tabela": Color(0.20, 0.45, 0.70), "tezgah": Color(0.92, 0.92, 0.95)},
	"kuruyemis": {"duvar": Color(0.86, 0.74, 0.52), "tente": [Color(0.65, 0.20, 0.15), Color(0.95, 0.85, 0.55)], "tabela": Color(0.40, 0.22, 0.10), "tezgah": Color(0.55, 0.38, 0.22)},
	"doner": {"duvar": Color(0.90, 0.78, 0.60), "tente": [Color(0.80, 0.15, 0.12), Color(0.98, 0.95, 0.88)], "tabela": Color(0.60, 0.10, 0.08), "tezgah": Color(0.70, 0.70, 0.72)},
	"cicek": {"duvar": Color(0.92, 0.96, 0.88), "tente": [Color(0.40, 0.65, 0.35), Color(0.98, 0.92, 0.95)], "tabela": Color(0.25, 0.45, 0.22), "tezgah": Color(0.65, 0.48, 0.32)},
	"balik": {"duvar": Color(0.78, 0.88, 0.95), "tente": [Color(0.10, 0.30, 0.55), Color(0.96, 0.96, 0.98)], "tabela": Color(0.08, 0.20, 0.38), "tezgah": Color(0.85, 0.88, 0.90)},
}


static func tema(t: String) -> Dictionary:
	return TEMA.get(t, TEMA["pastane"])


static func ciz(c: CanvasItem, sekil: String, renk: Color, p: Vector2, o: float = 1.0) -> void:
	var koyu := renk.darkened(0.35)
	match sekil:
		"halka":
			c.draw_arc(p, 11.0 * o, 0, TAU, 20, renk, 7.0 * o, true)
			c.draw_arc(p, 11.0 * o, PI * 1.1, PI * 1.6, 8, koyu, 2.0 * o, true)
		"top":
			c.draw_circle(p, 12.0 * o, renk)
			c.draw_circle(p + Vector2(-4, -4) * o, 4.0 * o, renk.lightened(0.3))
		"disk":
			c.draw_circle(p, 11.0 * o, renk)
			for k in range(4):
				c.draw_circle(p + Vector2(cos(k * 1.7) * 5.0, sin(k * 1.7) * 5.0) * o, 2.0 * o, koyu)
		"dilim":
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-13, 9) * o, p + Vector2(13, 9) * o, p + Vector2(4, -11) * o]), renk)
			c.draw_line(p + Vector2(-13, 9) * o, p + Vector2(13, 9) * o, koyu, 3.0 * o)
		"cubuk":
			c.draw_rect(Rect2(p + Vector2(-15, -5) * o, Vector2(30, 10) * o), renk)
			c.draw_rect(Rect2(p + Vector2(-15, -5) * o, Vector2(30, 3) * o), koyu)
		"pasta":
			c.draw_rect(Rect2(p + Vector2(-13, -6) * o, Vector2(26, 15) * o), renk)
			c.draw_rect(Rect2(p + Vector2(-13, -9) * o, Vector2(26, 4) * o), Color(1, 1, 1))
			c.draw_circle(p + Vector2(0, -12) * o, 3.5 * o, Color(0.85, 0.10, 0.15))
		"kare":
			c.draw_rect(Rect2(p + Vector2(-12, -10) * o, Vector2(24, 20) * o), renk)
			c.draw_line(p + Vector2(-12, 0) * o, p + Vector2(12, 0) * o, koyu, 2.0 * o)
			c.draw_line(p + Vector2(0, -10) * o, p + Vector2(0, 10) * o, koyu, 2.0 * o)
		"bardak":
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, -12) * o, p + Vector2(9, -12) * o, p + Vector2(7, 12) * o, p + Vector2(-7, 12) * o]), Color(0.96, 0.96, 0.94))
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-8, -6) * o, p + Vector2(8, -6) * o, p + Vector2(7, 10) * o, p + Vector2(-7, 10) * o]), renk)
		"fincan":
			c.draw_rect(Rect2(p + Vector2(-10, -6) * o, Vector2(20, 14) * o), Color(0.96, 0.96, 0.94))
			c.draw_arc(p + Vector2(11, 1) * o, 4.0 * o, -PI * 0.5, PI * 0.5, 8, Color(0.96, 0.96, 0.94), 2.5 * o)
			c.draw_rect(Rect2(p + Vector2(-9, -6) * o, Vector2(18, 3) * o), renk)
			c.draw_line(p + Vector2(-14, 9) * o, p + Vector2(14, 9) * o, Color(0.85, 0.85, 0.82), 3.0 * o)
		"kulah":
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-8, 0) * o, p + Vector2(8, 0) * o, p + Vector2(0, 16) * o]), Color(0.85, 0.62, 0.30))
			c.draw_circle(p + Vector2(0, -4) * o, 9.0 * o, renk)
		"kup":
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-12, -2) * o, p + Vector2(12, -2) * o, p + Vector2(5, 8) * o, p + Vector2(-5, 8) * o]), Color(0.85, 0.92, 0.98))
			c.draw_rect(Rect2(p + Vector2(-2, 8) * o, Vector2(4, 6) * o), Color(0.85, 0.92, 0.98))
			c.draw_circle(p + Vector2(-4, -5) * o, 6.0 * o, renk)
			c.draw_circle(p + Vector2(5, -6) * o, 6.0 * o, renk.lightened(0.2))
		"cuval":
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-12, 12) * o, p + Vector2(12, 12) * o, p + Vector2(10, -6) * o, p + Vector2(-10, -6) * o]), Color(0.75, 0.62, 0.42))
			for k in range(5):
				c.draw_circle(p + Vector2(-8 + k * 4, -7 + (k % 2) * 2) * o, 3.0 * o, renk)
		"kutu":
			c.draw_rect(Rect2(p + Vector2(-12, -10) * o, Vector2(24, 20) * o), renk)
			c.draw_line(p + Vector2(0, -10) * o, p + Vector2(0, 10) * o, Color(1, 0.85, 0.3), 3.0 * o)
			c.draw_line(p + Vector2(-12, 0) * o, p + Vector2(12, 0) * o, Color(1, 0.85, 0.3), 3.0 * o)
		"durum":
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-6, 14) * o, p + Vector2(6, 14) * o, p + Vector2(9, -12) * o, p + Vector2(-9, -12) * o]), Color(0.95, 0.88, 0.70))
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-8, -12) * o, p + Vector2(8, -12) * o, p + Vector2(5, -6) * o, p + Vector2(-5, -6) * o]), renk)
			c.draw_circle(p + Vector2(-2, -12) * o, 2.5 * o, Color(0.30, 0.65, 0.25))
		"tabak":
			c.draw_circle(p + Vector2(0, 4) * o, 15.0 * o, Color(0.96, 0.96, 0.96))
			c.draw_circle(p + Vector2(0, 2) * o, 9.0 * o, renk)
			c.draw_circle(p + Vector2(4, 0) * o, 3.0 * o, Color(0.35, 0.65, 0.25))
		"balik":
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-14, 0) * o, p + Vector2(-2, -7) * o, p + Vector2(8, -3) * o, p + Vector2(8, 3) * o, p + Vector2(-2, 7) * o]), renk)
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(8, 0) * o, p + Vector2(16, -7) * o, p + Vector2(16, 7) * o]), koyu)
			c.draw_circle(p + Vector2(-9, -1) * o, 1.8 * o, Color(0.05, 0.05, 0.05))
		"cicek":
			c.draw_line(p + Vector2(0, 2) * o, p + Vector2(0, 16) * o, Color(0.25, 0.55, 0.25), 3.0 * o)
			for k in range(5):
				var a := TAU * k / 5.0
				c.draw_circle(p + Vector2(cos(a), sin(a)) * 6.0 * o + Vector2(0, -3) * o, 5.0 * o, renk)
			c.draw_circle(p + Vector2(0, -3) * o, 3.5 * o, Color(0.98, 0.80, 0.20))
		"buket":
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-8, 2) * o, p + Vector2(8, 2) * o, p + Vector2(2, 16) * o, p + Vector2(-2, 16) * o]), Color(0.95, 0.90, 0.80))
			for k in range(6):
				c.draw_circle(p + Vector2(-9 + (k % 3) * 9, -10 + (k / 3) * 7) * o, 5.0 * o, renk if k % 2 == 0 else renk.lightened(0.3))
		"saksi":
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, 2) * o, p + Vector2(9, 2) * o, p + Vector2(6, 15) * o, p + Vector2(-6, 15) * o]), Color(0.75, 0.40, 0.25))
			c.draw_circle(p + Vector2(-5, -4) * o, 5.0 * o, Color(0.30, 0.60, 0.30))
			c.draw_circle(p + Vector2(5, -4) * o, 5.0 * o, Color(0.30, 0.60, 0.30))
			c.draw_circle(p + Vector2(0, -10) * o, 5.0 * o, renk)
		_:
			c.draw_circle(p, 10.0 * o, renk)


# basit insan figürü (müşteri)
static func insan(c: CanvasItem, p: Vector2, tip: int, o: float = 1.0) -> void:
	var tenler := [Color(0.96, 0.78, 0.62), Color(0.86, 0.65, 0.48), Color(0.72, 0.52, 0.38)]
	var gomlek := [Color(0.25, 0.45, 0.70), Color(0.55, 0.25, 0.25), Color(0.30, 0.55, 0.40), Color(0.45, 0.38, 0.62), Color(0.78, 0.60, 0.22), Color(0.35, 0.35, 0.40)]
	var sac := [Color(0.12, 0.09, 0.07), Color(0.32, 0.20, 0.12), Color(0.55, 0.55, 0.58), Color(0.62, 0.40, 0.18)]
	var gc: Color = gomlek[tip % gomlek.size()]
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-34, 0) * o, p + Vector2(34, 0) * o, p + Vector2(28, -70) * o, p + Vector2(-28, -70) * o]), gc)
	c.draw_circle(p + Vector2(0, -98) * o, 30.0 * o, tenler[tip % 3])
	c.draw_arc(p + Vector2(0, -102) * o, 30.0 * o, PI * 1.05, TAU - 0.15, 16, sac[tip % 4], 12.0 * o)
	c.draw_circle(p + Vector2(-10, -98) * o, 3.5 * o, Color(0.1, 0.08, 0.06))
	c.draw_circle(p + Vector2(10, -98) * o, 3.5 * o, Color(0.1, 0.08, 0.06))
	c.draw_arc(p + Vector2(0, -88) * o, 9.0 * o, 0.3, PI - 0.3, 8, Color(0.45, 0.20, 0.15), 2.5 * o)
