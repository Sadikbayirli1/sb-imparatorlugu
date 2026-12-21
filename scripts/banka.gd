extends "res://scripts/ekran.gd"
## Banka: mevduat, vadeli hesap, kredi ve altın.

const GrafikS := preload("res://scripts/grafik.gd")

var sekme: String = "hesap"
var sekme_btn := {}


func kur(a) -> void:
	kur_ekran(a, "BANKA", 204)
	var adlar := {"hesap": "HESAP", "kredi": "KREDİ", "altin": "ALTIN"}
	var xs := {"hesap": 25.0, "kredi": 250.0, "altin": 475.0}
	for k in ["hesap", "kredi", "altin"]:
		var b := UI.buton(self, adlar[k], Rect2(xs[k], 130, 220, 56), Color(0.30, 0.22, 0.16), 24)
		b.pressed.connect(sekme_sec.bind(k))
		sekme_btn[k] = b


func ac() -> void:
	visible = true
	scroll.scroll_vertical = 0
	yenile()


func sekme_sec(s: String) -> void:
	sekme = s
	yenile()


func yenile() -> void:
	temizle()
	var d = ana.dunya
	alt_lbl.text = "Nakit: %s · Net değer: %s" % [ana._para_metni(d.para), ana._para_metni(d.net_deger())]
	for k in sekme_btn.keys():
		UI.renk_ayarla(sekme_btn[k], Color(0.78, 0.55, 0.15) if k == sekme else Color(0.30, 0.22, 0.16))
	match sekme:
		"hesap":
			_hesap()
		"kredi":
			_kredi()
		"altin":
			_altin()


func _hesap() -> void:
	var d = ana.dunya
	var k := kart(224, "Vadesiz Mevduat", "Günlük %%%.1f faiz. İstediğin an yatır, istediğin an çek." % (d.MEVDUAT_ORAN * 100.0), "Bakiye: %s" % ana._para_metni(d.mevduat), UI.YESIL)
	var yat := [["+100", 100.0], ["+500", 500.0], ["TÜMÜNÜ YATIR", maxf(0.0, d.para)]]
	var cekl := [["-100", 100.0], ["-500", 500.0], ["TÜMÜNÜ ÇEK", d.mevduat]]
	for i in range(3):
		dugme(k, yat[i][0], Rect2(16 + i * 206, 126, 200, 42), Color(0.30, 0.55, 0.30), _islem.bind("yatir", yat[i][1]), d.para < float(yat[i][1]) or float(yat[i][1]) <= 0.0)
		dugme(k, cekl[i][0], Rect2(16 + i * 206, 174, 200, 42), Color(0.55, 0.33, 0.18), _islem.bind("cek", cekl[i][1]), d.mevduat < float(cekl[i][1]) - 0.001 or float(cekl[i][1]) <= 0.0)

	var v := kart(176, "Vadeli Hesap (%d gün)" % d.VADELI_GUN, "Günlük %%%.1f faiz! Vade dolmadan bozarsan %%3 kesinti olur." % (d.VADELI_ORAN * 100.0), "", UI.SARI)
	var secenek := [500.0, 1000.0, 2500.0]
	for i in range(3):
		dugme(v, "AÇ %d TL" % int(secenek[i]), Rect2(16 + i * 206, 114, 200, 48), Color(0.30, 0.45, 0.65), _islem.bind("vadeli", secenek[i]), d.para < float(secenek[i]))
	for i in range(d.vadeli.size()):
		var x: Dictionary = d.vadeli[i]
		var bitti := int(x["kalan"]) <= 0
		var c := kart(92, "Vadeli: %s" % ana._para_metni(float(x["tutar"])), "", "Vade doldu, çekebilirsin!" if bitti else "%d gün kaldı" % int(x["kalan"]), UI.YESIL if bitti else UI.SARI)
		dugme(c, "ÇEK" if bitti else "BOZ (-%3)", Rect2(460, 22, 176, 50), Color(0.25, 0.62, 0.30) if bitti else Color(0.55, 0.25, 0.20), _islem.bind("vadeli_bitir", float(i)))


func _kredi() -> void:
	var d = ana.dunya
	var limit: float = d.kredi_limiti()
	var durum := "Aktif kredin yok."
	if d.kredi_kalan > 0:
		durum = "Kalan borç: %s · %d taksit × %s" % [ana._para_metni(d.kredi_borc), d.kredi_kalan, ana._para_metni(d.kredi_taksit)]
	var k := kart(196, "Kredi Notu: %d / 900" % d.kredi_notu, "Limitin: %s. Taksitler her gün otomatik ödenir; ödeyemezsen not düşer." % ana._para_metni(limit), durum, UI.SARI)
	if d.kredi_kalan > 0:
		dugme(k, "ERKEN ÖDE (%s)" % ana._para_metni(d.kredi_erken_odeme()), Rect2(16, 134, 400, 48), Color(0.25, 0.62, 0.30), _islem.bind("kredi_ode", 0.0), d.para < d.kredi_erken_odeme())
	for p in d.KREDI_SECENEK:
		var faiz: float = float(p) * d.KREDI_ORAN * float(d.KREDI_VADE)
		var c := kart(130, "%s Kredi" % ana._para_metni(float(p)), "%d gün · taksit %s · toplam geri ödeme %s" % [d.KREDI_VADE, ana._para_metni((float(p) + faiz) / float(d.KREDI_VADE)), ana._para_metni(float(p) + faiz)], "", UI.SARI)
		var kapali: bool = d.kredi_kalan > 0 or float(p) > limit + 0.001
		dugme(c, "KREDİ AL", Rect2(16, 78, 300, 44), Color(0.78, 0.22, 0.16), _islem.bind("kredi_al", float(p)), kapali)


func _altin() -> void:
	var d = ana.dunya
	var k := kart(360, "Gram Altın: %.1f TL" % d.altin_fiyat, "Fiyat her gün oynar. Alırken %2, satarken %2 makas farkı vardır.", "Elinde: %.1f gr (≈ %s)" % [d.altin_gr, ana._para_metni(d.altin_gr * d.altin_fiyat)], UI.YESIL)
	var g := GrafikS.new()
	g.position = Vector2(16, 100)
	g.size = Vector2(618, 120)
	g.veri = d.altin_gecmis.duplicate()
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.add_child(g)
	var al := [1.0, 5.0, 10.0]
	for i in range(3):
		dugme(k, "AL %d gr" % int(al[i]), Rect2(16 + i * 206, 232, 200, 44), Color(0.30, 0.55, 0.30), _islem.bind("altin_al", al[i]), d.para < al[i] * d.altin_fiyat * 1.02)
	var sat := [1.0, 5.0, d.altin_gr]
	var sat_ad := ["SAT 1 gr", "SAT 5 gr", "TÜMÜNÜ SAT"]
	for i in range(3):
		dugme(k, sat_ad[i], Rect2(16 + i * 206, 286, 200, 44), Color(0.55, 0.33, 0.18), _islem.bind("altin_sat", float(sat[i])), d.altin_gr < float(sat[i]) - 0.0001 or float(sat[i]) <= 0.0)


func _islem(tur: String, miktar: float) -> void:
	var d = ana.dunya
	match tur:
		"yatir":
			d.yatir(miktar)
		"cek":
			d.cek(miktar)
		"vadeli":
			d.vadeli_ac(miktar)
		"vadeli_bitir":
			d.vadeli_bitir(int(miktar))
		"kredi_al":
			d.kredi_al(miktar)
		"kredi_ode":
			d.kredi_ode()
		"altin_al":
			d.altin_al(miktar)
		"altin_sat":
			d.altin_sat(miktar)
	ana.kaydet_hepsi()
	yenile()
