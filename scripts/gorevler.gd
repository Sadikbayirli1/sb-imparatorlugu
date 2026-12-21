extends "res://scripts/ekran.gd"
## v0.7 Görevler: günlük giriş serisi, 3 günlük görev (gerçek takvim günü), hepsini bitirince sandık,
## reklam izleyerek görev ödülünü ikiye katlama.

const IlerlemeS := preload("res://scripts/ilerleme.gd")
const BarS := preload("res://scripts/bar.gd")


func kur(a) -> void:
	kur_ekran(a, "GÜNLÜK GÖREVLER", 130)


func ac() -> void:
	visible = true
	scroll.scroll_vertical = 0
	yenile()
	_giris_animasyonu()


func _giris_animasyonu() -> void:
	var i := 0
	for c in liste.get_children():
		if c is Control:
			c.modulate.a = 0.0
			var tw := (c as Control).create_tween()
			tw.tween_interval(0.05 * i)
			tw.tween_property(c, "modulate:a", 1.0, 0.25)
			i += 1


func yenile() -> void:
	temizle()
	var il = ana.ilerleme
	il.gunluk_kontrol()
	var simdi := Time.get_datetime_dict_from_system()
	var kalan_dk := (23 - int(simdi["hour"])) * 60 + (59 - int(simdi["minute"]))
	alt_lbl.text = "Yeni görevlere %d sa %d dk · Seviye %d · %s" % [kalan_dk / 60, kalan_dk % 60, il.seviye, IlerlemeS.unvan(il.seviye)]

	# giriş serisi
	var gk := kart(176, "GİRİŞ SERİSİ: %d GÜN" % maxi(il.seri, 0), "", "", UI.SARI, Color(0.50, 0.92, 0.50))
	for g in range(7):
		var x := 16.0 + g * 88.0
		var alindi: bool = g < il.seri % 7 or (il.seri > 0 and il.seri % 7 == 0 and not il.giris_hazir())
		var bugun: bool = il.giris_hazir() and g == (il.giris_seri_hesapla() - 1) % 7
		var renk := Color(0.25, 0.55, 0.30) if alindi else (Color(0.78, 0.55, 0.15) if bugun else Color(0.25, 0.18, 0.12))
		UI.panel(gk, Rect2(x, 50, 80, 76), renk, UI.GOLD if bugun else Color(0, 0, 0, 0), 14)
		UI.etiket(gk, "%d. gün" % (g + 1), 15, UI.KREM, Rect2(x, 52, 80, 22))
		UI.etiket(gk, ("✔" if alindi else IlerlemeS._binlik(int(IlerlemeS.GIRIS_ODUL[g]))), 20 if not alindi else 30, UI.GOLD, Rect2(x, 74, 80, 46))
	if il.giris_hazir():
		dugme(gk, "BUGÜNKÜ ÖDÜLÜ AL", Rect2(16, 132, 618, 38), Color(0.25, 0.62, 0.30), _giris)
	else:
		UI.etiket(gk, "Bugünkü ödülünü aldın. Yarın tekrar gel!", 18, UI.SOLUK, Rect2(16, 132, 618, 38))

	for i in range(il.gorevler.size()):
		var g: Dictionary = il.gorevler[i]
		var hazir: bool = il.gorev_hazir(g)
		var alindi2 := bool(g["alindi"])
		var k := kart(170, str(g["metin"]), "", "", UI.SARI, UI.YESIL if hazir else (Color(0.35, 0.30, 0.25) if alindi2 else Color(0.55, 0.38, 0.20)))
		var oran := clampf(float(g["ilerleme"]) / maxf(float(g["hedef"]), 1.0), 0.0, 1.0)
		var b := BarS.new()
		b.position = Vector2(16, 58)
		b.size = Vector2(400, 22)
		b.bg_color = UI.YESIL if oran >= 1.0 else UI.SARI
		b.value = oran * 100.0
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		k.add_child(b)
		UI.etiket(k, "%s / %s" % [IlerlemeS._binlik(int(g["ilerleme"])), IlerlemeS._binlik(int(g["hedef"]))], 18, UI.KREM, Rect2(16, 84, 400, 28), HORIZONTAL_ALIGNMENT_LEFT)
		UI.etiket(k, "Ödül: %s + %d XP" % [ana._para_metni(float(g["odul"])), int(g["xp"])], 19, UI.GOLD, Rect2(16, 116, 420, 40), HORIZONTAL_ALIGNMENT_LEFT)
		if hazir:
			var ab := dugme(k, "ÖDÜLÜ AL", Rect2(440, 40, 194, 70), Color(0.25, 0.62, 0.30), _gorev_al.bind(i))
			_nabiz(ab)
		elif alindi2:
			UI.etiket(k, "ALINDI ✔", 22, UI.YESIL, Rect2(440, 36, 194, 50))
			if not bool(g["katlandi"]) and ana.reklam.hazir():
				dugme(k, "▶ 2 KAT AL\n(reklam)", Rect2(440, 90, 194, 70), Color(0.25, 0.45, 0.75), _katla.bind(i))
		else:
			UI.etiket(k, "%%%d" % int(oran * 100.0), 34, UI.SOLUK, Rect2(440, 40, 194, 70))

	# sandık
	var hepsi: bool = il.bonus_hazir()
	var sk := kart(150, "GÜNÜN SANDIĞI", "3 görevin ödülünü de alınca açılır: %s + 1 gr altın." % ana._para_metni(il.bonus_odul()), "",
		UI.SARI, UI.GOLD if hepsi else Color(0.55, 0.38, 0.20))
	if hepsi:
		var sb := dugme(sk, "SANDIĞI AÇ", Rect2(440, 90, 194, 52), Color(0.78, 0.22, 0.16), _sandik)
		_nabiz(sb)
	elif il.gorev_bonus_alindi:
		UI.etiket(sk, "AÇILDI ✔", 22, UI.YESIL, Rect2(440, 90, 194, 52))
	kart(110, "İpucu", "Mini oyunları MÜKEMMEL bitirmek, satış yapmak ve gün bitirmek tecrübe (XP) kazandırır. Her seviyede ödül var!", "")


func _nabiz(b: Control) -> void:
	b.pivot_offset = b.size * 0.5
	var tw := b.create_tween().set_loops()
	tw.tween_property(b, "scale", Vector2(1.06, 1.06), 0.45).set_trans(Tween.TRANS_SINE)
	tw.tween_property(b, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_SINE)


func _giris() -> void:
	var o: float = ana.ilerleme.giris_al(1.0)
	_odul_efekti(o, Vector2(360, 300))
	yenile()


func _gorev_al(i: int) -> void:
	var o: float = ana.ilerleme.gorev_al(i)
	_odul_efekti(o, Vector2(360, 400 + i * 180))
	yenile()


func _katla(i: int) -> void:
	ana.reklam.odullu_goster("gorev", func(ok):
		if ok:
			var o: float = ana.ilerleme.gorev_katla(i)
			_odul_efekti(o, Vector2(360, 400 + i * 180))
		yenile())


func _sandik() -> void:
	var o: float = ana.ilerleme.bonus_al()
	if o > 0.0:
		ana.fx.konfeti(Vector2(360, 900), 120)
		ana.fx.parla(Color(1, 0.9, 0.5), 0.3)
		ana.titret(80)
	_odul_efekti(o, Vector2(360, 900))
	yenile()


func _odul_efekti(o: float, p: Vector2) -> void:
	if o <= 0.0:
		return
	ana.fx.para_uc(p, 10, Vector2(360, 100))
	ana.fx.yazi(p, "+" + ana._para_metni(o), Color(0.5, 1.0, 0.5), 46)
	ana.fx.patlat(p, UI.GOLD, 26, "yildiz", 360.0, 10.0)
	ana.titret(40)
	ana.kaydet_hepsi()
