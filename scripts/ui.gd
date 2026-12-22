extends RefCounted
## Ortak arayüz yardımcıları (panel, etiket, buton, çubuk).

const BarS := preload("res://scripts/bar.gd")

const GOLD := Color(0.99, 0.84, 0.42)
const KREM := Color(0.97, 0.92, 0.80)
const KIRMIZI := Color(0.95, 0.40, 0.33)
const YESIL := Color(0.50, 0.92, 0.50)
const SARI := Color(0.98, 0.78, 0.28)
const SOLUK := Color(0.80, 0.72, 0.60)


static func panel(ebeveyn: Node, rect: Rect2, renk: Color, kenar: Color = Color(0, 0, 0, 0), yaricap: int = 20) -> Panel:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = renk
	sb.set_corner_radius_all(yaricap)
	if kenar.a > 0.0:
		sb.border_color = kenar
		sb.set_border_width_all(3)
	p.add_theme_stylebox_override("panel", sb)
	p.position = rect.position
	p.size = rect.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ebeveyn.add_child(p)
	return p


static func etiket(ebeveyn: Node, metin: String, boyut: int, renk: Color, rect: Rect2, hiza: int = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = metin
	l.add_theme_font_size_override("font_size", boyut)
	l.add_theme_color_override("font_color", renk)
	l.horizontal_alignment = hiza
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.position = rect.position
	l.size = rect.size
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ebeveyn.add_child(l)
	return l


static func buton_stili(renk: Color, bas: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = renk
	sb.set_corner_radius_all(20)
	sb.border_color = renk.darkened(0.40)
	sb.border_width_bottom = 2 if bas else 7
	sb.content_margin_top = 6.0 if bas else 0.0
	sb.shadow_color = Color(0, 0, 0, 0.30)
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(0, 3)
	return sb


static func renk_ayarla(b: Button, renk: Color) -> void:
	b.add_theme_stylebox_override("normal", buton_stili(renk))
	b.add_theme_stylebox_override("hover", buton_stili(renk.lightened(0.10)))
	b.add_theme_stylebox_override("pressed", buton_stili(renk.darkened(0.12), true))
	b.add_theme_stylebox_override("disabled", buton_stili(Color(0.30, 0.25, 0.22)))


static func buton(ebeveyn: Node, metin: String, rect: Rect2, renk: Color, boyut: int = 26) -> Button:
	var b := Button.new()
	b.text = metin
	b.position = rect.position
	b.size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", boyut)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.40))
	renk_ayarla(b, renk)
	# v0.7: basınca hafifçe içe göçer, bırakınca yaylanır
	b.button_down.connect(func():
		var kok = b.get_tree().root.get_node_or_null("Ana")
		if kok != null and kok.ses != null:
			kok.ses.cal("tik")
		b.pivot_offset = b.size * 0.5
		var tw := b.create_tween()
		tw.tween_property(b, "scale", Vector2(0.93, 0.93), 0.06))
	b.button_up.connect(func():
		var tw := b.create_tween()
		tw.tween_property(b, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT))
	ebeveyn.add_child(b)
	return b


static func bar(ebeveyn: Node, rect: Rect2, renk: Color) -> Control:
	var b := BarS.new()
	b.position = rect.position
	b.size = rect.size
	b.bg_color = renk
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ebeveyn.add_child(b)
	return b
