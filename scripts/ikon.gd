extends Control
## Ana sayfadaki iş dünyası düğmelerinin küçük ikonları.

var tur: String = "banka"
const ALTIN := Color(0.99, 0.84, 0.42)


func _draw() -> void:
	var cx := size.x * 0.5
	var h := size.y
	match tur:
		"banka":
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 44, 30), Vector2(cx, 6), Vector2(cx + 44, 30)]), ALTIN)
			for i in range(4):
				draw_rect(Rect2(cx - 36 + i * 22, 34, 12, h - 54), Color(0.95, 0.90, 0.75))
			draw_rect(Rect2(cx - 46, h - 18, 92, 10), ALTIN)
		"liderlik":
			draw_rect(Rect2(cx - 44, h - 40, 28, 32), Color(0.75, 0.75, 0.80))
			draw_rect(Rect2(cx - 14, h - 62, 28, 54), ALTIN)
			draw_rect(Rect2(cx + 16, h - 30, 28, 22), Color(0.80, 0.55, 0.30))
			var yildiz := PackedVector2Array()
			for i in range(10):
				var r := 10.0 if i % 2 == 0 else 4.5
				var a := -PI * 0.5 + PI * float(i) / 5.0
				yildiz.append(Vector2(cx + cos(a) * r, h - 78 + sin(a) * r))
			draw_colored_polygon(yildiz, ALTIN)
		"rakipler":
			for k in [-1.0, 1.0]:
				var x: float = cx + k * 30.0
				draw_circle(Vector2(x, 24), 12, Color(0.96, 0.78, 0.62))
				draw_colored_polygon(PackedVector2Array([Vector2(x - 16, h - 12), Vector2(x - 11, 40), Vector2(x + 11, 40), Vector2(x + 16, h - 12)]),
					Color(0.28, 0.40, 0.70) if k < 0 else Color(0.70, 0.25, 0.22))
			draw_string(ThemeDB.fallback_font, Vector2(cx - 20, h * 0.5 + 8), "VS", HORIZONTAL_ALIGNMENT_CENTER, 40, 22, ALTIN)
