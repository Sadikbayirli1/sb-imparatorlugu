extends Control
## v0.7 ortak ödül/bilgi penceresi: yaylanarak açılır, arkada dönen ışık hüzmeleri, büyük ödül rakamı,
## bir ana düğme ve isteğe bağlı ikinci düğme (ör. "2 KAT AL (reklam)").
## ac(baslik, metin, odul_metni, ana_yazi, ana_cb, ikinci_yazi, ikinci_cb, renk)

const UI := preload("res://scripts/ui.gd")
const FxS := preload("res://scripts/fx.gd")

var ana = null
var kutu: Control
var baslik_lbl: Label
var metin_lbl: Label
var odul_lbl: Label
var b1: Button
var b2: Button
var cb1: Callable = Callable()
var cb2: Callable = Callable()
var renk: Color = UI.GOLD
var ikon: String = "★"
var _t: float = 0.0
var kuyruk: Array = []
var rozet: Control


class Rozet extends Control:
	var pen = null

	func _draw() -> void:
		if pen == null:
			return
		var t: float = pen._t
		var r: Color = pen.renk
		var m := size * 0.5
		var nabiz := 1.0 + sin(t * 4.0) * 0.05
		draw_circle(m, 76 * nabiz, r.darkened(0.45))
		draw_circle(m, 66 * nabiz, r)
		FxS.yildiz_ciz(self, m, 52 * nabiz, Color(1, 1, 1, 0.25), t * 0.5)
		draw_string(ThemeDB.fallback_font, m + Vector2(-60, 22), pen.ikon, HORIZONTAL_ALIGNMENT_CENTER, 120, 64, Color.WHITE)


func kur(a) -> void:
	ana = a
	size = Vector2(720, 1280)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 80
	kutu = Control.new()
	kutu.size = Vector2(620, 640)
	kutu.position = Vector2(50, 330)
	kutu.pivot_offset = kutu.size * 0.5
	kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kutu)
	UI.panel(kutu, Rect2(0, 0, 620, 640), Color(0.13, 0.08, 0.06), UI.GOLD, 34)
	rozet = Rozet.new()
	rozet.pen = self
	rozet.position = Vector2(210, -10)
	rozet.size = Vector2(200, 170)
	rozet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kutu.add_child(rozet)
	baslik_lbl = UI.etiket(kutu, "", 38, UI.GOLD, Rect2(20, 150, 580, 60))
	metin_lbl = UI.etiket(kutu, "", 23, UI.KREM, Rect2(40, 210, 540, 150))
	odul_lbl = UI.etiket(kutu, "", 54, UI.YESIL, Rect2(20, 360, 580, 80))
	b1 = UI.buton(kutu, "", Rect2(40, 460, 540, 76), Color(0.25, 0.62, 0.30), 28)
	b1.pressed.connect(_b1)
	b2 = UI.buton(kutu, "", Rect2(40, 548, 540, 70), Color(0.25, 0.45, 0.75), 24)
	b2.pressed.connect(_b2)
	visible = false


func ac(baslik: String, metin: String, odul: String, y1: String, c1: Callable, y2: String = "", c2: Callable = Callable(), r: Color = UI.GOLD, ik: String = "★") -> void:
	if visible:
		kuyruk.append([baslik, metin, odul, y1, c1, y2, c2, r, ik])
		return
	visible = true
	move_to_front()
	renk = r
	ikon = ik
	baslik_lbl.text = baslik
	baslik_lbl.add_theme_color_override("font_color", r)
	metin_lbl.text = metin
	odul_lbl.text = odul
	b1.text = y1
	cb1 = c1
	b2.visible = y2 != ""
	b2.text = y2
	b2.disabled = false
	cb2 = c2
	_t = 0.0
	kutu.scale = Vector2(0.3, 0.3)
	kutu.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(kutu, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(kutu, "modulate:a", 1.0, 0.2)
	if ana != null and odul != "":
		ana.fx.konfeti(Vector2(360, 380), 60)


func kapat() -> void:
	var tw := create_tween()
	tw.tween_property(kutu, "scale", Vector2(0.6, 0.6), 0.12)
	tw.tween_callback(func():
		visible = false
		if not kuyruk.is_empty():
			var k: Array = kuyruk.pop_front()
			ac(k[0], k[1], k[2], k[3], k[4], k[5], k[6], k[7], k[8]))


func _b1() -> void:
	var c := cb1
	kapat()
	if c.is_valid():
		c.call()


func _b2() -> void:
	var c := cb2
	b2.disabled = true
	if c.is_valid():
		c.call()


func _process(dt: float) -> void:
	if visible:
		_t += dt
		queue_redraw()
		rozet.queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 720, 1280), Color(0.02, 0.01, 0.01, 0.80))
	var m := Vector2(360, 420)
	var n := 12
	for k in range(n):
		var a := _t * 0.6 + TAU * k / float(n)
		var p1 := m + Vector2(cos(a - 0.12), sin(a - 0.12)) * 520.0
		var p2 := m + Vector2(cos(a + 0.12), sin(a + 0.12)) * 520.0
		draw_colored_polygon(PackedVector2Array([m, p1, p2]), Color(renk.r, renk.g, renk.b, 0.07))
