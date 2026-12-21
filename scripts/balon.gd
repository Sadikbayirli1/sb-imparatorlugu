extends Control
## Konuşma balonu arka planı (sol tarafta kuyruklu).

func _draw() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.99, 0.97, 0.92)
	sb.set_corner_radius_all(26)
	sb.border_color = Color(0.45, 0.30, 0.18)
	sb.set_border_width_all(4)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 4)
	draw_style_box(sb, Rect2(18, 0, size.x - 18, size.y))
	# kuyruk
	var y := 64.0
	draw_colored_polygon(PackedVector2Array([Vector2(26, y - 22), Vector2(0, y), Vector2(26, y + 22)]), Color(0.99, 0.97, 0.92))
	draw_polyline(PackedVector2Array([Vector2(22, y - 20), Vector2(2, y), Vector2(22, y + 20)]), Color(0.45, 0.30, 0.18), 4.0, true)
