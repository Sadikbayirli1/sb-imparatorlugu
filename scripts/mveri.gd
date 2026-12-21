extends RefCounted
## Manav verileri: ürünler ve yükseltmeler.

const URUNLER := [
	{"id": "domates", "ad": "Domates", "hal": 14.0, "ref": 24.0, "raf": 0.18},
	{"id": "salatalik", "ad": "Salatalık", "hal": 10.0, "ref": 18.0, "raf": 0.22},
	{"id": "elma", "ad": "Elma", "hal": 12.0, "ref": 22.0, "raf": 0.10},
	{"id": "muz", "ad": "Muz", "hal": 28.0, "ref": 46.0, "raf": 0.25},
	{"id": "portakal", "ad": "Portakal", "hal": 11.0, "ref": 20.0, "raf": 0.12},
	{"id": "patates", "ad": "Patates", "hal": 8.0, "ref": 14.0, "raf": 0.06},
]

const YUKSELTMELER := [
	{"id": "tabela", "ad": "Yeni Tabela", "aciklama": "Pazar yerinden görünen büyük bir tabela.", "fiyat": 180.0, "talep": 0.10},
	{"id": "branda", "ad": "Renkli Branda", "aciklama": "Gölge yapan ve dikkat çeken yeşil branda.", "fiyat": 450.0, "talep": 0.10},
	{"id": "terazi", "ad": "Elektronik Terazi", "aciklama": "Daha hassas tartı: tolerans ±0,15 kg'dan ±0,30 kg'a çıkar.", "fiyat": 500.0, "talep": 0.0},
	{"id": "raf", "ad": "Raf Sistemi", "aciklama": "Her üründen 20 kg daha fazla stok tutarsın.", "fiyat": 700.0, "talep": 0.0},
	{"id": "afis", "ad": "Reklam Afişi", "aciklama": "Mahalle duvarlarına asılan afişler.", "fiyat": 1000.0, "talep": 0.15},
	{"id": "soguk", "ad": "Soğuk Hava Deposu", "aciklama": "Ürünler yarı hızda bozulur.", "fiyat": 1200.0, "talep": 0.0},
	{"id": "vitrin", "ad": "Cam Vitrin", "aciklama": "Taze ürünler vitrinde parlar.", "fiyat": 1800.0, "talep": 0.10},
	{"id": "klima", "ad": "Klima", "aciklama": "Yazın serin, kışın sıcak bir dükkan.", "fiyat": 2000.0, "talep": 0.10},
]

const KG_SECENEK := [0.5, 1.0, 1.0, 1.5, 1.5, 2.0, 2.0, 2.5, 3.0]


static func urun(id: String) -> Dictionary:
	for u in URUNLER:
		if u["id"] == id:
			return u
	return {}


static func yukseltme(id: String) -> Dictionary:
	for y in YUKSELTMELER:
		if y["id"] == id:
			return y
	return {}
