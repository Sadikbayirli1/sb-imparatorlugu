extends Control
## Ana sayfadaki yeni dükkan kartlarının küçük resmi (temaya göre).

const IK := preload("res://scripts/uikon.gd")

var dukkan = null


func _process(_d: float) -> void:
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	if dukkan == null:
		return
	var font := ThemeDB.fallback_font
	var w := size.x
	var h := size.y
	var tm: Dictionary = IK.tema(str(dukkan.V["tema"]))
	draw_rect(Rect2(0, 0, w, h), tm["duvar"])
	var n := 8
	var sw := w / float(n)
	for i in range(n):
		var renk: Color = tm["tente"][i % 2]
		draw_rect(Rect2(sw * i, 0, sw, 26), renk)
		var pts := PackedVector2Array()
		for j in range(9):
			var a := PI * float(j) / 8.0
			pts.append(Vector2(sw * i + sw * 0.5 + cos(a) * sw * 0.5, 26 + sin(a) * 10))
		draw_colored_polygon(pts, renk)
	var tb := StyleBoxFlat.new()
	tb.bg_color = tm["tabela"]
	tb.set_corner_radius_all(8)
	tb.border_color = Color(0.95, 0.85, 0.40)
	tb.set_border_width_all(3)
	draw_style_box(tb, Rect2(w * 0.5 - 90, 44, 180, 28))
	draw_string(font, Vector2(w * 0.5 - 90, 65), str(dukkan.V["kisa"]).to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 180, 17, Color(1, 0.93, 0.65))
	draw_rect(Rect2(0, h - 56, w, 56), tm["tezgah"])
	var l: Array = dukkan.acik_urunler()
	for k in range(mini(l.size(), 5)):
		var u: Dictionary = l[k]
		IK.ciz(self, u["sekil"], u["renk"], Vector2(w * (0.12 + 0.19 * k), h - 34), 1.0)
	var acik: bool = dukkan.faz == dukkan.Faz.ACIK
	var rozet := StyleBoxFlat.new()
	rozet.bg_color = Color(0.20, 0.65, 0.30) if acik else Color(0.55, 0.20, 0.18)
	rozet.set_corner_radius_all(12)
	draw_style_box(rozet, Rect2(w - 82, 82, 74, 26))
	draw_string(font, Vector2(w - 82, 101), "AÇIK" if acik else "KAPALI", HORIZONTAL_ALIGNMENT_CENTER, 74, 16, Color.WHITE)
