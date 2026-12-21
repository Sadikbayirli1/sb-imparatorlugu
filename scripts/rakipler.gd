extends "res://scripts/ekran.gd"
## Rakipler: mahalleye açılan rakip işletmeler, etkileri ve kampanya.


func kur(a) -> void:
	kur_ekran(a, "RAKİPLER", 130)


func ac() -> void:
	visible = true
	scroll.scroll_vertical = 0
	yenile()


func yenile() -> void:
	temizle()
	var d = ana.dunya
	var cay_k: float = (1.0 - float(d.rakip_etkisi("cay"))) * 100.0
	var man_k: float = (1.0 - float(d.rakip_etkisi("manav"))) * 100.0
	alt_lbl.text = "Rekabet etkisi · Çay: -%%%d · Manav: -%%%d müşteri" % [int(round(cay_k)), int(round(man_k))]
	for i in range(d.rakipler.size()):
		var r: Dictionary = d.rakipler[i]
		if r["dukkan"] == "":
			continue
		var tur := "%s rakibi" % preload("res://scripts/dveri.gd").ad(str(r["dukkan"]))
		var durum := ""
		var renk := UI.SOLUK
		if r["acildi"]:
			var g := float(r["guc"]) + float(r["guc_gecici"])
			if int(r["kampanya"]) > 0:
				g *= 0.5
			durum = "Açık · müşterini %%%d azaltıyor" % int(round(g * 100.0))
			if int(r["kampanya"]) > 0:
				durum += " (kampanya: %d gün)" % int(r["kampanya"])
			renk = UI.KIRMIZI
		else:
			durum = "Gün %d'de açılacak" % int(r["acilis"])
		var k := kart(176, String(r["ad"]), tur + " · tahmini servet: " + ana._para_metni(float(r["servet"])), durum, renk)
		var maliyet: float = d.kampanya_bedeli(r)
		var uygun: bool = r["acildi"] and int(r["kampanya"]) <= 0
		var b := dugme(k, "REKLAM KAMPANYASI · %d TL" % int(maliyet), Rect2(16, 122, 420, 44), Color(0.78, 0.22, 0.16), _kampanya.bind(i), not uygun or d.para < maliyet)
		UI.etiket(k, "3 gün etkisi yarıya iner", 16, UI.SOLUK, Rect2(444, 122, 196, 44), HORIZONTAL_ALIGNMENT_LEFT)
	var bilgi := kart(130, "Rekabetle nasıl başa çıkılır?", "Fiyatını makul tut, dükkanı yükselt (tabela, afiş, vitrin), reklam kampanyası yap. Rakipler zamanla büyür; bazen indirim savaşı başlatırlar.")


func _kampanya(i: int) -> void:
	ana.dunya.kampanya_yap(i)
	ana.kaydet_hepsi()
	yenile()
