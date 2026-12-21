extends "res://scripts/ekran.gd"
## Liderlik tablosu (v0.7): MAHALLE sekmesi (net değere göre rakiplerle sıralama + rekorlar) ve
## ÇEVRİM İÇİ sekmesi (cevrimici.gd üzerinden; sunucu gelene kadar cihazdaki en iyi puanlar).

const DVERI := preload("res://scripts/dveri.gd")

var sekme: String = "mahalle"
var sekme_btn := {}


func kur(a) -> void:
	kur_ekran(a, "LİDERLİK TABLOSU", 196)
	var tanim := [["mahalle", "MAHALLE"], ["cevrimici", "ÇEVRİM İÇİ"]]
	for i in range(2):
		var b := UI.buton(self, tanim[i][1], Rect2(30 + i * 336, 122, 324, 62), Color(0.30, 0.22, 0.16), 24)
		b.pressed.connect(_sekme.bind(tanim[i][0]))
		sekme_btn[tanim[i][0]] = b


func ac() -> void:
	visible = true
	scroll.scroll_vertical = 0
	yenile()


func _sekme(s: String) -> void:
	sekme = s
	yenile()


func yenile() -> void:
	for k in sekme_btn.keys():
		UI.renk_ayarla(sekme_btn[k], Color(0.78, 0.55, 0.15) if k == sekme else Color(0.30, 0.22, 0.16))
	temizle()
	if sekme == "cevrimici":
		alt_lbl.text = "Yükleniyor..."
		ana.cevrimici.puan_gonder(true)
		ana.cevrimici.tablo_getir(_cevrimici_geldi)
		return
	var d = ana.dunya
	var sira: Array = d.siralama()
	alt_lbl.text = "Net değere göre (nakit + banka + altın + stok + mülk − borç)"
	for i in range(sira.size()):
		var r: Dictionary = sira[i]
		var sen: bool = r["oyuncu"]
		var etiket := "Sen · Seviye %d" % ana.ilerleme.seviye if sen else (("%s rakibi" % DVERI.ad(str(r["dukkan"]))) if str(r["dukkan"]) != "" else "İş insanı")
		_satir(i, String(r["ad"]) if not sen or r["ad"] != "Sen" else "Sen", etiket, float(r["servet"]), sen)
	var rc: Dictionary = d.rekorlar
	var rk := kart(250, "REKORLARIN", "", "", UI.SARI)
	var satirlar := [
		"En iyi gün kârı: %s" % ana._para_metni(float(rc["en_iyi_gun"])),
		"Bir günde en çok satış: %d" % int(rc["en_cok_satis"]),
		"Kredi notu: %d / 900" % d.kredi_notu,
		"Oyunda geçen gün: %d" % (ana.oyun_gunu()),
		"Toplam müşteri: %d" % int(rc.get("toplam_musteri", 0)),
	]
	for i in range(satirlar.size()):
		UI.etiket(rk, satirlar[i], 21, UI.KREM, Rect2(20, 46 + i * 38, 610, 34), HORIZONTAL_ALIGNMENT_LEFT)
	_animasyon()


func _satir(i: int, ad: String, alt: String, deger: float, sen: bool) -> void:
	var k := UI.panel(liste, Rect2(0, 0, 650, 82), Color(0.30, 0.22, 0.06, 0.96) if sen else Color(0.20, 0.12, 0.08, 0.96), UI.GOLD if sen else Color(0.45, 0.32, 0.18), 16)
	k.custom_minimum_size = Vector2(650, 82)
	var madalya := Color(0.99, 0.84, 0.42) if i == 0 else (Color(0.80, 0.82, 0.88) if i == 1 else (Color(0.80, 0.55, 0.30) if i == 2 else Color(0.55, 0.45, 0.38)))
	UI.panel(k, Rect2(12, 14, 54, 54), madalya, Color(0, 0, 0, 0), 27)
	UI.etiket(k, str(i + 1), 28, Color(0.15, 0.10, 0.05), Rect2(12, 14, 54, 54))
	UI.etiket(k, ad, 24, UI.GOLD if sen else UI.KREM, Rect2(80, 8, 330, 36), HORIZONTAL_ALIGNMENT_LEFT)
	UI.etiket(k, alt, 16, UI.SOLUK, Rect2(80, 44, 320, 28), HORIZONTAL_ALIGNMENT_LEFT)
	UI.etiket(k, ana._para_metni(deger), 26, UI.YESIL if sen else UI.KREM, Rect2(380, 16, 256, 50), HORIZONTAL_ALIGNMENT_RIGHT)


func _cevrimici_geldi(l: Array, cevrimici: bool, mesaj: String) -> void:
	if not visible or sekme != "cevrimici":
		return
	temizle()
	alt_lbl.text = mesaj
	if not cevrimici:
		kart(150, "YAKINDA: ÇEVRİM İÇİ YARIŞ", "Bütün oyuncularla aylık sıralama gelecek. Adını Profil'den yaz, ilk günden hazır ol!", "Oyuncu adın: %s" % ana.dunya.oyuncu_adi, UI.YESIL)
		UI.etiket(liste, "CİHAZINDAKİ EN İYİ GÜNLER", 22, UI.GOLD, Rect2(0, 0, 650, 40), HORIZONTAL_ALIGNMENT_LEFT)
	for i in range(l.size()):
		var r: Dictionary = l[i]
		_satir(i, str(r["ad"]), "Seviye %d" % int(r["seviye"]), float(r["net"]), bool(r.get("sen", false)))
	if l.is_empty():
		kart(100, "Henüz puan yok", "Biraz oyna, puanın burada görünsün.", "")
	_animasyon()


func _animasyon() -> void:
	var i := 0
	for c in liste.get_children():
		if c is Control:
			c.modulate.a = 0.0
			var tw := (c as Control).create_tween()
			tw.tween_interval(0.04 * i)
			tw.tween_property(c, "modulate:a", 1.0, 0.2)
			i += 1
