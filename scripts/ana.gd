extends Control
## Kök yönetici: dükkanlar, ana sayfa, banka, liderlik, rakipler, olaylar ve ortak kayıt.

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

var kayit_aktif: bool = true
var dunya
var cay: Control
var manav: Control
var hub: Control
var banka: Control
var liderlik: Control
var rakipler: Control
var dukkanlar := {}
var cark: Control
var guncelleme: Control
var aktif: String = "hub"
var kayit_sn: float = 0.0


func _ready() -> void:
	dunya = DunyaS.new()
	dunya.stok_degeri_fn = Callable(self, "stok_degeri")
	if kayit_aktif:
		dunya.yukle()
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
	cark = CarkS.new()
	cark.kur(self)
	add_child(cark)
	guncelleme = GuncellemeS.new()
	add_child(guncelleme)
	guncelleme.kur(self)
	hub_goster()


func stok_degeri() -> float:
	var v := 0.0
	if cay != null:
		v += cay.stok_degeri()
	if manav != null and dunya.manav_acik:
		v += manav.stok_degeri()
	for id in dukkanlar.keys():
		v += dukkanlar[id].stok_degeri()
	return v


func _para_metni(x: float) -> String:
	return "%d TL" % int(round(x)) if x >= 0.0 else "-%d TL" % int(round(-x))


func _process(delta: float) -> void:
	if aktif == "hub":
		hub.guncelle()
	if kayit_aktif:
		kayit_sn += delta
		if kayit_sn >= 15.0:
			kayit_sn = 0.0
			dunya.kaydet()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		kaydet_hepsi()


func kaydet_hepsi() -> void:
	if not kayit_aktif:
		return
	dunya.kaydet()
	cay._kaydet()
	manav._kaydet()
	for id in dukkanlar.keys():
		dukkanlar[id]._kaydet()



func _hepsini_gizle() -> void:
	hub.visible = false
	banka.visible = false
	liderlik.visible = false
	rakipler.visible = false
	cark.visible = false


func ust_katman_acik() -> bool:
	return cark.visible or guncelleme.visible


func cark_ac() -> void:
	cark.ac()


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


func hub_goster() -> void:
	_hepsini_gizle()
	_dukkanlari_kapat()
	hub.visible = true
	hub.giris_animasyonu()
	aktif = "hub"
	hub.guncelle()
	if kayit_aktif:
		dunya.kaydet()


func dukkan_ac(id: String) -> void:
	_hepsini_gizle()
	aktif = id
	_dukkanlari_kapat(id)
	if id == "cay":
		cay._dukkana_gir()
	elif id == "manav":
		manav._dukkana_gir()
	elif dukkanlar.has(id):
		dukkanlar[id]._dukkana_gir()


func ekran_ac(ad: String) -> void:
	_hepsini_gizle()
	aktif = ad
	match ad:
		"banka":
			banka.ac()
		"liderlik":
			liderlik.ac()
		"rakipler":
			rakipler.ac()





# bir dükkanın günü bittiğinde: banka, rakipler ve altın ilerler
func gun_gecti(kaynak: String) -> void:
	dunya.dukkan_gun_gecti(kaynak)
	if kayit_aktif:
		dunya.kaydet()


func olay_cek(dukkan: String) -> Dictionary:
	var o: Dictionary = OlaylarS.cek(dukkan)
	if not o.is_empty():
		dunya.haber("%s: %s" % [DVERI.ad(dukkan), o["ad"]])
	return o


func rakip_carpan(dukkan: String) -> float:
	return dunya.rakip_etkisi(dukkan)
