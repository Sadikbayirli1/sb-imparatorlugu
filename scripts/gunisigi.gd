extends RefCounted
## v0.7 gündüz-gece döngüsü. f = günün ilerleyişi: 0.0 = 08:00 açılış, 1.0 = 20:00 kapanış,
## 1.0'dan büyük = gece (gün bitti), negatif = şafak (sabah hazırlığı).
## Dükkan sahneleri ve ana sayfa gökyüzü rengini, ışık tonunu ve gece karanlığını buradan alır.

const DURAKLAR := [
	# [f, gök üst, gök alt, karanlık]
	[-0.20, Color(0.10, 0.10, 0.25), Color(0.55, 0.35, 0.45), 0.35],
	[0.00, Color(0.45, 0.62, 0.90), Color(1.00, 0.78, 0.55), 0.10],
	[0.15, Color(0.38, 0.65, 0.95), Color(0.78, 0.90, 1.00), 0.0],
	[0.60, Color(0.32, 0.60, 0.95), Color(0.75, 0.88, 1.00), 0.0],
	[0.80, Color(0.40, 0.45, 0.80), Color(1.00, 0.62, 0.35), 0.08],
	[0.92, Color(0.25, 0.20, 0.50), Color(0.95, 0.45, 0.40), 0.22],
	[1.00, Color(0.12, 0.10, 0.30), Color(0.40, 0.25, 0.45), 0.35],
	[1.15, Color(0.04, 0.05, 0.14), Color(0.10, 0.10, 0.25), 0.50],
]


static func _ara(f: float) -> Array:
	f = clampf(f, -0.20, 1.15)
	for i in range(DURAKLAR.size() - 1):
		var a: Array = DURAKLAR[i]
		var b: Array = DURAKLAR[i + 1]
		if f <= float(b[0]):
			var k := (f - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.001)
			return [Color(a[1]).lerp(b[1], k), Color(a[2]).lerp(b[2], k), lerpf(float(a[3]), float(b[3]), k)]
	var s: Array = DURAKLAR[DURAKLAR.size() - 1]
	return [s[1], s[2], s[3]]


static func gok_ust(f: float) -> Color:
	return _ara(f)[0]


static func gok_alt(f: float) -> Color:
	return _ara(f)[1]


static func karanlik(f: float) -> float:
	return float(_ara(f)[2])


static func gece_mi(f: float) -> bool:
	return f >= 0.95 or f < 0.0


static func donem(f: float) -> String:
	if f < 0.0:
		return "Şafak"
	if f < 0.25:
		return "Sabah"
	if f < 0.55:
		return "Öğle"
	if f < 0.85:
		return "İkindi"
	if f < 1.0:
		return "Akşam"
	return "Gece"


# gökyüzü: degrade + güneş ya da ay + yıldızlar (verilen dikdörtgene)
static func gok_ciz(c: CanvasItem, r: Rect2, f: float, t: float) -> void:
	var ust := gok_ust(f)
	var alt := gok_alt(f)
	c.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([ust, ust, alt, alt]))
	var gece := clampf((f - 0.9) / 0.2, 0.0, 1.0) + clampf(-f / 0.2, 0.0, 1.0)
	if gece > 0.0:
		for k in range(28):
			var sx := r.position.x + fmod(k * 97.0, r.size.x)
			var sy := r.position.y + fmod(k * 53.0, r.size.y * 0.7)
			var a := gece * (0.5 + 0.5 * sin(t * 2.0 + k * 1.7))
			c.draw_circle(Vector2(sx, sy), 1.5 + float(k % 3) * 0.6, Color(1, 1, 0.9, a))
	# güneş yayı: sabah solda, öğlen tepede, akşam sağda batar
	var gf := clampf(f, 0.0, 1.0)
	if f >= -0.05 and f <= 1.02:
		var gx := r.position.x + r.size.x * (0.08 + 0.84 * gf)
		var gy := r.position.y + r.size.y * (0.85 - sin(gf * PI) * 0.65)
		var gr := Color(1.0, 0.95, 0.6).lerp(Color(1.0, 0.55, 0.25), clampf((f - 0.7) / 0.3, 0.0, 1.0))
		c.draw_circle(Vector2(gx, gy), 34, Color(gr.r, gr.g, gr.b, 0.25))
		c.draw_circle(Vector2(gx, gy), 24, gr)
	if gece > 0.2:
		var ax := r.position.x + r.size.x * 0.78
		var ay := r.position.y + r.size.y * 0.25
		c.draw_circle(Vector2(ax, ay), 22, Color(0.98, 0.96, 0.85, gece))
		c.draw_circle(Vector2(ax + 9, ay - 6), 20, Color(ust.r, ust.g, ust.b, gece))
