extends Control
## v0.7 dükkanlara özel mini oyunlar. Her dükkanın elle yapılan ilk aşaması artık farklı bir oyun:
##   pastane  "ritim"  : HAMUR YOĞUR  - daralan halka hedef çembere oturunca dokun (zamanlama)
##   kafe     "dok"    : KAHVEYİ DÖK  - basılı tut, fincan yeşil çizgiye gelince bırak (tut-bırak)
##   dondurma "sira"   : TARİFİ EZBERLE - gösterilen malzeme sırasını hatırla, sırayla ekle (hafıza)
##   kuruyemis "ayikla": AYIKLA        - taşları ve çürükleri bul, dokunup at; sağlamlara dokunma (hız)
##   doner    "kes"    : DÖNER KES     - dönen etin kızaran yeri bıçağa gelince aşağı kaydır (kaydırma)
##   cicek    "buket"  : BUKET YAP     - siparişteki renkleri vazoya sürükle (sürükle-bırak)
##   balik    "ovala"  : PUL AYIKLA    - parmağını balığın üstünde gezdir, pulları kazı (ovalama)
## Sonuç 0..1 kalite olarak "bitti" sinyaliyle döner. "vazgecti" sinyali: oyuncu SONRA'ya bastı.

signal bitti(kalite: float)
signal vazgecti

const UI := preload("res://scripts/ui.gd")
const IK := preload("res://scripts/uikon.gd")

const BILGI := {
	"ritim": ["HAMURU YOĞUR", "Daralan halka altın çembere oturunca dokun!"],
	"dok": ["KAHVEYİ DÖK", "Basılı tut, fincan yeşil çizgiye gelince BIRAK!"],
	"sira": ["TARİFİ EZBERLE", "Sırayı aklında tut, sonra malzemeleri aynı sırayla ekle!"],
	"ayikla": ["AYIKLA", "Taşlara ve çürüklere dokun, at! Sağlamlara dokunma."],
	"kes": ["DÖNER KES", "Kızaran yer bıçak çizgisine gelince AŞAĞI KAYDIR!"],
	"buket": ["BUKET YAP", "Çiçekleri kovadan sürükle, siparişteki renklere göre diz!"],
	"ovala": ["PULLARI AYIKLA", "Parmağını balığın üstünde gezdir, bütün pulları kazı!"],
}

var ana = null
var tur: String = ""
var urun: Dictionary = {}
var n: int = 4
var sure: float = 0.0
var limit: float = 10.0
var bitiyor: float = -1.0
var sonuc: float = 0.0
var puanlar: Array = []
var basili: bool = false
var bas_p: Vector2 = Vector2.ZERO
var bas_t: float = 0.0
var el_p: Vector2 = Vector2.ZERO
var sonra_btn: Button
var t: float = 0.0
var ezik: float = 0.0

# ritim
var halka_r: float = 230.0
var halka_bekle: float = 0.0
# dok
var dolum: float = 0.0
var hedef: float = 0.75
var tur_bitti: float = -1.0
var son_puan: float = 0.0
# sira
var sira: Array = []
var girilen: int = 0
var hata: int = 0
var goster_i: int = 0
var goster_sn: float = 0.0
var ipucu_sn: float = 0.0
var yanlis_sn: float = 0.0
var kase: Array = []
const MALZ := [["SÜT", Color(0.97, 0.97, 1.0)], ["ŞEKER", Color(1.0, 0.75, 0.85)], ["SALEP", Color(0.93, 0.80, 0.55)], ["AROMA", Color(0.55, 0.35, 0.22)]]
# ayikla
var taneler: Array = []          # {p, kotu:bool, tur:int, var:bool}
var kotu_toplam: int = 0
var atilan: int = 0
var yanlis: int = 0
# kes
var aci: float = 0.0
var kesilen: int = 0
var parca: Array = []            # tepside biriken et
# buket
var yuvalar: Array = []          # {p, hedef:int, renk:int}  renk=-1 boş
var paleti: Array = []
var surukle: int = -1
var secili: int = -1
# ovala
var pullar: Array = []           # Vector2 listesi (balık üstünde)
var pul_toplam: int = 1
var firca: float = 34.0


func kur(a) -> void:
	ana = a
	size = Vector2(720, 608)
	mouse_filter = Control.MOUSE_FILTER_STOP
	sonra_btn = UI.buton(self, "SONRA", Rect2(560, 12, 148, 56), Color(0.45, 0.30, 0.18), 20)
	sonra_btn.pressed.connect(_sonra)
	visible = false


func baslat(tur_: String, u: Dictionary, zorluk: int) -> void:
	tur = tur_
	urun = u
	sure = 0.0
	t = 0.0
	bitiyor = -1.0
	puanlar = []
	basili = false
	ezik = 0.0
	visible = true
	sonra_btn.visible = true
	modulate.a = 0.0
	position.y = 560.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "modulate:a", 1.0, 0.18)
	tw.tween_property(self, "position:y", 536.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	match tur:
		"ritim":
			n = clampi(zorluk, 3, 6)
			limit = 3.0 + n * 1.6
			halka_r = 240.0
			halka_bekle = 0.4
		"dok":
			n = clampi(zorluk / 2, 1, 3)
			limit = 6.0 * n
			_dok_yeni()
		"sira":
			n = clampi(zorluk - 1, 3, 5)
			limit = n * 0.6 + 10.0
			sira = []
			for i in range(n):
				sira.append(randi() % MALZ.size())
			girilen = 0
			hata = 0
			goster_i = -1
			goster_sn = 0.5
			ipucu_sn = 0.0
			yanlis_sn = 0.0
			kase = []
		"ayikla":
			kotu_toplam = clampi(zorluk, 3, 6)
			limit = 6.5
			atilan = 0
			yanlis = 0
			taneler = []
			var yer: Array = []
			var toplam := kotu_toplam + 11
			var deneme := 0
			while yer.size() < toplam and deneme < 400:
				deneme += 1
				var p := Vector2(randf_range(90, 630), randf_range(130, 470))
				var uygun := true
				for q in yer:
					if p.distance_to(q) < 66.0:
						uygun = false
						break
				if uygun:
					yer.append(p)
			for i in range(yer.size()):
				taneler.append({"p": yer[i], "kotu": i < kotu_toplam, "tur": randi() % 2, "var": true, "faz": randf() * TAU})
			taneler.shuffle()
		"kes":
			n = clampi(zorluk, 3, 6)
			limit = 4.0 + n * 1.6
			aci = randf() * TAU
			kesilen = 0
			parca = []
		"buket":
			n = clampi(zorluk - 1, 3, 5)
			limit = 6.0 + n * 2.0
			var ana_renk: Color = u.get("renk", Color(0.9, 0.2, 0.3))
			var ikinci := Color(0.98, 0.98, 0.95) if ana_renk.v < 0.9 or ana_renk.s > 0.2 else Color(1.0, 0.55, 0.75)
			paleti = [ana_renk, ikinci, Color(0.98, 0.80, 0.18)]
			yuvalar = []
			for i in range(n):
				var a := PI + PI * (float(i) + 0.5) / float(n)
				yuvalar.append({"p": Vector2(360, 330) + Vector2(cos(a) * 175.0, sin(a) * 150.0), "hedef": randi() % 3, "renk": -1})
			surukle = -1
			secili = -1
		"ovala":
			limit = 7.0
			firca = 34.0 + float(maxi(0, 6 - zorluk)) * 9.0
			pullar = []
			for i in range(10):
				for j in range(5):
					var p2 := Vector2(170 + i * 42 + (j % 2) * 21, 230 + j * 30)
					var dx := (p2.x - 360.0) / 230.0
					var dy := (p2.y - 290.0) / 85.0
					if dx * dx + dy * dy < 0.9:
						pullar.append(p2)
			pul_toplam = maxi(1, pullar.size())
	queue_redraw()


func _sonra() -> void:
	visible = false
	vazgecti.emit()


func _gp(p: Vector2) -> Vector2:
	return global_position + p


# =====================================================================
#  GİRİŞ
# =====================================================================
func _gui_input(e: InputEvent) -> void:
	if bitiyor >= 0.0:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := e as InputEventMouseButton
		if mb.pressed:
			basili = true
			bas_p = mb.position
			bas_t = t
			el_p = mb.position
			_bas(mb.position)
		else:
			basili = false
			_birak(mb.position)
		accept_event()
	elif e is InputEventMouseMotion:
		el_p = (e as InputEventMouseMotion).position
		if basili:
			_surukle(el_p)
		accept_event()


func _bas(p: Vector2) -> void:
	match tur:
		"ritim":
			if halka_bekle > 0.0:
				return
			var d := absf(halka_r - 70.0)
			var acc := clampf(1.0 - d / 75.0, 0.0, 1.0)
			_puan(acc, Vector2(360, 300))
			ana.ses.cal("tik")
			ezik = 1.0
			ana.fx.patlat(_gp(Vector2(360, 300)), Color(0.98, 0.95, 0.88), 10, "daire", 220.0, 5.0)
			halka_r = 240.0
			halka_bekle = 0.25
		"ayikla":
			for tn in taneler:
				if not bool(tn["var"]):
					continue
				if p.distance_to(Vector2(tn["p"])) < 40.0:
					tn["var"] = false
					if bool(tn["kotu"]):
						atilan += 1
						ana.fx.patlat(_gp(tn["p"]), Color(0.55, 0.55, 0.55), 12, "kare", 240.0, 6.0)
						ana.fx.yazi(_gp(Vector2(tn["p"]) + Vector2(0, -30)), "✓", Color(0.5, 1, 0.5), 30, 0.6)
						ana.ses.cal("tik")
						ana.titret(15)
					else:
						yanlis += 1
						ana.fx.yazi(_gp(Vector2(tn["p"]) + Vector2(0, -30)), "✗ sağlamdı!", Color(1, 0.45, 0.35), 26, 0.8)
						ana.ses.cal("hata")
						ana.fx.sars(4.0)
					break
		"sira":
			if goster_i < n or girilen >= n:
				return
			var i := _kova(p, MALZ.size())
			if i < 0:
				return
			if i == int(sira[girilen]):
				kase.append(i)
				girilen += 1
				ana.fx.patlat(_gp(Vector2(360, 200)), MALZ[i][1], 14, "daire", 200.0, 7.0)
				ana.ses.cal("tik")
				ana.titret(12)
			else:
				hata += 1
				yanlis_sn = 0.4
				ipucu_sn = 0.9
				ana.fx.yazi(_gp(Vector2(360, 140)), "YANLIŞ!", Color(1, 0.45, 0.35), 34, 0.7)
				ana.ses.cal("hata")
				ana.fx.sars(5.0)
		"buket":
			var k := _kova(p, 3)
			if k >= 0:
				surukle = k
				secili = k
				return
			var y := _yuva(p)
			if y >= 0:
				if int(yuvalar[y]["renk"]) >= 0:
					yuvalar[y]["renk"] = -1
				elif secili >= 0:
					_yerlestir(y, secili)


func _surukle(p: Vector2) -> void:
	if tur == "ovala":
		var silinen := 0
		var i := pullar.size() - 1
		while i >= 0:
			if p.distance_to(pullar[i]) < firca:
				if silinen < 3:
					ana.fx.patlat(_gp(pullar[i]), Color(0.85, 0.90, 0.95), 2, "daire", 160.0, 4.0)
				pullar.remove_at(i)
				silinen += 1
			i -= 1
		if silinen > 0 and randf() < 0.3:
			ana.titret(8)


func _birak(p: Vector2) -> void:
	match tur:
		"kes":
			var dy := p.y - bas_p.y
			var dsure := t - bas_t
			if dy > 90.0 and dsure < 0.9 and absf(p.x - 360.0) < 220.0:
				var q := _pisme(0)
				kesilen += 1
				_puan(q, Vector2(360, 300))
				for k in range(3):
					parca.append({"x": randf_range(250, 470), "renk": _et_renk(q)})
				ana.fx.patlat(_gp(Vector2(360, 380)), _et_renk(q), 14, "kare", 260.0, 7.0)
				ana.ses.cal("kesim")
				ana.titret(18)
			elif absf(dy) < 20.0:
				ana.fx.yazi(_gp(Vector2(360, 200)), "AŞAĞI KAYDIR ↓", UI.KREM, 28, 0.7)
		"dok":
			if tur_bitti < 0.0 and dolum > 0.02:
				_dok_bitir()
		"buket":
			if surukle >= 0:
				var y := _yuva(p)
				if y >= 0 and int(yuvalar[y]["renk"]) < 0:
					_yerlestir(y, surukle)
				surukle = -1


func _kova(p: Vector2, adet: int) -> int:
	# alttaki kovalar / malzeme kapları
	var w := 680.0 / float(adet)
	if p.y < 440.0 or p.y > 600.0:
		return -1
	return clampi(int((p.x - 20.0) / w), 0, adet - 1)


func _yuva(p: Vector2) -> int:
	var en := -1
	var ed := 70.0
	for i in range(yuvalar.size()):
		var d := p.distance_to(Vector2(yuvalar[i]["p"]))
		if d < ed:
			ed = d
			en = i
	return en


func _yerlestir(y: int, renk: int) -> void:
	yuvalar[y]["renk"] = renk
	var dogru: bool = int(yuvalar[y]["hedef"]) == renk
	ana.fx.patlat(_gp(yuvalar[y]["p"]), paleti[renk], 10, "yildiz" if dogru else "daire", 180.0, 7.0)
	ana.ses.cal("tik")
	ana.titret(10)
	var dolu := true
	for yv in yuvalar:
		if int(yv["renk"]) < 0:
			dolu = false
	if dolu:
		var m := 0
		for yv in yuvalar:
			if int(yv["renk"]) == int(yv["hedef"]):
				m += 1
		_bitir(float(m) / float(yuvalar.size()))


func _puan(q: float, p: Vector2) -> void:
	puanlar.append(q)
	var yazi := "TAM!" if q >= 0.85 else ("İYİ" if q >= 0.55 else ("OLDU" if q >= 0.25 else "KAÇTI"))
	var renk := Color(1, 0.85, 0.25) if q >= 0.85 else (Color(0.55, 1, 0.55) if q >= 0.55 else (Color(1, 0.85, 0.6) if q >= 0.25 else Color(1, 0.45, 0.35)))
	ana.fx.yazi(_gp(p + Vector2(0, -150)), yazi, renk, 36, 0.7)


func _ort() -> float:
	if puanlar.is_empty():
		return 0.0
	var s := 0.0
	for q in puanlar:
		s += float(q)
	return s / float(n)


func _bitir(k: float) -> void:
	if bitiyor >= 0.0:
		return
	sonuc = clampf(k, 0.0, 1.0)
	bitiyor = 0.7
	sonra_btn.visible = false
	ana.fx.basari(_gp(Vector2(360, 260)), sonuc)
	if sonuc >= 0.9:
		ana.titret(60)


# =====================================================================
#  DÖNGÜ
# =====================================================================
func _process(dt: float) -> void:
	if not visible:
		return
	t += dt
	ezik = maxf(0.0, ezik - dt * 4.0)
	if bitiyor >= 0.0:
		bitiyor -= dt
		if bitiyor < 0.0:
			var tw := create_tween()
			tw.tween_property(self, "modulate:a", 0.0, 0.15)
			tw.tween_callback(func():
				visible = false
				bitti.emit(sonuc))
			bitiyor = -2.0
		queue_redraw()
		return
	if bitiyor < -1.0:
		return
	sure += dt
	match tur:
		"ritim":
			if halka_bekle > 0.0:
				halka_bekle -= dt
			else:
				halka_r -= dt * 210.0
				if halka_r < 18.0:
					_puan(0.0, Vector2(360, 300))
					halka_r = 240.0
					halka_bekle = 0.25
			if puanlar.size() >= n:
				_bitir(_ort())
		"dok":
			if tur_bitti >= 0.0:
				tur_bitti -= dt
				if tur_bitti < 0.0:
					if puanlar.size() >= n:
						_bitir(_ort())
					else:
						_dok_yeni()
			elif basili:
				dolum += dt * (0.30 + dolum * 0.35)
				if randf() < 0.5:
					ana.fx.buhar(_gp(Vector2(360, 140)), 1)
				if dolum >= 1.0:
					dolum = 1.0
					_dok_bitir()
		"sira":
			if goster_i < n:
				goster_sn -= dt
				if goster_sn <= 0.0:
					goster_i += 1
					goster_sn = 0.65
			ipucu_sn = maxf(0.0, ipucu_sn - dt)
			yanlis_sn = maxf(0.0, yanlis_sn - dt)
			if girilen >= n:
				_bitir(clampf(1.0 - 0.34 * float(hata), 0.1, 1.0))
		"ayikla":
			if atilan >= kotu_toplam:
				_bitir(clampf(1.0 - 0.2 * float(yanlis) + (0.1 if sure < limit * 0.5 else 0.0), 0.0, 1.0))
		"kes":
			aci += dt * 2.4
			if kesilen >= n:
				_bitir(_ort())
		"ovala":
			if float(pullar.size()) <= float(pul_toplam) * 0.05:
				_bitir(1.0)
	if sure >= limit and bitiyor < 0.0:
		_sure_doldu()
	queue_redraw()


func _sure_doldu() -> void:
	ana.fx.yazi(_gp(Vector2(360, 120)), "SÜRE DOLDU", Color(1, 0.7, 0.4), 32, 0.8)
	match tur:
		"ritim", "kes", "dok":
			_bitir(_ort())
		"sira":
			_bitir(clampf(float(girilen) / float(n) - 0.34 * float(hata), 0.0, 1.0))
		"ayikla":
			_bitir(clampf(float(atilan) / float(kotu_toplam) - 0.2 * float(yanlis), 0.0, 1.0))
		"buket":
			var m := 0
			for yv in yuvalar:
				if int(yv["renk"]) == int(yv["hedef"]):
					m += 1
			_bitir(float(m) / float(yuvalar.size()))
		"ovala":
			_bitir(clampf(1.0 - float(pullar.size()) / float(pul_toplam), 0.0, 1.0))


func _dok_yeni() -> void:
	dolum = 0.0
	hedef = randf_range(0.62, 0.86)
	tur_bitti = -1.0
	son_puan = -1.0


func _dok_bitir() -> void:
	var q := 0.15 if dolum >= 1.0 else clampf(1.0 - absf(dolum - hedef) / 0.22, 0.0, 1.0)
	son_puan = q
	if dolum >= 1.0:
		ana.fx.yazi(_gp(Vector2(360, 120)), "TAŞTI!", Color(1, 0.45, 0.35), 34, 0.7)
		ana.ses.cal("hata")
		ana.fx.patlat(_gp(Vector2(360, 170)), Color(urun.get("renk", Color(0.5, 0.3, 0.1))), 18, "daire", 240.0, 6.0)
	_puan(q, Vector2(360, 330))
	tur_bitti = 0.8


# kesme: dönen etin bıçak hattındaki pişme oranı (0..1)
func _pisme(ofs: int) -> float:
	return clampf(0.5 + 0.5 * sin(aci + float(ofs) * 0.55) * 1.25, 0.0, 1.0)


func _et_renk(q: float) -> Color:
	return Color(0.92, 0.62, 0.62).lerp(Color(0.62, 0.34, 0.16), q)


# =====================================================================
#  ÇİZİM
# =====================================================================
func _draw() -> void:
	var font := ThemeDB.fallback_font
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.06, 0.05, 0.97)
	sb.set_corner_radius_all(26)
	sb.border_color = Color(0.99, 0.84, 0.42)
	sb.set_border_width_all(4)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 14
	draw_style_box(sb, Rect2(6, 0, 708, 604))
	var bil: Array = BILGI.get(tur, ["", ""])
	draw_string(font, Vector2(26, 46), str(bil[0]), HORIZONTAL_ALIGNMENT_LEFT, 520, 32, Color(0.99, 0.84, 0.42))
	draw_string(font, Vector2(26, 80), str(bil[1]), HORIZONTAL_ALIGNMENT_LEFT, 680, 18, Color(0.97, 0.92, 0.80))
	# süre çubuğu
	var kalan := clampf(1.0 - sure / maxf(limit, 0.1), 0.0, 1.0)
	draw_rect(Rect2(26, 92, 668, 8), Color(0.2, 0.14, 0.1))
	draw_rect(Rect2(26, 92, 668 * kalan, 8), Color(0.45, 0.85, 0.45).lerp(Color(0.95, 0.3, 0.2), 1.0 - kalan))
	match tur:
		"ritim":
			_ciz_ritim(font)
		"dok":
			_ciz_dok(font)
		"sira":
			_ciz_sira(font)
		"ayikla":
			_ciz_ayikla(font)
		"kes":
			_ciz_kes(font)
		"buket":
			_ciz_buket(font)
		"ovala":
			_ciz_ovala(font)


func _ilerleme_noktalari(yapilan: int, toplam: int, y: float) -> void:
	for i in range(toplam):
		var x := 360.0 + (float(i) - float(toplam - 1) * 0.5) * 34.0
		var r: Color = Color(0.3, 0.25, 0.2)
		if i < yapilan:
			var q := float(puanlar[i]) if i < puanlar.size() else 1.0
			r = Color(1, 0.85, 0.25) if q >= 0.85 else (Color(0.55, 1, 0.55) if q >= 0.55 else Color(1, 0.5, 0.4))
		draw_circle(Vector2(x, y), 11, r)


func _ciz_ritim(font: Font) -> void:
	var m := Vector2(360, 300)
	# tezgah ve un
	draw_rect(Rect2(60, 420, 600, 20), Color(0.55, 0.38, 0.22))
	for k in range(14):
		draw_circle(Vector2(140 + k * 33, 412 + sin(k * 3.1) * 4), 6, Color(1, 1, 1, 0.25))
	# hamur
	var sx := 1.0 + ezik * 0.35
	var sy := 1.0 - ezik * 0.28
	var pts := PackedVector2Array()
	for k in range(28):
		var a := TAU * k / 28.0
		var r := 95.0 + sin(a * 3.0 + t * 2.0) * 4.0
		pts.append(m + Vector2(cos(a) * r * sx, sin(a) * r * 0.78 * sy + ezik * 18.0))
	draw_colored_polygon(pts, Color(0.97, 0.88, 0.70))
	draw_circle(m + Vector2(-30, -20), 18, Color(1, 0.96, 0.85, 0.6))
	# hedef çember ve daralan halka
	draw_arc(m, 70, 0, TAU, 48, Color(0.35, 0.18, 0.05), 16)
	draw_arc(m, 70, 0, TAU, 48, Color(0.99, 0.74, 0.20), 9)
	if halka_bekle <= 0.0:
		var yak := clampf(1.0 - absf(halka_r - 70.0) / 60.0, 0.0, 1.0)
		draw_arc(m, halka_r, 0, TAU, 64, Color(1, 1, 1).lerp(Color(0.4, 1, 0.4), yak), 6)
	_ilerleme_noktalari(puanlar.size(), n, 560)


func _ciz_dok(font: Font) -> void:
	var c := Vector2(360, 330)
	var alt := 460.0
	var ust := 190.0
	# fincan gövdesi
	var gov := PackedVector2Array([Vector2(c.x - 120, ust), Vector2(c.x + 120, ust), Vector2(c.x + 95, alt), Vector2(c.x - 95, alt)])
	draw_colored_polygon(gov, Color(0.95, 0.95, 0.93))
	draw_arc(Vector2(c.x + 128, 300), 40, -PI * 0.5, PI * 0.5, 16, Color(0.95, 0.95, 0.93), 14)
	# içecek
	var h := (alt - ust - 10.0) * clampf(dolum, 0.0, 1.0)
	if h > 1.0:
		var yy := alt - 6.0 - h
		var k1 := (yy - ust) / (alt - ust)
		var gen := 120.0 - 25.0 * k1 - 8.0
		var renk: Color = urun.get("renk", Color(0.45, 0.25, 0.12))
		draw_colored_polygon(PackedVector2Array([Vector2(c.x - gen, yy), Vector2(c.x + gen, yy), Vector2(c.x + 88, alt - 6), Vector2(c.x - 88, alt - 6)]), renk)
		# köpük ve latte sanatı
		draw_rect(Rect2(c.x - gen, yy, gen * 2.0, 8), renk.lightened(0.45))
		if son_puan >= 0.0:
			var a := clampf(son_puan, 0.15, 1.0)
			var kalp := Vector2(c.x, yy + 10)
			draw_circle(kalp + Vector2(-14, 0), 16 * a, Color(1, 0.97, 0.9, a))
			draw_circle(kalp + Vector2(14, 0), 16 * a, Color(1, 0.97, 0.9, a))
			draw_colored_polygon(PackedVector2Array([kalp + Vector2(-29, 4) * a, kalp + Vector2(29, 4) * a, kalp + Vector2(0, 34) * a]), Color(1, 0.97, 0.9, a))
	# hedef çizgisi
	var hy := alt - 6.0 - (alt - ust - 10.0) * hedef
	draw_rect(Rect2(c.x - 170, hy - 2, 340, 5), Color(0.4, 1.0, 0.4))
	draw_rect(Rect2(c.x - 170, hy - (alt - ust) * 0.06, 340, (alt - ust) * 0.12), Color(0.4, 1.0, 0.4, 0.15))
	draw_string(font, Vector2(c.x + 175, hy + 8), "◀ BURADA BIRAK", HORIZONTAL_ALIGNMENT_LEFT, 200, 18, Color(0.5, 1, 0.5))
	# sürahi ve akış
	var akis := basili and tur_bitti < 0.0
	var sp := Vector2(c.x - 40, 120) + (Vector2(10, 14) if akis else Vector2.ZERO)
	draw_set_transform(sp, -0.5 if akis else 0.0, Vector2.ONE)
	draw_rect(Rect2(-30, -30, 60, 48), Color(0.75, 0.75, 0.78))
	draw_colored_polygon(PackedVector2Array([Vector2(30, -30), Vector2(48, -36), Vector2(30, -14)]), Color(0.75, 0.75, 0.78))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if akis:
		var su_alt := alt - 6.0 - h
		draw_line(Vector2(c.x + 6, 130), Vector2(c.x + 4 + sin(t * 30.0) * 2.0, su_alt), Color(urun.get("renk", Color(0.45, 0.25, 0.12))).lightened(0.2), 9)
	if not basili and tur_bitti < 0.0 and dolum <= 0.0:
		draw_string(font, Vector2(0, 540), "▼ BASILI TUT ▼", HORIZONTAL_ALIGNMENT_CENTER, 720, 26, Color(1, 0.95, 0.8, 0.5 + 0.5 * sin(t * 6.0)))
	_ilerleme_noktalari(puanlar.size(), n, 580)


func _ciz_sira(font: Font) -> void:
	# kase
	var k := Vector2(360, 210)
	draw_colored_polygon(PackedVector2Array([k + Vector2(-140, -40), k + Vector2(140, -40), k + Vector2(100, 60), k + Vector2(-100, 60)]), Color(0.75, 0.85, 0.95))
	for i in range(kase.size()):
		draw_circle(k + Vector2(-60 + (i % 4) * 40, 0 + (i / 4) * 18 - i * 4), 26, MALZ[kase[i]][1])
	draw_line(k + Vector2(-140, -40), k + Vector2(140, -40), Color(0.55, 0.65, 0.75), 6)
	if goster_i < n:
		draw_string(font, Vector2(0, 150), "EZBERLE!  %d / %d" % [mini(goster_i + 1, n), n], HORIZONTAL_ALIGNMENT_CENTER, 720, 30, Color(1, 0.9, 0.4))
		if goster_i >= 0:
			var gi: int = sira[goster_i]
			var b := 1.0 + 0.2 * clampf(goster_sn / 0.65, 0.0, 1.0)
			draw_circle(Vector2(360, 330), 60 * b, MALZ[gi][1])
			draw_string(font, Vector2(0, 345), MALZ[gi][0], HORIZONTAL_ALIGNMENT_CENTER, 720, 30, Color(0.15, 0.1, 0.05))
	else:
		draw_string(font, Vector2(0, 330), "SIRAYLA EKLE: %d / %d" % [girilen, n], HORIZONTAL_ALIGNMENT_CENTER, 720, 28, Color(0.97, 0.92, 0.80))
		for i in range(n):
			var x := 360.0 + (float(i) - float(n - 1) * 0.5) * 50.0
			var rr := Color(0.3, 0.25, 0.2)
			if i < girilen:
				rr = MALZ[sira[i]][1]
			elif i == girilen and ipucu_sn > 0.0:
				rr = MALZ[sira[i]][1].lerp(Color.WHITE, 0.5 + 0.5 * sin(t * 20.0))
			draw_circle(Vector2(x, 380), 18, rr)
	# malzeme kapları
	for i in range(MALZ.size()):
		var w := 680.0 / float(MALZ.size())
		var r := Rect2(20 + i * w + 6, 446, w - 12, 146)
		var sb := StyleBoxFlat.new()
		sb.bg_color = MALZ[i][1].darkened(0.15)
		sb.set_corner_radius_all(20)
		sb.border_color = Color(1, 1, 1, 0.4) if goster_i >= n else Color(0, 0, 0, 0.3)
		sb.set_border_width_all(4)
		draw_style_box(sb, r)
		draw_string(font, Vector2(r.position.x, r.position.y + 88), MALZ[i][0], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 26, Color(0.15, 0.1, 0.05))
	if yanlis_sn > 0.0:
		draw_rect(Rect2(6, 0, 708, 604), Color(1, 0, 0, yanlis_sn * 0.4))


func _ciz_ayikla(font: Font) -> void:
	var tepsi := StyleBoxFlat.new()
	tepsi.bg_color = Color(0.62, 0.45, 0.28)
	tepsi.set_corner_radius_all(30)
	tepsi.border_color = Color(0.40, 0.28, 0.16)
	tepsi.set_border_width_all(8)
	draw_style_box(tepsi, Rect2(50, 110, 620, 400))
	var renk: Color = urun.get("renk", Color(0.6, 0.4, 0.2))
	for tn in taneler:
		if not bool(tn["var"]):
			continue
		var p: Vector2 = Vector2(tn["p"]) + Vector2(sin(t * 9.0 + float(tn["faz"])) * 2.0, cos(t * 7.0 + float(tn["faz"])) * 2.0)
		if bool(tn["kotu"]):
			if int(tn["tur"]) == 0:
				var tas := PackedVector2Array([p + Vector2(-24, -8), p + Vector2(-6, -22), p + Vector2(20, -15), p + Vector2(26, 6), p + Vector2(4, 22), p + Vector2(-20, 15)])
				draw_colored_polygon(tas, Color(0.78, 0.76, 0.72))
				tas.append(tas[0])
				draw_polyline(tas, Color(0.40, 0.38, 0.36), 3)
				draw_line(p + Vector2(-10, -6), p + Vector2(8, 4), Color(0.55, 0.53, 0.50), 3)
			else:
				_tane(p, Color(0.22, 0.16, 0.10))
				draw_circle(p + Vector2(-5, -3), 4, Color(0.10, 0.25, 0.10))
				draw_circle(p + Vector2(6, 4), 3, Color(0.10, 0.25, 0.10))
		else:
			_tane(p, renk)
	draw_string(font, Vector2(0, 560), "Atılan: %d / %d    Yanlış: %d" % [atilan, kotu_toplam, yanlis], HORIZONTAL_ALIGNMENT_CENTER, 720, 24, Color(0.97, 0.92, 0.80))


func _tane(p: Vector2, renk: Color) -> void:
	var pts := PackedVector2Array()
	for k in range(14):
		var a := TAU * k / 14.0
		pts.append(p + Vector2(cos(a) * 22.0, sin(a) * 13.0))
	draw_colored_polygon(pts, renk)
	# tane çizgileri (çekirdek, fındık...) ve parlama: taştan kolay ayırt edilsin
	draw_line(p + Vector2(-14, 0), p + Vector2(14, 0), renk.lightened(0.55), 2)
	draw_line(p + Vector2(-10, -6), p + Vector2(10, -6), renk.lightened(0.45), 2)
	draw_circle(p + Vector2(-8, -4), 3.5, Color(1, 1, 1, 0.45))


func _ciz_kes(font: Font) -> void:
	var tepe := 120.0
	var dip := 440.0
	# şiş
	draw_rect(Rect2(354, tepe - 20, 12, dip - tepe + 40), Color(0.6, 0.6, 0.62))
	# et konisi: dikey şeritler döndükçe kızarır
	var serit := 14
	for i in range(serit):
		var u0 := float(i) / float(serit)
		var u1 := float(i + 1) / float(serit)
		var ofs := i - serit / 2
		var q := _pisme(ofs)
		var renk := _et_renk(q).darkened(absf(u0 - 0.5) * 0.6)
		var gt := 110.0
		var gd := 60.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(360 - gt + u0 * gt * 2.0, tepe), Vector2(360 - gt + u1 * gt * 2.0, tepe),
			Vector2(360 - gd + u1 * gd * 2.0, dip), Vector2(360 - gd + u0 * gd * 2.0, dip)]), renk)
	# ateş
	for k in range(6):
		var fy := 470.0 - sin(t * 12.0 + k) * 10.0
		draw_colored_polygon(PackedVector2Array([Vector2(240 + k * 48, 490), Vector2(264 + k * 48, 490), Vector2(252 + k * 48, fy)]), Color(1.0, 0.55, 0.15, 0.8))
	# bıçak hattı
	var q0 := _pisme(0)
	var hat := Color(1, 1, 1, 0.35).lerp(Color(0.4, 1, 0.4, 0.9), q0)
	draw_line(Vector2(360, tepe - 10), Vector2(360, dip + 10), hat, 4)
	draw_string(font, Vector2(500, 160), "Kızarma: %%%d" % int(q0 * 100.0), HORIZONTAL_ALIGNMENT_LEFT, 300, 22, Color(0.5, 1, 0.5) if q0 > 0.8 else Color(1, 0.85, 0.6))
	# bıçak
	if basili:
		var bp := el_p
		draw_colored_polygon(PackedVector2Array([bp + Vector2(-8, -60), bp + Vector2(10, -60), bp + Vector2(6, 30), bp + Vector2(-2, 40)]), Color(0.85, 0.87, 0.9))
		draw_rect(Rect2(bp + Vector2(-10, -100), Vector2(22, 42)), Color(0.25, 0.15, 0.08))
	# tepsi ve kesilen etler
	draw_rect(Rect2(170, 540, 380, 22), Color(0.75, 0.75, 0.78))
	for i in range(parca.size()):
		var pc: Dictionary = parca[i]
		draw_rect(Rect2(float(pc["x"]) - 14, 528 - (i / 6) * 6, 28, 10), pc["renk"])
	draw_string(font, Vector2(560, 560), "%d / %d" % [kesilen, n], HORIZONTAL_ALIGNMENT_LEFT, 140, 26, Color(0.97, 0.92, 0.80))


func _ciz_buket(font: Font) -> void:
	# sipariş kartı
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.98, 0.95, 0.88)
	sb.set_corner_radius_all(14)
	draw_style_box(sb, Rect2(26, 112, 240, 70))
	draw_string(font, Vector2(36, 136), "SİPARİŞ", HORIZONTAL_ALIGNMENT_LEFT, 200, 18, Color(0.4, 0.25, 0.15))
	for i in range(yuvalar.size()):
		draw_circle(Vector2(50 + i * 42, 160), 14, paleti[int(yuvalar[i]["hedef"])])
	# vazo
	var v := Vector2(360, 330)
	draw_colored_polygon(PackedVector2Array([v + Vector2(-70, 20), v + Vector2(70, 20), v + Vector2(50, 120), v + Vector2(-50, 120)]), Color(0.45, 0.65, 0.80, 0.85))
	draw_rect(Rect2(v + Vector2(-78, 12), Vector2(156, 14)), Color(0.55, 0.75, 0.90))
	# yuvalar
	for i in range(yuvalar.size()):
		var yv: Dictionary = yuvalar[i]
		var p: Vector2 = yv["p"]
		draw_line(p, v + Vector2(0, 24), Color(0.25, 0.55, 0.25), 5)
		if int(yv["renk"]) < 0:
			draw_arc(p, 30, 0, TAU, 24, Color(1, 1, 1, 0.35 + 0.2 * sin(t * 5.0 + i)), 3)
			draw_circle(p, 10, paleti[int(yv["hedef"])].darkened(0.3) * Color(1, 1, 1, 0.35))
		else:
			_cicek(p, paleti[int(yv["renk"])], 1.0)
	# kovalar
	for i in range(3):
		var w := 680.0 / 3.0
		var r := Rect2(20 + i * w + 10, 450, w - 20, 140)
		var kb := StyleBoxFlat.new()
		kb.bg_color = Color(0.40, 0.42, 0.48)
		kb.set_corner_radius_all(18)
		kb.border_color = Color(1, 0.9, 0.5) if secili == i else Color(0.25, 0.25, 0.3)
		kb.set_border_width_all(5)
		draw_style_box(kb, r)
		for j in range(3):
			_cicek(r.position + Vector2(r.size.x * (0.25 + 0.25 * j), 50 + (j % 2) * 18), paleti[i], 0.8)
	if surukle >= 0 and basili:
		_cicek(el_p, paleti[surukle], 1.2)


func _cicek(p: Vector2, renk: Color, o: float) -> void:
	for k in range(6):
		var a := TAU * k / 6.0 + t * 0.3
		draw_circle(p + Vector2(cos(a), sin(a)) * 14.0 * o, 11.0 * o, renk)
	draw_circle(p, 9.0 * o, Color(0.98, 0.85, 0.20) if renk.g < 0.75 else Color(0.85, 0.45, 0.15))


func _ciz_ovala(font: Font) -> void:
	var m := Vector2(360, 290)
	var renk: Color = urun.get("renk", Color(0.65, 0.68, 0.72)) if str(urun.get("sekil", "")) == "balik" else Color(0.62, 0.68, 0.75)
	var pts := PackedVector2Array()
	for k in range(36):
		var a := TAU * k / 36.0
		pts.append(m + Vector2(cos(a) * 240.0, sin(a) * 95.0))
	draw_colored_polygon(pts, renk.lightened(0.15))
	draw_colored_polygon(PackedVector2Array([m + Vector2(230, 0), m + Vector2(320, -80), m + Vector2(320, 80)]), renk.darkened(0.25))
	draw_circle(m + Vector2(-180, -20), 12, Color(1, 1, 1))
	draw_circle(m + Vector2(-182, -20), 6, Color(0.05, 0.05, 0.05))
	draw_arc(m + Vector2(-140, 0), 60, -0.8, 0.8, 10, renk.darkened(0.3), 4)
	for p in pullar:
		draw_arc(p, 14, PI * 0.15, PI * 0.85, 8, renk.darkened(0.25), 4)
		draw_arc(p + Vector2(0, -2), 12, PI * 0.25, PI * 0.75, 6, Color(1, 1, 1, 0.5), 2)
	if basili:
		draw_circle(el_p, firca, Color(1, 1, 1, 0.12))
		draw_rect(Rect2(el_p + Vector2(-24, -8), Vector2(48, 16)), Color(0.75, 0.55, 0.30))
	var yuzde := 1.0 - float(pullar.size()) / float(pul_toplam)
	draw_string(font, Vector2(0, 530), "Temizlendi: %%%d" % int(yuzde * 100.0), HORIZONTAL_ALIGNMENT_CENTER, 720, 28, Color(0.5, 1, 0.5) if yuzde > 0.9 else Color(0.97, 0.92, 0.80))
