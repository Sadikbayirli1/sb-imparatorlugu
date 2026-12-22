extends "res://scripts/ekran.gd"
## v0.7 "Daha" ekranı: profil (oyuncu adı, seviye, istatistikler), başarımlar, rakipler, müteahhitlik,
## haberler, ayarlar (düşük efekt, titreşim) ve güncelleme.

const IlerlemeS := preload("res://scripts/ilerleme.gd")
const BarS := preload("res://scripts/bar.gd")
const SezonS := preload("res://scripts/sezon.gd")

var ad_kutu: LineEdit


func kur(a) -> void:
	kur_ekran(a, "PROFİL VE DAHA FAZLASI", 130)


func ac() -> void:
	visible = true
	scroll.scroll_vertical = 0
	yenile()


func yenile() -> void:
	temizle()
	var il = ana.ilerleme
	var d = ana.dunya
	alt_lbl.text = "Oyunda %d. gün · başlangıç %s" % [ana.oyun_gunu(), _tarih(str(d.baslangic))]

	# profil
	var pk := kart(250, "PATRON KARTI", "", "", UI.SARI, UI.GOLD)
	UI.panel(pk, Rect2(16, 50, 110, 110), Color(0.78, 0.55, 0.15), Color(1, 0.9, 0.5), 55)
	UI.etiket(pk, str(il.seviye), 46, Color(0.20, 0.10, 0.04), Rect2(16, 50, 110, 110))
	UI.etiket(pk, IlerlemeS.unvan(il.seviye), 24, UI.GOLD, Rect2(140, 48, 490, 34), HORIZONTAL_ALIGNMENT_LEFT)
	var b := BarS.new()
	b.position = Vector2(140, 90)
	b.size = Vector2(490, 20)
	b.bg_color = UI.YESIL
	b.value = il.xp_oran() * 100.0
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pk.add_child(b)
	UI.etiket(pk, "%d / %d XP" % [il.xp, IlerlemeS.gerekli(il.seviye)], 17, UI.KREM, Rect2(140, 112, 490, 26), HORIZONTAL_ALIGNMENT_LEFT)
	ad_kutu = LineEdit.new()
	ad_kutu.position = Vector2(140, 150)
	ad_kutu.size = Vector2(300, 60)
	ad_kutu.max_length = 16
	ad_kutu.text = "" if d.oyuncu_adi == "Sen" else d.oyuncu_adi
	ad_kutu.placeholder_text = "Adını yaz"
	ad_kutu.add_theme_font_size_override("font_size", 26)
	pk.add_child(ad_kutu)
	dugme(pk, "ADI KAYDET", Rect2(450, 150, 184, 60), Color(0.25, 0.62, 0.30), _ad_kaydet)
	UI.etiket(pk, "Bu ad liderlik tablosunda görünür.", 15, UI.SOLUK, Rect2(16, 214, 618, 28), HORIZONTAL_ALIGNMENT_LEFT)

	# kısayollar
	var kk := kart(200, "KISAYOLLAR", "", "")
	var tus := [["BAŞARIMLAR\n%d/%d" % [il.acik_basarim(), IlerlemeS.BASARIMLAR.size()], "basarimlar", Color(0.78, 0.55, 0.15)],
		["RAKİPLER", "rakipler", Color(0.60, 0.25, 0.22)], ["MÜTEAHHİTLİK", "muteahhit", Color(0.30, 0.45, 0.65)]]
	for i in range(tus.size()):
		dugme(kk, tus[i][0], Rect2(16 + i * 208, 52, 196, 130), tus[i][2], ana.ekran_ac.bind(tus[i][1]))

	# sezon
	kart(130, "%s" % SezonS.ozet(), "%s\nBugün: %s" % [SezonS.sezon()["aciklama"], SezonS.bonus_metni()], "")

	# istatistik
	var st := kart(300, "İSTATİSTİKLER", "", "")
	var satir := [
		"Toplam satış: %s ürün" % IlerlemeS._binlik(int(il.s("satis"))),
		"Toplam ciro: %s" % ana._para_metni(il.s("ciro")),
		"Mini oyun: %s (MÜKEMMEL: %s)" % [IlerlemeS._binlik(int(il.s("mini"))), IlerlemeS._binlik(int(il.s("mukemmel")))],
		"Bahşiş: %s · Biten gün: %s" % [IlerlemeS._binlik(int(il.s("bahsis"))), IlerlemeS._binlik(int(il.s("gun")))],
		"Görev: %s · Giriş serisi: %d gün" % [IlerlemeS._binlik(int(il.s("gorev"))), il.seri],
		"Net değer: %s · Sıra: #%d" % [ana._para_metni(d.net_deger()), d.siram()],
	]
	for i in range(satir.size()):
		UI.etiket(st, satir[i], 19, UI.KREM, Rect2(16, 46 + i * 40, 618, 36), HORIZONTAL_ALIGNMENT_LEFT)

	# haberler
	var hk := kart(60 + mini(d.haberler.size(), 10) * 44, "SON HABERLER", "", "")
	for i in range(mini(d.haberler.size(), 10)):
		UI.etiket(hk, "• " + str(d.haberler[i]), 16, UI.KREM if i > 0 else UI.SARI, Rect2(16, 46 + i * 44, 618, 42), HORIZONTAL_ALIGNMENT_LEFT)

	# ayarlar
	var ak := kart(272, "AYARLAR", "", "")
	var dusuk := bool(il.ayar.get("dusuk_efekt", false))
	var tit := bool(il.ayar.get("titresim", true))
	UI.etiket(ak, "Düşük efekt (eski telefonlar için)", 19, UI.KREM, Rect2(16, 52, 420, 60), HORIZONTAL_ALIGNMENT_LEFT)
	dugme(ak, "AÇIK" if dusuk else "KAPALI", Rect2(450, 52, 184, 60), Color(0.25, 0.62, 0.30) if dusuk else Color(0.40, 0.32, 0.28), _ayar.bind("dusuk_efekt"))
	UI.etiket(ak, "Titreşim", 19, UI.KREM, Rect2(16, 124, 420, 60), HORIZONTAL_ALIGNMENT_LEFT)
	dugme(ak, "AÇIK" if tit else "KAPALI", Rect2(450, 124, 184, 60), Color(0.25, 0.62, 0.30) if tit else Color(0.40, 0.32, 0.28), _ayar.bind("titresim"))
	var sesv := bool(il.ayar.get("ses", true))
	UI.etiket(ak, "Ses efektleri", 19, UI.KREM, Rect2(16, 196, 420, 60), HORIZONTAL_ALIGNMENT_LEFT)
	dugme(ak, "AÇIK" if sesv else "KAPALI", Rect2(450, 196, 184, 60), Color(0.25, 0.62, 0.30) if sesv else Color(0.40, 0.32, 0.28), _ayar.bind("ses"))

	# güncelleme
	var g = ana.guncelleme
	var gk := kart(150, "SÜRÜM %s" % g.SURUM, g.durum, "")
	dugme(gk, "GÜNCELLE" if g.yeni_var else "KONTROL ET", Rect2(430, 80, 204, 60), Color(0.78, 0.22, 0.16) if g.yeni_var else Color(0.30, 0.45, 0.65), _surum)


func _tarih(t: String) -> String:
	var p := t.split("-")
	if p.size() != 3:
		return t
	return "%s.%s.%s" % [p[2], p[1], p[0]]


func _ad_kaydet() -> void:
	var a := ad_kutu.text.strip_edges().substr(0, 16)
	ana.dunya.oyuncu_adi = a if a != "" else "Sen"
	ana.dunya.kaydet()
	ad_kutu.release_focus()
	DisplayServer.virtual_keyboard_hide()
	ana.fx.yazi(Vector2(360, 300), "Kaydedildi!", UI.YESIL, 40)
	ana.cevrimici.puan_gonder(true)


func _ayar(k: String) -> void:
	var il = ana.ilerleme
	il.ayar[k] = not bool(il.ayar.get(k, false if k == "dusuk_efekt" else true))
	il.kaydet()
	ana.fx.dusuk = bool(il.ayar.get("dusuk_efekt", false))
	if k == "titresim":
		ana.titret(60)
	yenile()


func _surum() -> void:
	var g = ana.guncelleme
	if g.yeni_var:
		g.uyari_goster()
	else:
		g.kontrol_et()
		ana.fx.yazi(Vector2(360, 1000), "Kontrol ediliyor...", UI.KREM, 30)
		get_tree().create_timer(2.5).timeout.connect(func():
			if visible:
				yenile())
