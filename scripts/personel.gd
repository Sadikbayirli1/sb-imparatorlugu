extends Control
## Çalışanların görünür olduğu şerit: avatar, görev ve ilerleme.

var liste: Array = []      # {tur, ad, gorev, ilerleme}
var maks: int = 4

const RENKLER := {
	"cirak": {"gomlek": Color(0.35, 0.60, 0.38), "sapka": Color(0.95, 0.80, 0.25)},
	"usta": {"gomlek": Color(0.28, 0.40, 0.70), "sapka": Color(0.96, 0.96, 0.96)},
	"kidemli": {"gomlek": Color(0.60, 0.22, 0.22), "sapka": Color(0.15, 0.15, 0.18)},
}
const GOREV_ADI := {
	"servis": "Servis yapıyor", "yika": "Bardak yıkıyor", "satis": "Müşteriye bakıyor",
	"": "Boşta", "bekle": "Müşteri bekliyor", "izinli": "Hasta / izinli",
}


func guncelle(l: Array, m: int) -> void:
	liste = l
	maks = m


func _process(_d: float) -> void:
	if not liste.is_empty():
		queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var t := Time.get_ticks_msec() / 1000.0
	var sw := size.x / float(maks)
	for i in range(maks):
		var x0 := sw * i
		var cx := x0 + sw * 0.5
		if i >= liste.size():
			# boş kadro
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0, 0, 0, 0.18)
			sb.set_corner_radius_all(14)
			sb.border_color = Color(1, 1, 1, 0.18)
			sb.set_border_width_all(2)
			draw_style_box(sb, Rect2(x0 + 6, 6, sw - 12, size.y - 12))
			draw_string(font, Vector2(x0, size.y * 0.5 + 6), "BOŞ KADRO", HORIZONTAL_ALIGNMENT_CENTER, sw, 13, Color(1, 1, 1, 0.35))
			continue
		var e: Dictionary = liste[i]
		var renk: Dictionary = RENKLER.get(e["tur"], RENKLER["cirak"])
		var gorev: String = e["gorev"]
		var calisiyor: bool = gorev == "servis" or gorev == "yika" or gorev == "satis"
		var izinli: bool = gorev == "izinli"
		var sal := sin(t * 7.0 + i) * 4.0 if calisiyor else 0.0
		var zemin := StyleBoxFlat.new()
		zemin.bg_color = Color(0, 0, 0, 0.30) if not calisiyor else Color(0.1, 0.35, 0.15, 0.40)
		zemin.set_corner_radius_all(14)
		draw_style_box(zemin, Rect2(x0 + 4, 4, sw - 8, size.y - 8))
		var ten := Color(0.96, 0.78, 0.62) if not izinli else Color(0.80, 0.82, 0.60)
		# gövde
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx - 24, 64), Vector2(cx - 17, 42), Vector2(cx + 17, 42), Vector2(cx + 24, 64)]), renk["gomlek"])
		draw_rect(Rect2(cx - 11, 48, 22, 16), Color(0.97, 0.95, 0.88))      # önlük
		# kollar
		draw_line(Vector2(cx - 20, 48), Vector2(cx - 30, 56 + sal), renk["gomlek"], 6.0, true)
		draw_line(Vector2(cx + 20, 48), Vector2(cx + 30, 56 - sal), renk["gomlek"], 6.0, true)
		# kafa
		draw_circle(Vector2(cx, 32), 14, ten)
		draw_circle(Vector2(cx - 5, 31), 2, Color(0.1, 0.08, 0.07))
		draw_circle(Vector2(cx + 5, 31), 2, Color(0.1, 0.08, 0.07))
		draw_arc(Vector2(cx, 36), 5.0, 0.3, PI - 0.3, 8, Color(0.45, 0.15, 0.12), 2.0, true)
		# şapka
		draw_rect(Rect2(cx - 14, 17, 28, 8), renk["sapka"])
		draw_rect(Rect2(cx - 10, 11, 20, 8), renk["sapka"])
		if izinli:
			draw_string(font, Vector2(cx + 8, 20), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.8))
		# yazılar
		draw_string(font, Vector2(x0, 78), String(e["ad"]), HORIZONTAL_ALIGNMENT_CENTER, sw, 13, Color(1, 0.95, 0.8))
		draw_string(font, Vector2(x0, 91), String(GOREV_ADI.get(gorev, "")), HORIZONTAL_ALIGNMENT_CENTER, sw, 11, Color(0.85, 0.9, 0.75) if calisiyor else Color(0.8, 0.75, 0.7))
		# ilerleme
		if calisiyor:
			var ilr := clampf(float(e["ilerleme"]), 0.0, 1.0)
			var arka := StyleBoxFlat.new()
			arka.bg_color = Color(0, 0, 0, 0.5)
			arka.set_corner_radius_all(3)
			draw_style_box(arka, Rect2(x0 + 12, 94, sw - 24, 5))
			var dol := StyleBoxFlat.new()
			dol.bg_color = Color(0.5, 0.95, 0.5)
			dol.set_corner_radius_all(3)
			draw_style_box(dol, Rect2(x0 + 12, 94, maxf(4.0, (sw - 24) * ilr), 5))
