extends RefCounted
## v0.6 yeni dükkanların verileri. Hepsi ortak dükkan tabanını (dukkan.gd) kullanır.
## Ürün: malzeme = bir partinin malzeme bedeli, adet = partiden çıkan ürün, sure = her aşamanın saniyesi
## (ilk aşama elle yapılır, çalışan varsa kendisi yapar), fiyat = önerilen satış fiyatı, raf = kaç günde bayatlar.

# ana sayfadaki açılış sırası (manav her zaman ilk koşul)
const SIRA := ["pastane", "kafe", "dondurma", "kuruyemis", "doner", "cicek", "balik"]

const ROL_AD := {"tasiyici": "Taşır", "uretici": "Üretir", "satici": "Satar"}
const ROL_ACIKLAMA := {
	"tasiyici": "Biten ürünü hemen vitrine taşır, hiçbir şey yanmaz.",
	"uretici": "Boş makineye en az kalan ürünü koyar, elle yapılan işi de kendisi yapar (iyi kalitede).",
	"satici": "Müşteriye kendisi servis yapar. Hızlı satış için en önemli çalışan.",
}

const DUKKANLAR := {
	"pastane": {
		"ad": "S.B Pastane", "kisa": "Pastane", "kurulus": 3000.0, "tema": "pastane",
		"mini": "ritim", "yogun": [[8.0, 11.0, 2.0], [15.5, 18.0, 1.4]], "ozel": "toplu",
		"oynanis": "Sabah kahvaltı kalabalığı! Hamuru ritimle yoğur, fırını kaçırma. Günde bir kez toplu sipariş gelebilir.",
		"aciklama": "Hamuru yoğur, mayalandır, fırına ver. Sıcak ürün kapış kapış gider, bayatlayan çöpe gider.",
		"asamalar": ["Hamur", "Mayalanma", "Fırın"], "el": "YOĞUR", "el_tik": 6, "yanma": 18.0,
		"makine": "FIRIN", "aralik": 4.5, "adet_max": 3, "sabir": 26.0, "vitrin": 30,
		"kademeler": [{"ad": "Mahalle Pastanesi", "bedel": 0.0, "slot": 2, "talep": 1.0, "fiyat": 1.0, "kira": 220.0, "fatura": 80.0}],
		"urunler": [
			{"id": "simit", "ad": "Simit", "malzeme": 30.0, "adet": 10, "sure": [5.0, 8.0, 12.0], "fiyat": 8.0, "raf": 0.6, "pop": 3, "renk": Color(0.80, 0.52, 0.22), "sekil": "halka"},
			{"id": "pogaca", "ad": "Poğaça", "malzeme": 40.0, "adet": 10, "sure": [5.0, 10.0, 12.0], "fiyat": 10.0, "raf": 0.8, "pop": 3, "renk": Color(0.92, 0.72, 0.38), "sekil": "top"},
			{"id": "acma", "ad": "Açma", "malzeme": 45.0, "adet": 8, "sure": [5.0, 10.0, 14.0], "fiyat": 12.0, "raf": 0.8, "pop": 2, "renk": Color(0.95, 0.80, 0.45), "sekil": "halka"},
			{"id": "kurabiye", "ad": "Kurabiye", "malzeme": 60.0, "adet": 8, "sure": [5.0, 0.0, 10.0], "fiyat": 18.0, "raf": 4.0, "pop": 2, "renk": Color(0.85, 0.62, 0.35), "sekil": "disk"},
			{"id": "borek", "ad": "Su Böreği", "malzeme": 90.0, "adet": 8, "sure": [6.0, 0.0, 18.0], "fiyat": 25.0, "raf": 0.7, "pop": 2, "renk": Color(0.96, 0.86, 0.55), "sekil": "dilim"},
			{"id": "ekler", "ad": "Ekler", "malzeme": 70.0, "adet": 10, "sure": [6.0, 0.0, 12.0], "fiyat": 15.0, "raf": 1.5, "pop": 2, "renk": Color(0.45, 0.25, 0.14), "sekil": "cubuk"},
			{"id": "yaspasta", "ad": "Yaş Pasta", "malzeme": 160.0, "adet": 8, "sure": [7.0, 0.0, 22.0], "fiyat": 45.0, "raf": 2.0, "pop": 1, "renk": Color(0.98, 0.80, 0.85), "sekil": "pasta", "gerek": "atolye"},
			{"id": "baklava", "ad": "Baklava", "malzeme": 220.0, "adet": 10, "sure": [8.0, 0.0, 25.0], "fiyat": 50.0, "raf": 5.0, "pop": 1, "renk": Color(0.85, 0.65, 0.20), "sekil": "kare", "gerek": "atolye"},
		],
		"yukseltmeler": [
			{"id": "tabela", "ad": "Işıklı Tabela", "aciklama": "Gece gündüz parlayan tabela. Müşteri +%15.", "fiyat": 900.0, "etki": {"talep": 0.15}},
			{"id": "mikser", "ad": "Hamur Makinesi", "aciklama": "Yoğurma ritmi 3 vuruş kısalır, üretim %10 hızlı.", "fiyat": 1100.0, "etki": {"el": 3, "hiz": 0.10}},
			{"id": "tepsi", "ad": "İkinci Fırın Rafı", "aciklama": "Fırına bir tepsi daha girer (+1 üretim yeri).", "fiyat": 1400.0, "etki": {"slot": 1}},
			{"id": "vitrin", "ad": "Soğutmalı Vitrin", "aciklama": "Ürünler yarı hızda bayatlar, vitrine 15 adet daha sığar.", "fiyat": 1500.0, "etki": {"taze": 0.5, "kap": 15}},
			{"id": "masa", "ad": "Oturma Köşesi", "aciklama": "Müşteri +%10, sabır +%30.", "fiyat": 1800.0, "etki": {"talep": 0.10, "sabir": 0.30}},
			{"id": "atolye", "ad": "Pasta Atölyesi", "aciklama": "Yaş pasta ve baklava yapmaya başlarsın.", "fiyat": 2500.0, "etki": {}},
			{"id": "tasfirin", "ad": "Taş Fırın", "aciklama": "+1 üretim yeri, pişirme %15 hızlı, pahalıya satış toleransı +%10.", "fiyat": 4000.0, "etki": {"slot": 1, "hiz": 0.15, "tolerans": 0.10}},
		],
		"calisanlar": {"tasiyici": ["Çırak", 50.0], "uretici": ["Hamur Ustası", 110.0], "satici": ["Tezgahtar", 80.0]},
	},
	"kafe": {
		"ad": "S.B Kafe", "kisa": "Kafe", "kurulus": 5000.0, "tema": "kafe",
		"mini": "dok", "yogun": [[8.0, 10.0, 1.6], [15.0, 18.5, 1.5]], "ozel": "kafe",
		"oynanis": "Kahveyi tam kıvamında dök: latte sanatı güzel olursa bahşiş iki katı. Kafede müşteri sabırlıdır.",
		"aciklama": "Yolda seyyar kahve tezgahıyla başla, küçük kafeye, oradan lüks kafeye büyü.",
		"asamalar": ["Öğütme", "Demleme"], "el": "ÖĞÜT", "el_tik": 4, "yanma": 0.0,
		"makine": "MAKİNE", "aralik": 5.0, "adet_max": 2, "sabir": 24.0, "vitrin": 20,
		"kademeler": [
			{"ad": "Seyyar Kahve Tezgahı", "bedel": 0.0, "slot": 1, "talep": 1.0, "fiyat": 1.0, "kira": 60.0, "fatura": 20.0},
			{"ad": "Küçük Kafe", "bedel": 9000.0, "slot": 2, "talep": 1.35, "fiyat": 1.25, "kira": 260.0, "fatura": 80.0},
			{"ad": "Lüks Kafe", "bedel": 32000.0, "slot": 3, "talep": 1.8, "fiyat": 1.8, "kira": 800.0, "fatura": 220.0},
		],
		"urunler": [
			{"id": "filtre", "ad": "Filtre Kahve", "malzeme": 20.0, "adet": 6, "sure": [3.0, 8.0], "fiyat": 12.0, "raf": 0.4, "pop": 3, "renk": Color(0.35, 0.20, 0.10), "sekil": "bardak"},
			{"id": "turk", "ad": "Türk Kahvesi", "malzeme": 24.0, "adet": 4, "sure": [3.0, 10.0], "fiyat": 15.0, "raf": 0.35, "pop": 3, "renk": Color(0.28, 0.15, 0.08), "sekil": "fincan"},
			{"id": "limonata", "ad": "Limonata", "malzeme": 18.0, "adet": 6, "sure": [2.0, 6.0], "fiyat": 10.0, "raf": 0.5, "pop": 2, "renk": Color(0.98, 0.92, 0.40), "sekil": "bardak"},
			{"id": "latte", "ad": "Latte", "malzeme": 40.0, "adet": 6, "sure": [3.0, 10.0], "fiyat": 25.0, "raf": 0.4, "pop": 3, "renk": Color(0.80, 0.62, 0.42), "sekil": "bardak", "kademe": 1},
			{"id": "cappuccino", "ad": "Cappuccino", "malzeme": 38.0, "adet": 6, "sure": [3.0, 10.0], "fiyat": 24.0, "raf": 0.4, "pop": 2, "renk": Color(0.72, 0.52, 0.32), "sekil": "fincan", "kademe": 1},
			{"id": "cheesecake", "ad": "Cheesecake", "malzeme": 90.0, "adet": 8, "sure": [4.0, 16.0], "fiyat": 40.0, "raf": 2.0, "pop": 2, "renk": Color(0.98, 0.92, 0.75), "sekil": "dilim", "kademe": 1},
			{"id": "sandvic", "ad": "Sandviç", "malzeme": 60.0, "adet": 6, "sure": [3.0, 12.0], "fiyat": 30.0, "raf": 0.5, "pop": 2, "renk": Color(0.90, 0.75, 0.45), "sekil": "dilim", "kademe": 1},
			{"id": "v60", "ad": "Özel Demleme", "malzeme": 70.0, "adet": 4, "sure": [4.0, 14.0], "fiyat": 60.0, "raf": 0.35, "pop": 2, "renk": Color(0.45, 0.25, 0.12), "sekil": "bardak", "kademe": 2},
			{"id": "waffle", "ad": "Waffle", "malzeme": 120.0, "adet": 6, "sure": [4.0, 18.0], "fiyat": 90.0, "raf": 0.8, "pop": 2, "renk": Color(0.90, 0.68, 0.30), "sekil": "kare", "kademe": 2},
			{"id": "brunch", "ad": "Brunch Tabağı", "malzeme": 300.0, "adet": 6, "sure": [5.0, 24.0], "fiyat": 180.0, "raf": 0.5, "pop": 1, "renk": Color(0.95, 0.60, 0.30), "sekil": "tabak", "kademe": 2},
		],
		"yukseltmeler": [
			{"id": "termos", "ad": "Isıtmalı Termos", "aciklama": "İçecekler yarı hızda soğur.", "fiyat": 700.0, "etki": {"taze": 0.5}},
			{"id": "degirmen", "ad": "Profesyonel Değirmen", "aciklama": "Daha az fincan dökersin, hazırlık %10 hızlı.", "fiyat": 800.0, "etki": {"el": 2, "hiz": 0.10}},
			{"id": "menu", "ad": "Dijital Menü", "aciklama": "Pahalıya satış toleransı +%15.", "fiyat": 1200.0, "etki": {"tolerans": 0.15}},
			{"id": "espresso", "ad": "Çift Gruplu Espresso", "aciklama": "+1 üretim yeri. Küçük Kafe gerekir.", "fiyat": 3500.0, "etki": {"slot": 1}, "kademe": 1},
			{"id": "muzik", "ad": "Canlı Müzik Köşesi", "aciklama": "Müşteri +%15. Küçük Kafe gerekir.", "fiyat": 2500.0, "etki": {"talep": 0.15}, "kademe": 1},
			{"id": "teras", "ad": "Teras ve Bahçe", "aciklama": "Müşteri +%20, sabır +%30. Lüks Kafe gerekir.", "fiyat": 6000.0, "etki": {"talep": 0.20, "sabir": 0.30}, "kademe": 2},
		],
		"calisanlar": {"tasiyici": ["Komi", 50.0], "uretici": ["Barista", 120.0], "satici": ["Garson", 90.0]},
	},
	"dondurma": {
		"ad": "S.B Dondurmacı", "kisa": "Dondurmacı", "kurulus": 7500.0, "tema": "dondurma",
		"mini": "sira", "yogun": [[13.0, 18.0, 1.8]], "ozel": "sicaklik",
		"oynanis": "Tarifi ezberle, sırayla ekle. Hava sıcaksa kuyruk uzar, soğuksa azalır: termometreye bak!",
		"aciklama": "Karıştır, makinede dondur, olgunlaştır. Maraş usulü dövme dondurma en pahalısı.",
		"asamalar": ["Karışım", "Makine", "Olgunlaşma"], "el": "KARIŞTIR", "el_tik": 5, "yanma": 0.0,
		"makine": "MAKİNE", "aralik": 4.5, "adet_max": 3, "sabir": 24.0, "vitrin": 36,
		"kademeler": [{"ad": "Dondurma Salonu", "bedel": 0.0, "slot": 2, "talep": 1.0, "fiyat": 1.0, "kira": 180.0, "fatura": 90.0}],
		"urunler": [
			{"id": "sade", "ad": "Sade", "malzeme": 20.0, "adet": 12, "sure": [4.0, 10.0, 6.0], "fiyat": 10.0, "raf": 3.0, "pop": 3, "renk": Color(0.98, 0.96, 0.88), "sekil": "kulah"},
			{"id": "kakao", "ad": "Kakaolu", "malzeme": 25.0, "adet": 12, "sure": [4.0, 10.0, 6.0], "fiyat": 11.0, "raf": 3.0, "pop": 3, "renk": Color(0.45, 0.28, 0.16), "sekil": "kulah"},
			{"id": "cilek", "ad": "Çilekli", "malzeme": 30.0, "adet": 12, "sure": [4.0, 10.0, 6.0], "fiyat": 12.0, "raf": 3.0, "pop": 2, "renk": Color(0.96, 0.55, 0.65), "sekil": "kulah"},
			{"id": "fistik", "ad": "Fıstıklı", "malzeme": 70.0, "adet": 12, "sure": [5.0, 12.0, 8.0], "fiyat": 22.0, "raf": 3.0, "pop": 2, "renk": Color(0.62, 0.80, 0.38), "sekil": "kulah"},
			{"id": "kup", "ad": "Dondurmalı Kup", "malzeme": 80.0, "adet": 6, "sure": [4.0, 10.0, 4.0], "fiyat": 40.0, "raf": 2.0, "pop": 1, "renk": Color(0.95, 0.75, 0.80), "sekil": "kup"},
			{"id": "maras", "ad": "Maraş Dövme", "malzeme": 90.0, "adet": 10, "sure": [6.0, 14.0, 10.0], "fiyat": 30.0, "raf": 4.0, "pop": 2, "renk": Color(1.0, 0.98, 0.94), "sekil": "kulah", "gerek": "dovme"},
		],
		"yukseltmeler": [
			{"id": "semsiye", "ad": "Renkli Şemsiyeler", "aciklama": "Dışarıya masa ve şemsiye. Müşteri +%15.", "fiyat": 800.0, "etki": {"talep": 0.15}},
			{"id": "dondurucu", "ad": "Derin Dondurucu Vitrin", "aciklama": "Dondurmalar yarı hızda erir, vitrine 20 top daha sığar.", "fiyat": 1400.0, "etki": {"taze": 0.5, "kap": 20}},
			{"id": "kulah", "ad": "Çıtır Külah Makinesi", "aciklama": "Pahalıya satış toleransı +%15.", "fiyat": 1500.0, "etki": {"tolerans": 0.15}},
			{"id": "mikser", "ad": "Endüstriyel Mikser", "aciklama": "Tarif 2 malzeme kısalır, üretim %15 hızlı.", "fiyat": 1800.0, "etki": {"el": 2, "hiz": 0.15}},
			{"id": "makine2", "ad": "İkinci Dondurma Makinesi", "aciklama": "+1 üretim yeri.", "fiyat": 2000.0, "etki": {"slot": 1}},
			{"id": "dovme", "ad": "Maraş Dövme Tezgahı", "aciklama": "Maraş usulü dövme dondurma satmaya başlarsın.", "fiyat": 2200.0, "etki": {}},
		],
		"calisanlar": {"tasiyici": ["Çırak", 55.0], "uretici": ["Dondurma Ustası", 120.0], "satici": ["Satış Elemanı", 85.0]},
	},
	"kuruyemis": {
		"ad": "S.B Kuruyemiş", "kisa": "Kuruyemişçi", "kurulus": 10000.0, "tema": "kuruyemis",
		"mini": "ayikla", "yogun": [[17.0, 20.0, 2.2]], "ozel": "mac",
		"oynanis": "Taşları ve çürükleri ayıkla. Akşamüstü kalabalık; maç günü çekirdek ve leblebi uçar gider.",
		"aciklama": "Ayıkla, kazanda kavur, soğut. Uzun dayanır ama fazla kavurursan yanar.",
		"asamalar": ["Ayıklama", "Kavurma", "Soğutma"], "el": "AYIKLA", "el_tik": 5, "yanma": 15.0,
		"makine": "KAZAN", "aralik": 5.0, "adet_max": 3, "sabir": 28.0, "vitrin": 40,
		"kademeler": [{"ad": "Kuruyemiş Dükkanı", "bedel": 0.0, "slot": 2, "talep": 1.0, "fiyat": 1.0, "kira": 200.0, "fatura": 70.0}],
		"urunler": [
			{"id": "cekirdek", "ad": "Ay Çekirdeği", "malzeme": 30.0, "adet": 15, "sure": [4.0, 10.0, 4.0], "fiyat": 5.0, "raf": 10.0, "pop": 3, "renk": Color(0.30, 0.30, 0.32), "sekil": "cuval"},
			{"id": "leblebi", "ad": "Leblebi", "malzeme": 35.0, "adet": 15, "sure": [4.0, 10.0, 4.0], "fiyat": 6.0, "raf": 12.0, "pop": 3, "renk": Color(0.95, 0.85, 0.55), "sekil": "cuval"},
			{"id": "findik", "ad": "Fındık", "malzeme": 120.0, "adet": 12, "sure": [4.0, 12.0, 5.0], "fiyat": 20.0, "raf": 12.0, "pop": 2, "renk": Color(0.60, 0.38, 0.20), "sekil": "cuval"},
			{"id": "badem", "ad": "Badem", "malzeme": 150.0, "adet": 12, "sure": [4.0, 12.0, 5.0], "fiyat": 26.0, "raf": 12.0, "pop": 1, "renk": Color(0.78, 0.55, 0.35), "sekil": "cuval"},
			{"id": "fistik", "ad": "Antep Fıstığı", "malzeme": 220.0, "adet": 12, "sure": [5.0, 14.0, 5.0], "fiyat": 38.0, "raf": 14.0, "pop": 2, "renk": Color(0.65, 0.78, 0.40), "sekil": "cuval"},
			{"id": "karisik", "ad": "Lüks Paket", "malzeme": 260.0, "adet": 10, "sure": [6.0, 14.0, 6.0], "fiyat": 55.0, "raf": 14.0, "pop": 1, "renk": Color(0.85, 0.30, 0.25), "sekil": "kutu", "gerek": "paket"},
		],
		"yukseltmeler": [
			{"id": "tabela", "ad": "Işıklı Tabela", "aciklama": "Müşteri +%15.", "fiyat": 900.0, "etki": {"talep": 0.15}},
			{"id": "kavanoz", "ad": "Cam Kavanozlu Teşhir", "aciklama": "Ürünler yarı hızda bayatlar, müşteri +%5.", "fiyat": 1200.0, "etki": {"taze": 0.5, "talep": 0.05}},
			{"id": "tuzlama", "ad": "Otomatik Tuzlama", "aciklama": "Ayıklanacak taş ve çürük azalır, üretim %10 hızlı.", "fiyat": 1500.0, "etki": {"el": 2, "hiz": 0.10}},
			{"id": "tadim", "ad": "Tadım Tabağı", "aciklama": "Pahalıya satış toleransı +%20.", "fiyat": 1600.0, "etki": {"tolerans": 0.20}},
			{"id": "kazan2", "ad": "İkinci Kavurma Kazanı", "aciklama": "+1 üretim yeri.", "fiyat": 2500.0, "etki": {"slot": 1}},
			{"id": "paket", "ad": "Hediye Paketi Bölümü", "aciklama": "Lüks karışık paket satmaya başlarsın.", "fiyat": 2600.0, "etki": {}},
		],
		"calisanlar": {"tasiyici": ["Çırak", 55.0], "uretici": ["Kavurmacı Usta", 120.0], "satici": ["Satış Elemanı", 85.0]},
	},
	"doner": {
		"ad": "S.B Dönerci", "kisa": "Dönerci", "kurulus": 14000.0, "tema": "doner",
		"mini": "kes", "yogun": [[11.5, 14.0, 2.6], [18.0, 20.0, 1.4]], "ozel": "ogle",
		"oynanis": "Döner kızarınca kes! Öğle saatinde müşteriler grup grup gelir, sabırları azdır.",
		"aciklama": "Eti hazırla, ocakta pişir, dürüm sar. Öğle saatinde kuyruk biter mi?",
		"asamalar": ["Hazırlık", "Ocak"], "el": "DOĞRA", "el_tik": 5, "yanma": 15.0,
		"makine": "OCAK", "aralik": 4.5, "adet_max": 2, "sabir": 22.0, "vitrin": 30,
		"kademeler": [{"ad": "Döner Salonu", "bedel": 0.0, "slot": 2, "talep": 1.0, "fiyat": 1.0, "kira": 350.0, "fatura": 120.0}],
		"urunler": [
			{"id": "tavukdurum", "ad": "Tavuk Dürüm", "malzeme": 120.0, "adet": 10, "sure": [5.0, 14.0], "fiyat": 35.0, "raf": 0.8, "pop": 3, "renk": Color(0.95, 0.80, 0.50), "sekil": "durum"},
			{"id": "yarim", "ad": "Yarım Ekmek", "malzeme": 100.0, "adet": 10, "sure": [4.0, 12.0], "fiyat": 30.0, "raf": 0.8, "pop": 3, "renk": Color(0.90, 0.70, 0.40), "sekil": "cubuk"},
			{"id": "etdurum", "ad": "Et Dürüm", "malzeme": 220.0, "adet": 10, "sure": [5.0, 16.0], "fiyat": 60.0, "raf": 0.8, "pop": 2, "renk": Color(0.70, 0.40, 0.25), "sekil": "durum"},
			{"id": "pilav", "ad": "Pilav Üstü", "malzeme": 160.0, "adet": 8, "sure": [4.0, 14.0], "fiyat": 55.0, "raf": 0.5, "pop": 2, "renk": Color(0.98, 0.95, 0.85), "sekil": "tabak"},
			{"id": "ayran", "ad": "Ayran", "malzeme": 25.0, "adet": 12, "sure": [2.0, 4.0], "fiyat": 10.0, "raf": 2.0, "pop": 2, "renk": Color(0.98, 0.98, 0.98), "sekil": "bardak"},
			{"id": "iskender", "ad": "İskender", "malzeme": 350.0, "adet": 8, "sure": [6.0, 20.0], "fiyat": 110.0, "raf": 0.8, "pop": 1, "renk": Color(0.75, 0.30, 0.20), "sekil": "tabak", "gerek": "tava"},
		],
		"yukseltmeler": [
			{"id": "sos", "ad": "Özel Sos Tarifi", "aciklama": "Pahalıya satış toleransı +%20.", "fiyat": 2000.0, "etki": {"tolerans": 0.20}},
			{"id": "bicak", "ad": "Elektrikli Döner Bıçağı", "aciklama": "Daha az kesimle biter, pişirme %15 hızlı.", "fiyat": 2200.0, "etki": {"el": 2, "hiz": 0.15}},
			{"id": "tava", "ad": "İskender Tereyağ Tavası", "aciklama": "İskender satmaya başlarsın.", "fiyat": 3000.0, "etki": {}},
			{"id": "ocak2", "ad": "İkinci Döner Ocağı", "aciklama": "+1 üretim yeri.", "fiyat": 3500.0, "etki": {"slot": 1}},
			{"id": "masa", "ad": "Salon Masaları", "aciklama": "Müşteri +%20, sabır +%30.", "fiyat": 4000.0, "etki": {"talep": 0.20, "sabir": 0.30}},
			{"id": "motor", "ad": "Paket Servis Motoru", "aciklama": "Eve sipariş başlar: müşteri +%25.", "fiyat": 5500.0, "etki": {"talep": 0.25}},
		],
		"calisanlar": {"tasiyici": ["Komi", 60.0], "uretici": ["Döner Ustası", 140.0], "satici": ["Kasiyer", 90.0]},
	},
	"cicek": {
		"ad": "S.B Çiçekçi", "kisa": "Çiçekçi", "kurulus": 18000.0, "tema": "cicek",
		"mini": "buket", "yogun": [[10.0, 13.0, 1.3], [16.5, 19.0, 1.6]], "ozel": "ozelgun",
		"oynanis": "Buketi siparişteki renklere göre diz. Özel günlerde ve düğün siparişlerinde kazanç katlanır.",
		"aciklama": "Çiçekleri düzenle, paketle. Kesme çiçek çabuk solar, saksılar uzun yaşar.",
		"asamalar": ["Düzenleme", "Paketleme"], "el": "DÜZENLE", "el_tik": 6, "yanma": 0.0,
		"makine": "MASA", "aralik": 6.0, "adet_max": 1, "sabir": 30.0, "vitrin": 24,
		"kademeler": [{"ad": "Çiçek Dükkanı", "bedel": 0.0, "slot": 2, "talep": 1.0, "fiyat": 1.0, "kira": 300.0, "fatura": 80.0}],
		"urunler": [
			{"id": "gul", "ad": "Tek Gül", "malzeme": 40.0, "adet": 10, "sure": [3.0, 4.0], "fiyat": 12.0, "raf": 2.0, "pop": 3, "renk": Color(0.85, 0.12, 0.18), "sekil": "cicek"},
			{"id": "papatya", "ad": "Papatya Demeti", "malzeme": 60.0, "adet": 8, "sure": [3.0, 5.0], "fiyat": 20.0, "raf": 1.5, "pop": 3, "renk": Color(0.98, 0.98, 0.95), "sekil": "cicek"},
			{"id": "sukulent", "ad": "Sukulent", "malzeme": 90.0, "adet": 8, "sure": [3.0, 6.0], "fiyat": 35.0, "raf": 20.0, "pop": 2, "renk": Color(0.45, 0.70, 0.45), "sekil": "saksi"},
			{"id": "buket", "ad": "Mevsim Buketi", "malzeme": 200.0, "adet": 6, "sure": [6.0, 8.0], "fiyat": 80.0, "raf": 2.0, "pop": 2, "renk": Color(0.95, 0.55, 0.70), "sekil": "buket"},
			{"id": "orkide", "ad": "Saksı Orkide", "malzeme": 600.0, "adet": 4, "sure": [4.0, 8.0], "fiyat": 300.0, "raf": 12.0, "pop": 1, "renk": Color(0.80, 0.50, 0.90), "sekil": "saksi"},
			{"id": "aranjman", "ad": "Aranjman Sepeti", "malzeme": 450.0, "adet": 4, "sure": [8.0, 12.0], "fiyat": 220.0, "raf": 3.0, "pop": 1, "renk": Color(0.98, 0.70, 0.30), "sekil": "buket", "gerek": "atolye"},
		],
		"yukseltmeler": [
			{"id": "kurdele", "ad": "Kurdele ve Ambalaj Seti", "aciklama": "Buket 2 çiçek kısalır, paketleme %10 hızlı.", "fiyat": 1500.0, "etki": {"el": 2, "hiz": 0.10}},
			{"id": "vitrin", "ad": "Çiçekli Vitrin", "aciklama": "Müşteri +%20.", "fiyat": 2500.0, "etki": {"talep": 0.20}},
			{"id": "masa2", "ad": "İkinci Tasarım Masası", "aciklama": "+1 üretim yeri.", "fiyat": 3000.0, "etki": {"slot": 1}},
			{"id": "sogukoda", "ad": "Soğuk Oda", "aciklama": "Çiçekler yarı hızda solar, vitrine 12 adet daha sığar.", "fiyat": 3500.0, "etki": {"taze": 0.5, "kap": 12}},
			{"id": "atolye", "ad": "Aranjman Atölyesi", "aciklama": "Aranjman sepeti satmaya başlarsın.", "fiyat": 4000.0, "etki": {}},
			{"id": "online", "ad": "Online Sipariş", "aciklama": "Müşteri +%25, pahalıya satış toleransı +%10.", "fiyat": 6000.0, "etki": {"talep": 0.25, "tolerans": 0.10}},
		],
		"calisanlar": {"tasiyici": ["Çırak", 60.0], "uretici": ["Florist", 140.0], "satici": ["Satış Danışmanı", 100.0]},
	},
	"balik": {
		"ad": "S.B Balık Restoranı", "kisa": "Balık Restoranı", "kurulus": 25000.0, "tema": "balik",
		"mini": "ovala", "yogun": [[12.0, 14.0, 1.4], [17.5, 20.0, 2.4]], "ozel": "hava",
		"oynanis": "Pulları kazı, ızgarada yakma. Akşam yemeği kalabalığı büyük; fırtınada balık pahalı, bereketli avda ucuz.",
		"aciklama": "Balığı temizle, ızgarada pişir. En pahalı menü, ama ızgarada unutursan kömür olur.",
		"asamalar": ["Temizleme", "Izgara"], "el": "TEMİZLE", "el_tik": 6, "yanma": 12.0,
		"makine": "IZGARA", "aralik": 5.5, "adet_max": 2, "sabir": 26.0, "vitrin": 30,
		"kademeler": [{"ad": "Balık Restoranı", "bedel": 0.0, "slot": 3, "talep": 1.0, "fiyat": 1.0, "kira": 700.0, "fatura": 250.0}],
		"urunler": [
			{"id": "balikekmek", "ad": "Balık Ekmek", "malzeme": 150.0, "adet": 10, "sure": [4.0, 10.0], "fiyat": 45.0, "raf": 0.8, "pop": 3, "renk": Color(0.90, 0.72, 0.42), "sekil": "cubuk"},
			{"id": "hamsi", "ad": "Hamsi Tava", "malzeme": 200.0, "adet": 8, "sure": [5.0, 12.0], "fiyat": 70.0, "raf": 0.8, "pop": 3, "renk": Color(0.55, 0.62, 0.70), "sekil": "balik"},
			{"id": "meze", "ad": "Meze Tabağı", "malzeme": 180.0, "adet": 8, "sure": [4.0, 6.0], "fiyat": 70.0, "raf": 1.0, "pop": 2, "renk": Color(0.55, 0.78, 0.40), "sekil": "tabak"},
			{"id": "kalamar", "ad": "Kalamar", "malzeme": 350.0, "adet": 6, "sure": [5.0, 14.0], "fiyat": 130.0, "raf": 0.8, "pop": 2, "renk": Color(0.95, 0.85, 0.60), "sekil": "halka"},
			{"id": "cipura", "ad": "Çipura Izgara", "malzeme": 480.0, "adet": 6, "sure": [6.0, 18.0], "fiyat": 170.0, "raf": 0.8, "pop": 2, "renk": Color(0.70, 0.72, 0.75), "sekil": "balik"},
			{"id": "levrek", "ad": "Levrek Izgara", "malzeme": 500.0, "adet": 6, "sure": [6.0, 18.0], "fiyat": 180.0, "raf": 0.8, "pop": 2, "renk": Color(0.62, 0.66, 0.72), "sekil": "balik"},
			{"id": "somon", "ad": "Somon Izgara", "malzeme": 800.0, "adet": 6, "sure": [6.0, 20.0], "fiyat": 290.0, "raf": 0.8, "pop": 1, "renk": Color(0.98, 0.55, 0.40), "sekil": "balik", "gerek": "somon"},
		],
		"yukseltmeler": [
			{"id": "sef", "ad": "Şef Bıçak Seti", "aciklama": "Daha geniş kazıyıcı: pullar çabuk biter, ızgara %10 hızlı.", "fiyat": 3500.0, "etki": {"el": 3, "hiz": 0.10}},
			{"id": "buz", "ad": "Buzlu Balık Tezgahı", "aciklama": "Yemekler yarı hızda soğur, vitrine 15 tabak daha sığar.", "fiyat": 4000.0, "etki": {"taze": 0.5, "kap": 15}},
			{"id": "fasil", "ad": "Canlı Fasıl", "aciklama": "Müşteri +%15, pahalıya satış toleransı +%10.", "fiyat": 5000.0, "etki": {"talep": 0.15, "tolerans": 0.10}},
			{"id": "izgara2", "ad": "İkinci Mangal", "aciklama": "+1 üretim yeri.", "fiyat": 6000.0, "etki": {"slot": 1}},
			{"id": "somon", "ad": "Somon Tedarikçisi", "aciklama": "Somon ızgara satmaya başlarsın.", "fiyat": 7000.0, "etki": {}},
			{"id": "teras", "ad": "Deniz Manzaralı Teras", "aciklama": "Müşteri +%25, sabır +%30.", "fiyat": 12000.0, "etki": {"talep": 0.25, "sabir": 0.30}},
		],
		"calisanlar": {"tasiyici": ["Komi", 70.0], "uretici": ["Aşçıbaşı", 180.0], "satici": ["Garson", 110.0]},
	},
}


static func veri(id: String) -> Dictionary:
	return DUKKANLAR.get(id, {})


static func onceki(id: String) -> String:
	var i := SIRA.find(id)
	if i <= 0:
		return "manav"
	return SIRA[i - 1]


static func ad(id: String) -> String:
	match id:
		"cay":
			return "Çay Ocağı"
		"manav":
			return "Manav"
	return str(veri(id).get("kisa", id))
