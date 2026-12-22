extends Control
## Kök yönetici: dükkanlar, ana sayfa, banka, liderlik, rakipler, müteahhitlik, görevler, başarımlar,
## ilerleme (seviye), efektler, reklam ve çevrim içi hazırlığı, ortak kayıt.

const UI := preload("res://scripts/ui.gd")
const DunyaS := preload("res://scripts/dunya.gd")
const OlaylarS := preload("res://scripts/olaylar.gd")
const CayS := preload("res://scripts/cay.gd")
const ManavS := preload("res://scripts/manav.gd")
const HubS := preload("res://scripts/hub.gd")
const BankaS := preload("res://scripts/banka.gd")
const LiderlikS := preload("res://scripts/liderlik.gd")
const RakiplerS := preload("res://scripts/rakipler.gd")
const DukkanS := preload("res://scripts/dukkan.gd")
const DVERI := preload("res://scripts/dveri.gd")
const CarkS := preload("res://scripts/cark.gd")
const GuncellemeS := preload("res://scripts/guncelleme.gd")
const IlerlemeS := preload("res://scripts/ilerleme.gd")
const FxS := preload("res://scripts/fx.gd")
const ReklamS := preload("res://scripts/reklam.gd")
const CevrimiciS := preload("res://scripts/cevrimici.gd")
const PencereS := preload("res://scripts/pencere.gd")
const GorevlerS := preload("res://scripts/gorevler.gd")
const BasarimlarS := preload("res://scripts/basarimlar.gd")
const DahaS := preload("res://scripts/daha.gd")
const MuteahhitS := preload("res://scripts/muteahhit.gd")
const SezonS := preload("res://scripts/sezon.gd")
const SesS := preload("res://scripts/ses.gd")

var kayit_aktif: bool = true
var dunya
var ilerleme
var cay: Control
var manav: Control
var hub: Control
var banka: Control
var liderlik: Control
var rakipler: Control
var gorevler: Control
var basarimlar: Control
var daha: Control
var muteahhit: Control
var dukkanlar := {}
var cark: Control
var guncelleme: Control
var fx: Control
var reklam: Control
var cevrimici: Node
var pencere: Control
var ses: Node
var aktif: String = "hub"
var kayit_sn: float = 0.0
var kontrol_sn: float = 0.0
var giris_soruldu: bool = false
var ilk_kurulum: bool = false


func _ready() -> void:
	ilk_kurulum = kayit_aktif and not FileAccess.file_exists("user://sb_dunya.json")
	dunya = DunyaS.new()
	dunya.stok_degeri_fn = Callable(self, "stok_degeri")
	if kayit_aktif:
		dunya.yukle()
	if dunya.baslangic == "":
		dunya.baslangic = Time.get_date_string_from_system()
	ilerleme = IlerlemeS.new(dunya)
	ilerleme.kayit_aktif = kayit_aktif
	ilerleme.yukle()
	ses = SesS.new()
	add_child(ses)
	ses.kur(self)
	cay = CayS.new()
	cay.ana = self
	cay.dunya = dunya
	cay.kayit_aktif = kayit_aktif
	add_child(cay)
	manav = ManavS.new()
	manav.ana = self
	manav.dunya = dunya
	manav.kayit_aktif = kayit_aktif
	add_child(manav)
	# v0.6: bütün dükkanlar baştan açık
	if not dunya.manav_acik:
		dunya.manav_acik = true
		dunya.dukkan_gun["manav"] = dunya.dukkan_gun_max
		manav.kurulus()
	for id in DVERI.SIRA:
		var dk := DukkanS.new()
		dk.kur_veri(id)
		dk.ana = self
		dk.dunya = dunya
		dk.kayit_aktif = kayit_aktif
		var yeni := not FileAccess.file_exists("user://sb_%s.json" % id)
		add_child(dk)
		if yeni or not dunya.dukkan_gun.has(id):
			dunya.dukkan_gun[id] = dunya.dukkan_gun_max   # yeni dükkan dünyanın gününden başlar
		if yeni:
			dk.kurulus()
		dukkanlar[id] = dk
	muteahhit = MuteahhitS.new()
	muteahhit.kur(self)
	add_child(muteahhit)
	hub = HubS.new()
	hub.kur(self)
	add_child(hub)
	banka = BankaS.new()
	banka.kur(self)
	add_child(banka)
	liderlik = LiderlikS.new()
	liderlik.kur(self)
	add_child(liderlik)
	rakipler = RakiplerS.new()
	rakipler.kur(self)
	add_child(rakipler)
	gorevler = GorevlerS.new()
	gorevler.kur(self)
	add_child(gorevler)
	basarimlar = BasarimlarS.new()
	basarimlar.kur(self)
	add_child(basarimlar)
	daha = DahaS.new()
	daha.kur(self)
	add_child(daha)
	cark = CarkS.new()
	cark.kur(self)
	add_child(cark)
	cevrimici = CevrimiciS.new()
	add_child(cevrimici)
	cevrimici.kur(self)
	pencere = PencereS.new()
	pencere.kur(self)
	add_child(pencere)
	reklam = ReklamS.new()
	reklam.kur(self)
	add_child(reklam)
	guncelleme = GuncellemeS.new()
	add_child(guncelleme)
	guncelleme.kur(self)
	fx = FxS.new()
	fx.kur(self)
	fx.dusuk = bool(ilerleme.ayar.get("dusuk_efekt", false))
	add_child(fx)
	ilerleme.seviye_atladi.connect(_seviye_atladi)
	ilerleme.basarim_acildi.connect(_basarim_acildi)
	ilerleme.gorev_tamam.connect(_gorev_tamam)
	ilerleme.gunluk_kontrol(dunya.net_deger())
	hub_goster(false)


func stok_degeri() -> float:
	var v := 0.0
	if cay != null:
		v += cay.stok_degeri()
	if manav != null and dunya.manav_acik:
		v += manav.stok_degeri()
	for id in dukkanlar.keys():
		v += dukkanlar[id].stok_degeri()
	if muteahhit != null:
		v += muteahhit.varlik_degeri()
	return v


func _para_metni(x: float) -> String:
	var s := IlerlemeS._binlik(int(round(absf(x))))
	return ("%s TL" % s) if x >= 0.0 else ("-%s TL" % s)


func _process(delta: float) -> void:
	if aktif == "hub":
		hub.guncelle()
	kontrol_sn += delta
	if kontrol_sn >= 2.0:
		kontrol_sn = 0.0
		ilerleme.basarim_kontrol(self)
		ilerleme.gunluk_kontrol()
		if not giris_soruldu and aktif == "hub" and not ust_katman_acik():
			giris_soruldu = true
			_yenilik_goster()
			_giris_odulu_sor()
	if kayit_aktif:
		kayit_sn += delta
		if kayit_sn >= 15.0:
			kayit_sn = 0.0
			dunya.kaydet()
			muteahhit.kaydet()
			if ilerleme.kirli:
				ilerleme.kaydet()
			cevrimici.puan_gonder()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		kaydet_hepsi()


func kaydet_hepsi() -> void:
	if not kayit_aktif:
		return
	dunya.kaydet()
	ilerleme.kaydet()
	cay._kaydet()
	manav._kaydet()
	for id in dukkanlar.keys():
		dukkanlar[id]._kaydet()
	if muteahhit != null:
		muteahhit.kaydet()


# kısa titreşim (ayarlardan kapatılabilir)
func titret(ms: int = 30) -> void:
	if bool(ilerleme.ayar.get("titresim", true)) and OS.get_name() == "Android":
		Input.vibrate_handheld(ms)


# ------------------------------------------------------------ ilerleme bildirimleri
func satis_bildir(dukkan: String, adet: int, tutar: float, oyuncu: bool, poz: Vector2 = Vector2(-1, -1)) -> void:
	ilerleme.olay("satis", {"dukkan": dukkan, "adet": adet, "tutar": tutar, "oyuncu": oyuncu})
	if oyuncu:
		ses.cal("para")
	if oyuncu and poz.x >= 0.0 and fx != null:
		fx.para_uc(poz, clampi(int(tutar / 15.0) + 2, 2, 9))
		fx.yazi(poz + Vector2(0, -40), "+" + _para_metni(tutar), Color(1.0, 0.88, 0.35), 34)


func _seviye_atladi(sv: int, odul: float) -> void:
	if fx == null:
		return
	fx.konfeti(Vector2(360, 200), 110)
	fx.parla(Color(1, 0.9, 0.5), 0.35)
	titret(80)
	ses.cal("seviye")
	pencere.ac("SEVİYE %d!" % sv, "Yeni unvanın: %s\nTebrikler patron, imparatorluk büyüyor!" % IlerlemeS.unvan(sv),
		"+" + _para_metni(odul), "HARİKA!", Callable(), "", Callable(), Color(0.99, 0.84, 0.42), str(sv))


func _basarim_acildi(b: Dictionary) -> void:
	if fx == null:
		return
	fx.toast("BAŞARIM: " + str(b["ad"]), "%s  +%s" % [b["aciklama"], _para_metni(float(b["odul"]))], Color(0.99, 0.84, 0.42), str(b["ikon"]))
	fx.konfeti(Vector2(360, 120), 40)
	titret(50)
	ses.cal("mukemmel")


func _gorev_tamam(g: Dictionary) -> void:
	if fx == null:
		return
	fx.toast("GÖREV TAMAM!", "%s · ödülünü Görevler'den al" % g["metin"], Color(0.50, 0.92, 0.50), "✔")
	ses.cal("guzel")


func _yenilik_goster() -> void:
	if str(ilerleme.ayar.get("son_surum", "")) == guncelleme.SURUM:
		return
	ilerleme.ayar["son_surum"] = guncelleme.SURUM
	ilerleme.kaydet()
	if ilk_kurulum:
		pencere.ac("HOŞ GELDİN PATRON!",
			"Bir dükkana dokun, ürün seç, makinede mini oyunu oyna,\nbiten ürünü vitrine al, müşteriye VER.\nÇalışan alırsan dükkan sen yokken de çalışır.\nHer dükkanın oyunu farklı!",
			"İlk sermaye: " + _para_metni(dunya.para), "BAŞLAYALIM!", Callable(), "", Callable(), Color(0.99, 0.84, 0.42), "♛")
		return
	pencere.ac("SÜRÜM %s GELDİ!" % guncelleme.SURUM,
		"Yeni ana sayfa ve her dükkana özel mini oyun\nSeviye, görev, başarım, giriş ödülü\nGündüz-gece döngüsü ve mevsim olayları\nMüteahhitlik açıldı, tek tuşla güncelleme",
		"Kayıtların yerinde!", "HADİ OYNAYALIM!", Callable(), "", Callable(), Color(0.55, 0.85, 1.0), "★")


func _giris_odulu_sor() -> void:
	if not ilerleme.giris_hazir():
		return
	var sr: int = ilerleme.giris_seri_hesapla()
	var o: float = IlerlemeS.giris_odulu_seri(sr)
	var metin := "Seri: %d. gün. Her gün gir, ödül büyüsün!\n(7. günün ödülü %s)" % [sr, _para_metni(IlerlemeS.GIRIS_ODUL[6])]
	var r2 := ""
	if reklam.hazir():
		r2 = "▶ REKLAM İZLE, 2 KAT AL"
	pencere.ac("GÜNLÜK GİRİŞ ÖDÜLÜ", metin, "+" + _para_metni(o), "AL", func(): _giris_al(1.0), r2,
		func(): reklam.odullu_goster("giris", func(ok): _giris_reklam(ok)), Color(0.50, 0.92, 0.50), "✪")


func _giris_al(c: float) -> void:
	var o: float = ilerleme.giris_al(c)
	if o > 0.0:
		ses.cal("para")
		fx.para_uc(Vector2(360, 760), 10)
		fx.yazi(Vector2(360, 700), "+" + _para_metni(o), Color(0.5, 1, 0.5), 44)
	kaydet_hepsi()


func _giris_reklam(ok: bool) -> void:
	if ok and ilerleme.giris_hazir():
		pencere.kapat()
		_giris_al(2.0)


# ------------------------------------------------------------ gezinme
func _hepsini_gizle() -> void:
	hub.visible = false
	banka.visible = false
	liderlik.visible = false
	rakipler.visible = false
	cark.visible = false
	gorevler.visible = false
	basarimlar.visible = false
	daha.visible = false
	muteahhit.visible = false


func ust_katman_acik() -> bool:
	return cark.visible or guncelleme.visible or pencere.visible or reklam.visible


func cark_ac() -> void:
	fx.gecis(func(): cark.ac())


func _dukkanlari_kapat(haric: String = "") -> void:
	if haric != "cay":
		cay.oyun.visible = false
		cay.ekranda = false
	if haric != "manav":
		manav.oyun.visible = false
		manav.ekranda = false
	for id in dukkanlar.keys():
		if id != haric:
			var dk = dukkanlar[id]
			dk.oyun.visible = false
			dk.modal.visible = false
			dk.ekranda = false


func hub_goster(gecisli: bool = true) -> void:
	if gecisli and fx != null:
		if aktif != "hub":
			reklam.gecis_goster("hub")
		fx.gecis(_hub_goster_hemen)
	else:
		_hub_goster_hemen()


func _hub_goster_hemen() -> void:
	_hepsini_gizle()
	_dukkanlari_kapat()
	hub.visible = true
	aktif = "hub"
	hub.giris_animasyonu()
	hub.guncelle()
	if kayit_aktif:
		dunya.kaydet()
		cevrimici.puan_gonder()


func dukkan_ac(id: String) -> void:
	fx.gecis(func(): _dukkan_ac_hemen(id))


func _dukkan_ac_hemen(id: String) -> void:
	_hepsini_gizle()
	aktif = id
	_dukkanlari_kapat(id)
	if id == "cay":
		cay._dukkana_gir()
	elif id == "manav":
		manav._dukkana_gir()
	elif id == "muteahhit":
		muteahhit.ac()
	elif dukkanlar.has(id):
		dukkanlar[id]._dukkana_gir()


func ekran_ac(ad: String) -> void:
	fx.gecis(func(): _ekran_ac_hemen(ad))


func _ekran_ac_hemen(ad: String) -> void:
	_hepsini_gizle()
	_dukkanlari_kapat()
	aktif = ad
	match ad:
		"banka":
			banka.ac()
		"liderlik":
			liderlik.ac()
		"rakipler":
			rakipler.ac()
		"gorevler":
			gorevler.ac()
		"basarimlar":
			basarimlar.ac()
		"daha":
			daha.ac()
		"muteahhit":
			muteahhit.ac()
		_:
			_hub_goster_hemen()


# bir dükkanın günü bittiğinde: banka, rakipler ve altın ilerler
func gun_gecti(kaynak: String) -> void:
	var ilerledi: bool = dunya.dukkan_gun_gecti(kaynak)
	if ilerledi and muteahhit != null:
		muteahhit.gun_gecti()
	ilerleme.olay("gun_bitti", {"dukkan": kaynak})
	if kayit_aktif:
		dunya.kaydet()


func olay_cek(dukkan: String) -> Dictionary:
	var o: Dictionary = OlaylarS.cek(dukkan)
	if not o.is_empty():
		dunya.haber("%s: %s" % [DVERI.ad(dukkan), o["ad"]])
	return o


func rakip_carpan(dukkan: String) -> float:
	return dunya.rakip_etkisi(dukkan)


# oyun günü: oyuncunun başladığı günden beri geçen oyun günleri (her gün sonu +1)
func oyun_gunu() -> int:
	return maxi(1, int(dunya.dunya_gun))


# en önde giden dükkanın saati: 0 = 08:00, 1 = 20:00, >1 gece, <0 şafak (gündüz-gece döngüsü için)
func oyun_saati() -> float:
	var en_gun := -1
	var f := 0.0
	var liste: Array = [cay, manav]
	liste.append_array(dukkanlar.values())
	for d in liste:
		var g := int(d.gun)
		var ff := 0.0
		match int(d.faz):
			0:
				ff = -0.1
			1:
				ff = clampf(float(d.zaman) / 210.0, 0.0, 1.1)
			_:
				ff = 1.12
		if g > en_gun or (g == en_gun and ff > f):
			en_gun = g
			f = ff
	return f


func sezon_bonus(dukkan: String) -> float:
	return SezonS.bonus(dukkan)
