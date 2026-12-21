extends Control
## Ana sayfa süs animasyonları.
## tur "isci": kartın altında yürüyen küçük çalışanlar ve yükselen paralar (dükkan çalışıyorsa).
## tur "parilti": başlığın üstünden geçen parıltı ve uçuşan altın pullar.

var tur: String = "isci"
var veri_fn: Callable = Callable()     # isci: [çalışan sayısı, açık mı]


func _process(_d: float) -> void:
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	if tur == "parilti":
		var w := size.x
		var x := fmod(t * 260.0, w + 400.0) - 200.0
		var pts := PackedVector2Array([Vector2(x, 0), Vector2(x + 60, 0), Vector2(x + 20, size.y), Vector2(x - 40, size.y)])
		draw_colored_polygon(pts, Color(1, 0.95, 0.7, 0.10))
		for k in range(10):
			var px := fmod(k * 83.0 + t * (14.0 + k * 3.0), w)
			var py := size.y * 0.5 + sin(t * 1.5 + k) * size.y * 0.4
			var a := 0.35 + 0.35 * sin(t * 3.0 + k * 1.3)
			draw_circle(Vector2(px, py), 2.0 + float(k % 3), Color(1.0, 0.85, 0.35, a))
		return
	if not veri_fn.is_valid():
		return
	var v: Array = veri_fn.call()
	var n := int(v[0])
	var acik := bool(v[1])
	if n <= 0:
		return
	var w2 := size.x
	var zemin := size.y - 4.0
	for k in range(mini(n, 4)):
		var hiz := 22.0 + k * 7.0
		var gidis := fmod(t * hiz + k * 60.0, (w2 - 30.0) * 2.0)
		var px := gidis if gidis < w2 - 30.0 else (w2 - 30.0) * 2.0 - gidis
		px += 15.0
		var adim := sin(t * 10.0 + k) * 3.0 if acik else 0.0
		var renk: Color = [Color(0.35, 0.60, 0.38), Color(0.28, 0.40, 0.70), Color(0.60, 0.22, 0.22), Color(0.78, 0.60, 0.22)][k % 4]
		draw_line(Vector2(px - 3, zemin), Vector2(px + adim * 0.5, zemin - 9), Color(0.2, 0.15, 0.1), 2.5)
		draw_line(Vector2(px + 3, zemin), Vector2(px - adim * 0.5, zemin - 9), Color(0.2, 0.15, 0.1), 2.5)
		draw_rect(Rect2(px - 5, zemin - 21, 10, 13), renk)
		draw_circle(Vector2(px, zemin - 26), 5, Color(0.96, 0.80, 0.62))
		draw_arc(Vector2(px, zemin - 28), 5, PI, TAU, 8, Color(1, 0.85, 0.2), 3)
	if acik:
		for k in range(3):
			var f := fmod(t * 0.7 + k * 0.33, 1.0)
			var px2 := w2 * (0.25 + 0.25 * k)
			var py2 := size.y - 30.0 - f * 50.0
			var a2 := 1.0 - f
			draw_circle(Vector2(px2, py2), 7, Color(0.98, 0.80, 0.25, a2))
			draw_arc(Vector2(px2, py2), 4.0, 0, TAU, 10, Color(0.75, 0.52, 0.10, a2), 1.5)
