extends RefCounted
## v0.7 sezonluk olaylar: telefonun gerçek tarihine göre. Her mevsim birkaç dükkanın müşterisini artırır,
## ana sayfaya mevsim süsü (kar, yaprak, çiçek, güneş) gelir. Özel günler ayrıca eklenir.

const SEZONLAR := {
	"kis": {"ad": "Kış Festivali", "ikon": "❄", "renk": Color(0.65, 0.85, 1.0), "susu": "kar",
		"aciklama": "Soğuk havada sıcak içecekler kapış kapış.", "bonus": {"kafe": 0.20, "cay": 0.20, "pastane": 0.10}},
	"bahar": {"ad": "Bahar Şenliği", "ikon": "✿", "renk": Color(1.0, 0.70, 0.82), "susu": "cicek",
		"aciklama": "Herkes çiçek alıyor, bahçeler açıldı.", "bonus": {"cicek": 0.25, "manav": 0.10, "kafe": 0.05}},
	"yaz": {"ad": "Yaz Sıcakları", "ikon": "☀", "renk": Color(1.0, 0.82, 0.30), "susu": "gunes",
		"aciklama": "Sahiller dolu, dondurma ve balık zamanı.", "bonus": {"dondurma": 0.30, "balik": 0.15, "manav": 0.05}},
	"guz": {"ad": "Hasat Zamanı", "ikon": "❦", "renk": Color(0.95, 0.60, 0.25), "susu": "yaprak",
		"aciklama": "Taze ürün ve kuruyemiş mevsimi.", "bonus": {"manav": 0.20, "kuruyemis": 0.20, "doner": 0.05}},
}


static func bugun() -> Dictionary:
	return Time.get_date_dict_from_system()


static func sezon_id(tarih: Dictionary = {}) -> String:
	var d := tarih if not tarih.is_empty() else bugun()
	var ay := int(d.get("month", 1))
	if ay == 12 or ay <= 2:
		return "kis"
	if ay <= 5:
		return "bahar"
	if ay <= 8:
		return "yaz"
	return "guz"


static func sezon(tarih: Dictionary = {}) -> Dictionary:
	return SEZONLAR[sezon_id(tarih)]


# özel gün: {ad, ikon, bonus{dukkan: oran}, hepsi: oran}
static func ozel_gun(tarih: Dictionary = {}) -> Dictionary:
	var d := tarih if not tarih.is_empty() else bugun()
	var ay := int(d.get("month", 1))
	var gun := int(d.get("day", 1))
	var hg := int(d.get("weekday", 1))       # 0 = pazar
	if (ay == 12 and gun == 31) or (ay == 1 and gun == 1):
		return {"ad": "Yılbaşı Coşkusu", "ikon": "✦", "bonus": {}, "hepsi": 0.15}
	if ay == 2 and gun == 14:
		return {"ad": "Sevgililer Günü", "ikon": "♥", "bonus": {"cicek": 0.60, "pastane": 0.20}, "hepsi": 0.0}
	if ay == 5 and hg == 0 and gun >= 8 and gun <= 14:
		return {"ad": "Anneler Günü", "ikon": "♥", "bonus": {"cicek": 0.60, "pastane": 0.25}, "hepsi": 0.0}
	if ay == 4 and gun == 23:
		return {"ad": "Çocuk Bayramı", "ikon": "★", "bonus": {"dondurma": 0.40, "pastane": 0.20}, "hepsi": 0.0}
	if ay == 10 and gun == 29:
		return {"ad": "Cumhuriyet Bayramı", "ikon": "★", "bonus": {}, "hepsi": 0.15}
	if hg == 0 or hg == 6:
		return {"ad": "Hafta Sonu Kalabalığı", "ikon": "☺", "bonus": {"pastane": 0.10, "kafe": 0.10, "balik": 0.15}, "hepsi": 0.05}
	return {}


# bir dükkanın bugünkü toplam sezon/özel gün müşteri bonusu (0.0 = yok)
static func bonus(dukkan: String) -> float:
	var b := float((sezon()["bonus"] as Dictionary).get(dukkan, 0.0))
	var o := ozel_gun()
	if not o.is_empty():
		b += float((o["bonus"] as Dictionary).get(dukkan, 0.0)) + float(o.get("hepsi", 0.0))
	return b


static func ozet() -> String:
	var s := sezon()
	var metin := "%s %s" % [s["ikon"], s["ad"]]
	var o := ozel_gun()
	if not o.is_empty():
		metin += "  ·  %s %s" % [o["ikon"], o["ad"]]
	return metin


static func bonus_metni() -> String:
	var parca: Array = []
	var toplam := {}
	for k in (sezon()["bonus"] as Dictionary).keys():
		toplam[k] = float(sezon()["bonus"][k])
	var o := ozel_gun()
	if not o.is_empty():
		for k in (o["bonus"] as Dictionary).keys():
			toplam[k] = float(toplam.get(k, 0.0)) + float(o["bonus"][k])
	for k in toplam.keys():
		parca.append("%s +%%%d" % [_ad(k), int(round(float(toplam[k]) * 100.0))])
	if not o.is_empty() and float(o.get("hepsi", 0.0)) > 0.0:
		parca.append("tüm dükkanlar +%%%d" % int(round(float(o["hepsi"]) * 100.0)))
	return ", ".join(parca)


static func _ad(id: String) -> String:
	return {"cay": "Çay", "manav": "Manav", "pastane": "Pastane", "kafe": "Kafe", "dondurma": "Dondurma",
		"kuruyemis": "Kuruyemiş", "doner": "Döner", "cicek": "Çiçek", "balik": "Balık"}.get(id, id)
