extends Control
## Ortak tam ekran taban sınıfı: başlık, kaydırılan liste, geri düğmesi.

const UI := preload("res://scripts/ui.gd")

var ana
var alt_lbl: Label
var liste: VBoxContainer
var scroll: ScrollContainer


func _draw() -> void:
	draw_polygon(
		PackedVector2Array([Vector2(0, 0), Vector2(720, 0), Vector2(720, 1280), Vector2(0, 1280)]),
		PackedColorArray([Color(0.14, 0.09, 0.07), Color(0.14, 0.09, 0.07), Color(0.06, 0.04, 0.03), Color(0.06, 0.04, 0.03)]))


func kur_ekran(a, baslik: String, scroll_y: float = 150.0) -> void:
	ana = a
	position = Vector2.ZERO
	size = Vector2(720, 1280)
	mouse_filter = Control.MOUSE_FILTER_STOP
	UI.etiket(self, baslik, 44, UI.GOLD, Rect2(0, 20, 720, 58))
	alt_lbl = UI.etiket(self, "", 22, UI.KREM, Rect2(20, 78, 680, 38))
	scroll = ScrollContainer.new()
	scroll.position = Vector2(20, scroll_y)
	scroll.size = Vector2(680, 1130 - scroll_y)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	liste = VBoxContainer.new()
	liste.add_theme_constant_override("separation", 12)
	liste.custom_minimum_size = Vector2(650, 0)
	scroll.add_child(liste)
	var geri := UI.buton(self, "ANA SAYFAYA DÖN", Rect2(110, 1152, 500, 94), Color(0.55, 0.33, 0.18), 30)
	geri.pressed.connect(ana.hub_goster)
	visible = false


func temizle() -> void:
	for c in liste.get_children():
		liste.remove_child(c)
		c.queue_free()


func kart(h: float, baslik: String, aciklama: String = "", ek: String = "", ek_renk: Color = UI.SARI, kenar: Color = Color(0.55, 0.38, 0.20)) -> Panel:
	var k := UI.panel(liste, Rect2(0, 0, 650, h), Color(0.20, 0.12, 0.08, 0.96), kenar, 18)
	k.custom_minimum_size = Vector2(650, h)
	UI.etiket(k, baslik, 26, UI.GOLD, Rect2(16, 8, 440, 36), HORIZONTAL_ALIGNMENT_LEFT)
	if aciklama != "":
		UI.etiket(k, aciklama, 18, UI.KREM, Rect2(16, 44, 618, 52), HORIZONTAL_ALIGNMENT_LEFT)
	if ek != "":
		UI.etiket(k, ek, 20, ek_renk, Rect2(16, 92, 618, 34), HORIZONTAL_ALIGNMENT_LEFT)
	return k


func dugme(k: Control, metin: String, rect: Rect2, renk: Color, cb: Callable, kapali: bool = false) -> Button:
	var b := UI.buton(k, metin, rect, renk, 20)
	b.disabled = kapali
	b.pressed.connect(cb)
	return b
