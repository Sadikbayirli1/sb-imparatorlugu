extends RefCounted
## Sabit oyun verileri: demlikler, yükseltmeler, çalışanlar.

const CAY_U_BARDAK := 50.0     # ortalama (orta) bir bardak için çay birimi
const CAY_U_STOK := 200.0      # 1 stok birimi = 200 çay birimi (≈ 4 bardak)
const ASGARI_UCRET := 80.0     # oyundaki günlük asgari ücret (TL)
const MAX_CALISAN := 4

const DEMLIKLER := [
	{"ad": "Küçük Demlik", "kap": 600.0, "fiyat": 0.0, "sure": 3.0, "aciklama": "Eski ama güvenilir bir demlik."},
	{"ad": "Çift Katlı Çaydanlık", "kap": 1200.0, "fiyat": 300.0, "sure": 3.5, "aciklama": "Alt katta su, üst katta demlik."},
	{"ad": "Büyük Çaydanlık", "kap": 2400.0, "fiyat": 900.0, "sure": 4.0, "aciklama": "Kalabalık saatler için ideal."},
	{"ad": "Semaver", "kap": 5000.0, "fiyat": 3000.0, "sure": 5.0, "aciklama": "Dükkanın gururu. En büyük çay kapasitesi."},
]

const YUKSELTMELER := [
	{"id": "tabela", "ad": "Yeni Tabela", "aciklama": "Sokaktan parlayan, dikkat çeken bir tabela.", "fiyat": 150.0, "talep": 0.10, "yikama": 0.0},
	{"id": "masa", "ad": "Masa ve Sandalyeler", "aciklama": "Müşteriler oturup çayını yudumlar. Sıra kapasitesi +2.", "fiyat": 400.0, "talep": 0.15, "yikama": 0.0},
	{"id": "isik", "ad": "Işıklandırma", "aciklama": "Akşamları da davetkar görünen sıcak ışıklar.", "fiyat": 700.0, "talep": 0.10, "yikama": 0.0},
	{"id": "afis", "ad": "Reklam Afişi", "aciklama": "Mahalleye asılan afişler yeni müşteri getirir.", "fiyat": 1200.0, "talep": 0.15, "yikama": 0.0},
	{"id": "klima", "ad": "Klima", "aciklama": "Yazın serin, kışın sıcak bir dükkan.", "fiyat": 2000.0, "talep": 0.10, "yikama": 0.0},
	{"id": "sunger", "ad": "Bulaşık Süngeri Seti", "aciklama": "Bardakları 1,5 kat hızlı yıkarsın.", "fiyat": 200.0, "talep": 0.0, "yikama": 1.5},
	{"id": "makine", "ad": "Bulaşık Makinesi", "aciklama": "Bardakları 3 kat hızlı yıkarsın.", "fiyat": 1500.0, "talep": 0.0, "yikama": 3.0},
]

const CALISANLAR := [
	{"id": "cirak", "ad": "Çırak", "kat": 0.75, "ise_alim": 200.0, "sure": 12.0, "msure": 9.0, "beceri": 0.80,
		"aciklama": "Yavaş ama gayretli (%80 başarı). Boşken yardım eder."},
	{"id": "usta", "ad": "Usta", "kat": 1.25, "ise_alim": 600.0, "sure": 7.0, "msure": 5.0, "beceri": 0.92,
		"aciklama": "Tecrübeli usta. Hızlı ve titiz (%92 başarı)."},
	{"id": "kidemli", "ad": "Kıdemli", "kat": 2.0, "ise_alim": 1500.0, "sure": 4.0, "msure": 3.0, "beceri": 0.98,
		"aciklama": "Mahallenin en iyisi. Çok hızlı (%98 başarı)."},
]


static func yukseltme(id: String) -> Dictionary:
	for y in YUKSELTMELER:
		if y["id"] == id:
			return y
	return {}


static func calisan(id: String) -> Dictionary:
	for c in CALISANLAR:
		if c["id"] == id:
			return c
	return {}


static func maas(id: String) -> float:
	return ASGARI_UCRET * float(calisan(id)["kat"])
