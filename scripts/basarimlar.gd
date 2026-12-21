extends "res://scripts/ekran.gd"
## v0.7 Başarımlar: kilitli/açık rozetler, ilerleme çubuğu ve ödül.

const IlerlemeS := preload("res://scripts/ilerleme.gd")
const BarS := preload("res://scripts/bar.gd")


func kur(a) -> void:
	kur_ekran(a, "BAŞARIMLAR", 130)


func ac() -> void:
	visible = true
	scroll.scroll_vertical = 0
	yenile()


func yenile() -> void:
	temizle()
	var il = ana.ilerleme
	alt_lbl.text = "%d / %d başarım açıldı" % [il.acik_basarim(), IlerlemeS.BASARIMLAR.size()]
	# önce açılanlar değil, en yakın olanlar en üstte
	var l: Array = []
	for b in IlerlemeS.BASARIMLAR:
		var acik: bool = il.basarim.has(b["id"])
		var oran := clampf(float(il.basarim_degeri(b, ana)) / maxf(float(b["hedef"]), 1.0), 0.0, 1.0)
		l.append({"b": b, "acik": acik, "oran": 1.0 if acik else oran})
	l.sort_custom(func(x, y):
		if x["acik"] != y["acik"]:
			return not x["acik"]
		return float(x["oran"]) > float(y["oran"]))
	for e in l:
		var b: Dictionary = e["b"]
		var acik: bool = e["acik"]
		var k := UI.panel(liste, Rect2(0, 0, 650, 120), Color(0.24, 0.17, 0.06, 0.96) if acik else Color(0.16, 0.10, 0.07, 0.96),
			UI.GOLD if acik else Color(0.40, 0.30, 0.20), 18)
		k.custom_minimum_size = Vector2(650, 120)
		UI.panel(k, Rect2(14, 14, 92, 92), UI.GOLD if acik else Color(0.30, 0.24, 0.20), Color(0, 0, 0, 0), 46)
		UI.etiket(k, str(b["ikon"]) if acik else "?", 46, Color(0.25, 0.14, 0.05) if acik else Color(0.55, 0.48, 0.40), Rect2(14, 14, 92, 92))
		UI.etiket(k, str(b["ad"]), 24, UI.GOLD if acik else UI.KREM, Rect2(122, 8, 360, 34), HORIZONTAL_ALIGNMENT_LEFT)
		UI.etiket(k, str(b["aciklama"]), 17, UI.SOLUK, Rect2(122, 40, 380, 44), HORIZONTAL_ALIGNMENT_LEFT)
		UI.etiket(k, "+" + ana._para_metni(float(b["odul"])), 20, UI.YESIL if acik else UI.SARI, Rect2(470, 8, 166, 34), HORIZONTAL_ALIGNMENT_RIGHT)
		if acik:
			UI.etiket(k, "AÇILDI · %s" % str(il.basarim[b["id"]]), 16, UI.YESIL, Rect2(122, 86, 510, 26), HORIZONTAL_ALIGNMENT_LEFT)
		else:
			var bar := BarS.new()
			bar.position = Vector2(122, 90)
			bar.size = Vector2(400, 16)
			bar.bg_color = UI.SARI
			bar.value = float(e["oran"]) * 100.0
			bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			k.add_child(bar)
			UI.etiket(k, "%%%d" % int(float(e["oran"]) * 100.0), 16, UI.SOLUK, Rect2(530, 82, 106, 30), HORIZONTAL_ALIGNMENT_RIGHT)
