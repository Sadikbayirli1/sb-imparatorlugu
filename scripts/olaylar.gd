extends RefCounted
## İşyerinde başa gelebilecek sıkıntılar (ve şanslar). Her dükkan gün başında bir olay çekebilir.

const LISTE := [
	{"id": "elektrik", "ad": "Elektrik kesintisi", "aciklama": "Bugün demleme yapılamaz, eldeki demliğe güven.", "dukkan": "cay", "tip": "kotu", "etki": {"demle_yok": true}},
	{"id": "musluk", "ad": "Musluk arızası", "aciklama": "Bardak yıkama bugün yarı hızda.", "dukkan": "cay", "tip": "kotu", "etki": {"yikama": 0.5}},
	{"id": "kirildi", "ad": "Bardaklar kırıldı", "aciklama": "Raftan 3 temiz bardak düştü ve kırıldı.", "dukkan": "cay", "tip": "kotu", "etki": {"bardak_kayip": 3}},
	{"id": "kamyon", "ad": "Hal'e giden kamyon gecikti", "aciklama": "Bugün Hal'den mal alınamaz.", "dukkan": "manav", "tip": "kotu", "etki": {"alim_yok": true}},
	{"id": "soguk", "ad": "Soğuk hava deposu arızası", "aciklama": "Bugün ürünler 2 kat hızlı bozulur.", "dukkan": "manav", "tip": "kotu", "etki": {"bozulma": 2.0}},
	{"id": "fare", "ad": "Fare istilası", "aciklama": "Stokların %10'u kemirildi.", "dukkan": "manav", "tip": "kotu", "etki": {"stok_kayip": 0.1}},
	{"id": "hirsiz", "ad": "Hırsızlık", "aciklama": "Çekmeceden 40 TL çalındı.", "dukkan": "hepsi", "tip": "kotu", "etki": {"para_kayip": 40}},
	{"id": "denetim", "ad": "Belediye denetimi", "aciklama": "Denetçi geldi, 35 TL ceza kesti.", "dukkan": "hepsi", "tip": "kotu", "etki": {"para_kayip": 35}},
	{"id": "vergi", "ad": "Vergi dairesi", "aciklama": "Ek vergi çıktı: 50 TL.", "dukkan": "hepsi", "tip": "kotu", "etki": {"para_kayip": 50}},
	{"id": "yagmur", "ad": "Yağmurlu hava", "aciklama": "Sokakta kimse yok. Müşteri akışı %25 düştü.", "dukkan": "hepsi", "tip": "kotu", "etki": {"talep": 0.75}},
	{"id": "zam", "ad": "Toptan fiyat zammı", "aciklama": "Bugün alış fiyatları %30 pahalı.", "dukkan": "hepsi", "tip": "kotu", "etki": {"alis": 1.3}},
	{"id": "hasta", "ad": "Çalışan hastalandı", "aciklama": "Bir çalışanın bugün izinli (varsa).", "dukkan": "hepsi", "tip": "kotu", "etki": {"calisan_yok": 1}},
	{"id": "festival", "ad": "Mahalle şenliği", "aciklama": "Kalabalık var! Müşteri akışı %40 arttı.", "dukkan": "hepsi", "tip": "iyi", "etki": {"talep": 1.4}},
	{"id": "turist", "ad": "Turist kafilesi", "aciklama": "Gezi otobüsü geldi: müşteri akışı %25 arttı.", "dukkan": "hepsi", "tip": "iyi", "etki": {"talep": 1.25}},
	{"id": "indirim", "ad": "Toptancıdan kampanya", "aciklama": "Bugün alış fiyatları %20 ucuz.", "dukkan": "hepsi", "tip": "iyi", "etki": {"alis": 0.8}},
	{"id": "ariza", "ad": "Makine arızası", "aciklama": "Makinelerden biri bugün çalışmıyor (1 üretim yeri kapalı).", "dukkan": "yeni", "tip": "kotu", "etki": {"slot_kayip": 1}},
	{"id": "fenomen", "ad": "Fenomen paylaşımı", "aciklama": "Ünlü biri dükkanını paylaştı: müşteri %50 arttı, itibar +5.", "dukkan": "yeni", "tip": "iyi", "etki": {"talep": 1.5, "itibar": 5}},
	{"id": "hediye", "ad": "Hayırsever müşteri", "aciklama": "Memnun bir müşteri 60 TL bahşiş bıraktı.", "dukkan": "hepsi", "tip": "iyi", "etki": {"para_kazanc": 60}},
]


static func bul(id: String) -> Dictionary:
	for o in LISTE:
		if o["id"] == id:
			return (o as Dictionary).duplicate(true)
	return {}


static func cek(dukkan: String, sans: float = 0.55) -> Dictionary:
	if randf() > sans:
		return {}
	var aday: Array = []
	for o in LISTE:
		if o["dukkan"] == "hepsi" or o["dukkan"] == dukkan or (o["dukkan"] == "yeni" and dukkan != "cay" and dukkan != "manav"):
			aday.append(o)
	if aday.is_empty():
		return {}
	return (aday.pick_random() as Dictionary).duplicate(true)
