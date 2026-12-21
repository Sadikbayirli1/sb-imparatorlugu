extends RefCounted
## Ürün resimleri (kodla çizilir). Çizim, çağıran CanvasItem üzerinden yapılır.

static func tek(c: CanvasItem, id: String, p: Vector2, s: float) -> void:
	match id:
		"domates":
			c.draw_circle(p + Vector2(0, 1) * s, 13.0 * s, Color(0.70, 0.10, 0.08))
			c.draw_circle(p, 13.0 * s, Color(0.88, 0.16, 0.12))
			c.draw_circle(p + Vector2(-4, -4) * s, 4.0 * s, Color(1, 1, 1, 0.35))
			for a in range(5):
				var t := TAU * float(a) / 5.0
				c.draw_line(p + Vector2(0, -11) * s, p + Vector2(cos(t) * 6.0, -11.0 + sin(t) * 3.0) * s, Color(0.25, 0.60, 0.20), 2.0 * s)
		"salatalik":
			c.draw_set_transform(p, -0.5, Vector2(1, 1))
			c.draw_rect(Rect2(Vector2(-17, -6) * s, Vector2(34, 12) * s), Color(0.20, 0.55, 0.18))
			c.draw_circle(Vector2(-17, 0) * s, 6.0 * s, Color(0.20, 0.55, 0.18))
			c.draw_circle(Vector2(17, 0) * s, 6.0 * s, Color(0.20, 0.55, 0.18))
			c.draw_line(Vector2(-12, -2) * s, Vector2(12, -2) * s, Color(0.55, 0.85, 0.40, 0.7), 2.0 * s)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"elma":
			c.draw_circle(p, 13.0 * s, Color(0.85, 0.18, 0.15))
			c.draw_circle(p + Vector2(5, 2) * s, 9.0 * s, Color(0.95, 0.65, 0.20, 0.5))
			c.draw_circle(p + Vector2(-4, -4) * s, 3.5 * s, Color(1, 1, 1, 0.4))
			c.draw_line(p + Vector2(0, -12) * s, p + Vector2(2, -18) * s, Color(0.35, 0.22, 0.10), 2.0 * s)
			c.draw_circle(p + Vector2(6, -15) * s, 4.0 * s, Color(0.30, 0.65, 0.20))
		"muz":
			c.draw_arc(p + Vector2(0, -4) * s, 16.0 * s, 0.25, PI - 0.25, 14, Color(0.98, 0.85, 0.20), 9.0 * s, true)
			c.draw_circle(p + Vector2(16, 0) * s, 3.0 * s, Color(0.35, 0.25, 0.10))
			c.draw_circle(p + Vector2(-16, 0) * s, 3.0 * s, Color(0.35, 0.25, 0.10))
		"portakal":
			c.draw_circle(p, 13.0 * s, Color(0.98, 0.55, 0.10))
			c.draw_circle(p + Vector2(-4, -4) * s, 4.0 * s, Color(1, 1, 1, 0.3))
			for k in range(5):
				c.draw_circle(p + Vector2(sin(k * 2.0) * 7.0, cos(k * 3.0) * 7.0) * s, 1.0 * s, Color(0.85, 0.40, 0.05))
			c.draw_circle(p + Vector2(0, -12) * s, 2.5 * s, Color(0.30, 0.55, 0.18))
		"patates":
			c.draw_set_transform(p, 0.3, Vector2(1.25, 1.0))
			c.draw_circle(Vector2.ZERO, 12.0 * s, Color(0.70, 0.52, 0.30))
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			c.draw_circle(p + Vector2(-5, -2) * s, 1.4 * s, Color(0.45, 0.30, 0.15))
			c.draw_circle(p + Vector2(5, 3) * s, 1.4 * s, Color(0.45, 0.30, 0.15))


static func yigin(c: CanvasItem, id: String, merkez: Vector2, s: float) -> void:
	# üç ürünlük küçük yığın
	tek(c, id, merkez + Vector2(-16, 4) * s, s)
	tek(c, id, merkez + Vector2(16, 4) * s, s)
	tek(c, id, merkez + Vector2(0, -10) * s, s)
