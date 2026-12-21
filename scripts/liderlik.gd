extends "res://scripts/ekran.gd"
## Liderlik tablosu: net değere göre sıralama + rekorlar.


func kur(a) -> void:
	kur_ekran(a, "LİDERLİK TABLOSU", 130)


func ac() -> void:
	visible = true
	scroll.scroll_vertical = 0
	yenile()


func yenile() -> void:
	temizle()
	var d = ana.dunya
	var sira: Array = d.siralama()
	alt_lbl.text = "Sıralama net değere (nakit + banka + altın + stok − borç) göre"
	for i in range(sira.size()):
		var r: Dictionary = sira[i]
		var sen: bool = r["oyuncu"]
		var etiket := "Sen" if sen else ("Çay rakibi" if r["dukkan"] == "cay" else ("Manav rakibi" if r["dukkan"] == "manav" else "İş insanı"))
		var k := UI.panel(liste, Rect2(0, 0, 650, 78), Color(0.30, 0.22, 0.06, 0.96) if sen else Color(0.20, 0.12, 0.08, 0.96), UI.GOLD if sen else Color(0.45, 0.32, 0.18), 16)
		k.custom_minimum_size = Vector2(650, 78)
		var madalya := Color(0.99, 0.84, 0.42) if i == 0 else (Color(0.80, 0.82, 0.88) if i == 1 else (Color(0.80, 0.55, 0.30) if i == 2 else Color(0.55, 0.45, 0.38)))
		UI.panel(k, Rect2(12, 14, 50, 50), madalya, Color(0, 0, 0, 0), 25)
		UI.etiket(k, str(i + 1), 28, Color(0.15, 0.10, 0.05), Rect2(12, 14, 50, 50))
		UI.etiket(k, String(r["ad"]), 24, UI.GOLD if sen else UI.KREM, Rect2(76, 8, 330, 36), HORIZONTAL_ALIGNMENT_LEFT)
		UI.etiket(k, etiket, 16, UI.SOLUK, Rect2(76, 42, 300, 28), HORIZONTAL_ALIGNMENT_LEFT)
		UI.etiket(k, ana._para_metni(float(r["servet"])), 26, UI.YESIL if sen else UI.KREM, Rect2(380, 14, 256, 50), HORIZONTAL_ALIGNMENT_RIGHT)
	var rc: Dictionary = d.rekorlar
	var rk := kart(210, "REKORLARIN", "", "", UI.SARI)
	var satirlar := [
		"En iyi gün kârı: %s" % ana._para_metni(float(rc["en_iyi_gun"])),
		"Bir günde en çok satış: %d" % int(rc["en_cok_satis"]),
		"Kredi notu: %d / 900" % d.kredi_notu,
		"Geçen gün sayısı: %d" % (d.dunya_gun - 1),
	]
	for i in range(satirlar.size()):
		UI.etiket(rk, satirlar[i], 21, UI.KREM, Rect2(20, 46 + i * 38, 610, 34), HORIZONTAL_ALIGNMENT_LEFT)
