extends Control
## S.B Manav: tartı ile satış, hal alımı, bozulma, çalışanlar, olaylar.
## ana.gd tarafından yönetilir.

const UI := preload("res://scripts/ui.gd")
const VERI := preload("res://scripts/veri.gd")
const MVERI := preload("res://scripts/mveri.gd")
const OlaylarS := preload("res://scripts/olaylar.gd")
const ArkaplanS := preload("res://scripts/arkaplan.gd")
const MusteriS := preload("res://scripts/musteri.gd")
const BalonS := preload("res://scripts/balon.gd")
const RafS := preload("res://scripts/raf.gd")
const TartiS := preload("res://scripts/tarti.gd")
const PersonelS := preload("res://scripts/personel.gd")
const MagazaS := preload("res://scripts/magaza.gd")

const KAYIT_YOLU := "user://sb_manav.json"
const ALTIN := Color(0.91, 0.69, 0.29)

const GUN_SURESI := 210.0
const ACILIS_SAATI := 8.0
const KAPANIS_SAATI := 20.0
const KAPANIS_TOLERANS := 15.0
const KIRA := 150.0
const FATURA := 50.0
const KUYRUK_MAX := 4
const BASLANGIC_KG := 12.0
const KAPASITE := 40.0
const MIN_URUN_KG := 5.0
const MIN_URUN_SAYI := 3
const SABIR_BASLANGIC := 55.0
const SABIR_MIN := 34.0
const MAKS_TARTI := 5.0
const ALIM_PAKET_1 := 10.0
const ALIM_PAKET_2 := 25.0

enum Faz { HAZIRLIK, ACIK, GUN_SONU }
enum Tezgah { BOS, SERVIS, SONUC }

const MUTLU_SOZ := ["Tam tartı, eline sağlık!", "Hesap kitap tamam!", "Taze mallar, sağ ol!", "Şahane ürünler!"]

# ---------- durum ----------
var ana = null
var dunya = null
var kayit_aktif: bool = true
var olay: Dictionary = {}

var para: float:
	get:
		return dunya.para
	set(v):
		dunya.para = v

var ekranda: bool = false
var faz: int = Faz.HAZIRLIK
var tezgah: int = Tezgah.BOS
var modal: String = ""
var magaza_acik: bool = false
var magaza_donus: String = ""
var depo_sekme: String = "hal"
var depo_sabah: bool = true

var gun: int = 1
var zaman: float = 0.0
var kapanis: bool = false
var kapanis_sn: float = 0.0

var stok := {}
var taze := {}
var fiyat := {}
var hal := {}
var yukseltmeler := {}
var calisan := {"cirak": 0, "usta": 0, "kidemli": 0}
var calisan_isleri: Array = []

var kuyruk: Array = []
var mevcut = null
var varis_sayac: float = 1.0
var alma_gecikme: float = 0.0
var bekleme: float = 0.0
var hal_sn: float = 0.0
var sonuc_sn: float = 0.0
var kayit_sn: float = 0.0

# terazi
var secili: String = "domates"
var agirlik: float = 0.0
var tutma: String = ""
var tutma_sn: float = 0.0

# gün istatistikleri
var gun_basi_para: float = 0.0
var gun_gelir := {}
var gun_kg := {}
var gun_gider_hal: float = 0.0
var gun_gider_maas: float = 0.0
var gun_yatirim: float = 0.0
var yatirim_gunsonu: float = 0.0
var gun_beklenmedik: float = 0.0
var gun_ekstra_gelir: float = 0.0
var gun_atlanan: int = 0
var gun_giden: int = 0
var gun_kacan: int = 0
var gun_calisan_kg: float = 0.0
var gun_curuk_kg: float = 0.0
var gun_curuk_deger: float = 0.0
var gun_red: int = 0

# ---------- arayüz ----------
var oyun: Control
var magaza: Control
var bg: Control
var para_lbl: Label
var gun_lbl: Label
var saat_lbl: Label
var saat_bar: Control
var liste_lbl: Label
var sonuc_lbl: Label
var bilgi_lbl: Label
var sira_lbl: Label
var sabir_bar: Control
var ana_btn: Button
var kapat_btn: Button
var hal_btn: Button
var koy_btn: Button
var al_btn: Button
var ver_btn: Button
var atla_btn: Button
var raf: Control
var tarti: Control
var musteri: Control
var balon: Control
var personel: Control
var musteri_tween: Tween
var urun_btnlar := {}

var dimmer: Control
var depo_panel: Panel
var depo_baslik: Label
var depo_kasa: Label
var hal_kap: Control
var fiyat_kap: Control
var hal_satir := {}
var fiyat_satir := {}
var depo_sekme_btn := {}
var talep_lbl: Label
var talep_bar: Control
var olay_lbl: Label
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
	for u in MVERI.URUNLER:
		var id: String = u["id"]
		stok[id] = 0.0
		taze[id] = 1.0
		fiyat[id] = int(u["ref"])
		hal[id] = float(u["hal"])
		gun_gelir[id] = 0.0
		gun_kg[id] = 0.0
	_arayuz_kur()
	_calisanlari_kur()
	if kayit_aktif:
		_yukle()
	_calisanlari_kur()
	_hal_fiyatlari_belirle()
	oyun.visible = false
	bilgi("Hoş geldin manav!")
	_guncelle()


func kurulus() -> void:
	# dükkan ilk kurulduğunda başlangıç stoğu
	for u in MVERI.URUNLER:
		stok[u["id"]] = BASLANGIC_KG
		taze[u["id"]] = 1.0
	_hal_fiyatlari_belirle()


# =====================================================================
#  ARAYÜZ
# =====================================================================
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
	bg.tema = 1
	bg.size = Vector2(720, 1280)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alt.add_child(bg)

	ana_btn = UI.buton(alt, "◀ ANA\nMENÜ", Rect2(12, 12, 168, 76), Color(0.45, 0.30, 0.18), 22)
	ana_btn.pressed.connect(_ana_sayfaya_don)
	UI.panel(alt, Rect2(186, 14, 140, 72), Color(0.07, 0.04, 0.03), ALTIN)
	UI.panel(alt, Rect2(192, 36, 26, 26), Color(0.96, 0.76, 0.25), Color(0.70, 0.48, 0.10), 13)
	para_lbl = UI.etiket(alt, "150 TL", 22, UI.GOLD, Rect2(220, 14, 104, 72), HORIZONTAL_ALIGNMENT_LEFT)
	UI.panel(alt, Rect2(332, 14, 148, 72), Color(0.07, 0.04, 0.03), ALTIN)
	gun_lbl = UI.etiket(alt, "GÜN 1", 16, Color(0.80, 0.72, 0.60), Rect2(332, 17, 148, 22))
	saat_lbl = UI.etiket(alt, "08:00", 32, UI.GOLD, Rect2(332, 34, 148, 38))
	saat_bar = UI.bar(alt, Rect2(344, 72, 124, 7), Color(0.55, 0.85, 0.35))
	hal_btn = UI.buton(alt, "HAL\nalım · fiyat", Rect2(486, 14, 218, 72), Color(0.30, 0.50, 0.30), 21)
	hal_btn.pressed.connect(_on_depo_btn)
	kapat_btn = UI.buton(alt, "KAPAT", Rect2(630, 208, 76, 56), Color(0.55, 0.20, 0.18), 17)
	kapat_btn.pressed.connect(_onay_ac)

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
	liste_lbl = UI.etiket(balon, "", 19, Color(0.25, 0.12, 0.06), Rect2(40, 4, 368, 92), HORIZONTAL_ALIGNMENT_LEFT)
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

	raf = RafS.new()
	raf.position = Vector2(20, 600)
	raf.size = Vector2(432, 354)
	raf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alt.add_child(raf)
	for i in range(MVERI.URUNLER.size()):
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		var p: Vector2 = raf.konum(i)
		b.position = raf.position + p
		b.size = Vector2(RafS.KUTU_W, RafS.KUTU_H)
		b.pressed.connect(_on_urun_sec.bind(MVERI.URUNLER[i]["id"]))
		alt.add_child(b)
		urun_btnlar[MVERI.URUNLER[i]["id"]] = b
	tarti = TartiS.new()
	tarti.position = Vector2(462, 600)
	tarti.size = Vector2(243, 354)
	tarti.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alt.add_child(tarti)

	bilgi_lbl = UI.etiket(alt, "", 22, Color(0.99, 0.93, 0.80), Rect2(30, 954, 660, 44))
	koy_btn = UI.buton(alt, "KOY\nbasılı tut", Rect2(25, 1030, 338, 116), Color(0.25, 0.55, 0.28), 32)
	al_btn = UI.buton(alt, "AL\nbasılı tut", Rect2(377, 1030, 318, 116), Color(0.70, 0.40, 0.15), 32)
	ver_btn = UI.buton(alt, "VER", Rect2(25, 1158, 455, 98), Color(0.25, 0.62, 0.30), 40)
	atla_btn = UI.buton(alt, "ATLA", Rect2(492, 1158, 203, 98), Color(0.50, 0.42, 0.44), 28)
	koy_btn.button_down.connect(_on_tut_basla.bind("koy"))
	al_btn.button_down.connect(_on_tut_basla.bind("al"))
	koy_btn.button_up.connect(_birak)
	al_btn.button_up.connect(_birak)
	ver_btn.pressed.connect(_on_ver)
	atla_btn.pressed.connect(_on_atla)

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

	depo_panel = UI.panel(dimmer, Rect2(40, 100, 640, 860), Color(0.13, 0.08, 0.06), UI.GOLD, 28)
	depo_baslik = UI.etiket(depo_panel, "", 32, UI.GOLD, Rect2(196, 12, 336, 48))
	var dana := UI.buton(depo_panel, "◀ ANA MENÜ", Rect2(14, 10, 174, 54), Color(0.45, 0.30, 0.18), 19)
	dana.pressed.connect(_ana_sayfaya_don)
	depo_magaza_btn = UI.buton(depo_panel, "MAĞAZA", Rect2(540, 14, 86, 44), Color(0.55, 0.33, 0.18), 14)
	depo_magaza_btn.pressed.connect(_magaza_ac.bind("depo"))
	depo_kasa = UI.etiket(depo_panel, "", 26, UI.KREM, Rect2(10, 62, 620, 36))
	for t in [["hal", "HAL (ALIM)", 20.0], ["fiyat", "FİYAT", 320.0]]:
		var b := UI.buton(depo_panel, t[1], Rect2(t[2], 102, 300, 46), Color(0.30, 0.22, 0.16), 22)
		b.pressed.connect(_depo_sekme_sec.bind(t[0]))
		depo_sekme_btn[t[0]] = b

	hal_kap = Control.new()
	hal_kap.position = Vector2(0, 158)
	hal_kap.size = Vector2(640, 400)
	hal_kap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	depo_panel.add_child(hal_kap)
	fiyat_kap = Control.new()
	fiyat_kap.position = Vector2(0, 158)
	fiyat_kap.size = Vector2(640, 400)
	fiyat_kap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	depo_panel.add_child(fiyat_kap)
	var y := 0.0
	for u in MVERI.URUNLER:
		var id: String = u["id"]
		var k := UI.panel(hal_kap, Rect2(20, y, 600, 58), Color(0.20, 0.12, 0.08, 0.95), Color(0.55, 0.38, 0.20), 14)
		UI.etiket(k, u["ad"], 19, UI.GOLD, Rect2(12, 2, 150, 28), HORIZONTAL_ALIGNMENT_LEFT)
		var info := UI.etiket(k, "", 14, Color(0.85, 0.78, 0.66), Rect2(12, 28, 230, 26), HORIZONTAL_ALIGNMENT_LEFT)
		var half := UI.etiket(k, "", 15, UI.SARI, Rect2(160, 2, 150, 28), HORIZONTAL_ALIGNMENT_LEFT)
		var b1 := UI.buton(k, "", Rect2(326, 6, 126, 46), Color(0.30, 0.55, 0.30), 15)
		var b2 := UI.buton(k, "", Rect2(462, 6, 126, 46), Color(0.30, 0.45, 0.65), 15)
		b1.pressed.connect(_on_hal_al.bind(id, ALIM_PAKET_1))
		b2.pressed.connect(_on_hal_al.bind(id, ALIM_PAKET_2))
		hal_satir[id] = {"info": info, "hal": half, "b1": b1, "b2": b2}
		y += 64.0
	y = 0.0
	for u in MVERI.URUNLER:
		var id2: String = u["id"]
		var k2 := UI.panel(fiyat_kap, Rect2(20, y, 600, 48), Color(0.20, 0.12, 0.08, 0.95), Color(0.55, 0.38, 0.20), 14)
		UI.etiket(k2, u["ad"], 19, UI.GOLD, Rect2(12, 4, 130, 40), HORIZONTAL_ALIGNMENT_LEFT)
		var ip := UI.etiket(k2, "", 14, Color(0.85, 0.78, 0.66), Rect2(140, 4, 190, 40), HORIZONTAL_ALIGNMENT_LEFT)
		var eksi := UI.buton(k2, "-", Rect2(340, 3, 60, 42), Color(0.55, 0.30, 0.22), 30)
		var dg := UI.etiket(k2, "", 24, Color.WHITE, Rect2(404, 3, 110, 42))
		var arti := UI.buton(k2, "+", Rect2(518, 3, 60, 42), Color(0.30, 0.55, 0.30), 30)
		eksi.pressed.connect(_on_fiyat.bind(id2, -1))
		arti.pressed.connect(_on_fiyat.bind(id2, 1))
		fiyat_satir[id2] = {"deger": dg, "ipucu": ip}
		y += 54.0
	var tk := UI.panel(fiyat_kap, Rect2(20, 328, 600, 68), Color(0.12, 0.08, 0.06, 0.95), Color(0.55, 0.38, 0.20), 14)
	UI.etiket(tk, "MÜŞTERİ AKIŞI", 17, UI.SARI, Rect2(14, 2, 240, 26), HORIZONTAL_ALIGNMENT_LEFT)
	talep_lbl = UI.etiket(tk, "", 22, Color.WHITE, Rect2(300, 2, 284, 28), HORIZONTAL_ALIGNMENT_RIGHT)
	talep_bar = UI.bar(tk, Rect2(14, 34, 572, 12), Color(0.4, 0.8, 0.4))
	UI.etiket(tk, "Pahalı fiyat müşteriyi azaltır.", 14, Color(0.85, 0.78, 0.66), Rect2(14, 46, 572, 20), HORIZONTAL_ALIGNMENT_LEFT)

	olay_lbl = UI.etiket(depo_panel, "", 19, UI.SARI, Rect2(20, 566, 600, 54))
	depo_uyari = UI.etiket(depo_panel, "", 21, UI.SARI, Rect2(20, 622, 600, 50))
	depo_mesaj = UI.etiket(depo_panel, "", 18, Color(0.85, 0.78, 0.66), Rect2(20, 674, 600, 36))
	depo_ana_btn = UI.buton(depo_panel, "DÜKKANI AÇ", Rect2(130, 724, 380, 88), Color(0.78, 0.22, 0.16), 36)
	depo_ana_btn.pressed.connect(_on_depo_ana)

	rapor_panel = UI.panel(dimmer, Rect2(30, 80, 660, 1030), Color(0.13, 0.08, 0.06), UI.GOLD, 28)
	rapor_baslik = UI.etiket(rapor_panel, "", 40, UI.GOLD, Rect2(196, 12, 380, 54))
	var rana := UI.buton(rapor_panel, "◀ ANA MENÜ", Rect2(14, 10, 174, 58), Color(0.45, 0.30, 0.18), 19)
	rana.pressed.connect(_ana_sayfaya_don)
	UI.etiket(rapor_panel, "Dükkan kapandı", 20, Color(0.80, 0.72, 0.60), Rect2(10, 64, 640, 28))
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

	onay_panel = UI.panel(dimmer, Rect2(90, 470, 540, 300), Color(0.13, 0.08, 0.06), UI.GOLD, 28)
	UI.etiket(onay_panel, "Dükkanı kapatalım mı?", 34, UI.GOLD, Rect2(10, 22, 520, 50))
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


# =====================================================================
#  HESAPLAR
# =====================================================================
func olay_etki(anahtar: String, varsayilan = null):
	if olay.is_empty():
		return varsayilan
	return (olay["etki"] as Dictionary).get(anahtar, varsayilan)


func kapasite() -> float:
	return KAPASITE + (20.0 if yukseltmeler.has("raf") else 0.0)


func tol() -> float:
	return 0.30 if yukseltmeler.has("terazi") else 0.15


func calisan_sayisi() -> int:
	return int(calisan["cirak"]) + int(calisan["usta"]) + int(calisan["kidemli"])


func maas_toplam() -> float:
	var t := 0.0
	for id in calisan.keys():
		t += float(calisan[id]) * VERI.maas(id)
	return t


func talep_bonusu() -> float:
	var b := 0.0
	for y in MVERI.YUKSELTMELER:
		if yukseltmeler.has(y["id"]):
			b += float(y["talep"])
	if dunya != null:
		b += dunya.cark_talep()
	b += preload("res://scripts/sezon.gd").bonus("manav")
	return b


func bozulma_carpan() -> float:
	return (0.5 if yukseltmeler.has("soguk") else 1.0) * float(olay_etki("bozulma", 1.0))


func rakip_carpan() -> float:
	return dunya.rakip_etkisi("manav") if dunya != null else 1.0


func fiyat_talebi() -> float:
	var r := 0.0
	for u in MVERI.URUNLER:
		r += float(fiyat[u["id"]]) / float(u["ref"])
	r /= float(MVERI.URUNLER.size())
	return clampf(1.7 - 0.7 * r, 0.35, 1.3)


func talep() -> float:
	return fiyat_talebi() * (1.0 + talep_bonusu()) * float(olay_etki("talep", 1.0)) * rakip_carpan()


func taze_carpan(id: String) -> float:
	return clampf(0.6 + float(taze[id]) * 0.5, 0.6, 1.0)


func _hal_fiyatlari_belirle() -> void:
	var alis := float(olay_etki("alis", 1.0))
	for u in MVERI.URUNLER:
		hal[u["id"]] = roundf(float(u["hal"]) * randf_range(0.85, 1.2) * alis * 2.0) / 2.0


func stok_degeri() -> float:
	var v := 0.0
	for u in MVERI.URUNLER:
		v += float(stok[u["id"]]) * float(u["hal"]) * float(taze[u["id"]])
	for y in MVERI.YUKSELTMELER:
		if yukseltmeler.has(y["id"]):
			v += float(y["fiyat"]) * 0.5
	return v


func saat_metni() -> String:
	var h := ACILIS_SAATI + (KAPANIS_SAATI - ACILIS_SAATI) * clampf(zaman / GUN_SURESI, 0.0, 1.0)
	var hh := int(h)
	var mm := int((h - hh) * 60.0 / 5.0) * 5
	return "%02d:%02d" % [hh, mm]


func _para_metni(x: float) -> String:
	return "%d TL" % int(round(x)) if x >= 0.0 else "-%d TL" % int(round(-x))


func _isaretli(x: float) -> String:
	return "+%d TL" % int(round(x)) if x >= 0.0 else "-%d TL" % int(round(-x))


func _gelir_ekle(t: float) -> void:
	dunya.gelir(t)


func _gider_ekle(t: float) -> void:
	dunya.gider(t)


func _yatirim_harca(t: float) -> void:
	_gider_ekle(t)
	if faz == Faz.GUN_SONU:
		yatirim_gunsonu += t
	else:
		gun_yatirim += t


func bilgi(metin: String) -> void:
	if bilgi_lbl:
		bilgi_lbl.text = metin
	if depo_mesaj:
		depo_mesaj.text = metin


func calisan_uyari() -> String:
	if calisan_sayisi() <= 0 or faz != Faz.ACIK:
		return ""
	var t := 0.0
	for u in MVERI.URUNLER:
		t += float(stok[u["id"]])
	if t < 3.0:
		return "Mal bitti!"
	return ""


func hub_durum() -> Array:
	match faz:
		Faz.HAZIRLIK:
			return ["Gün %d · Sabah hazırlığı\nDükkan henüz açılmadı" % gun, UI.SARI]
		Faz.GUN_SONU:
			return ["Gün %d bitti · Rapor seni bekliyor\nMağazaya gidip yükseltme yap" % gun, UI.SARI]
	var s := "Gün %d · %s · %s" % [gun, saat_metni(), "KAPANIYOR" if kapanis else "AÇIK"]
	if calisan_sayisi() > 0:
		var u := calisan_uyari()
		if u != "":
			return [s + "\n" + u, UI.KIRMIZI]
		return [s + "\n%d çalışan işbaşında, para geliyor" % calisan_sayisi(), UI.YESIL]
	return [s + "\nÇalışan yok: sen yokken dükkan durur", UI.SARI]


# =====================================================================
#  ANA DÖNGÜ
# =====================================================================
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and not event.pressed:
		_birak()
	elif event is InputEventScreenTouch and not event.pressed:
		_birak()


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
	if sonuc_sn > 0.0:
		sonuc_sn -= delta
		if sonuc_sn <= 0.0 and tezgah != Tezgah.SONUC:
			sonuc_lbl.text = ""
	if sim_calisir():
		_sim_adim(delta)
	_arka_plan_devam()
	if kayit_aktif:
		kayit_sn += delta
		if kayit_sn >= 15.0:
			kayit_sn = 0.0
			_kaydet()
	_guncelle()


# ekranda değilsek ve çalışan varsa dükkan ertesi güne kendiliğinden geçer
func _arka_plan_devam() -> void:
	if ekranda or calisan_sayisi() <= 0 or (dunya != null and not dunya.manav_acik):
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
		bilgi("Saat 20:00. Dükkan kapanıyor, kalan müşterileri bitir.")
	if kapanis:
		kapanis_sn += delta
	else:
		varis_sayac -= delta
		if varis_sayac <= 0.0:
			_musteri_gelsin()
			varis_sayac = randf_range(5.0, 9.0) / maxf(0.2, talep())
	var i := kuyruk.size() - 1
	while i >= 0:
		kuyruk[i]["sabir"] -= delta
		if kuyruk[i]["sabir"] <= 0.0:
			kuyruk.remove_at(i)
			gun_giden += 1
		i -= 1
	_tezgah_adim(delta)
	_calisan_adim(delta)
	if kapanis:
		var is_var := false
		for e in calisan_isleri:
			if e["gorev"] == "satis":
				is_var = true
		if (mevcut == null and kuyruk.is_empty() and not is_var) or kapanis_sn > KAPANIS_TOLERANS:
			_gun_bitir()


# =====================================================================
#  MÜŞTERİLER
# =====================================================================
func _musteri_uret() -> Dictionary:
	var r := randf()
	var n := 1 if r < 0.5 else (2 if r < 0.85 else 3)
	var ids: Array = []
	for u in MVERI.URUNLER:
		ids.append(u["id"])
	ids.shuffle()
	var satirlar: Array = []
	for k in range(n):
		satirlar.append({"urun": ids[k], "kg": float((MVERI.KG_SECENEK as Array).pick_random()), "bitti": false, "atlandi": false})
	var baz := maxf(SABIR_MIN, SABIR_BASLANGIC - 2.0 * (gun - 1))
	var smax := baz * (0.8 + 0.4 * n)
	return {"satirlar": satirlar, "sabir": smax, "sabir_max": smax, "toplam": 0.0, "gorunum": musteri.gorunum_uret()}


func _musteri_gelsin() -> void:
	var kmax := KUYRUK_MAX + (2 if yukseltmeler.has("vitrin") else 0)
	if kuyruk.size() >= kmax:
		gun_kacan += 1
		return
	kuyruk.append(_musteri_uret())


func _satir_i(c: Dictionary) -> int:
	var l: Array = c["satirlar"]
	for i in range(l.size()):
		if not l[i]["bitti"]:
			return i
	return -1


func _liste_metni(c: Dictionary) -> String:
	var cur := _satir_i(c)
	var m := ""
	var l: Array = c["satirlar"]
	for i in range(l.size()):
		var s: Dictionary = l[i]
		var ad: String = MVERI.urun(s["urun"])["ad"]
		var on := ">> " if i == cur else "     "
		var son := ""
		if s["atlandi"]:
			son = "  (yok)"
		elif s["bitti"]:
			son = "  (tamam)"
		m += "%s%.1f kg %s%s" % [on, float(s["kg"]), ad, son]
		if i < l.size() - 1:
			m += "\n"
	return m


func _musteri_al() -> void:
	mevcut = kuyruk.pop_front()
	tezgah = Tezgah.SERVIS
	_tarti_sifirla()
	sonuc_lbl.text = ""
	_oto_sec()
	_musteri_goster(true)
	bilgi("İstenen ürüne KOY'a basılı tut, yeşil aralıkta bırak, VER!")


func _oto_sec() -> void:
	if mevcut == null:
		return
	var i := _satir_i(mevcut)
	if i >= 0:
		secili = mevcut["satirlar"][i]["urun"]


func _musteri_goster(animasyon: bool) -> void:
	var c: Dictionary = mevcut
	musteri.gorunum_uygula(c["gorunum"])
	liste_lbl.text = _liste_metni(c)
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
			_tarti_isle(delta)
		if mevcut["sabir"] <= 0.0:
			_musteri_sabirsiz()
	elif tezgah == Tezgah.SONUC:
		bekleme -= delta
		if bekleme <= 0.0:
			_musteri_cikar()


func _musteri_cikar() -> void:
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
	_tarti_sifirla()
	gun_giden += 1
	musteri.hal = MusteriS.Hal.KIZGIN
	_sonuc_goster("Müşteri sabırsızlandı ve gitti...", Color(1.0, 0.55, 0.45))
	bilgi("Biraz daha çabuk ol!")
	tezgah = Tezgah.SONUC
	bekleme = 1.0


func _mevcut_kuyruga_don() -> void:
	if mevcut == null:
		return
	_tarti_sifirla()
	if tezgah == Tezgah.SERVIS and _satir_i(mevcut) >= 0:
		kuyruk.push_front(mevcut)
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
#  TARTI
# =====================================================================
func _tarti_sifirla() -> void:
	if agirlik > 0.0:
		stok[secili] = float(stok[secili]) + agirlik
	agirlik = 0.0
	tutma = ""
	tutma_sn = 0.0


func _tarti_isle(delta: float) -> void:
	if tutma == "":
		return
	tutma_sn += delta
	var hiz := 0.3 + minf(1.6, tutma_sn * 1.4)
	if tutma == "koy":
		var eldeki := float(stok[secili])
		var ekle := minf(hiz * delta, eldeki)
		ekle = minf(ekle, MAKS_TARTI - agirlik)
		stok[secili] = eldeki - ekle
		agirlik += ekle
		if eldeki <= 0.0005:
			tutma = ""
			bilgi("Kasa bitti! HAL'den mal almalısın.")
	else:
		var al := minf(hiz * delta, agirlik)
		agirlik -= al
		stok[secili] = float(stok[secili]) + al


func _on_urun_sec(id: String) -> void:
	if not (ekranda and modal == "" and not magaza_acik):
		return
	if tezgah == Tezgah.SERVIS and id != secili:
		_tarti_sifirla()
	secili = id


func _on_tut_basla(tur: String) -> void:
	if not (ekranda and modal == "" and not magaza_acik):
		return
	if tezgah != Tezgah.SERVIS or mevcut == null or tutma != "":
		return
	tutma = tur
	tutma_sn = 0.0


func _birak() -> void:
	if tutma == "":
		return
	tutma = ""
	tutma_sn = 0.0


func _on_ver() -> void:
	if tezgah != Tezgah.SERVIS or mevcut == null:
		return
	var i := _satir_i(mevcut)
	if i < 0:
		return
	var satir: Dictionary = mevcut["satirlar"][i]
	var ad: String = MVERI.urun(satir["urun"])["ad"]
	if agirlik < 0.05:
		bilgi("Terazi boş! KOY'a basılı tut.")
		return
	if secili != satir["urun"]:
		sonuc_sn = 1.6
		_sonuc_goster("Yanlış ürün!\n%s isteniyor." % ad, Color(1.0, 0.50, 0.42))
		bilgi("Müşteri %s istiyor. Raftan doğru ürünü seç." % ad)
		return
	var hedef := float(satir["kg"])
	if absf(agirlik - hedef) > tol():
		sonuc_sn = 1.6
		if agirlik < hedef:
			_sonuc_goster("Eksik tartı!\n%.1f kg isteniyor." % hedef, Color(1.0, 0.50, 0.42))
		else:
			_sonuc_goster("Fazla koydun!\n%.1f kg isteniyor." % hedef, Color(1.0, 0.50, 0.42))
		bilgi("Yeşil aralığa getir (KOY / AL), sonra VER.")
		return

	var id: String = satir["urun"]
	var tc := taze_carpan(id)
	var tutar := float(fiyat[id]) * agirlik * tc
	_gelir_ekle(tutar)
	gun_gelir[id] += tutar
	gun_kg[id] += agirlik
	satir["bitti"] = true
	mevcut["toplam"] += tutar
	agirlik = 0.0
	var metin: String = MUTLU_SOZ.pick_random()
	metin += "\n+%d TL" % int(round(tutar))
	if tc < 0.98:
		metin += "  (taze değil: %%%d)" % int(round(tc * 100.0))
	_yuzen("+%d TL" % int(round(tutar)), Color(1.0, 0.88, 0.35), Vector2(80, 600))
	if ana != null:
		ana.satis_bildir("manav", 1, tutar, true, Vector2(200, 560))
	if _satir_i(mevcut) < 0:
		musteri.hal = MusteriS.Hal.MUTLU
		_sonuc_goster(metin, Color(0.55, 1.0, 0.55))
		bilgi("Müşteri alışverişini tamamladı.")
		tezgah = Tezgah.SONUC
		bekleme = 0.9
	else:
		_oto_sec()
		sonuc_sn = 1.4
		_sonuc_goster(metin, Color(0.55, 1.0, 0.55))
		bilgi("Sıradaki ürün: %s" % MVERI.urun(secili)["ad"])


func _on_atla() -> void:
	if tezgah != Tezgah.SERVIS or mevcut == null:
		return
	var i := _satir_i(mevcut)
	if i < 0:
		return
	var satir: Dictionary = mevcut["satirlar"][i]
	satir["bitti"] = true
	satir["atlandi"] = true
	_tarti_sifirla()
	gun_atlanan += 1
	musteri.hal = MusteriS.Hal.KIZGIN
	if _satir_i(mevcut) < 0:
		_sonuc_goster("Eksik alışverişle gitti...", Color(1.0, 0.55, 0.45))
		tezgah = Tezgah.SONUC
		bekleme = 0.9
	else:
		hal_sn = 1.0
		_oto_sec()
		sonuc_sn = 1.4
		_sonuc_goster("Bu ürün atlandı.", Color(1.0, 0.7, 0.5))


# =====================================================================
#  ÇALIŞANLAR
# =====================================================================
func _calisanlari_kur() -> void:
	for e in calisan_isleri:
		if e["gorev"] == "satis" and e["is"] != null:
			for s in e["is"]["satirlar"]:
				if not s["bitti"]:
					stok[s["urun"]] = float(stok[s["urun"]]) + float(s["kg"])
	calisan_isleri.clear()
	for id in ["cirak", "usta", "kidemli"]:
		for i in range(int(calisan[id])):
			calisan_isleri.append({"tur": id, "gorev": "", "kalan": 0.0, "toplam": 1.0, "is": null, "izinli": false})
	var yok := int(olay_etki("calisan_yok", 0))
	for k in range(mini(yok, calisan_isleri.size())):
		calisan_isleri[k]["izinli"] = true


# v0.6.1: çalışan varsa Hal'den eksik malı kendisi alır
var tedarik_sn: float = 0.0


func _calisan_tedarik() -> void:
	if calisan_sayisi() <= 0 or bool(olay_etki("alim_yok", false)):
		return
	for u in MVERI.URUNLER:
		var id: String = u["id"]
		var kg := ALIM_PAKET_1
		var maliyet := float(hal[id]) * kg
		if float(stok[id]) < 8.0 and float(stok[id]) + kg <= kapasite() + 0.001 and para >= maliyet + 50.0:
			_gider_ekle(maliyet)
			gun_gider_hal += maliyet
			var s0 := float(stok[id])
			taze[id] = (s0 * float(taze[id]) + kg) / (s0 + kg)
			stok[id] = s0 + kg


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
	if kuyruk.is_empty():
		return
	var c: Dictionary = kuyruk[0]
	var adet := 0
	for s in c["satirlar"]:
		if s["bitti"]:
			continue
		if float(stok[s["urun"]]) < float(s["kg"]) - 0.001:
			s["bitti"] = true          # yoksa o kalemi atlar
			gun_atlanan += 1
			continue
		adet += 1
	if adet == 0:
		kuyruk.pop_front()
		return
	kuyruk.pop_front()
	for s in c["satirlar"]:
		if not s["bitti"]:
			stok[s["urun"]] = float(stok[s["urun"]]) - float(s["kg"])
	var veri: Dictionary = VERI.calisan(e["tur"])
	e["gorev"] = "satis"
	e["is"] = c
	e["kalan"] = float(veri["msure"]) * adet
	e["toplam"] = e["kalan"]


func _calisan_gorev_bitir(e: Dictionary) -> void:
	var veri: Dictionary = VERI.calisan(e["tur"])
	if e["gorev"] == "satis" and e["is"] != null:
		var c: Dictionary = e["is"]
		if randf() < float(veri["beceri"]):
			for s in c["satirlar"]:
				if s["bitti"]:
					continue
				var id: String = s["urun"]
				var tutar := float(fiyat[id]) * float(s["kg"]) * taze_carpan(id)
				_gelir_ekle(tutar)
				gun_gelir[id] += tutar
				gun_kg[id] += float(s["kg"])
				gun_calisan_kg += float(s["kg"])
				if ana != null:
					ana.satis_bildir("manav", 1, tutar, false)
		else:
			gun_red += 1                     # mal zayi oldu, satış yok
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


# =====================================================================
#  ARAYÜZ GÜNCELLEME
# =====================================================================
func _guncelle() -> void:
	if not ekranda:
		return
	var serviste: bool = tezgah == Tezgah.SERVIS and mevcut != null
	var oyuncu: bool = modal == "" and not magaza_acik
	var aktif: bool = serviste and oyuncu
	var acik: bool = faz == Faz.ACIK

	para_lbl.text = _para_metni(para)
	para_lbl.add_theme_color_override("font_color", UI.GOLD if para >= 0.0 else UI.KIRMIZI)
	gun_lbl.text = "GÜN %d" % gun
	saat_lbl.text = saat_metni() if not kapanis else "KAPANIŞ"
	if faz == Faz.HAZIRLIK:
		saat_lbl.text = "08:00"
	saat_bar.value = clampf(zaman / GUN_SURESI, 0.0, 1.0) * 100.0
	sira_lbl.text = "SIRADA: %d" % kuyruk.size()
	personel.guncelle(_personel_listesi(), VERI.MAX_CALISAN)

	koy_btn.disabled = not (aktif and float(stok[secili]) > 0.001)
	al_btn.disabled = not (aktif and agirlik > 0.001)
	ver_btn.disabled = not (aktif and agirlik > 0.05)
	atla_btn.disabled = not aktif
	hal_btn.disabled = not (acik and oyuncu)
	kapat_btn.disabled = not (acik and oyuncu and not kapanis)
	ana_btn.disabled = not oyuncu
	if tutma == "koy" and koy_btn.disabled:
		tutma = ""
	if tutma == "al" and al_btn.disabled:
		tutma = ""

	raf.stok = stok
	raf.taze = taze
	raf.fiyat = fiyat
	raf.secili = secili
	var cur := ""
	if serviste:
		var i := _satir_i(mevcut)
		if i >= 0:
			cur = mevcut["satirlar"][i]["urun"]
	raf.istenen = cur
	tarti.agirlik = agirlik
	tarti.tol = tol()
	var u: Dictionary = MVERI.urun(secili)
	tarti.urun_ad = u.get("ad", "")
	var tcar := taze_carpan(secili)
	tarti.tutar = float(fiyat[secili]) * agirlik * tcar
	if serviste and cur != "":
		tarti.hedef = float(mevcut["satirlar"][_satir_i(mevcut)]["kg"])
	else:
		tarti.hedef = 0.0
	tarti.durum_metin = "Tazelik %%%d" % int(round(float(taze[secili]) * 100.0)) if secili != "" else ""

	if serviste:
		var c: Dictionary = mevcut
		liste_lbl.text = _liste_metni(c)
		var s := clampf(float(c["sabir"]) / float(c["sabir_max"]), 0.0, 1.0)
		sabir_bar.value = s * 100.0
		sabir_bar.bg_color = Color(0.85, 0.25, 0.20).lerp(Color(0.30, 0.75, 0.30), s)

	var oran := clampf(zaman / GUN_SURESI, 0.0, 1.0) if faz == Faz.ACIK else (1.0 if faz == Faz.GUN_SONU else 0.0)
	if absf(bg.gun_orani - oran) > 0.01:
		bg.gun_orani = oran
	if modal == "depo" and dimmer.visible and depo_panel.visible and not magaza_acik:
		_depo_guncelle()


# =====================================================================
#  HAL / FİYAT
# =====================================================================
func eksikler() -> Array:
	var n := 0
	for u in MVERI.URUNLER:
		if float(stok[u["id"]]) >= MIN_URUN_KG:
			n += 1
	var e: Array = []
	if n < MIN_URUN_SAYI:
		e.append("en az %d çeşit ürün (5+ kg)" % MIN_URUN_SAYI)
	return e


func dusukler() -> Array:
	var d: Array = []
	for u in MVERI.URUNLER:
		if float(stok[u["id"]]) < 10.0:
			d.append(String(u["ad"]).to_lower())
	return d


func _depo_ac(sabah: bool) -> void:
	depo_sabah = sabah
	modal = "depo"
	tutma = ""
	dimmer.visible = true
	depo_panel.visible = true
	rapor_panel.visible = false
	onay_panel.visible = false
	depo_baslik.text = "GÜN %d · HAZIRLIK" % gun if sabah else "HAL ve FİYAT"
	depo_ana_btn.text = "DÜKKANI AÇ" if sabah else "DEVAM ET"
	depo_magaza_btn.visible = sabah
	_depo_sekme_sec("hal")
	_depo_guncelle()


func _depo_kapat() -> void:
	modal = ""
	dimmer.visible = false
	_kaydet()


func _depo_sekme_sec(s: String) -> void:
	depo_sekme = s
	hal_kap.visible = s == "hal"
	fiyat_kap.visible = s == "fiyat"
	for k in depo_sekme_btn.keys():
		UI.renk_ayarla(depo_sekme_btn[k], Color(0.78, 0.55, 0.15) if k == s else Color(0.30, 0.22, 0.16))


func _depo_guncelle() -> void:
	depo_kasa.text = "Kasa: %s" % _para_metni(para)
	depo_kasa.add_theme_color_override("font_color", UI.KREM if para >= 0.0 else UI.KIRMIZI)
	var alim_yok: bool = bool(olay_etki("alim_yok", false))
	var cap := kapasite()
	for u in MVERI.URUNLER:
		var id: String = u["id"]
		var s: Dictionary = hal_satir[id]
		s["info"].text = "Stok %.1f / %d kg · taze %%%d" % [float(stok[id]), int(cap), int(round(float(taze[id]) * 100.0))]
		s["hal"].text = "Hal: %s TL/kg" % str(hal[id])
		for pk in [[s["b1"], ALIM_PAKET_1], [s["b2"], ALIM_PAKET_2]]:
			var b: Button = pk[0]
			var kg: float = pk[1]
			var maliyet := float(hal[id]) * kg
			b.text = "+%d kg\n%d TL" % [int(kg), int(round(maliyet))]
			b.disabled = alim_yok or para < maliyet or float(stok[id]) + kg > cap + 0.001
		var f: Dictionary = fiyat_satir[id]
		f["deger"].text = "%d TL" % int(fiyat[id])
		var ref := float(u["ref"])
		var ip := "Hal %s · ref. %d" % [str(hal[id]), int(ref)]
		if float(fiyat[id]) > ref * 1.2:
			ip += "\npahalı"
		elif float(fiyat[id]) < ref * 0.9:
			ip += "\nucuz"
		f["ipucu"].text = ip
	var t := talep()
	talep_lbl.text = "%%%d" % int(round(t * 100.0))
	talep_bar.value = clampf(t / 1.8, 0.0, 1.0) * 100.0
	talep_bar.bg_color = Color(0.85, 0.25, 0.20) if t < 0.7 else (Color(0.95, 0.70, 0.20) if t < 1.0 else Color(0.40, 0.80, 0.40))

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
		depo_uyari.text = "Raflar dolu! İyi satışlar."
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
		bilgi("Dükkan açıldı! Müşteriler geliyor.")
	else:
		_depo_kapat()


func _on_fiyat(id: String, d: int) -> void:
	fiyat[id] = clampi(int(fiyat[id]) + d, 2, 120)
	_kaydet()


func _on_hal_al(id: String, kg: float) -> void:
	if bool(olay_etki("alim_yok", false)):
		bilgi("Kamyon yok: bugün Hal'den mal alınamaz.")
		return
	if float(stok[id]) + kg > kapasite() + 0.001:
		bilgi("Kasa dolu! En fazla %d kg." % int(kapasite()))
		return
	var maliyet := float(hal[id]) * kg
	if para < maliyet:
		bilgi("Yeterli paran yok! (%d TL gerekli)" % int(round(maliyet)))
		return
	_gider_ekle(maliyet)
	gun_gider_hal += maliyet
	var s := float(stok[id])
	taze[id] = (s * float(taze[id]) + kg * 1.0) / (s + kg)
	stok[id] = s + kg
	bilgi("%d kg %s alındı." % [int(kg), MVERI.urun(id)["ad"]])
	_kaydet()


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
		bilgi("Dükkan kapanıyor, kalan müşterileri bitir.")


func _gun_bitir() -> void:
	_tarti_sifirla()
	for e in calisan_isleri:
		if e["gorev"] == "satis":
			_calisan_gorev_bitir(e)
	gun_giden += kuyruk.size()
	kuyruk.clear()
	mevcut = null
	tezgah = Tezgah.BOS
	musteri.visible = false
	balon.visible = false
	sonuc_lbl.text = ""
	faz = Faz.GUN_SONU

	# bozulma
	var carp := bozulma_carpan()
	for u in MVERI.URUNLER:
		var id: String = u["id"]
		taze[id] = maxf(0.0, float(taze[id]) - float(u["raf"]) * carp)
		if float(stok[id]) > 0.05 and float(taze[id]) <= 0.25:
			gun_curuk_kg += float(stok[id])
			gun_curuk_deger += float(stok[id]) * float(u["hal"])
			stok[id] = 0.0
		if float(stok[id]) <= 0.05:
			stok[id] = 0.0
			taze[id] = 1.0

	gun_gider_maas = maas_toplam()
	_gider_ekle(KIRA + FATURA + gun_gider_maas)
	_rapor_doldur()
	_kaydet()
	if ekranda:
		_rapor_ac()


func _rapor_doldur() -> void:
	# en çok gelir getiren 3 ürün
	var sira: Array = []
	for u in MVERI.URUNLER:
		sira.append({"ad": u["ad"], "tutar": float(gun_gelir[u["id"]]), "kg": float(gun_kg[u["id"]])})
	sira.sort_custom(func(a, b): return a["tutar"] > b["tutar"])
	var toplam := 0.0
	for s in sira:
		toplam += float(s["tutar"])
	var gosterilen := 0.0
	for i in range(3):
		rapor_gelir[i][0].text = "%s  (%.1f kg)" % [sira[i]["ad"], sira[i]["kg"]]
		rapor_gelir[i][1].text = _isaretli(sira[i]["tutar"])
		gosterilen += float(sira[i]["tutar"])
	rapor_gelir[3][0].text = "Diğer ürünler / ekstra"
	rapor_gelir[3][1].text = _isaretli(toplam - gosterilen + gun_ekstra_gelir)
	var gelir_toplam := toplam + gun_ekstra_gelir
	rapor_gelir[4][0].text = "Toplam gelir"
	rapor_gelir[4][1].text = _isaretli(gelir_toplam)

	var gider := [
		["Hal alımı", gun_gider_hal], ["Mağaza yatırımı", gun_yatirim], ["Kira", KIRA],
		["Elektrik ve su", FATURA], ["Maaşlar", gun_gider_maas], ["Beklenmedik giderler", gun_beklenmedik],
	]
	var gider_toplam := 0.0
	for i in range(6):
		var tutar := float(gider[i][1])
		gider_toplam += tutar
		rapor_gider[i][0].text = gider[i][0]
		rapor_gider[i][1].text = _isaretli(-tutar) if tutar > 0.0 else "0 TL"
	rapor_gider[6][0].text = ""
	rapor_gider[6][1].text = ""
	rapor_gider[7][0].text = "Toplam gider"
	rapor_gider[7][1].text = _isaretli(-gider_toplam)

	var net := gelir_toplam - gider_toplam
	rapor_net[0].text = "NET KÂR" if net >= 0.0 else "NET ZARAR"
	rapor_net[1].text = _isaretli(net)
	var nr := UI.YESIL if net >= 0.0 else UI.KIRMIZI
	rapor_net[0].add_theme_color_override("font_color", nr)
	rapor_net[1].add_theme_color_override("font_color", nr)
	rapor_kasa.text = "Kasa: %s" % _para_metni(para)
	var kg_toplam := 0.0
	for s in sira:
		kg_toplam += float(s["kg"])
	rapor_stat.text = "Satılan: %.1f kg (çalışanlar: %.1f) · Atlanan kalem: %d\nSabırsızlanıp giden: %d · Sıra dolu yüzünden kaçan: %d\nÇürüyen mal: %.1f kg (≈ %d TL kayıp)" % [kg_toplam, gun_calisan_kg, gun_atlanan, gun_giden, gun_kacan, gun_curuk_kg, int(gun_curuk_deger)]
	rapor_baslik.text = "GÜN %d SONU" % gun
	if dunya != null:
		dunya.rekor("en_iyi_gun", net)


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
	for u in MVERI.URUNLER:
		gun_gelir[u["id"]] = 0.0
		gun_kg[u["id"]] = 0.0
	gun_gider_hal = 0.0
	gun_gider_maas = 0.0
	gun_beklenmedik = 0.0
	gun_ekstra_gelir = 0.0
	gun_atlanan = 0
	gun_giden = 0
	gun_kacan = 0
	gun_calisan_kg = 0.0
	gun_curuk_kg = 0.0
	gun_curuk_deger = 0.0
	gun_red = 0
	faz = Faz.HAZIRLIK
	bg.gun_orani = 0.0
	if ana != null:
		ana.gun_gecti("manav")
		_olay_uygula(ana.olay_cek("manav"))
	_hal_fiyatlari_belirle()
	_calisanlari_kur()
	bilgi("Yeni gün! Hal fiyatları değişti, stokları kontrol et.")
	_depo_ac(true)
	_kaydet()


func _olay_uygula(o: Dictionary) -> void:
	olay = o
	if o.is_empty():
		return
	var e: Dictionary = o["etki"]
	if e.has("stok_kayip"):
		for u in MVERI.URUNLER:
			stok[u["id"]] = float(stok[u["id"]]) * (1.0 - float(e["stok_kayip"]))
	if e.has("para_kayip"):
		var kayip := minf(float(e["para_kayip"]), maxf(para, 0.0))
		_gider_ekle(kayip)
		gun_beklenmedik += kayip
	if e.has("para_kazanc"):
		_gelir_ekle(float(e["para_kazanc"]))
		gun_ekstra_gelir += float(e["para_kazanc"])


# =====================================================================
#  MAĞAZA (ortak magaza.gd bu kancaları kullanır)
# =====================================================================
func magaza_sekmeleri() -> Array:
	return [["dukkan", "DÜKKAN"], ["calisan", "ÇALIŞAN"]]


func yuk_liste() -> Array:
	return MVERI.YUKSELTMELER


func yuk_etki_metni(y: Dictionary) -> String:
	if float(y["talep"]) > 0.0:
		return "+%%%d müşteri" % int(round(float(y["talep"]) * 100.0))
	match y["id"]:
		"terazi":
			return "Tartı toleransı ±0,30 kg"
		"raf":
			return "Ürün başına +20 kg kapasite"
		"soguk":
			return "Bozulma yarıya iner"
	return ""


func yuk_gerek(_y: Dictionary) -> String:
	return ""


func magaza_bilgi_dukkan() -> String:
	return "Toplam müşteri artışı: %%%d · Tolerans ±%s kg · Kapasite %d kg" % [int(round(talep_bonusu() * 100.0)), str(tol()), int(kapasite())]


func calisan_sure_metni(c: Dictionary) -> String:
	return "müşteri kalemi başı %s sn" % str(c["msure"])


func ise_alim_bedeli(c: Dictionary) -> float:
	return float(c["ise_alim"]) * 1.5


func _magaza_ac(donus: String) -> void:
	magaza_acik = true
	magaza_donus = donus
	magaza.ac("dukkan")


func _magaza_kapat() -> void:
	magaza.visible = false
	magaza_acik = false
	_kaydet()


func yukseltme_al(id: String) -> bool:
	var y: Dictionary = MVERI.yukseltme(id)
	if y.is_empty() or yukseltmeler.has(id) or para < float(y["fiyat"]):
		return false
	_yatirim_harca(float(y["fiyat"]))
	yukseltmeler[id] = true
	_kaydet()
	return true


func calisan_al(id: String) -> bool:
	var c: Dictionary = VERI.calisan(id)
	var bedel := ise_alim_bedeli(c)
	if c.is_empty() or calisan_sayisi() >= VERI.MAX_CALISAN or para < bedel:
		return false
	_yatirim_harca(bedel)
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
#  GEZİNME / KAYIT
# =====================================================================
func _dukkana_gir() -> void:
	ekranda = true
	oyun.visible = true
	alma_gecikme = 0.0
	_musteri_gorsel_yenile()
	if not magaza_acik and modal == "":
		if faz == Faz.HAZIRLIK:
			_depo_ac(true)
		elif faz == Faz.GUN_SONU:
			_rapor_ac()
	_guncelle()


func _ana_sayfaya_don() -> void:
	tutma = ""
	_mevcut_kuyruga_don()
	ekranda = false
	oyun.visible = false
	_kaydet()
	if ana != null:
		ana.hub_goster()


func _kaydet() -> void:
	if not kayit_aktif:
		return
	var d := {
		"gun": gun, "zaman": zaman, "faz": faz, "kapanis": kapanis, "olay": olay.get("id", ""),
		"stok": stok, "taze": taze, "fiyat": fiyat, "hal": hal,
		"yukseltmeler": yukseltmeler.keys(), "calisan": calisan,
		"gun_basi_para": gun_basi_para, "gun_gelir": gun_gelir, "gun_kg": gun_kg,
		"gun_gider_hal": gun_gider_hal, "gun_gider_maas": gun_gider_maas, "gun_yatirim": gun_yatirim,
		"yatirim_gunsonu": yatirim_gunsonu, "gun_beklenmedik": gun_beklenmedik, "gun_ekstra_gelir": gun_ekstra_gelir,
		"gun_atlanan": gun_atlanan, "gun_giden": gun_giden, "gun_kacan": gun_kacan,
		"gun_calisan_kg": gun_calisan_kg, "gun_curuk_kg": gun_curuk_kg, "gun_curuk_deger": gun_curuk_deger,
	}
	# terazideki ürün stoğa geri döner
	if agirlik > 0.0:
		var st: Dictionary = (d["stok"] as Dictionary).duplicate()
		st[secili] = float(st[secili]) + agirlik
		d["stok"] = st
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
	for k in ["stok", "taze", "fiyat", "hal", "gun_gelir", "gun_kg"]:
		var src: Dictionary = d.get(k, {})
		var hedef: Dictionary = get(k)
		for id in hedef.keys():
			if src.has(id):
				hedef[id] = int(src[id]) if k == "fiyat" else float(src[id])
	yukseltmeler.clear()
	for id in d.get("yukseltmeler", []):
		yukseltmeler[str(id)] = true
	var cal: Dictionary = d.get("calisan", {})
	for id in ["cirak", "usta", "kidemli"]:
		calisan[id] = int(cal.get(id, 0))
	gun_basi_para = float(d.get("gun_basi_para", 0.0))
	gun_gider_hal = float(d.get("gun_gider_hal", 0.0))
	gun_gider_maas = float(d.get("gun_gider_maas", 0.0))
	gun_yatirim = float(d.get("gun_yatirim", 0.0))
	yatirim_gunsonu = float(d.get("yatirim_gunsonu", 0.0))
	gun_beklenmedik = float(d.get("gun_beklenmedik", 0.0))
	gun_ekstra_gelir = float(d.get("gun_ekstra_gelir", 0.0))
	gun_atlanan = int(d.get("gun_atlanan", 0))
	gun_giden = int(d.get("gun_giden", 0))
	gun_kacan = int(d.get("gun_kacan", 0))
	gun_calisan_kg = float(d.get("gun_calisan_kg", 0.0))
	gun_curuk_kg = float(d.get("gun_curuk_kg", 0.0))
	gun_curuk_deger = float(d.get("gun_curuk_deger", 0.0))
	tezgah = Tezgah.BOS
	kuyruk.clear()
	mevcut = null
	varis_sayac = 2.0
	if faz == Faz.GUN_SONU:
		_rapor_doldur()


# v0.7: ana sayfa için bugünkü ciro
func bugun_gelir() -> float:
	var t := 0.0
	for k in gun_gelir.keys():
		t += float(gun_gelir[k])
	return t
