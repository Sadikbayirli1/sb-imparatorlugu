extends Control
## Ürün rafı: 6 ürün kasası (stok, tazelik, fiyat). Dokunma, üstteki düğmelerle yapılır.

const MVERI := preload("res://scripts/mveri.gd")
const UrunS := preload("res://scripts/urun_ciz.gd")

const KOLON := 3
const KUTU_W := 138.0
const KUTU_H := 172.0
const ARA := 9.0

var stok := {}
var taze := {}
var fiyat := {}
var secili: String = ""
var istenen: String = ""
var fiyat_carpan := {}      # tazeliğe göre fiyat çarpanı gösterimi (isteğe bağlı)


func _process(_d: float) -> void:
	queue_redraw()


func konum(i: int) -> Vector2:
	return Vector2((i % KOLON) * (KUTU_W + ARA), (i / KOLON) * (KUTU_H + ARA))


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var t := Time.get_ticks_msec() / 1000.0
	for i in range(MVERI.URUNLER.size()):
		var u: Dictionary = MVERI.URUNLER[i]
		var id: String = u["id"]
		var p := konum(i)
		var s := float(stok.get(id, 0.0))
		var tz := float(taze.get(id, 1.0))
		var kasa := StyleBoxFlat.new()
		kasa.bg_color = Color(0.30, 0.19, 0.10, 0.92)
		kasa.set_corner_radius_all(14)
		var kenar := Color(0.55, 0.38, 0.20)
		var kal := 3
		if id == istenen:
			kenar = Color(0.55, 1.0, 0.55).lerp(Color(1.0, 1.0, 0.5), 0.5 + 0.5 * sin(t * 6.0))
			kal = 4
		elif id == secili:
			kenar = Color(1.0, 0.85, 0.35)
		kasa.border_color = kenar
		kasa.set_border_width_all(kal)
		draw_style_box(kasa, Rect2(p, Vector2(KUTU_W, KUTU_H)))
		# ürün yığını
		if s >= 0.25:
			UrunS.yigin(self, id, p + Vector2(KUTU_W * 0.5, 58), 1.1 if s >= 3.0 else 0.8)
		else:
			draw_string(font, p + Vector2(0, 62), "BİTTİ", HORIZONTAL_ALIGNMENT_CENTER, KUTU_W, 22, Color(1, 0.4, 0.35))
		# kasa şeridi
		draw_rect(Rect2(p + Vector2(8, 88), Vector2(KUTU_W - 16, 5)), Color(0.45, 0.30, 0.15))
		# yazılar
		draw_string(font, p + Vector2(0, 112), u["ad"], HORIZONTAL_ALIGNMENT_CENTER, KUTU_W, 19, Color(1.0, 0.93, 0.75))
		var sk := "%.1f kg" % s
		draw_string(font, p + Vector2(0, 132), sk, HORIZONTAL_ALIGNMENT_CENTER, KUTU_W, 18, Color(0.85, 1.0, 0.8) if s >= 3.0 else Color(1.0, 0.7, 0.5))
		draw_string(font, p + Vector2(0, 150), "%d TL/kg" % int(fiyat.get(id, 0)), HORIZONTAL_ALIGNMENT_CENTER, KUTU_W, 15, Color(0.99, 0.84, 0.42))
		# tazelik çubuğu
		var arka := StyleBoxFlat.new()
		arka.bg_color = Color(0, 0, 0, 0.5)
		arka.set_corner_radius_all(4)
		draw_style_box(arka, Rect2(p + Vector2(12, 158), Vector2(KUTU_W - 24, 8)))
		if s >= 0.25:
			var dol := StyleBoxFlat.new()
			dol.bg_color = Color(0.85, 0.25, 0.2).lerp(Color(0.4, 0.85, 0.35), clampf((tz - 0.25) / 0.6, 0.0, 1.0))
			dol.set_corner_radius_all(4)
			draw_style_box(dol, Rect2(p + Vector2(12, 158), Vector2(maxf(6.0, (KUTU_W - 24) * tz), 8)))
