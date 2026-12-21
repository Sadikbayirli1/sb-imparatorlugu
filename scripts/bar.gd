extends Control
## Hafif ilerleme çubuğu (ProgressBar'ın en az yüksekliği olduğu için özel çizim).

var value: float = 0.0:
	set(v):
		value = v
		queue_redraw()
var bg_color: Color = Color(0.4, 0.8, 0.4):
	set(v):
		bg_color = v
		queue_redraw()


func _draw() -> void:
	var r := int(size.y * 0.5)
	var arka := StyleBoxFlat.new()
	arka.bg_color = Color(0.10, 0.06, 0.04)
	arka.set_corner_radius_all(r)
	draw_style_box(arka, Rect2(Vector2.ZERO, size))
	var w := size.x * clampf(value / 100.0, 0.0, 1.0)
	if w > 0.5:
		var dolgu := StyleBoxFlat.new()
		dolgu.bg_color = bg_color
		dolgu.set_corner_radius_all(r)
		draw_style_box(dolgu, Rect2(0, 0, maxf(w, size.y), size.y))
