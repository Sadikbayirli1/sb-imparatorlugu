extends Control
## v0.7 ortak efekt katmanı: parçacıklar, uçan yazılar, para uçuşu, ekran sarsıntısı, parlama,
## başarım bildirimleri (toast) ve ekran geçişleri. Her şey tek bir _draw ile çizilir (telefonda ucuz).
## ana.fx üzerinden her ekran kullanır. Fare/dokunuşları engellemez.

const IK := preload("res://scripts/uikon.gd")

const PARCA_MAX := 420
const GOLD := Color(0.99, 0.84, 0.42)

var ana = null
var dusuk: bool = false               # ayarlardan "düşük efekt": parçacık sayısı azalır
var parcalar: Array = []              # {p, v, g, omur, max, boy, renk, tur, don, dv, sekil}
var yazilar: Array = []               # {metin, p, v, omur, max, renk, boy}
var paralar: Array = []               # {p0, p1, k, t, sure, gecik}
var toastlar: Array = []              # {baslik, alt, renk, ikon, t}
var halkalar: Array = []              # {p, r, omur, max, renk}
var para_hedef := Vector2(250, 50)
var para_nabiz: float = 0.0           # para ikonu vardığında yükselir (ekranlar sayaçta zıplama için okur)
var sarsma: float = 0.0
var flas: Color = Color(0, 0, 0, 0)
var perde: float = 0.0                # geçiş perdesi (0 = yok, 1 = tam kapalı)
var _gecis_tw: Tween


func kur(a) -> void:
	ana = a
	size = Vector2(720, 1280)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 100


func aktif() -> bool:
	return not parcalar.is_empty() or not yazilar.is_empty() or not paralar.is_empty() \
		or not toastlar.is_empty() or not halkalar.is_empty() or sarsma > 0.05 or flas.a > 0.01 or perde > 0.0


# ------------------------------------------------------------------ API
func patlat(p: Vector2, renk: Color, n: int = 16, tur: String = "daire", hiz: float = 260.0, boy: float = 6.0) -> void:
	if dusuk:
		n = maxi(1, n / 3)
	for i in range(n):
		if parcalar.size() >= PARCA_MAX:
			parcalar.pop_front()
		var a := randf() * TAU
		var h := hiz * randf_range(0.35, 1.0)
		var omur := randf_range(0.5, 1.0)
		parcalar.append({"p": p, "v": Vector2(cos(a), sin(a)) * h + Vector2(0, -hiz * 0.35), "g": 520.0,
			"omur": omur, "max": omur, "boy": boy * randf_range(0.6, 1.3), "renk": renk.lerp(Color.WHITE, randf() * 0.25),
			"tur": tur, "don": randf() * TAU, "dv": randf_range(-8.0, 8.0), "sekil": ""})


func konfeti(p: Vector2 = Vector2(360, 260), n: int = 90) -> void:
	var renkler := [Color(0.95, 0.30, 0.35), Color(0.30, 0.70, 0.95), Color(0.98, 0.82, 0.25), Color(0.45, 0.85, 0.45), Color(0.85, 0.45, 0.95), Color(1, 1, 1)]
	if dusuk:
		n = n / 3
	for i in range(n):
		if parcalar.size() >= PARCA_MAX:
			parcalar.pop_front()
		var a := randf_range(-PI * 0.85, -PI * 0.15)
		var h := randf_range(380.0, 900.0)
		var omur := randf_range(1.4, 2.4)
		parcalar.append({"p": p + Vector2(randf_range(-40, 40), 0), "v": Vector2(cos(a), sin(a)) * h, "g": 700.0,
			"omur": omur, "max": omur, "boy": randf_range(6.0, 12.0), "renk": renkler.pick_random(),
			"tur": "konfeti", "don": randf() * TAU, "dv": randf_range(-10.0, 10.0), "sekil": ""})


func ikon_uc(p0: Vector2, p1: Vector2, sekil: String, renk: Color, sure: float = 0.55) -> void:
	# ürün simgesini bir yerden başka yere uçurur (makineden vitrine vb.)
	paralar.append({"p0": p0, "p1": p1, "k": (p0 + p1) * 0.5 + Vector2(0, -160), "t": 0.0, "sure": sure, "gecik": 0.0, "sekil": sekil, "renk": renk})


func buhar(p: Vector2, n: int = 3, renk: Color = Color(1, 1, 1, 0.5)) -> void:
	if dusuk:
		return
	for i in range(n):
		var omur := randf_range(0.9, 1.6)
		parcalar.append({"p": p + Vector2(randf_range(-14, 14), 0), "v": Vector2(randf_range(-12, 12), randf_range(-70, -40)), "g": -10.0,
			"omur": omur, "max": omur, "boy": randf_range(8.0, 14.0), "renk": renk, "tur": "duman", "don": 0.0, "dv": 0.0, "sekil": ""})


func duman(p: Vector2, n: int = 10) -> void:
	for i in range(n if not dusuk else 3):
		var omur := randf_range(1.0, 1.8)
		parcalar.append({"p": p + Vector2(randf_range(-30, 30), randf_range(-10, 10)), "v": Vector2(randf_range(-30, 30), randf_range(-110, -60)), "g": -15.0,
			"omur": omur, "max": omur, "boy": randf_range(14.0, 24.0), "renk": Color(0.18, 0.16, 0.15, 0.75), "tur": "duman", "don": 0.0, "dv": 0.0, "sekil": ""})


func yazi(p: Vector2, metin: String, renk: Color = GOLD, boy: int = 34, omur: float = 1.2) -> void:
	yazilar.append({"metin": metin, "p": p, "v": Vector2(0, -90), "omur": omur, "max": omur, "renk": renk, "boy": boy})


func para_uc(p0: Vector2, n: int = 6, hedef: Vector2 = Vector2(-1, -1)) -> void:
	var p1 := para_hedef if hedef.x < 0.0 else hedef
	if dusuk:
		n = mini(n, 2)
	for i in range(clampi(n, 1, 14)):
		var k := (p0 + p1) * 0.5 + Vector2(randf_range(-180, 180), randf_range(-160, 40))
		paralar.append({"p0": p0 + Vector2(randf_range(-20, 20), randf_range(-20, 20)), "p1": p1, "k": k, "t": 0.0,
			"sure": randf_range(0.55, 0.8), "gecik": i * 0.05, "sekil": "", "renk": GOLD})


func halka(p: Vector2, renk: Color = GOLD, r: float = 60.0, omur: float = 0.45) -> void:
	halkalar.append({"p": p, "r": r, "omur": omur, "max": omur, "renk": renk})


func sars(guc: float = 10.0) -> void:
	if dusuk:
		guc *= 0.5
	sarsma = maxf(sarsma, guc)


func parla(renk: Color = Color(1, 1, 1), a: float = 0.35) -> void:
	flas = Color(renk.r, renk.g, renk.b, maxf(flas.a, a))


func toast(baslik: String, alt: String = "", renk: Color = GOLD, ikon: String = "★") -> void:
	toastlar.append({"baslik": baslik, "alt": alt, "renk": renk, "ikon": ikon, "t": 0.0})


func basari(p: Vector2, kalite: float) -> void:
	# mini oyun sonucu: kaliteye göre yazı, parçacık ve ses
	if ana != null and ana.ses != null:
		ana.ses.cal("mukemmel" if kalite >= 0.9 else ("guzel" if kalite >= 0.7 else ("tik" if kalite >= 0.45 else "hata")))
	if kalite >= 0.9:
		yazi(p, "MÜKEMMEL!", Color(1.0, 0.85, 0.25), 48, 1.4)
		konfeti(p, 50)
		halka(p, Color(1, 0.9, 0.4), 120.0, 0.6)
		parla(Color(1, 0.95, 0.7), 0.25)
	elif kalite >= 0.7:
		yazi(p, "GÜZEL!", Color(0.55, 1.0, 0.55), 42)
		patlat(p, Color(0.55, 1.0, 0.55), 22, "yildiz", 320.0, 9.0)
	elif kalite >= 0.45:
		yazi(p, "İDARE EDER", Color(1.0, 0.85, 0.55), 36)
		patlat(p, Color(1.0, 0.85, 0.55), 10)
	else:
		yazi(p, "OLMADI...", Color(1.0, 0.5, 0.4), 36)
		sars(6.0)


# geçiş: perde kapanır, cb çağrılır, perde açılır
func gecis(cb: Callable) -> void:
	if _gecis_tw != null and _gecis_tw.is_valid():
		_gecis_tw.kill()
	if dusuk:
		cb.call()
		return
	_gecis_tw = create_tween()
	_gecis_tw.tween_property(self, "perde", 1.0, 0.13).set_trans(Tween.TRANS_SINE)
	_gecis_tw.tween_callback(cb)
	_gecis_tw.tween_property(self, "perde", 0.0, 0.22).set_trans(Tween.TRANS_SINE)


# ------------------------------------------------------------------ döngü
func _process(dt: float) -> void:
	if not aktif():
		if ana != null and ana.position != Vector2.ZERO:
			ana.position = Vector2.ZERO
		return
	dt = minf(dt, 0.05)
	var i := parcalar.size() - 1
	while i >= 0:
		var pr: Dictionary = parcalar[i]
		pr["omur"] = float(pr["omur"]) - dt
		if float(pr["omur"]) <= 0.0:
			parcalar.remove_at(i)
		else:
			var v: Vector2 = pr["v"]
			v.y += float(pr["g"]) * dt
			if pr["tur"] == "konfeti":
				v *= 0.985
				v.x += sin(float(pr["omur"]) * 9.0) * 6.0
			elif pr["tur"] == "duman":
				v *= 0.98
			pr["v"] = v
			pr["p"] = Vector2(pr["p"]) + v * dt
			pr["don"] = float(pr["don"]) + float(pr["dv"]) * dt
		i -= 1
	i = yazilar.size() - 1
	while i >= 0:
		var y: Dictionary = yazilar[i]
		y["omur"] = float(y["omur"]) - dt
		y["p"] = Vector2(y["p"]) + Vector2(y["v"]) * dt
		y["v"] = Vector2(y["v"]) * 0.94
		if float(y["omur"]) <= 0.0:
			yazilar.remove_at(i)
		i -= 1
	i = paralar.size() - 1
	while i >= 0:
		var c: Dictionary = paralar[i]
		if float(c["gecik"]) > 0.0:
			c["gecik"] = float(c["gecik"]) - dt
		else:
			c["t"] = float(c["t"]) + dt / float(c["sure"])
			if float(c["t"]) >= 1.0:
				if str(c["sekil"]) == "":
					para_nabiz = 1.0
					halka(Vector2(c["p1"]), GOLD, 26.0, 0.25)
				paralar.remove_at(i)
		i -= 1
	i = halkalar.size() - 1
	while i >= 0:
		var h: Dictionary = halkalar[i]
		h["omur"] = float(h["omur"]) - dt
		if float(h["omur"]) <= 0.0:
			halkalar.remove_at(i)
		i -= 1
	if not toastlar.is_empty():
		toastlar[0]["t"] = float(toastlar[0]["t"]) + dt
		if float(toastlar[0]["t"]) > 3.0:
			toastlar.pop_front()
	para_nabiz = maxf(0.0, para_nabiz - dt * 3.0)
	if sarsma > 0.05:
		sarsma *= pow(0.02, dt)
		if ana != null:
			ana.position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * sarsma
	else:
		sarsma = 0.0
		if ana != null:
			ana.position = Vector2.ZERO
	flas.a = maxf(0.0, flas.a - dt * 1.6)
	queue_redraw()


func _bez(c: Dictionary) -> Vector2:
	var t: float = clampf(float(c["t"]), 0.0, 1.0)
	var e := t * t * (3.0 - 2.0 * t)
	var a: Vector2 = Vector2(c["p0"]).lerp(Vector2(c["k"]), e)
	var b: Vector2 = Vector2(c["k"]).lerp(Vector2(c["p1"]), e)
	return a.lerp(b, e)


func _draw() -> void:
	var font := ThemeDB.fallback_font
	# kayan konumu geri al: efektler sarsıntıyla titremesin
	if ana != null:
		draw_set_transform(-ana.position, 0.0, Vector2.ONE)
	for h in halkalar:
		var f := 1.0 - float(h["omur"]) / float(h["max"])
		var rr: Color = h["renk"]
		draw_arc(h["p"], float(h["r"]) * (0.3 + f), 0, TAU, 32, Color(rr.r, rr.g, rr.b, 1.0 - f), 6.0 * (1.0 - f) + 1.0)
	for pr in parcalar:
		var a := clampf(float(pr["omur"]) / float(pr["max"]), 0.0, 1.0)
		var rk: Color = pr["renk"]
		var r := Color(rk.r, rk.g, rk.b, rk.a * minf(1.0, a * 1.6))
		var p: Vector2 = pr["p"]
		var b := float(pr["boy"])
		match str(pr["tur"]):
			"konfeti":
				var d := float(pr["don"])
				var gx := Vector2(cos(d), sin(d)) * b
				var gy := Vector2(-sin(d), cos(d)) * b * 0.45 * maxf(0.2, absf(sin(d * 2.0)))
				draw_colored_polygon(PackedVector2Array([p - gx - gy, p + gx - gy, p + gx + gy, p - gx + gy]), r)
			"yildiz":
				_yildiz(p, b, r, float(pr["don"]))
			"duman":
				draw_circle(p, b * (1.6 - a * 0.6), Color(r.r, r.g, r.b, r.a * 0.6))
			"kare":
				draw_rect(Rect2(p - Vector2(b, b) * 0.5, Vector2(b, b)), r)
			"kar":
				draw_circle(p, b, Color(1, 1, 1, r.a))
			_:
				draw_circle(p, b * (0.5 + a * 0.5), r)
	for c in paralar:
		if float(c["gecik"]) > 0.0:
			continue
		var p2 := _bez(c)
		if str(c["sekil"]) != "":
			IK.ciz(self, str(c["sekil"]), c["renk"], p2, 1.3)
		else:
			var sx := absf(cos(float(c["t"]) * 12.0)) * 0.7 + 0.3
			draw_set_transform(p2 - (ana.position if ana != null else Vector2.ZERO), 0.0, Vector2(sx, 1.0))
			draw_circle(Vector2.ZERO, 13, Color(0.75, 0.52, 0.10))
			draw_circle(Vector2.ZERO, 11, GOLD)
			draw_circle(Vector2(-3, -3), 4, Color(1, 0.96, 0.75))
			draw_set_transform(-ana.position if ana != null else Vector2.ZERO, 0.0, Vector2.ONE)
	for y in yazilar:
		var a2 := clampf(float(y["omur"]) / float(y["max"]) * 2.0, 0.0, 1.0)
		var rk2: Color = y["renk"]
		var boy := int(y["boy"])
		var buyu := 1.0 + maxf(0.0, (float(y["omur"]) - float(y["max"]) + 0.15) / 0.15) * 0.4
		var pp: Vector2 = y["p"]
		draw_set_transform(pp - (ana.position if ana != null else Vector2.ZERO), 0.0, Vector2(buyu, buyu))
		for o in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2)]:
			draw_string(font, Vector2(-300, 0) + o, str(y["metin"]), HORIZONTAL_ALIGNMENT_CENTER, 600, boy, Color(0.1, 0.05, 0.02, a2 * 0.8))
		draw_string(font, Vector2(-300, 0), str(y["metin"]), HORIZONTAL_ALIGNMENT_CENTER, 600, boy, Color(rk2.r, rk2.g, rk2.b, a2))
		draw_set_transform(-ana.position if ana != null else Vector2.ZERO, 0.0, Vector2.ONE)
	if not toastlar.is_empty():
		_toast_ciz(toastlar[0], font)
	if flas.a > 0.01:
		draw_rect(Rect2(-20, -20, 760, 1320), flas)
	if perde > 0.0:
		draw_rect(Rect2(-20, -20, 760, 1320), Color(0.05, 0.03, 0.02, perde))
		if perde > 0.6:
			var t := Time.get_ticks_msec() / 1000.0
			for k in range(3):
				draw_circle(Vector2(330 + k * 30, 640 + sin(t * 10.0 + k) * 8.0), 7, Color(0.99, 0.84, 0.42, (perde - 0.6) * 2.5))


func _toast_ciz(ts: Dictionary, font: Font) -> void:
	var t := float(ts["t"])
	var giris := clampf(t / 0.3, 0.0, 1.0)
	var cikis := clampf((3.0 - t) / 0.3, 0.0, 1.0)
	var k := minf(giris, cikis)
	var e := 1.0 - pow(1.0 - k, 3.0)
	var y := -130.0 + 150.0 * e
	var r: Color = ts["renk"]
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.06, 0.04, 0.96)
	sb.set_corner_radius_all(26)
	sb.border_color = r
	sb.set_border_width_all(4)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 12
	draw_style_box(sb, Rect2(40, y, 640, 112))
	draw_circle(Vector2(102, y + 56), 38, r)
	draw_circle(Vector2(102, y + 56), 31, r.darkened(0.35))
	draw_string(font, Vector2(64, y + 72), str(ts["ikon"]), HORIZONTAL_ALIGNMENT_CENTER, 76, 40, Color.WHITE)
	draw_string(font, Vector2(156, y + 48), str(ts["baslik"]), HORIZONTAL_ALIGNMENT_LEFT, 510, 28, r)
	draw_string(font, Vector2(156, y + 86), str(ts["alt"]), HORIZONTAL_ALIGNMENT_LEFT, 510, 20, Color(0.97, 0.92, 0.80))
	# parıltı süpürmesi
	var sx := fmod(t * 500.0, 900.0) - 100.0
	draw_colored_polygon(PackedVector2Array([Vector2(sx, y + 4), Vector2(sx + 40, y + 4), Vector2(sx + 10, y + 108), Vector2(sx - 30, y + 108)]), Color(1, 1, 1, 0.08))


func _yildiz(p: Vector2, r: float, renk: Color, don: float = 0.0) -> void:
	var pts := PackedVector2Array()
	for k in range(10):
		var a := don + TAU * k / 10.0 - PI * 0.5
		var rr := r if k % 2 == 0 else r * 0.45
		pts.append(p + Vector2(cos(a), sin(a)) * rr)
	draw_colored_polygon(pts, renk)


static func yildiz_ciz(c: CanvasItem, p: Vector2, r: float, renk: Color, don: float = 0.0) -> void:
	var pts := PackedVector2Array()
	for k in range(10):
		var a := don + TAU * k / 10.0 - PI * 0.5
		var rr := r if k % 2 == 0 else r * 0.45
		pts.append(p + Vector2(cos(a), sin(a)) * rr)
	c.draw_colored_polygon(pts, renk)
