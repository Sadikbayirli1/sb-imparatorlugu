extends Control
## S.B Çay Ocağı (v0.5): ana.gd tarafından yönetilir.
##  Gün: hazırlık -> açık (08:00-20:00) -> gün sonu -> mağaza -> sonraki gün.

const UI := preload("res://scripts/ui.gd")
const VERI := preload("res://scripts/veri.gd")
const ArkaplanS := preload("res://scripts/arkaplan.gd")
const BardakS := preload("res://scripts/bardak.gd")
const DemlikS := preload("res://scripts/demlik.gd")
const MusteriS := preload("res://scripts/musteri.gd")
const BalonS := preload("res://scripts/balon.gd")
const LavaboS := preload("res://scripts/lavabo.gd")
const PersonelS := preload("res://scripts/personel.gd")
const OlaylarS := preload("res://scripts/olaylar.gd")
const MagazaS := preload("res://scripts/magaza.gd")

const KAYIT_YOLU := "user://sb_cay.json"
const ALTIN := Color(0.91, 0.69, 0.29)

# ---------- Ayarlar ----------
const BASLANGIC_PARA := 150.0
const BASLANGIC_CAY := 12
const BASLANGIC_BARDAK := 12

const GUN_SURESI := 210.0          # gerçek saniye = 3,5 dakika (08:00 -> 20:00)
const ACILIS_SAATI := 8.0
const KAPANIS_SAATI := 20.0
const KAPANIS_TOLERANS := 15.0     # kapanıştan sonra en fazla bu kadar beklenir

const CAY_PAKET := 20
const CAY_FIYAT := 80.0
const BARDAK_PAKET := 6            # bardaklar 6'şar alınır
const BARDAK_FIYAT := 24.0
const MIN_BARDAK := 6
const MIN_DEMLIK := 0.30
const ONERI_CAY := 10
const ONERI_BARDAK := 12
const ONERI_DEMLIK := 0.70

const CAY_HIZ := 0.34              # saniyede bardağın dolma oranı
const SU_HIZ := 0.45
const KARISIM_SURE := 1.2
const YIKA_HIZ := 0.8              # saniyede yıkanan bardak (temel)

const SABIR_BASLANGIC := 45.0
const SABIR_MIN := 28.0
const BAHSIS := 3.0
const TASMA_CEZASI := 2.0
const KIRA := 90.0
const FATURA := 30.0
const KUYRUK_MAX := 4
const REF_FIYAT := {"acik": 8.0, "orta": 10.0, "demli": 12.0}
const ORT_U := {"acik": 30.0, "orta": 50.0, "demli": 74.0}   # çalışanların bardak başı çay kullanımı
const ISTEK_ADI := {"acik": "AÇIK", "orta": "ORTA", "demli": "DEMLİ"}
const TUR_ADI := {"acik": "Açık çay", "orta": "Orta çay", "demli": "Demli çay"}

const ISTEKLER := {
	"acik": ["Bir AÇIK çay lütfen!", "AÇIK olsun usta, çok koyu sevmem.", "Hafif bir AÇIK çay alayım."],
	"orta": ["Bir ORTA çay alayım usta!", "ORTA olsun, ne açık ne koyu.", "Normal, ORTA kıvamda bir çay lütfen."],
	"demli": ["DEMLİ olsun, tavşan kanı gibi!", "Koyu bir DEMLİ çay lütfen!", "Bana DEMLİ ver usta, uykum var."],
}
const COKLU_ISTEK := ["%d bardak %s çay lütfen!", "%d tane %s çay alayım usta!", "Arkadaşlarla geldik: %d %s çay!"]
const ISTEK_RENK := {
	"acik": Color(0.80, 0.50, 0.05),
	"orta": Color(0.75, 0.25, 0.08),
	"demli": Color(0.40, 0.10, 0.06),
}
const MUTLU_SOZ := ["Eline sağlık usta!", "Tam kıvamında!", "İşte bu çay!", "Eksik olma!"]

enum Faz { HAZIRLIK, ACIK, GUN_SONU }
enum Tezgah { BOS, SERVIS, SONUC }

# ---------- Oyun durumu ----------
var kayit_aktif: bool = true
var ekranda: bool = false           # false = ana sayfadayız
var faz: int = Faz.HAZIRLIK
var tezgah: int = Tezgah.BOS
var modal: String = ""              # "", "depo", "rapor", "onay"
var magaza_acik: bool = false
var magaza_donus: String = ""
var sekme: String = "cay"           # "cay" | "lavabo"
var depo_sekme: String = "stok"

var gun: int = 1
var zaman: float = 0.0
var kapanis: bool = false
var kapanis_sn: float = 0.0

var ana = null
var dunya = null
var olay: Dictionary = {}

var para: float:
	get:
		return dunya.para
	set(v):
		dunya.para = v
var toplam_gelir: float:
	get:
		return dunya.toplam_gelir
	set(v):
		dunya.toplam_gelir = v
var toplam_gider: float:
	get:
		return dunya.toplam_gider
	set(v):
		dunya.toplam_gider = v
var cay_stok: int = BASLANGIC_CAY
var temiz: int = BASLANGIC_BARDAK
var kirli: int = 0
var demlik_tier: int = 0
var demlik_u: float = 600.0
var demle_sure_kalan: float = -1.0
var yukseltmeler := {}
var calisan := {"cirak": 0, "usta": 0, "kidemli": 0}
var calisan_isleri: Array = []
var fiyat := {"acik": 8, "orta": 10, "demli": 12}

var kuyruk: Array = []
var mevcut = null
var varis_sayac: float = 1.0
var alma_gecikme: float = 0.0
var bekleme: float = 0.0
var hal_sn: float = 0.0
var sonuc_sn: float = 0.0
var kayit_sn: float = 0.0

# elimizdeki bardak
var cay: float = 0.0
var su: float = 0.0
var ilk: String = ""
var dokuyor: String = ""
var tasti: bool = false
var karisim: float = 1.0
# lavabo
var yikaniyor: bool = false
var yika_ilerleme: float = 0.0

# gün istatistikleri
var gun_basi_para: float = BASLANGIC_PARA
var gun_gelir := {"acik": 0.0, "orta": 0.0, "demli": 0.0}
var gun_adet := {"acik": 0, "orta": 0, "demli": 0}
var gun_bahsis: float = 0.0
var gun_tasma: float = 0.0
var gun_gider_cay: float = 0.0
var gun_gider_bardak: float = 0.0
var gun_gider_maas: float = 0.0
var gun_yatirim: float = 0.0
var yatirim_gunsonu: float = 0.0
var gun_red: int = 0
var gun_giden: int = 0
var gun_kacan: int = 0
var gun_calisan_satis: int = 0
var toplam_memnun: int = 0

# ---------- Arayüz ----------
var oyun: Control
var magaza: Control
var personel: Control
var kirli_panel: Panel
var kirli_btn: Button
var olay_lbl: Label
var bg: Control
var para_lbl: Label
var gun_lbl: Label
var saat_lbl: Label
var saat_bar: Control
var temiz_lbl: Label
var kirli_lbl: Label
var cay_stok_lbl: Label
var istek_lbl: Label
var kalem_lbl: Label
var sonuc_lbl: Label
var bilgi_lbl: Label
var sira_lbl: Label
var sabir_bar: Control
var ana_btn: Button
var kapat_btn: Button
var depo_btn: Button
var cay_tab: Button
var lav_tab: Button
var cay_btn: Button
var su_btn: Button
var ver_btn: Button
var dok_btn: Button
var demle_btn: Button
var yika_btn: Button
var don_btn: Button
var bardak: Control
var demlik: Control
var lavabo: Control
var musteri: Control
var balon: Control
var pill_cay: Panel
var pill_cay_lbl: Label
var pill_dolu: Panel
var pill_dolu_lbl: Label
var pill_stil: Array = ["", ""]
var cay_grup: Array = []
var lav_grup: Array = []
var son_sekme_stili: String = ""
var musteri_tween: Tween

# modal arayüz
var dimmer: Control
var depo_panel: Panel
var depo_baslik: Label
var depo_kasa: Label
var depo_satir := {}
var fiyat_satir := {}
var depo_sekme_btn := {}
var stok_kap: Control
var fiyat_kap: Control
var talep_lbl: Label
var talep_bar: Control
var depo_uyari: Label
var depo_mesaj: Label
var depo_ana_btn: Button
var depo_magaza_btn: Button
var rapor_panel: Panel
var rapor_baslik: Label
var rapor_gelir: Array = []
var rapor_gider: Array = []
var rapor_net: Array = []
var rapor_kasa: Label
var rapor_stat: Label
var onay_panel: Panel


func _ready() -> void:
	randomize()
	_arayuz_kur()
	_calisanlari_kur()
	if kayit_aktif:
		_yukle()
	_calisanlari_kur()
	_sekme_uygula()
	oyun.visible = false
	bilgi("Günaydın usta!")
	_guncelle()


# =====================================================================
#  ARAYÜZ KURULUMU
# =====================================================================
var son_kutu_panel: Panel


func _kutu(ebeveyn: Node, y: float, baslik: String) -> Label:
	son_kutu_panel = UI.panel(ebeveyn, Rect2(25, y, 160, 76), Color(0.10, 0.06, 0.04, 0.88), ALTIN, 18)
	UI.etiket(ebeveyn, baslik, 15, Color(0.95, 0.88, 0.70), Rect2(25, y + 4, 160, 24))
	return UI.etiket(ebeveyn, "", 34, UI.GOLD, Rect2(25, y + 28, 160, 44))


func _arayuz_kur() -> void:
	oyun = Control.new()
	oyun.size = Vector2(720, 1280)
	oyun.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(oyun)
	var alt := Control.new()
	alt.size = Vector2(720, 1280)
	alt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	oyun.add_child(alt)

	bg = ArkaplanS.new()
	bg.size = Vector2(720, 1280)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alt.add_child(bg)

	# --- üst çubuk ---
	ana_btn = UI.buton(alt, "◀ ANA\nMENÜ", Rect2(12, 12, 168, 76), Color(0.45, 0.30, 0.18), 22)
	ana_btn.pressed.connect(_ana_sayfaya_don)
	UI.panel(alt, Rect2(186, 14, 140, 72), Color(0.07, 0.04, 0.03), ALTIN)
	UI.panel(alt, Rect2(192, 36, 26, 26), Color(0.96, 0.76, 0.25), Color(0.70, 0.48, 0.10), 13)
	para_lbl = UI.etiket(alt, "150 TL", 22, UI.GOLD, Rect2(220, 14, 104, 72), HORIZONTAL_ALIGNMENT_LEFT)
	UI.panel(alt, Rect2(332, 14, 148, 72), Color(0.07, 0.04, 0.03), ALTIN)
	gun_lbl = UI.etiket(alt, "GÜN 1", 16, Color(0.80, 0.72, 0.60), Rect2(332, 17, 148, 22))
	saat_lbl = UI.etiket(alt, "08:00", 32, UI.GOLD, Rect2(332, 34, 148, 38))
	saat_bar = UI.bar(alt, Rect2(344, 72, 124, 7), Color(0.97, 0.72, 0.25))
	depo_btn = UI.buton(alt, "DEPO\nstok · fiyat", Rect2(486, 14, 218, 72), Color(0.30, 0.50, 0.30), 21)
	depo_btn.pressed.connect(_on_depo_btn)
	kapat_btn = UI.buton(alt, "KAPAT", Rect2(630, 208, 76, 56), Color(0.55, 0.20, 0.18), 17)
	kapat_btn.pressed.connect(_onay_ac)

	# --- müşteri alanı ---
	musteri = MusteriS.new()
	musteri.position = Vector2(30, 270)
	musteri.size = Vector2(240, 320)
	musteri.clip_contents = true
	musteri.visible = false
	musteri.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alt.add_child(musteri)

	UI.panel(alt, Rect2(20, 282, 160, 34), Color(0.07, 0.04, 0.03, 0.85), ALTIN, 17)
	sira_lbl = UI.etiket(alt, "SIRADA: 0", 18, UI.KREM, Rect2(20, 282, 160, 34))

	balon = BalonS.new()
	balon.position = Vector2(285, 290)
	balon.size = Vector2(420, 140)
	balon.visible = false
	balon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alt.add_child(balon)
	istek_lbl = UI.etiket(balon, "", 24, Color(0.25, 0.12, 0.06), Rect2(44, 4, 360, 64))
	kalem_lbl = UI.etiket(balon, "", 19, Color(0.45, 0.30, 0.18), Rect2(44, 68, 360, 26))
	UI.etiket(balon, "SABIR", 16, Color(0.45, 0.30, 0.18), Rect2(44, 98, 56, 28), HORIZONTAL_ALIGNMENT_LEFT)
	sabir_bar = UI.bar(balon, Rect2(104, 103, 296, 18), Color(0.3, 0.75, 0.3))
	sabir_bar.value = 100.0

	sonuc_lbl = UI.etiket(alt, "", 25, Color.WHITE, Rect2(285, 434, 420, 58))
	sonuc_lbl.add_theme_constant_override("outline_size", 10)
	sonuc_lbl.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.03))

	personel = PersonelS.new()
	personel.position = Vector2(285, 492)
	personel.size = Vector2(420, 98)
	personel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alt.add_child(personel)

	# --- sekmeler ---
	cay_tab = UI.buton(alt, "ÇAY TEZGAHI", Rect2(35, 592, 325, 44), Color(0.78, 0.55, 0.15), 20)
	lav_tab = UI.buton(alt, "LAVABO", Rect2(365, 592, 320, 44), Color(0.30, 0.22, 0.16), 21)
	cay_tab.pressed.connect(_sekme_sec.bind("cay"))
	lav_tab.pressed.connect(_sekme_sec.bind("lavabo"))

	# --- çay tezgahı görünümü ---
	pill_cay = UI.panel(alt, Rect2(35, 640, 320, 30), Color(0.2, 0.13, 0.1, 0.85), Color(0, 0, 0, 0), 15)
	pill_cay_lbl = UI.etiket(pill_cay, "", 18, Color.WHITE, Rect2(0, 0, 320, 30))
	pill_dolu = UI.panel(alt, Rect2(365, 640, 320, 30), Color(0.2, 0.13, 0.1, 0.85), Color(0, 0, 0, 0), 15)
	pill_dolu_lbl = UI.etiket(pill_dolu, "", 18, Color.WHITE, Rect2(0, 0, 320, 30))

	bardak = BardakS.new()
	bardak.position = Vector2(200, 664)
	bardak.size = Vector2(300, 300)
	bardak.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alt.add_child(bardak)

	demlik = DemlikS.new()
	demlik.position = Vector2(515, 672)
	demlik.size = Vector2(190, 222)
	demlik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alt.add_child(demlik)
	demle_btn = UI.buton(alt, "DEMLE", Rect2(520, 896, 180, 54), Color(0.55, 0.33, 0.18), 18)
	demle_btn.pressed.connect(_on_demle)

	# --- lavabo görünümü ---
	lavabo = LavaboS.new()
	lavabo.position = Vector2(200, 646)
	lavabo.size = Vector2(500, 304)
	lavabo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alt.add_child(lavabo)

	# --- sol sütun ---
	temiz_lbl = _kutu(alt, 690, "TEMİZ BARDAK")
	kirli_lbl = _kutu(alt, 776, "KİRLİ · LAVABO'YA GİT")
	kirli_panel = son_kutu_panel
	kirli_btn = Button.new()
	kirli_btn.flat = true
	kirli_btn.focus_mode = Control.FOCUS_NONE
	kirli_btn.position = Vector2(25, 776)
	kirli_btn.size = Vector2(160, 76)
	kirli_btn.pressed.connect(_sekme_sec.bind("lavabo"))
	alt.add_child(kirli_btn)
	cay_stok_lbl = _kutu(alt, 862, "ÇAY STOĞU")

	# --- bilgi + kontrol ---
	bilgi_lbl = UI.etiket(alt, "", 22, Color(0.99, 0.93, 0.80), Rect2(30, 952, 660, 46))
	cay_btn = UI.buton(alt, "ÇAY", Rect2(25, 1030, 338, 116), Color(0.62, 0.20, 0.12), 32)
	su_btn = UI.buton(alt, "SU", Rect2(377, 1030, 318, 116), Color(0.22, 0.50, 0.75), 32)
	ver_btn = UI.buton(alt, "VER", Rect2(25, 1158, 455, 98), Color(0.25, 0.62, 0.30), 40)
	dok_btn = UI.buton(alt, "DÖK", Rect2(492, 1158, 203, 98), Color(0.50, 0.42, 0.44), 28)
	cay_btn.button_down.connect(_on_dok_basla.bind("cay"))
	su_btn.button_down.connect(_on_dok_basla.bind("su"))
	cay_btn.button_up.connect(_dolumu_birak)
	su_btn.button_up.connect(_dolumu_birak)
	ver_btn.pressed.connect(_on_ver)
	dok_btn.pressed.connect(_on_dok)

	yika_btn = UI.buton(alt, "YIKA\nbasılı tut", Rect2(25, 1030, 670, 116), Color(0.22, 0.50, 0.75), 32)
	don_btn = UI.buton(alt, "ÇAY TEZGAHINA DÖN", Rect2(25, 1158, 670, 98), Color(0.62, 0.20, 0.12), 30)
	yika_btn.button_down.connect(_on_yika_basla)
	yika_btn.button_up.connect(_yikamayi_birak)
	don_btn.pressed.connect(_sekme_sec.bind("cay"))

	cay_grup = [pill_cay, pill_dolu, bardak, demlik, demle_btn, cay_btn, su_btn, ver_btn, dok_btn]
	lav_grup = [lavabo, yika_btn, don_btn]

	_modal_kur()

	magaza = MagazaS.new()
	magaza.kur(self)
	oyun.add_child(magaza)



func _modal_kur() -> void:
	dimmer = Control.new()
	dimmer.size = Vector2(720, 1280)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	oyun.add_child(dimmer)
	var karart := ColorRect.new()
	karart.color = Color(0.04, 0.02, 0.02, 0.80)
	karart.size = Vector2(720, 1280)
	karart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dimmer.add_child(karart)

	# ---- DEPO / SABAH HAZIRLIĞI ----
	depo_panel = UI.panel(dimmer, Rect2(40, 100, 640, 860), Color(0.13, 0.08, 0.06), UI.GOLD, 28)
	depo_baslik = UI.etiket(depo_panel, "", 32, UI.GOLD, Rect2(196, 12, 336, 48))
	var depo_ana_sayfa := UI.buton(depo_panel, "◀ ANA MENÜ", Rect2(14, 10, 174, 54), Color(0.45, 0.30, 0.18), 19)
	depo_ana_sayfa.pressed.connect(_ana_sayfaya_don)
	depo_magaza_btn = UI.buton(depo_panel, "MAĞAZA", Rect2(540, 14, 86, 44), Color(0.55, 0.33, 0.18), 14)
	depo_magaza_btn.pressed.connect(_magaza_ac.bind("depo"))
	depo_kasa = UI.etiket(depo_panel, "", 26, UI.KREM, Rect2(10, 62, 620, 36))
	for t in [["stok", "STOK", 20.0], ["fiyat", "FİYAT", 320.0]]:
		var b := UI.buton(depo_panel, t[1], Rect2(t[2], 102, 300, 46), Color(0.30, 0.22, 0.16), 22)
		b.pressed.connect(_depo_sekme_sec.bind(t[0]))
		depo_sekme_btn[t[0]] = b

	# stok sekmesi
	stok_kap = Control.new()
	stok_kap.position = Vector2(0, 158)
	stok_kap.size = Vector2(640, 410)
	stok_kap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	depo_panel.add_child(stok_kap)
	var tanim := [
		["cay", "ÇAY STOĞU", "+%d  •  %d TL" % [CAY_PAKET, int(CAY_FIYAT)], Color(0.30, 0.55, 0.30)],
		["bardak", "BARDAK", "+%d  •  %d TL" % [BARDAK_PAKET, int(BARDAK_FIYAT)], Color(0.30, 0.45, 0.65)],
		["demlik", "DEMLİK", "DEMLE", Color(0.60, 0.36, 0.18)],
	]
	var y := 0.0
	for t in tanim:
		var kutu := UI.panel(stok_kap, Rect2(20, y, 600, 124), Color(0.20, 0.12, 0.08, 0.95), Color(0.55, 0.38, 0.20), 18)
		UI.etiket(kutu, t[1], 26, UI.GOLD, Rect2(16, 6, 220, 38), HORIZONTAL_ALIGNMENT_LEFT)
		var deger := UI.etiket(kutu, "", 22, Color.WHITE, Rect2(230, 6, 354, 38), HORIZONTAL_ALIGNMENT_RIGHT)
		var b := UI.bar(kutu, Rect2(16, 52, 568, 14), Color(0.4, 0.8, 0.4))
		var ipucu := UI.etiket(kutu, "", 17, Color(0.85, 0.78, 0.66), Rect2(16, 72, 336, 46), HORIZONTAL_ALIGNMENT_LEFT)
		var btn := UI.buton(kutu, t[2], Rect2(360, 72, 224, 46), t[3], 20)
		depo_satir[t[0]] = {"deger": deger, "bar": b, "ipucu": ipucu, "btn": btn}
		y += 134.0
	depo_satir["cay"]["btn"].pressed.connect(_on_cay_al)
	depo_satir["bardak"]["btn"].pressed.connect(_on_bardak_al)
	depo_satir["demlik"]["btn"].pressed.connect(_on_demle)

	# fiyat sekmesi
	fiyat_kap = Control.new()
	fiyat_kap.position = Vector2(0, 158)
	fiyat_kap.size = Vector2(640, 410)
	fiyat_kap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	depo_panel.add_child(fiyat_kap)
	y = 0.0
	for tur in ["acik", "orta", "demli"]:
		var kutu2 := UI.panel(fiyat_kap, Rect2(20, y, 600, 84), Color(0.20, 0.12, 0.08, 0.95), Color(0.55, 0.38, 0.20), 18)
		UI.etiket(kutu2, TUR_ADI[tur], 26, UI.GOLD, Rect2(16, 8, 250, 36), HORIZONTAL_ALIGNMENT_LEFT)
		var ip2 := UI.etiket(kutu2, "", 16, Color(0.85, 0.78, 0.66), Rect2(16, 46, 270, 30), HORIZONTAL_ALIGNMENT_LEFT)
		var eksi := UI.buton(kutu2, "-", Rect2(300, 12, 70, 60), Color(0.55, 0.30, 0.22), 40)
		var dg := UI.etiket(kutu2, "", 32, Color.WHITE, Rect2(376, 12, 120, 60))
		var arti := UI.buton(kutu2, "+", Rect2(502, 12, 70, 60), Color(0.30, 0.55, 0.30), 40)
		eksi.pressed.connect(_on_fiyat.bind(tur, -1))
		arti.pressed.connect(_on_fiyat.bind(tur, 1))
		fiyat_satir[tur] = {"deger": dg, "ipucu": ip2}
		y += 94.0
	var tk := UI.panel(fiyat_kap, Rect2(20, 290, 600, 112), Color(0.12, 0.08, 0.06, 0.95), Color(0.55, 0.38, 0.20), 18)
	UI.etiket(tk, "MÜŞTERİ AKIŞI", 20, UI.SARI, Rect2(16, 6, 260, 30), HORIZONTAL_ALIGNMENT_LEFT)
	talep_lbl = UI.etiket(tk, "", 26, Color.WHITE, Rect2(300, 6, 284, 30), HORIZONTAL_ALIGNMENT_RIGHT)
	talep_bar = UI.bar(tk, Rect2(16, 42, 568, 14), Color(0.4, 0.8, 0.4))
	UI.etiket(tk, "Fiyat arttıkça müşteri azalır. Dükkan yükseltmeleri müşteriyi artırır.", 17, Color(0.85, 0.78, 0.66), Rect2(16, 62, 568, 46), HORIZONTAL_ALIGNMENT_LEFT)

	olay_lbl = UI.etiket(depo_panel, "", 19, UI.SARI, Rect2(20, 566, 600, 54))
	depo_uyari = UI.etiket(depo_panel, "", 21, UI.SARI, Rect2(20, 622, 600, 50))
	depo_mesaj = UI.etiket(depo_panel, "", 18, Color(0.85, 0.78, 0.66), Rect2(20, 674, 600, 36))
	depo_ana_btn = UI.buton(depo_panel, "TEZGAHI AÇ", Rect2(130, 724, 380, 88), Color(0.78, 0.22, 0.16), 36)
	depo_ana_btn.pressed.connect(_on_depo_ana)

	# ---- GÜN SONU RAPORU ----
	rapor_panel = UI.panel(dimmer, Rect2(30, 80, 660, 1030), Color(0.13, 0.08, 0.06), UI.GOLD, 28)
	rapor_baslik = UI.etiket(rapor_panel, "", 40, UI.GOLD, Rect2(196, 12, 380, 54))
	var rapor_ana := UI.buton(rapor_panel, "◀ ANA MENÜ", Rect2(14, 10, 174, 58), Color(0.45, 0.30, 0.18), 19)
	rapor_ana.pressed.connect(_ana_sayfaya_don)
	UI.etiket(rapor_panel, "Tezgah kapandı", 20, Color(0.80, 0.72, 0.60), Rect2(10, 64, 640, 28))
	var ry := 100.0
	UI.etiket(rapor_panel, "GELİRLER", 22, UI.SARI, Rect2(24, ry, 300, 30), HORIZONTAL_ALIGNMENT_LEFT)
	ry += 32.0
	for i in range(5):
		rapor_gelir.append(_rapor_satir(ry, 24 if i == 4 else 21, UI.GOLD if i == 4 else UI.KREM))
		ry += 37.0
	ry += 8.0
	UI.etiket(rapor_panel, "GİDERLER", 22, UI.SARI, Rect2(24, ry, 300, 30), HORIZONTAL_ALIGNMENT_LEFT)
	ry += 32.0
	for i in range(8):
		rapor_gider.append(_rapor_satir(ry, 24 if i == 7 else 21, UI.GOLD if i == 7 else UI.KREM))
		ry += 35.0
	ry += 8.0
	UI.panel(rapor_panel, Rect2(24, ry, 612, 2), ALTIN, Color(0, 0, 0, 0), 1)
	ry += 8.0
	rapor_net = _rapor_satir(ry, 34, UI.GOLD)
	ry += 54.0
	rapor_kasa = UI.etiket(rapor_panel, "", 23, UI.KREM, Rect2(24, ry, 612, 34))
	ry += 40.0
	rapor_stat = UI.etiket(rapor_panel, "", 18, Color(0.85, 0.78, 0.66), Rect2(24, ry, 612, 76))
	var m_btn := UI.buton(rapor_panel, "MAĞAZAYA GİT", Rect2(24, 920, 300, 90), Color(0.55, 0.33, 0.18), 26)
	m_btn.pressed.connect(_magaza_ac.bind("rapor"))
	var s_btn := UI.buton(rapor_panel, "SONRAKİ GÜNE GEÇ", Rect2(336, 920, 300, 90), Color(0.25, 0.62, 0.30), 24)
	s_btn.pressed.connect(_sonraki_gun)

	# ---- KAPAT ONAYI ----
	onay_panel = UI.panel(dimmer, Rect2(90, 470, 540, 300), Color(0.13, 0.08, 0.06), UI.GOLD, 28)
	UI.etiket(onay_panel, "Tezgahı kapatalım mı?", 34, UI.GOLD, Rect2(10, 22, 520, 50))
	UI.etiket(onay_panel, "Yeni müşteri alınmaz, kalanlar bitince gün sonu raporu açılır.", 21, UI.KREM, Rect2(24, 80, 492, 80))
	var evet := UI.buton(onay_panel, "EVET, KAPAT", Rect2(24, 190, 240, 80), Color(0.78, 0.22, 0.16), 24)
	var hayir := UI.buton(onay_panel, "VAZGEÇ", Rect2(276, 190, 240, 80), Color(0.30, 0.45, 0.30), 24)
	evet.pressed.connect(_onay_evet)
	hayir.pressed.connect(_onay_iptal)

	dimmer.visible = false
	rapor_panel.visible = false
	onay_panel.visible = false


func _rapor_satir(y: float, boyut: int, renk: Color) -> Array:
	var sol := UI.etiket(rapor_panel, "", boyut, renk, Rect2(24, y, 400, 34), HORIZONTAL_ALIGNMENT_LEFT)
	var sag := UI.etiket(rapor_panel, "", boyut, renk, Rect2(420, y, 216, 34), HORIZONTAL_ALIGNMENT_RIGHT)
	return [sol, sag]


var depo_sabah: bool = true


# =====================================================================
#  YARDIMCI HESAPLAR
# =====================================================================
func kap() -> float:
	return float(VERI.DEMLIKLER[demlik_tier]["kap"])


func demle_sure() -> float:
	return float(VERI.DEMLIKLER[demlik_tier]["sure"])


func demle_maliyeti() -> int:
	var eksik := maxf(0.0, kap() - demlik_u)
	return maxi(1, int(ceil(eksik / VERI.CAY_U_STOK)))


func demle_uygun() -> bool:
	return demle_sure_kalan < 0.0 and demlik_u < kap() * 0.9 and cay_stok >= demle_maliyeti() and not bool(olay_etki("demle_yok", false))


func _demle_baslat() -> void:
	cay_stok -= demle_maliyeti()
	demle_sure_kalan = demle_sure()


func calisan_sayisi() -> int:
	return int(calisan["cirak"]) + int(calisan["usta"]) + int(calisan["kidemli"])


func maas_toplam() -> float:
	var t := 0.0
	for id in calisan.keys():
		t += float(calisan[id]) * VERI.maas(id)
	return t


func talep_bonusu() -> float:
	var b := 0.0
	for y in VERI.YUKSELTMELER:
		if yukseltmeler.has(y["id"]):
			b += float(y["talep"])
	if dunya != null:
		b += dunya.cark_talep()
	b += preload("res://scripts/sezon.gd").bonus("cay")
	return b


func olay_etki(anahtar: String, varsayilan = null):
	if olay.is_empty():
		return varsayilan
	return (olay["etki"] as Dictionary).get(anahtar, varsayilan)


func yikama_carpan() -> float:
	var m := 1.0
	for y in VERI.YUKSELTMELER:
		if yukseltmeler.has(y["id"]) and float(y["yikama"]) > m:
			m = float(y["yikama"])
	return m * float(olay_etki("yikama", 1.0))


func cay_fiyati() -> float:
	return roundf(CAY_FIYAT * float(olay_etki("alis", 1.0)))


func rakip_carpan() -> float:
	return dunya.rakip_etkisi("cay") if dunya != null else 1.0


func stok_degeri() -> float:
	var v := float(cay_stok) * CAY_FIYAT / float(CAY_PAKET) + float(temiz + kirli) * BARDAK_FIYAT / float(BARDAK_PAKET)
	for i in range(demlik_tier + 1):
		v += float(VERI.DEMLIKLER[i]["fiyat"]) * 0.5
	for y in VERI.YUKSELTMELER:
		if yukseltmeler.has(y["id"]):
			v += float(y["fiyat"]) * 0.5
	return v


func kuyruk_max() -> int:
	return KUYRUK_MAX + (2 if yukseltmeler.has("masa") else 0)


func fiyat_talebi() -> float:
	var r := (float(fiyat["acik"]) / REF_FIYAT["acik"] + float(fiyat["orta"]) / REF_FIYAT["orta"] + float(fiyat["demli"]) / REF_FIYAT["demli"]) / 3.0
	return clampf(1.7 - 0.7 * r, 0.35, 1.3)


func talep() -> float:
	return fiyat_talebi() * (1.0 + talep_bonusu()) * float(olay_etki("talep", 1.0)) * rakip_carpan()


func saat_metni() -> String:
	var h := ACILIS_SAATI + (KAPANIS_SAATI - ACILIS_SAATI) * clampf(zaman / GUN_SURESI, 0.0, 1.0)
	var hh := int(h)
	var mm := int((h - hh) * 60.0 / 5.0) * 5
	return "%02d:%02d" % [hh, mm]


func _para_metni(x: float) -> String:
	return "%d TL" % int(round(x)) if x >= 0.0 else "-%d TL" % int(round(-x))


func _isaretli(x: float) -> String:
	return "+%d TL" % int(round(x)) if x >= 0.0 else "-%d TL" % int(round(-x))


func _gelir_ekle(tutar: float) -> void:
	para += tutar
	toplam_gelir += tutar


func _gider_ekle(tutar: float) -> void:
	para -= tutar
	toplam_gider += tutar


func _yatirim_harca(tutar: float) -> void:
	_gider_ekle(tutar)
	if faz == Faz.GUN_SONU:
		yatirim_gunsonu += tutar
	else:
		gun_yatirim += tutar


func bilgi(metin: String) -> void:
	if bilgi_lbl:
		bilgi_lbl.text = metin
	if depo_mesaj:
		depo_mesaj.text = metin


func hub_durum() -> Array:
	var uyari := calisan_uyari()
	match faz:
		Faz.HAZIRLIK:
			return ["Gün %d · Sabah hazırlığı\nDükkan henüz açılmadı" % gun, UI.SARI]
		Faz.GUN_SONU:
			return ["Gün %d bitti · Rapor seni bekliyor\nMağazaya gidip yükseltme yap" % gun, UI.SARI]
	var s := "Gün %d · %s · %s" % [gun, saat_metni(), "KAPANIYOR" if kapanis else "AÇIK"]
	if calisan_sayisi() > 0:
		if uyari != "":
			return [s + "\n" + uyari, UI.KIRMIZI]
		return [s + "\n%d çalışan işbaşında, para geliyor" % calisan_sayisi(), UI.YESIL]
	return [s + "\nÇalışan yok: sen yokken dükkan durur", UI.SARI]


func calisan_uyari() -> String:
	if calisan_sayisi() <= 0 or faz != Faz.ACIK:
		return ""
	if temiz + kirli <= 0:
		return "Bardak yok!"
	if demlik_u < 50.0 and demle_sure_kalan < 0.0 and cay_stok < demle_maliyeti():
		return "Çay stoğu bitti!"
	return ""


# =====================================================================
#  ANA DÖNGÜ
# =====================================================================
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and not event.pressed:
		_dolumu_birak()
		_yikamayi_birak()
	elif event is InputEventScreenTouch and not event.pressed:
		_dolumu_birak()
		_yikamayi_birak()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		_kaydet()


func sim_calisir() -> bool:
	if faz != Faz.ACIK:
		return false
	if ekranda:
		return modal == "" and not magaza_acik
	return calisan_sayisi() > 0


func _process(delta: float) -> void:
	_demleme_isle(delta)
	if sonuc_sn > 0.0:
		sonuc_sn -= delta
		if sonuc_sn <= 0.0 and tezgah != Tezgah.SONUC:
			sonuc_lbl.text = ""
	if sim_calisir():
		_sim_adim(delta)
	_arka_plan_devam()
	_kurtarma_kontrolu()
	if kayit_aktif:
		kayit_sn += delta
		if kayit_sn >= 15.0:
			kayit_sn = 0.0
			_kaydet()
	_guncelle()


func _demleme_isle(delta: float) -> void:
	if demle_sure_kalan >= 0.0:
		demle_sure_kalan -= delta
		if demle_sure_kalan <= 0.0:
			demle_sure_kalan = -1.0
			demlik_u = kap()
			if ekranda:
				bilgi("Demlik hazır! Çaylar kokuyor.")


# ekranda değilsek ve çalışan varsa dükkan ertesi güne kendiliğinden geçer
func _arka_plan_devam() -> void:
	if ekranda or calisan_sayisi() <= 0:
		return
	if faz == Faz.GUN_SONU:
		if para >= KIRA + FATURA + maas_toplam() + 100.0:   # para yoksa çalışanlar yeni güne başlamaz
			_sonraki_gun()
	elif faz == Faz.HAZIRLIK:
		_calisan_tedarik()
		if eksikler().is_empty():
			depo_sabah = true
			_on_depo_ana()


func _sim_adim(delta: float) -> void:
	zaman += delta
	if not kapanis and zaman >= GUN_SURESI:
		kapanis = true
		kapanis_sn = 0.0
		bilgi("Saat 20:00. Tezgah kapanıyor, kalan müşterileri bitir.")
	if kapanis:
		kapanis_sn += delta
	else:
		varis_sayac -= delta
		if varis_sayac <= 0.0:
			_musteri_gelsin()
			varis_sayac = randf_range(4.0, 7.0) / maxf(0.2, talep())

	# sıradaki müşterilerin sabrı
	var i := kuyruk.size() - 1
	while i >= 0:
		kuyruk[i]["sabir"] -= delta
		if kuyruk[i]["sabir"] <= 0.0:
			kuyruk.remove_at(i)
			gun_giden += 1
		i -= 1

	_tezgah_adim(delta)
	_yika_isle(delta)
	_calisan_adim(delta)

	if kapanis:
		var is_var := false
		for e in calisan_isleri:
			if e["gorev"] == "servis":
				is_var = true
		if (mevcut == null and kuyruk.is_empty() and not is_var) or kapanis_sn > KAPANIS_TOLERANS:
			_gun_bitir()


# =====================================================================
#  MÜŞTERİLER
# =====================================================================
func _musteri_uret() -> Dictionary:
	var istek: String = ["acik", "orta", "demli"].pick_random()
	var r := randf()
	var adet := 1 if r < 0.6 else (2 if r < 0.9 else 3)
	var baz := maxf(SABIR_MIN, SABIR_BASLANGIC - 2.0 * (gun - 1))
	var smax := baz * (1.0 + 0.5 * (adet - 1))
	var metin := ""
	if adet == 1:
		metin = (ISTEKLER[istek] as Array).pick_random()
	else:
		metin = (COKLU_ISTEK as Array).pick_random() % [adet, ISTEK_ADI[istek]]
	return {
		"istek": istek, "adet": adet, "kalan": adet, "verilen": 0,
		"sabir": smax, "sabir_max": smax, "metin": metin,
		"gorunum": musteri.gorunum_uret(),
	}


func _musteri_gelsin() -> void:
	if kuyruk.size() >= kuyruk_max():
		gun_kacan += 1
		return
	kuyruk.append(_musteri_uret())


func _musteri_al() -> void:
	mevcut = kuyruk.pop_front()
	tezgah = Tezgah.SERVIS
	_bardagi_sifirla()
	sonuc_lbl.text = ""
	_musteri_goster(true)
	if temiz <= 0:
		bilgi("Temiz bardak yok! LAVABO sekmesinde bardak yıka.")
	elif demlik_u <= 0.5:
		bilgi("Demlik boş! Sağdaki DEMLE'ye bas.")
	else:
		bilgi("ÇAY'ı çizgiye kadar, sonra SU ile TAM'a doldur.")


func _musteri_goster(animasyon: bool) -> void:
	var c: Dictionary = mevcut
	musteri.gorunum_uygula(c["gorunum"])
	istek_lbl.text = c["metin"]
	istek_lbl.add_theme_color_override("font_color", ISTEK_RENK[c["istek"]])
	musteri.visible = true
	balon.visible = true
	if musteri_tween:
		musteri_tween.kill()
	if animasyon:
		musteri.position.x = -280.0
		balon.modulate.a = 0.0
		musteri_tween = create_tween()
		musteri_tween.tween_property(musteri, "position:x", 30.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		musteri_tween.tween_property(balon, "modulate:a", 1.0, 0.2)
	else:
		musteri.position.x = 30.0
		balon.modulate.a = 1.0


func _musteri_gorsel_yenile() -> void:
	if mevcut != null:
		_musteri_goster(false)
	else:
		musteri.visible = false
		balon.visible = false


func _tezgah_adim(delta: float) -> void:
	if hal_sn > 0.0:
		hal_sn -= delta
		if hal_sn <= 0.0 and mevcut != null and tezgah == Tezgah.SERVIS:
			musteri.hal = MusteriS.Hal.BEKLIYOR
	if mevcut == null:
		alma_gecikme -= delta
		if alma_gecikme <= 0.0 and ekranda and not kuyruk.is_empty():
			_musteri_al()
		return
	if tezgah == Tezgah.SERVIS:
		mevcut["sabir"] -= delta
		if ekranda:
			_dolum_isle(delta)
		if mevcut["sabir"] <= 0.0:
			_musteri_sabirsiz()
	elif tezgah == Tezgah.SONUC:
		bekleme -= delta
		if bekleme <= 0.0:
			_musteri_cikar()


func _musteri_cikar() -> void:
	if mevcut != null:
		kirli += int(mevcut["verilen"])      # müşteri içti, bardaklar lavaboya döndü
	mevcut = null
	tezgah = Tezgah.BOS
	alma_gecikme = 0.6
	sonuc_lbl.text = ""
	if musteri_tween:
		musteri_tween.kill()
	if ekranda:
		musteri_tween = create_tween()
		musteri_tween.tween_property(balon, "modulate:a", 0.0, 0.15)
		musteri_tween.tween_property(musteri, "position:x", 760.0, 0.40).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		musteri_tween.tween_callback(func():
			if mevcut == null:
				musteri.visible = false
				balon.visible = false)
	else:
		musteri.visible = false
		balon.visible = false


func _musteri_sabirsiz() -> void:
	kirli += int(mevcut["verilen"])
	mevcut["verilen"] = 0
	_bardagi_sifirla()
	gun_giden += 1
	musteri.hal = MusteriS.Hal.KIZGIN
	_sonuc_goster("Müşteri sabırsızlandı ve gitti...", Color(1.0, 0.55, 0.45))
	bilgi("Biraz daha çabuk ol usta!")
	tezgah = Tezgah.SONUC
	bekleme = 1.0


func _mevcut_kuyruga_don() -> void:
	if mevcut == null:
		return
	var c = mevcut
	kirli += int(c["verilen"])
	c["verilen"] = 0
	_bardagi_sifirla()
	if tezgah == Tezgah.SERVIS and int(c["kalan"]) > 0:
		c["adet"] = c["kalan"]
		kuyruk.push_front(c)
	mevcut = null
	tezgah = Tezgah.BOS
	musteri.visible = false
	balon.visible = false
	sonuc_lbl.text = ""


func _sonuc_goster(metin: String, renk: Color) -> void:
	sonuc_lbl.text = metin
	sonuc_lbl.add_theme_color_override("font_color", renk)
	sonuc_lbl.pivot_offset = sonuc_lbl.size * 0.5
	sonuc_lbl.scale = Vector2(0.6, 0.6)
	var t := create_tween()
	t.tween_property(sonuc_lbl, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _yuzen(metin: String, renk: Color, konum: Vector2) -> void:
	if not ekranda:
		return
	var l := Label.new()
	l.text = metin
	l.add_theme_font_size_override("font_size", 38)
	l.add_theme_color_override("font_color", renk)
	l.add_theme_constant_override("outline_size", 10)
	l.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.03))
	l.position = konum
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	oyun.add_child(l)
	oyun.move_child(l, dimmer.get_index())
	var t := create_tween().set_parallel(true)
	t.tween_property(l, "position:y", konum.y - 80.0, 1.0)
	t.tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.4)
	t.chain().tween_callback(l.queue_free)


# =====================================================================
#  ÇAY DOLDURMA
# =====================================================================
func _bardagi_sifirla() -> void:
	cay = 0.0
	su = 0.0
	ilk = ""
	dokuyor = ""
	tasti = false
	karisim = 1.0


func _dolum_isle(delta: float) -> void:
	if dokuyor == "":
		if karisim < 1.0:
			karisim = minf(1.0, karisim + delta / KARISIM_SURE)
		return
	if temiz <= 0 or sekme != "cay":
		dokuyor = ""
		return
	var miktar := 0.0
	if dokuyor == "cay":
		if demlik_u <= 0.5:
			dokuyor = ""
			bilgi("Demlik boş! DEMLE'ye bas.")
			return
		miktar = minf(CAY_HIZ * delta, demlik_u / 100.0)
		demlik_u = maxf(0.0, demlik_u - miktar * 100.0)   # taşsa bile çay harcanır
	else:
		miktar = SU_HIZ * delta
	if ilk == "":
		ilk = dokuyor
	karisim = 0.0
	var toplam := cay + su
	var bos := maxf(0.0, 1.0 - toplam)
	var eklenen := minf(miktar, bos)
	if dokuyor == "cay":
		cay += eklenen
	else:
		su += eklenen
	if miktar > bos + 0.0001 and not tasti:
		tasti = true
		bilgi("TAŞIYOR! Hemen bırak!")


func _on_dok_basla(tur: String) -> void:
	if not (ekranda and modal == "" and not magaza_acik and sekme == "cay"):
		return
	if tezgah != Tezgah.SERVIS or mevcut == null or dokuyor != "" or temiz <= 0:
		return
	if tur == "cay" and demlik_u <= 0.5:
		bilgi("Demlik boş! DEMLE'ye bas.")
		return
	dokuyor = tur


func _dolumu_birak() -> void:
	if dokuyor == "":
		return
	dokuyor = ""
	if tezgah == Tezgah.SERVIS and not tasti:
		var toplam := cay + su
		if toplam >= BardakS.TAM_MIN:
			bilgi("Bardak tam dolu. Çay gücü doğruysa VER!")
		elif cay > 0.01 and su < 0.01:
			bilgi("Şimdi SU ile bardağı TAM çizgisine kadar doldur.")
		else:
			bilgi("Devam et: çay çizgisi ve TAM çizgisi tutmalı.")


func _on_dok() -> void:
	if tezgah != Tezgah.SERVIS or (cay + su) <= 0.01:
		return
	_bardagi_sifirla()
	bilgi("Bardak boşaltıldı, çay boşa gitti. Baştan doldur.")


func _on_ver() -> void:
	var toplam := cay + su
	if tezgah != Tezgah.SERVIS or mevcut == null or toplam <= 0.05 or temiz <= 0:
		return
	var c: Dictionary = mevcut
	var istek: String = c["istek"]
	var zon: Dictionary = BardakS.ZONLAR[istek]
	var cay_ok: bool = cay >= zon["min"] and cay <= zon["max"]
	var tam_ok: bool = toplam >= BardakS.TAM_MIN
	temiz -= 1                                       # bardak müşteriye gitti

	if cay_ok and tam_ok:
		var f := float(fiyat[istek])                 # fiyatı biz belirledik
		_gelir_ekle(f)
		gun_gelir[istek] += f
		gun_adet[istek] += 1
		c["verilen"] += 1
		c["kalan"] -= 1
		var metin: String = MUTLU_SOZ.pick_random()
		if tasti:
			_gider_ekle(TASMA_CEZASI)
			gun_tasma += TASMA_CEZASI
			metin += "\n+%d TL (taştı: -%d)" % [int(f), int(TASMA_CEZASI)]
		else:
			metin += "\n+%d TL" % int(f)
		_yuzen("+%d TL" % int(f), Color(1.0, 0.88, 0.35), Vector2(300, 600))
		if ana != null:
			ana.satis_bildir("cay", 1, f, true, Vector2(300, 560))
		if int(c["kalan"]) <= 0:
			if not tasti and float(c["sabir"]) / float(c["sabir_max"]) > 0.5:
				_gelir_ekle(BAHSIS)
				gun_bahsis += BAHSIS
				if ana != null:
					ana.ilerleme.olay("bahsis")
					ana.fx.patlat(Vector2(300, 500), Color(1, 0.9, 0.4), 12, "yildiz", 220.0, 8.0)
				metin += "  (+%d bahşiş)" % int(BAHSIS)
			toplam_memnun += 1
			musteri.hal = MusteriS.Hal.MUTLU
			_sonuc_goster(metin, Color(0.55, 1.0, 0.55))
			bilgi("Müşteri çayını içip bardakları lavaboya bırakacak.")
			tezgah = Tezgah.SONUC
			bekleme = 0.9
		else:
			sonuc_sn = 1.6
			_sonuc_goster(metin + "\nSıradaki bardak: %d / %d" % [int(c["adet"]) - int(c["kalan"]) + 1, int(c["adet"])], Color(0.55, 1.0, 0.55))
			bilgi("Sıradaki bardağı hazırla.")
	else:
		kirli += 1                                   # geri çevrilen bardak lavaboya
		gun_red += 1
		musteri.hal = MusteriS.Hal.KIZGIN
		hal_sn = 1.2
		var neden := ""
		if not cay_ok:
			neden = "Bu çay fazla AÇIK olmuş!" if cay < zon["min"] else "Bu çay fazla DEMLİ olmuş!"
		else:
			neden = "Bardak yarım kalmış!"
		sonuc_sn = 1.8
		_sonuc_goster(neden + "\nBir daha yap.", Color(1.0, 0.50, 0.42))
		bilgi("Bardak lavaboya gitti. Yeniden doldur.")
	_bardagi_sifirla()


# =====================================================================
#  LAVABO
# =====================================================================
func _on_yika_basla() -> void:
	if not (ekranda and modal == "" and not magaza_acik and sekme == "lavabo"):
		return
	if kirli <= 0:
		bilgi("Lavaboda kirli bardak yok.")
		return
	yikaniyor = true


func _yikamayi_birak() -> void:
	yikaniyor = false


func _yika_isle(delta: float) -> void:
	if not yikaniyor:
		return
	if kirli <= 0 or sekme != "lavabo":
		yikaniyor = false
		yika_ilerleme = 0.0
		return
	yika_ilerleme += delta * YIKA_HIZ * yikama_carpan()
	while yika_ilerleme >= 1.0 and kirli > 0:
		yika_ilerleme -= 1.0
		kirli -= 1
		temiz += 1
	if kirli <= 0:
		yika_ilerleme = 0.0
		yikaniyor = false
		bilgi("Tüm bardaklar tertemiz!")


func _sekme_sec(s: String) -> void:
	if sekme == s:
		return
	sekme = s
	dokuyor = ""
	yikaniyor = false
	yika_ilerleme = 0.0
	_sekme_uygula()
	if s == "lavabo":
		bilgi("YIKA'ya basılı tut. Müşteri bekliyor, acele et!")
	else:
		bilgi("Çay tezgahı.")


func _sekme_uygula() -> void:
	for n in cay_grup:
		n.visible = sekme == "cay"
	for n in lav_grup:
		n.visible = sekme == "lavabo"
	if son_sekme_stili != sekme:
		son_sekme_stili = sekme
		UI.renk_ayarla(cay_tab, Color(0.78, 0.55, 0.15) if sekme == "cay" else Color(0.30, 0.22, 0.16))
		UI.renk_ayarla(lav_tab, Color(0.78, 0.55, 0.15) if sekme == "lavabo" else Color(0.30, 0.22, 0.16))


# =====================================================================
#  ÇALIŞANLAR
# =====================================================================
func _calisanlari_kur() -> void:
	# işteki bardaklar kirli sayılarak sıfırlanır
	for e in calisan_isleri:
		if e["gorev"] == "servis" and e["is"] != null:
			kirli += int(e["is"]["kalan"])
	calisan_isleri.clear()
	for id in ["cirak", "usta", "kidemli"]:
		for i in range(int(calisan[id])):
			calisan_isleri.append({"tur": id, "gorev": "", "kalan": 0.0, "toplam": 1.0, "is": null, "izinli": false})
	var yok := int(olay_etki("calisan_yok", 0))
	for k in range(mini(yok, calisan_isleri.size())):
		calisan_isleri[k]["izinli"] = true


# v0.6.1: çalışan varsa eksikleri kendisi tamamlar (çay alır, bardak alır, demler)
var tedarik_sn: float = 0.0


func _calisan_tedarik() -> void:
	if calisan_sayisi() <= 0:
		return
	if cay_stok < maxi(ONERI_CAY, demle_maliyeti()) and para >= cay_fiyati() + 50.0:
		var cf := cay_fiyati()
		_gider_ekle(cf)
		gun_gider_cay += cf
		cay_stok += CAY_PAKET
	if temiz + kirli < ONERI_BARDAK and para >= BARDAK_FIYAT + 50.0:
		_gider_ekle(BARDAK_FIYAT)
		gun_gider_bardak += BARDAK_FIYAT
		temiz += BARDAK_PAKET
	if demlik_u < kap() * ONERI_DEMLIK and demle_uygun():
		_demle_baslat()


func _calisan_adim(delta: float) -> void:
	tedarik_sn -= delta
	if tedarik_sn <= 0.0:
		tedarik_sn = 3.0
		_calisan_tedarik()
	for e in calisan_isleri:
		if e["izinli"]:
			continue
		if e["gorev"] != "":
			e["kalan"] -= delta
			if e["kalan"] <= 0.0:
				_calisan_gorev_bitir(e)
		else:
			_calisan_gorev_sec(e)


func _calisan_gorev_sec(e: Dictionary) -> void:
	var veri: Dictionary = VERI.calisan(e["tur"])
	if not kuyruk.is_empty():
		var c: Dictionary = kuyruk[0]
		var n := int(c["kalan"])
		var gerek: float = ORT_U[c["istek"]] * n
		if temiz >= n:
			if demlik_u >= gerek:
				kuyruk.pop_front()
				temiz -= n
				demlik_u -= gerek
				e["gorev"] = "servis"
				e["is"] = c
				e["kalan"] = float(veri["sure"]) * n
				e["toplam"] = e["kalan"]
				return
			elif demle_uygun():
				_demle_baslat()
	if kirli > 0:
		e["gorev"] = "yika"
		e["is"] = null
		e["kalan"] = float(veri["sure"]) * 0.5
		e["toplam"] = e["kalan"]


func _calisan_gorev_bitir(e: Dictionary) -> void:
	var veri: Dictionary = VERI.calisan(e["tur"])
	if e["gorev"] == "servis" and e["is"] != null:
		var c: Dictionary = e["is"]
		var n := int(c["kalan"])
		if randf() < float(veri["beceri"]):
			var tutar := float(fiyat[c["istek"]]) * n
			_gelir_ekle(tutar)
			gun_gelir[c["istek"]] += tutar
			gun_adet[c["istek"]] += n
			gun_calisan_satis += n
			toplam_memnun += 1
			if ana != null:
				ana.satis_bildir("cay", n, tutar, false)
				if ekranda:
					ana.fx.para_uc(Vector2(300, 520), 2)
		else:
			gun_red += 1
		kirli += n
	elif e["gorev"] == "yika":
		if kirli > 0:
			kirli -= 1
			temiz += 1
	e["gorev"] = ""
	e["is"] = null
	e["kalan"] = 0.0


func _personel_listesi() -> Array:
	var l: Array = []
	for e in calisan_isleri:
		var veri: Dictionary = VERI.calisan(e["tur"])
		var g: String = e["gorev"]
		if e["izinli"]:
			g = "izinli"
		elif g == "" and not kuyruk.is_empty():
			g = "bekle"
		var ilr := 0.0
		if e["gorev"] != "" and float(e["toplam"]) > 0.0:
			ilr = 1.0 - float(e["kalan"]) / float(e["toplam"])
		l.append({"tur": e["tur"], "ad": veri["ad"], "gorev": g, "ilerleme": ilr})
	return l


func _tutulan_bardak() -> int:
	var n := 0
	if mevcut != null:
		n += int(mevcut["verilen"])
	for e in calisan_isleri:
		if e["gorev"] == "servis" and e["is"] != null:
			n += int(e["is"]["kalan"])
	return n


# =====================================================================
#  ARAYÜZ GÜNCELLEME
# =====================================================================
func _pill_ayarla(i: int, panel: Panel, lbl: Label, metin: String, tip: String) -> void:
	lbl.text = metin
	if pill_stil[i] == tip:
		return
	pill_stil[i] = tip
	var renkler := {
		"nötr": [Color(0.20, 0.13, 0.10, 0.85), Color(0.75, 0.68, 0.60)],
		"sari": [Color(0.95, 0.72, 0.22), Color(0.20, 0.10, 0.04)],
		"yesil": [Color(0.25, 0.60, 0.32), Color.WHITE],
		"kirmizi": [Color(0.75, 0.20, 0.16), Color.WHITE],
	}
	var sb := StyleBoxFlat.new()
	sb.bg_color = renkler[tip][0]
	sb.set_corner_radius_all(15)
	panel.add_theme_stylebox_override("panel", sb)
	lbl.add_theme_color_override("font_color", renkler[tip][1])


func _durum_rengi(deger: float, mn: float, oneri: float) -> Color:
	if deger < mn:
		return Color(0.85, 0.25, 0.20)
	if deger < oneri:
		return Color(0.95, 0.70, 0.20)
	return Color(0.40, 0.80, 0.40)


func _guncelle() -> void:
	if not ekranda:
		return
	var serviste: bool = tezgah == Tezgah.SERVIS and mevcut != null
	var oyuncu: bool = modal == "" and not magaza_acik
	var aktif: bool = serviste and oyuncu and sekme == "cay"
	var acik: bool = faz == Faz.ACIK
	var toplam := cay + su

	para_lbl.text = _para_metni(para)
	para_lbl.add_theme_color_override("font_color", UI.GOLD if para >= 0.0 else UI.KIRMIZI)
	gun_lbl.text = "GÜN %d" % gun
	saat_lbl.text = saat_metni() if not kapanis else "KAPANIŞ"
	if faz == Faz.HAZIRLIK:
		saat_lbl.text = "08:00"
	saat_bar.value = clampf(zaman / GUN_SURESI, 0.0, 1.0) * 100.0
	temiz_lbl.text = str(temiz)
	temiz_lbl.add_theme_color_override("font_color", UI.KIRMIZI if temiz <= 0 else UI.GOLD)
	kirli_lbl.text = str(kirli)
	kirli_lbl.add_theme_color_override("font_color", UI.SARI if kirli > 0 else UI.GOLD)
	cay_stok_lbl.text = str(cay_stok)
	cay_stok_lbl.add_theme_color_override("font_color", UI.KIRMIZI if cay_stok < 1 else UI.GOLD)
	sira_lbl.text = "SIRADA: %d" % kuyruk.size()
	lav_tab.text = "LAVABO · %d kirli" % kirli
	personel.guncelle(_personel_listesi(), VERI.MAX_CALISAN)
	var acil: bool = kirli > 0 and (temiz <= 3 or kirli >= 5) and faz == Faz.ACIK
	var nabiz := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 1000.0 * 6.0)
	if acil and sekme == "cay":
		lav_tab.modulate = Color(1, 1, 1).lerp(Color(1.5, 1.0, 0.45), nabiz)
		kirli_panel.modulate = Color(1, 1, 1).lerp(Color(1.6, 1.0, 0.5), nabiz)
	else:
		lav_tab.modulate = Color.WHITE
		kirli_panel.modulate = Color.WHITE
	kirli_btn.visible = sekme == "cay"

	# butonlar
	cay_btn.disabled = not (aktif and temiz > 0 and demlik_u > 0.5)
	su_btn.disabled = not (aktif and temiz > 0)
	ver_btn.disabled = not (aktif and toplam > 0.05)
	dok_btn.disabled = not (aktif and toplam > 0.01)
	demle_btn.disabled = not (acik and oyuncu and demle_uygun())
	depo_btn.disabled = not (acik and oyuncu)
	kapat_btn.disabled = not (acik and oyuncu and not kapanis)
	ana_btn.disabled = not oyuncu
	yika_btn.disabled = not (oyuncu and sekme == "lavabo" and kirli > 0)
	if dokuyor == "cay" and cay_btn.disabled:
		dokuyor = ""
	if dokuyor == "su" and su_btn.disabled:
		dokuyor = ""

	if temiz <= 0:
		cay_btn.text = "BARDAK\nYOK"
		su_btn.text = "BARDAK\nYOK"
	else:
		cay_btn.text = "ÇAY\n%%%d demlik" % int(round(demlik_u / kap() * 100.0))
		su_btn.text = "SU\nsıcak su"
	demle_btn.text = ("DEMLE\n(%d çay)" % demle_maliyeti()) if demlik_u < kap() * 0.9 else "DEMLİK\nDOLU"
	yika_btn.text = "YIKA\nbasılı tut" if kirli > 0 else "KİRLİ BARDAK YOK"

	# çizimler
	if bardak.cay != cay:
		bardak.cay = cay
	if bardak.su != su:
		bardak.su = su
	if bardak.ilk != ilk:
		bardak.ilk = ilk
	if bardak.karisim != karisim:
		bardak.karisim = karisim
	if bardak.dokuyor != dokuyor:
		bardak.dokuyor = dokuyor
	if bardak.tasti != tasti:
		bardak.tasti = tasti
	var dolum: float = demlik_u / kap()
	if demlik.dolum != dolum:
		demlik.dolum = dolum
	if demlik.tur != demlik_tier:
		demlik.tur = demlik_tier
	var yazi := "≈ %d bardak" % int(round(kap() / VERI.CAY_U_BARDAK))
	if demlik.alt_yazi != yazi:
		demlik.alt_yazi = yazi
	var ilerleme := -1.0
	if demle_sure_kalan >= 0.0:
		ilerleme = 1.0 - demle_sure_kalan / demle_sure()
	if demlik.demleniyor != ilerleme:
		demlik.demleniyor = ilerleme
	var akiyor: bool = dokuyor == "cay"
	if demlik.akiyor != akiyor:
		demlik.akiyor = akiyor
	if lavabo.kirli != kirli:
		lavabo.kirli = kirli
	if lavabo.temiz != temiz:
		lavabo.temiz = temiz
	if lavabo.yikaniyor != yikaniyor:
		lavabo.yikaniyor = yikaniyor
	if absf(lavabo.ilerleme - yika_ilerleme) > 0.005:
		lavabo.ilerleme = yika_ilerleme
	var oran := clampf(zaman / GUN_SURESI, 0.0, 1.0) if faz == Faz.ACIK else (1.0 if faz == Faz.GUN_SONU else 0.0)
	if absf(bg.gun_orani - oran) > 0.01:
		bg.gun_orani = oran

	# müşteri baloncuğu
	if serviste:
		var c: Dictionary = mevcut
		kalem_lbl.text = "Bardak %d / %d  ·  %d TL" % [mini(int(c["adet"]) - int(c["kalan"]) + 1, int(c["adet"])), int(c["adet"]), int(fiyat[c["istek"]])]
		var s := clampf(float(c["sabir"]) / float(c["sabir_max"]), 0.0, 1.0)
		sabir_bar.value = s * 100.0
		sabir_bar.bg_color = Color(0.85, 0.25, 0.20).lerp(Color(0.30, 0.75, 0.30), s)

	# canlı haplar
	var zon_ad := ""
	for k in BardakS.ZONLAR.keys():
		var z: Dictionary = BardakS.ZONLAR[k]
		if cay >= z["min"] and cay <= z["max"]:
			zon_ad = z["ad"]
	if serviste:
		var hedef: Dictionary = BardakS.ZONLAR[mevcut["istek"]]
		var cay_metin := "Çay %%%d" % int(round(cay * 100.0))
		if zon_ad != "":
			cay_metin += " · " + zon_ad
		var tip := "nötr"
		if cay > 0.01:
			tip = "yesil" if (cay >= hedef["min"] and cay <= hedef["max"]) else "sari"
		_pill_ayarla(0, pill_cay, pill_cay_lbl, cay_metin, tip)
		var dolu_metin := "Doluluk %%%d" % int(round(toplam * 100.0))
		var dtip := "nötr"
		if tasti:
			dolu_metin = "TAŞTI!"
			dtip = "kirmizi"
		elif toplam >= BardakS.TAM_MIN:
			dtip = "yesil"
		elif toplam > 0.01:
			dtip = "sari"
		_pill_ayarla(1, pill_dolu, pill_dolu_lbl, dolu_metin, dtip)
	else:
		_pill_ayarla(0, pill_cay, pill_cay_lbl, "Çay: —", "nötr")
		_pill_ayarla(1, pill_dolu, pill_dolu_lbl, "Doluluk: —", "nötr")

	if modal == "depo" and dimmer.visible and depo_panel.visible and not magaza_acik:
		_depo_guncelle()


# =====================================================================
#  DEPO / HAZIRLIK / FİYAT
# =====================================================================
func eksikler() -> Array:
	var e: Array = []
	if temiz + kirli < MIN_BARDAK:
		e.append("Bardak (en az %d)" % MIN_BARDAK)
	if demlik_u < kap() * MIN_DEMLIK:
		e.append("Demlik (en az %%%d)" % int(MIN_DEMLIK * 100.0))
	return e


func dusukler() -> Array:
	var d: Array = []
	if cay_stok < ONERI_CAY:
		d.append("çay stoğu")
	if temiz + kirli < ONERI_BARDAK:
		d.append("bardak")
	if demlik_u < kap() * ONERI_DEMLIK:
		d.append("demlik")
	return d


func _depo_ac(sabah: bool) -> void:
	depo_sabah = sabah
	modal = "depo"
	dokuyor = ""
	dimmer.visible = true
	depo_panel.visible = true
	rapor_panel.visible = false
	onay_panel.visible = false
	depo_baslik.text = "GÜN %d · HAZIRLIK" % gun if sabah else "DEPO ve FİYAT"
	depo_ana_btn.text = "TEZGAHI AÇ" if sabah else "DEVAM ET"
	depo_magaza_btn.visible = sabah
	_depo_sekme_sec("stok")
	_depo_guncelle()


func _depo_kapat() -> void:
	modal = ""
	dimmer.visible = false
	_kaydet()


func _depo_sekme_sec(s: String) -> void:
	depo_sekme = s
	stok_kap.visible = s == "stok"
	fiyat_kap.visible = s == "fiyat"
	for k in depo_sekme_btn.keys():
		UI.renk_ayarla(depo_sekme_btn[k], Color(0.78, 0.55, 0.15) if k == s else Color(0.30, 0.22, 0.16))


func _depo_guncelle() -> void:
	depo_kasa.text = "Kasa: %s" % _para_metni(para)
	depo_kasa.add_theme_color_override("font_color", UI.KREM if para >= 0.0 else UI.KIRMIZI)

	var s: Dictionary = depo_satir["cay"]
	s["deger"].text = "%d birim" % cay_stok
	s["bar"].value = clampf(float(cay_stok) / ONERI_CAY, 0.0, 1.0) * 100.0
	s["bar"].bg_color = _durum_rengi(cay_stok, 3, ONERI_CAY)
	s["ipucu"].text = "1 birim ≈ 4 bardak · önerilen %d" % ONERI_CAY
	s["btn"].text = "+%d  •  %d TL" % [CAY_PAKET, int(cay_fiyati())]
	s["btn"].disabled = para < cay_fiyati()

	s = depo_satir["bardak"]
	s["deger"].text = "temiz %d · kirli %d" % [temiz, kirli]
	s["bar"].value = clampf(float(temiz + kirli) / ONERI_BARDAK, 0.0, 1.0) * 100.0
	s["bar"].bg_color = _durum_rengi(temiz + kirli, MIN_BARDAK, ONERI_BARDAK)
	s["ipucu"].text = "%d'şar alınır · önerilen %d" % [BARDAK_PAKET, ONERI_BARDAK]
	s["btn"].disabled = para < BARDAK_FIYAT

	s = depo_satir["demlik"]
	var oran: float = demlik_u / kap()
	s["deger"].text = ("%s · %%%d" % [VERI.DEMLIKLER[demlik_tier]["ad"], int(round(oran * 100.0))]) if demle_sure_kalan < 0.0 else "demleniyor..."
	s["bar"].value = clampf(oran, 0.0, 1.0) * 100.0
	s["bar"].bg_color = _durum_rengi(oran, MIN_DEMLIK, ONERI_DEMLIK)
	s["ipucu"].text = "Kapasite ≈ %d bardak · önerilen %%%d" % [int(round(kap() / VERI.CAY_U_BARDAK)), int(ONERI_DEMLIK * 100.0)]
	s["btn"].text = ("DEMLE (%d çay)" % demle_maliyeti()) if oran < 0.9 else "DEMLİK DOLU"
	s["btn"].disabled = not demle_uygun()

	for tur in ["acik", "orta", "demli"]:
		fiyat_satir[tur]["deger"].text = "%d TL" % int(fiyat[tur])
		var ref: float = REF_FIYAT[tur]
		var ipucu := "Referans: %d TL" % int(ref)
		if float(fiyat[tur]) > ref * 1.2:
			ipucu += " · pahalı, müşteri azalır"
		elif float(fiyat[tur]) < ref * 0.9:
			ipucu += " · ucuz, müşteri artar"
		fiyat_satir[tur]["ipucu"].text = ipucu
	var t := talep()
	talep_lbl.text = "%%%d" % int(round(t * 100.0))
	talep_bar.value = clampf(t / 1.8, 0.0, 1.0) * 100.0
	talep_bar.bg_color = _durum_rengi(t, 0.7, 1.0)

	if olay.is_empty():
		olay_lbl.text = "Bugün sıradan bir gün gibi görünüyor."
		olay_lbl.add_theme_color_override("font_color", UI.SOLUK)
	else:
		olay_lbl.text = "OLAY: %s. %s" % [olay["ad"], olay["aciklama"]]
		olay_lbl.add_theme_color_override("font_color", UI.YESIL if olay["tip"] == "iyi" else UI.KIRMIZI)
	var e := eksikler()
	var d := dusukler()
	if not e.is_empty():
		depo_uyari.text = "Açmadan önce tamamla: " + ", ".join(e)
		depo_uyari.add_theme_color_override("font_color", UI.KIRMIZI)
	elif not d.is_empty():
		depo_uyari.text = "Azalıyor: " + ", ".join(d) + ". Yine de açabilirsin."
		depo_uyari.add_theme_color_override("font_color", UI.SARI)
	else:
		depo_uyari.text = "Her şey hazır! İyi satışlar usta."
		depo_uyari.add_theme_color_override("font_color", UI.YESIL)
	depo_ana_btn.disabled = depo_sabah and not e.is_empty()


func _on_depo_btn() -> void:
	if modal != "" or faz != Faz.ACIK:
		return
	_depo_ac(false)


func _on_depo_ana() -> void:
	if depo_sabah:
		if not eksikler().is_empty():
			return
		_depo_kapat()
		faz = Faz.ACIK
		zaman = 0.0
		kapanis = false
		kapanis_sn = 0.0
		varis_sayac = 1.0
		alma_gecikme = 0.0
		kuyruk.clear()
		_calisanlari_kur()
		bilgi("Tezgah açıldı! Müşteriler geliyor.")
	else:
		_depo_kapat()


func _on_fiyat(tur: String, d: int) -> void:
	fiyat[tur] = clampi(int(fiyat[tur]) + d, 2, 40)
	_kaydet()


func _on_cay_al() -> void:
	var cf := cay_fiyati()
	if para < cf:
		bilgi("Yeterli paran yok! (%d TL gerekli)" % int(cf))
		return
	_gider_ekle(cf)
	gun_gider_cay += cf
	cay_stok += CAY_PAKET
	bilgi("%d birim çay stoğu alındı." % CAY_PAKET)
	_kaydet()


func _on_bardak_al() -> void:
	if para < BARDAK_FIYAT:
		bilgi("Yeterli paran yok! (%d TL gerekli)" % int(BARDAK_FIYAT))
		return
	_gider_ekle(BARDAK_FIYAT)
	gun_gider_bardak += BARDAK_FIYAT
	temiz += BARDAK_PAKET
	bilgi("%d bardak alındı." % BARDAK_PAKET)
	_kaydet()


func _on_demle() -> void:
	if not demle_uygun():
		return
	_demle_baslat()
	bilgi("Demlik demleniyor...")


# Hiçbir şekilde ilerleyemeyecek duruma düşersen komşu yardım eder
func _kurtarma_kontrolu() -> void:
	if faz == Faz.GUN_SONU:
		return
	if temiz + kirli < MIN_BARDAK and para < BARDAK_FIYAT:
		temiz += MIN_BARDAK
		bilgi("Komşu Hasan Abi imdada yetişti: +%d bardak!" % MIN_BARDAK)
	if demlik_u < kap() * MIN_DEMLIK and demle_sure_kalan < 0.0 and cay_stok < demle_maliyeti() and para < cay_fiyati():
		cay_stok += 5
		bilgi("Komşu Hasan Abi imdada yetişti: +5 çay stoğu!")


# =====================================================================
#  KAPAT / GÜN SONU / SONRAKİ GÜN
# =====================================================================
func _onay_ac() -> void:
	if faz != Faz.ACIK or kapanis or modal != "":
		return
	modal = "onay"
	dimmer.visible = true
	depo_panel.visible = false
	rapor_panel.visible = false
	onay_panel.visible = true


func _onay_iptal() -> void:
	modal = ""
	dimmer.visible = false
	onay_panel.visible = false


func _onay_evet() -> void:
	modal = ""
	dimmer.visible = false
	onay_panel.visible = false
	if faz == Faz.ACIK and not kapanis:
		kapanis = true
		kapanis_sn = 0.0
		bilgi("Tezgah kapanıyor, kalan müşterileri bitir.")


func _tum_bardaklari_topla() -> void:
	if mevcut != null:
		kirli += int(mevcut["verilen"])
		mevcut["verilen"] = 0
	for e in calisan_isleri:
		if e["gorev"] == "servis":
			_calisan_gorev_bitir(e)
		elif e["gorev"] == "yika":
			e["gorev"] = ""
	_bardagi_sifirla()


func _gun_bitir() -> void:
	_tum_bardaklari_topla()
	gun_giden += kuyruk.size()
	kuyruk.clear()
	mevcut = null
	tezgah = Tezgah.BOS
	musteri.visible = false
	balon.visible = false
	sonuc_lbl.text = ""
	yikaniyor = false
	yika_ilerleme = 0.0
	faz = Faz.GUN_SONU

	gun_gider_maas = maas_toplam()
	_gider_ekle(KIRA + FATURA + gun_gider_maas)      # sabit giderler gün sonunda ödenir
	_rapor_doldur()
	_kaydet()
	if ekranda:
		_rapor_ac()


func _rapor_doldur() -> void:
	var gelir_toplam := gun_bahsis
	var sira := ["acik", "orta", "demli"]
	for i in range(3):
		var k: String = sira[i]
		gelir_toplam += float(gun_gelir[k])
		rapor_gelir[i][0].text = "%s  (%d bardak)" % [TUR_ADI[k], int(gun_adet[k])]
		rapor_gelir[i][1].text = _isaretli(float(gun_gelir[k]))
	rapor_gelir[3][0].text = "Bahşiş"
	rapor_gelir[3][1].text = _isaretli(gun_bahsis)
	rapor_gelir[4][0].text = "Toplam gelir"
	rapor_gelir[4][1].text = _isaretli(gelir_toplam)

	var gider := [
		["Çay stoğu alımı", gun_gider_cay], ["Bardak alımı", gun_gider_bardak],
		["Mağaza yatırımı", gun_yatirim], ["Kira", KIRA], ["Elektrik ve su", FATURA],
		["Maaşlar", gun_gider_maas], ["Taşma / beklenmedik", gun_tasma],
	]
	var gider_toplam := 0.0
	for i in range(7):
		var tutar := float(gider[i][1])
		gider_toplam += tutar
		rapor_gider[i][0].text = gider[i][0]
		rapor_gider[i][1].text = _isaretli(-tutar) if tutar > 0.0 else "0 TL"
	rapor_gider[7][0].text = "Toplam gider"
	rapor_gider[7][1].text = _isaretli(-gider_toplam)

	var net := gelir_toplam - gider_toplam
	rapor_net[0].text = "NET KÂR" if net >= 0.0 else "NET ZARAR"
	rapor_net[1].text = _isaretli(net)
	var net_renk := UI.YESIL if net >= 0.0 else UI.KIRMIZI
	rapor_net[0].add_theme_color_override("font_color", net_renk)
	rapor_net[1].add_theme_color_override("font_color", net_renk)
	rapor_kasa.text = "Kasa: %s" % _para_metni(para)
	var memnun: int = int(gun_adet["acik"]) + int(gun_adet["orta"]) + int(gun_adet["demli"])
	rapor_stat.text = "Satılan: %d bardak (çalışanlar: %d) · Reddedilen: %d\nSabırsızlanıp giden: %d · Sıra dolu yüzünden kaçan: %d\nKalan: %d çay · %d temiz · %d kirli bardak" % [memnun, gun_calisan_satis, gun_red, gun_giden, gun_kacan, cay_stok, temiz, kirli]
	rapor_baslik.text = "GÜN %d SONU" % gun
	if dunya != null:
		dunya.rekor("en_iyi_gun", net)
		dunya.rekor("en_cok_satis", float(memnun))
		dunya.rekorlar["toplam_musteri"] = float(dunya.rekorlar.get("toplam_musteri", 0.0)) + float(memnun)


func _rapor_ac() -> void:
	modal = "rapor"
	dimmer.visible = true
	depo_panel.visible = false
	onay_panel.visible = false
	rapor_panel.visible = true


func _sonraki_gun() -> void:
	gun += 1
	zaman = 0.0
	kapanis = false
	kapanis_sn = 0.0
	gun_yatirim = yatirim_gunsonu
	yatirim_gunsonu = 0.0
	gun_basi_para = para + gun_yatirim
	gun_gelir = {"acik": 0.0, "orta": 0.0, "demli": 0.0}
	gun_adet = {"acik": 0, "orta": 0, "demli": 0}
	gun_bahsis = 0.0
	gun_tasma = 0.0
	gun_gider_cay = 0.0
	gun_gider_bardak = 0.0
	gun_gider_maas = 0.0
	gun_red = 0
	gun_giden = 0
	gun_kacan = 0
	gun_calisan_satis = 0
	faz = Faz.HAZIRLIK
	bg.gun_orani = 0.0
	_bardagi_sifirla()
	if ana != null:
		ana.gun_gecti("cay")
		_olay_uygula(ana.olay_cek("cay"))
	_calisanlari_kur()
	bilgi("Yeni gün! Stokları kontrol et.")
	_depo_ac(true)
	_kaydet()


func _olay_uygula(o: Dictionary) -> void:
	olay = o
	if o.is_empty():
		return
	var e: Dictionary = o["etki"]
	if e.has("bardak_kayip"):
		temiz = maxi(0, temiz - int(e["bardak_kayip"]))
	if e.has("para_kayip"):
		var kayip := minf(float(e["para_kayip"]), maxf(para, 0.0))
		_gider_ekle(kayip)
		gun_tasma += kayip
	if e.has("para_kazanc"):
		_gelir_ekle(float(e["para_kazanc"]))
		gun_bahsis += float(e["para_kazanc"])


# =====================================================================
#  MAĞAZA
# =====================================================================
func magaza_sekmeleri() -> Array:
	return [["demlik", "DEMLİK"], ["dukkan", "DÜKKAN"], ["calisan", "ÇALIŞAN"]]


func yuk_liste() -> Array:
	return VERI.YUKSELTMELER


func yuk_etki_metni(y: Dictionary) -> String:
	if float(y["talep"]) > 0.0:
		return "+%%%d müşteri" % int(round(float(y["talep"]) * 100.0))
	return "Yıkama hızı ×%s" % str(y["yikama"])


func yuk_gerek(y: Dictionary) -> String:
	if y["id"] == "makine" and not yukseltmeler.has("sunger"):
		return "(önce süngerler)"
	return ""


func magaza_bilgi_dukkan() -> String:
	return "Toplam müşteri artışı: %%%d · Yıkama hızı: ×%s" % [int(round(talep_bonusu() * 100.0)), str(yikama_carpan())]


func calisan_sure_metni(c: Dictionary) -> String:
	return "bardak başı %s sn" % str(c["sure"])


func ise_alim_bedeli(c: Dictionary) -> float:
	return float(c["ise_alim"])


func _magaza_ac(donus: String) -> void:
	magaza_acik = true
	magaza_donus = donus
	magaza.ac("demlik")


func _magaza_kapat() -> void:
	magaza.visible = false
	magaza_acik = false
	_kaydet()


func demlik_satin_al(i: int) -> bool:
	if i != demlik_tier + 1 or i >= VERI.DEMLIKLER.size():
		return false
	var f := float(VERI.DEMLIKLER[i]["fiyat"])
	if para < f:
		return false
	_yatirim_harca(f)
	demlik_tier = i
	demlik_u = minf(demlik_u, kap())
	_kaydet()
	return true


func yukseltme_al(id: String) -> bool:
	var y: Dictionary = VERI.yukseltme(id)
	if y.is_empty() or yukseltmeler.has(id) or para < float(y["fiyat"]):
		return false
	if id == "makine" and not yukseltmeler.has("sunger"):
		return false
	_yatirim_harca(float(y["fiyat"]))
	yukseltmeler[id] = true
	_kaydet()
	return true


func calisan_al(id: String) -> bool:
	var c: Dictionary = VERI.calisan(id)
	if c.is_empty() or calisan_sayisi() >= VERI.MAX_CALISAN or para < ise_alim_bedeli(c):
		return false
	_yatirim_harca(ise_alim_bedeli(c))
	calisan[id] = int(calisan[id]) + 1
	_calisanlari_kur()
	_kaydet()
	return true


func calisan_cikar(id: String) -> bool:
	if int(calisan[id]) <= 0:
		return false
	calisan[id] = int(calisan[id]) - 1
	_calisanlari_kur()
	_kaydet()
	return true


# =====================================================================
#  GEZİNME (ANA SAYFA <-> DÜKKAN)
# =====================================================================
func _dukkana_gir() -> void:
	ekranda = true
	oyun.visible = true
	alma_gecikme = 0.0
	_musteri_gorsel_yenile()
	_sekme_uygula()
	if not magaza_acik and modal == "":
		if faz == Faz.HAZIRLIK:
			_depo_ac(true)
		elif faz == Faz.GUN_SONU:
			_rapor_ac()
	_guncelle()


func _ana_sayfaya_don() -> void:
	dokuyor = ""
	yikaniyor = false
	yika_ilerleme = 0.0
	_mevcut_kuyruga_don()
	ekranda = false
	oyun.visible = false
	_kaydet()
	if ana != null:
		ana.hub_goster()


# =====================================================================
#  KAYIT
# =====================================================================
func _kaydet() -> void:
	if not kayit_aktif:
		return
	var d := {
		"surum": 4, "gun": gun, "zaman": zaman, "faz": faz, "kapanis": kapanis,
		"olay": olay.get("id", ""),
		"cay_stok": cay_stok, "temiz": temiz, "kirli": kirli + _tutulan_bardak(),
		"demlik_tier": demlik_tier, "demlik_u": demlik_u,
		"yukseltmeler": yukseltmeler.keys(), "calisan": calisan, "fiyat": fiyat,
		"gun_basi_para": gun_basi_para, "gun_gelir": gun_gelir, "gun_adet": gun_adet,
		"gun_bahsis": gun_bahsis, "gun_tasma": gun_tasma, "gun_gider_cay": gun_gider_cay,
		"gun_gider_bardak": gun_gider_bardak, "gun_gider_maas": gun_gider_maas,
		"gun_yatirim": gun_yatirim, "yatirim_gunsonu": yatirim_gunsonu,
		"gun_red": gun_red, "gun_giden": gun_giden, "gun_kacan": gun_kacan,
		"gun_calisan_satis": gun_calisan_satis, "toplam_memnun": toplam_memnun,
	}
	var f := FileAccess.open(KAYIT_YOLU, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))
		f.close()


func _yukle() -> void:
	if not FileAccess.file_exists(KAYIT_YOLU):
		return
	var f := FileAccess.open(KAYIT_YOLU, FileAccess.READ)
	if not f:
		return
	var d = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(d) != TYPE_DICTIONARY:
		return
	gun = int(d.get("gun", 1))
	zaman = float(d.get("zaman", 0.0))
	faz = int(d.get("faz", Faz.HAZIRLIK))
	kapanis = bool(d.get("kapanis", false))
	olay = OlaylarS.bul(str(d.get("olay", "")))
	cay_stok = int(d.get("cay_stok", BASLANGIC_CAY))
	temiz = int(d.get("temiz", BASLANGIC_BARDAK))
	kirli = int(d.get("kirli", 0))
	demlik_tier = clampi(int(d.get("demlik_tier", 0)), 0, VERI.DEMLIKLER.size() - 1)
	demlik_u = minf(float(d.get("demlik_u", kap())), kap())
	yukseltmeler.clear()
	for id in d.get("yukseltmeler", []):
		yukseltmeler[str(id)] = true
	var cal: Dictionary = d.get("calisan", {})
	for id in ["cirak", "usta", "kidemli"]:
		calisan[id] = int(cal.get(id, 0))
	var fy: Dictionary = d.get("fiyat", {})
	for id in ["acik", "orta", "demli"]:
		fiyat[id] = int(fy.get(id, fiyat[id]))
	gun_basi_para = float(d.get("gun_basi_para", 0.0))
	var gg: Dictionary = d.get("gun_gelir", {})
	var ga: Dictionary = d.get("gun_adet", {})
	for id in ["acik", "orta", "demli"]:
		gun_gelir[id] = float(gg.get(id, 0.0))
		gun_adet[id] = int(ga.get(id, 0))
	gun_bahsis = float(d.get("gun_bahsis", 0.0))
	gun_tasma = float(d.get("gun_tasma", 0.0))
	gun_gider_cay = float(d.get("gun_gider_cay", 0.0))
	gun_gider_bardak = float(d.get("gun_gider_bardak", 0.0))
	gun_gider_maas = float(d.get("gun_gider_maas", 0.0))
	gun_yatirim = float(d.get("gun_yatirim", 0.0))
	yatirim_gunsonu = float(d.get("yatirim_gunsonu", 0.0))
	gun_red = int(d.get("gun_red", 0))
	gun_giden = int(d.get("gun_giden", 0))
	gun_kacan = int(d.get("gun_kacan", 0))
	gun_calisan_satis = int(d.get("gun_calisan_satis", 0))
	toplam_memnun = int(d.get("toplam_memnun", 0))
	tezgah = Tezgah.BOS
	kuyruk.clear()
	mevcut = null
	varis_sayac = 2.0
	if faz == Faz.GUN_SONU:
		_rapor_doldur()


# v0.7: ana sayfa için bugünkü ciro
func bugun_gelir() -> float:
	var t := gun_bahsis
	for k in gun_gelir.keys():
		t += float(gun_gelir[k])
	return t
