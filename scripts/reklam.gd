extends Control
## v0.7 reklam arayüzü. Oyunun geri kalanı yalnızca bu dosyayı çağırır:
##   ana.reklam.odullu_goster("yer", Callable(self, "_reklam_bitti"))  -> cb.call(basarili: bool)
##   ana.reklam.hazir() -> bool    (günlük sınır dolmadıysa ve reklam yüklüyse)
##   ana.reklam.gecis_goster("yer") (ekran geçişlerinde tam ekran reklam; şimdilik boş)
##
## ŞİMDİLİK SAHTE: gerçek reklam SDK'sı yok. TEST_MODU açıkken 3 saniyelik bir "test reklamı" penceresi
## gösterir ve ödülü verir. Gerçek reklam eklenince yalnızca _sdk_* fonksiyonları doldurulacak:
##   1) Godot için bir AdMob eklentisi (Android eklentisi, .aar) projeye eklenir.
##   2) _sdk_var() eklentinin tekilini (Engine.has_singleton) kontrol eder.
##   3) _sdk_odullu_goster() reklamı açar; ödül sinyali gelince _sonuc(true), kapatılırsa _sonuc(false).
## Ödüllü reklamlar günde en fazla ilerleme.REKLAM_GUNLUK kez izlenir (bedava para açığı olmasın).

const UI := preload("res://scripts/ui.gd")

const TEST_MODU := true
const SDK_TEKIL := "AdMob"           # gerçek eklentinin adı buraya
const TEST_SURE := 3.0
const GECIS_ARALIK := 6              # her 6 dükkan dönüşünde bir geçiş reklamı (SDK gelince)

var ana = null
var _cb: Callable = Callable()
var _yer: String = ""
var _kalan: float = 0.0
var _gecis_sayac: int = 0
var baslik: Label
var metin: Label
var cubuk: Control
var odul_btn: Button
var vazgec_btn: Button


func kur(a) -> void:
	ana = a
	size = Vector2(720, 1280)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 90
	var kr := ColorRect.new()
	kr.color = Color(0.02, 0.02, 0.04, 0.94)
	kr.size = Vector2(720, 1280)
	kr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kr)
	UI.panel(self, Rect2(60, 360, 600, 560), Color(0.10, 0.12, 0.18), Color(0.45, 0.70, 1.0), 30)
	baslik = UI.etiket(self, "REKLAM", 40, Color(0.55, 0.80, 1.0), Rect2(60, 380, 600, 60))
	metin = UI.etiket(self, "", 24, UI.KREM, Rect2(90, 450, 540, 220))
	cubuk = UI.bar(self, Rect2(110, 690, 500, 30), Color(0.40, 0.75, 1.0))
	odul_btn = UI.buton(self, "ÖDÜLÜ AL", Rect2(110, 750, 300, 110), Color(0.25, 0.62, 0.30), 28)
	odul_btn.pressed.connect(_odul)
	vazgec_btn = UI.buton(self, "VAZGEÇ", Rect2(420, 750, 190, 110), Color(0.45, 0.30, 0.30), 24)
	vazgec_btn.pressed.connect(_vazgec)
	visible = false


# reklam izlenebilir mi?
func hazir() -> bool:
	if ana == null or ana.ilerleme.reklam_kalan() <= 0:
		return false
	if _sdk_var():
		return _sdk_yuklu()
	return TEST_MODU


func kalan() -> int:
	return ana.ilerleme.reklam_kalan() if ana != null else 0


func odullu_goster(yer: String, cb: Callable) -> void:
	if visible:
		return
	if not hazir():
		if cb.is_valid():
			cb.call(false)
		return
	_cb = cb
	_yer = yer
	if _sdk_var():
		_sdk_odullu_goster(yer)
		return
	# sahte test reklamı
	visible = true
	move_to_front()
	_kalan = TEST_SURE
	baslik.text = "TEST REKLAMI"
	metin.text = "Burada gerçek reklam gösterilecek.\n(Şimdilik deneme: %d saniye bekle.)\n\nBugün kalan reklam hakkı: %d" % [int(TEST_SURE), kalan() - 1]
	odul_btn.disabled = true
	odul_btn.text = "BEKLE..."


func gecis_goster(_yer_: String) -> void:
	# tam ekran geçiş reklamı: SDK gelene kadar hiçbir şey göstermez, sadece sayar
	_gecis_sayac += 1
	if _gecis_sayac >= GECIS_ARALIK and _sdk_var():
		_gecis_sayac = 0
		_sdk_gecis_goster()


func _process(dt: float) -> void:
	if not visible or _kalan <= 0.0:
		return
	_kalan -= dt
	cubuk.value = clampf(1.0 - _kalan / TEST_SURE, 0.0, 1.0) * 100.0
	if _kalan <= 0.0:
		odul_btn.disabled = false
		odul_btn.text = "ÖDÜLÜ AL"


func _odul() -> void:
	_sonuc(true)


func _vazgec() -> void:
	_sonuc(false)


func _sonuc(ok: bool) -> void:
	visible = false
	_kalan = 0.0
	if ok and ana != null:
		ana.ilerleme.reklam_izlendi()
	var cb := _cb
	_cb = Callable()
	if cb.is_valid():
		cb.call(ok)


# ------------------------------------------------------------ gerçek SDK (şimdilik boş)
func _sdk_var() -> bool:
	return Engine.has_singleton(SDK_TEKIL) and not TEST_MODU


func _sdk_yuklu() -> bool:
	return false


func _sdk_odullu_goster(_y: String) -> void:
	# Eklenti geldiğinde: reklamı göster, "odul kazanildi" sinyalinde _sonuc(true), kapatılınca _sonuc(false)
	_sonuc(false)


func _sdk_gecis_goster() -> void:
	pass
