extends Control
## Oyun içi güncelleme (v0.7: tek tuş).
## 1) Açılışta GitHub'daki version.json okunur. Yeni sürüm varsa büyük uyarı çıkar: GÜNCELLE / DAHA SONRA.
## 2) GÜNCELLE: APK oyunun İÇİNDE indirilir (ilerleme çubuğu, yüzde, MB, İPTAL). Tarayıcı açılmaz.
## 3) İndirme bitince Android'in kurulum ekranı KENDİLİĞİNDEN açılır, oyuncu sadece "Yükle"ye basar.
##    Kurulum ekranı Godot'un kendi FileProvider'ı ile açılır (OS.shell_open + dosya yolu), eklenti gerekmez.
##    SBGuncelleyici eklentisi kuruluysa o kullanılır.
##    Gerekli izin: dışa aktarmada Android > İzinler > Özel İzinler'e
##    "android.permission.REQUEST_INSTALL_PACKAGES" eklenmeli (README'ye bak).
## Aynı paket adı ve aynı imza anahtarıyla kurulan APK eski kayıtları (user://) silmez.

const UI := preload("res://scripts/ui.gd")

const SURUM := "0.7.0"
# Sadikbayirli1 ve sb-imparatorlugu'nı kendi GitHub bilgilerinle değiştir (README'ye bak).
const SURUM_URL := "https://raw.githubusercontent.com/Sadikbayirli1/sb-imparatorlugu/main/version.json"
const APK_YOLU := "user://guncelleme.apk"
const APK_BILGI := "user://guncelleme_surum.txt"   # indirilen APK'nın sürümü (tekrar indirmemek için)
const EKLENTI := "SBGuncelleyici"

var ana = null
var yeni_var: bool = false
var yeni_surum: String = ""
var apk_url: String = ""
var notlar: String = ""
var boyut_mb: float = 0.0
var durum: String = ""
var mod: String = ""             # "", "uyari", "indir", "bitti", "hata"

var kontrol_http: HTTPRequest
var indir_http: HTTPRequest

var baslik_lbl: Label
var metin_lbl: Label
var oran_lbl: Label
var mb_lbl: Label
var cubuk: Control
var sol_btn: Button
var sag_btn: Button
var kurulum_acildi: int = 0


func kur(a) -> void:
	ana = a
	size = Vector2(720, 1280)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var kr := ColorRect.new()
	kr.color = Color(0.03, 0.02, 0.02, 0.88)
	kr.size = Vector2(720, 1280)
	kr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kr)
	UI.panel(self, Rect2(40, 300, 640, 680), Color(0.13, 0.08, 0.06), UI.GOLD, 30)
	baslik_lbl = UI.etiket(self, "", 38, UI.GOLD, Rect2(60, 320, 600, 70))
	metin_lbl = UI.etiket(self, "", 22, UI.KREM, Rect2(70, 396, 580, 250))
	cubuk = UI.bar(self, Rect2(80, 660, 560, 40), Color(0.30, 0.75, 0.35))
	oran_lbl = UI.etiket(self, "", 34, UI.GOLD, Rect2(60, 708, 600, 50))
	mb_lbl = UI.etiket(self, "", 24, UI.KREM, Rect2(60, 756, 600, 40))
	sol_btn = UI.buton(self, "", Rect2(70, 830, 300, 120), Color(0.25, 0.62, 0.30), 28)
	sol_btn.pressed.connect(_sol)
	sag_btn = UI.buton(self, "", Rect2(390, 830, 260, 120), Color(0.55, 0.20, 0.18), 28)
	sag_btn.pressed.connect(_sag)
	visible = false

	kontrol_http = HTTPRequest.new()
	kontrol_http.timeout = 10.0
	add_child(kontrol_http)
	kontrol_http.request_completed.connect(_kontrol_geldi)
	indir_http = HTTPRequest.new()
	indir_http.download_file = APK_YOLU
	indir_http.download_chunk_size = 262144
	indir_http.use_threads = true
	add_child(indir_http)
	indir_http.request_completed.connect(_indirme_bitti)
	_eski_apk_temizle()
	kontrol_et()


# yüklü sürüm indirilen APK'dan yeni ya da eşitse eski dosyayı sil (yer kaplamasın)
func _eski_apk_temizle() -> void:
	if not FileAccess.file_exists(APK_YOLU):
		return
	var v := _indirilen_surum()
	if v == "" or karsilastir(v, SURUM) <= 0:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(APK_YOLU))
		if FileAccess.file_exists(APK_BILGI):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(APK_BILGI))


func _indirilen_surum() -> String:
	if not FileAccess.file_exists(APK_BILGI):
		return ""
	var f := FileAccess.open(APK_BILGI, FileAccess.READ)
	if not f:
		return ""
	var v := f.get_as_text().strip_edges()
	f.close()
	return v


# indirilmiş dosya sağlam bir APK mı? (en az 1 MB ve ZIP başlığı "PK")
func _apk_saglam() -> bool:
	if not FileAccess.file_exists(APK_YOLU):
		return false
	var f := FileAccess.open(APK_YOLU, FileAccess.READ)
	if not f:
		return false
	var boy := f.get_length()
	var b := f.get_buffer(2)
	f.close()
	return boy > 1048576 and b.size() == 2 and b[0] == 0x50 and b[1] == 0x4B


func ayarli_mi() -> bool:
	return not SURUM_URL.contains("KULLANICI_ADI")


func eklenti_var() -> bool:
	return Engine.has_singleton(EKLENTI)


func kontrol_et() -> void:
	if not ayarli_mi():
		durum = "Sürüm %s" % SURUM
		return
	if kontrol_http.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		return
	durum = "Güncelleme kontrol ediliyor..."
	if kontrol_http.request(SURUM_URL + "?t=%d" % int(Time.get_unix_time_from_system())) != OK:
		durum = "Sürüm %s · kontrol edilemedi" % SURUM


func _kontrol_geldi(sonuc: int, kod: int, _b: PackedStringArray, govde: PackedByteArray) -> void:
	if sonuc != HTTPRequest.RESULT_SUCCESS or kod != 200:
		durum = "Sürüm %s · internet yok, kontrol edilemedi" % SURUM
		return
	var d = JSON.parse_string(govde.get_string_from_utf8())
	if typeof(d) != TYPE_DICTIONARY:
		durum = "Sürüm %s · sürüm bilgisi okunamadı" % SURUM
		return
	yeni_surum = str(d.get("surum", ""))
	apk_url = str(d.get("apk", ""))
	notlar = str(d.get("notlar", ""))
	boyut_mb = float(d.get("boyut_mb", 0.0))
	yeni_var = yeni_surum != "" and apk_url.begins_with("https://") and karsilastir(yeni_surum, SURUM) > 0
	durum = ("YENİ SÜRÜM VAR: %s" % yeni_surum) if yeni_var else ("Sürüm %s · güncel" % SURUM)
	if yeni_var and mod == "":
		uyari_goster()


# a > b ise 1, eşitse 0, küçükse -1
static func karsilastir(a: String, b: String) -> int:
	var x := a.split(".")
	var y := b.split(".")
	for i in range(maxi(x.size(), y.size())):
		var p := int(x[i]) if i < x.size() else 0
		var q := int(y[i]) if i < y.size() else 0
		if p != q:
			return 1 if p > q else -1
	return 0


# ------------------------------------------------------------ ekranlar
func uyari_goster() -> void:
	if not yeni_var:
		return
	mod = "uyari"
	visible = true
	move_to_front()
	baslik_lbl.text = "YENİ GÜNCELLEME VAR! (%s)" % yeni_surum
	var m := "Şu an %s sürümündesin.\nGÜNCELLE'ye bas, gerisini oyun yapar." % SURUM
	if notlar != "":
		m += "\n\nYenilikler: %s" % notlar
	if boyut_mb > 0.0:
		m += "\n\nİndirme boyutu: %.1f MB" % boyut_mb
	m += "\n\nKayıtların ve paran silinmez."
	metin_lbl.text = m
	_cubuk_goster(false)
	sol_btn.text = "GÜNCELLE"
	sag_btn.text = "DAHA SONRA"
	sol_btn.visible = true
	sag_btn.visible = true
	sol_btn.disabled = false


func _cubuk_goster(g: bool) -> void:
	cubuk.visible = g
	oran_lbl.visible = g
	mb_lbl.visible = g


func _sol() -> void:
	match mod:
		"uyari", "hata":
			indir_basla()
		"bitti":
			kur_ac()


func _sag() -> void:
	match mod:
		"indir":
			iptal()
		_:
			mod = ""
			visible = false


func indir_basla() -> void:
	if not apk_url.begins_with("https://"):
		return
	ana.kaydet_hepsi()
	# aynı sürüm daha önce tamamen indirildiyse tekrar indirme: doğrudan kurulumu aç
	if _indirilen_surum() == yeni_surum and _apk_saglam():
		_indirme_tamam()
		return
	if FileAccess.file_exists(APK_YOLU):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(APK_YOLU))
	mod = "indir"
	baslik_lbl.text = "Güncelleme indiriliyor (%s)" % yeni_surum
	metin_lbl.text = "Oyundan çıkma, internet açık kalsın.\nİndirme bitince kurulum ekranı kendiliğinden açılacak."
	_cubuk_goster(true)
	cubuk.value = 0.0
	oran_lbl.text = "%0"
	mb_lbl.text = "Başlıyor..."
	sol_btn.visible = false
	sag_btn.visible = true
	sag_btn.text = "İPTAL"
	if indir_http.request(apk_url) != OK:
		_hata("İndirme başlatılamadı. İnterneti kontrol edip TEKRAR DENE'ye bas.")


func iptal() -> void:
	indir_http.cancel_request()
	if FileAccess.file_exists(APK_YOLU):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(APK_YOLU))
	mod = ""
	visible = false
	durum = "YENİ SÜRÜM VAR: %s · indirme iptal edildi" % yeni_surum


func _process(_d: float) -> void:
	if mod != "indir":
		return
	var inen := float(indir_http.get_downloaded_bytes())
	var toplam := float(indir_http.get_body_size())
	var mb := 1048576.0
	if toplam > 0.0:
		var o := clampf(inen / toplam, 0.0, 1.0)
		cubuk.value = o * 100.0
		oran_lbl.text = "%%%d" % int(o * 100.0)
		mb_lbl.text = "%.1f MB / %.1f MB" % [inen / mb, toplam / mb]
	else:
		oran_lbl.text = "..."
		mb_lbl.text = "%.1f MB indi" % (inen / mb)


func _indirme_bitti(sonuc: int, kod: int, _b: PackedStringArray, _g: PackedByteArray) -> void:
	if mod != "indir":
		return
	if sonuc != HTTPRequest.RESULT_SUCCESS or kod != 200 or not _apk_saglam():
		_hata("İndirme tamamlanamadı (kod %d). İnterneti kontrol edip TEKRAR DENE'ye bas." % kod)
		return
	var f := FileAccess.open(APK_BILGI, FileAccess.WRITE)
	if f:
		f.store_string(yeni_surum)
		f.close()
	_indirme_tamam()


func _indirme_tamam() -> void:
	mod = "bitti"
	visible = true
	move_to_front()
	_cubuk_goster(true)
	cubuk.value = 100.0
	oran_lbl.text = "%100"
	mb_lbl.text = "İndirme tamam"
	baslik_lbl.text = "Neredeyse bitti!"
	metin_lbl.text = "Açılan ekranda \"YÜKLE\"ye bas.\n\nİlk seferde Android \"izin ver\" diye sorarsa izni aç ve geri dön, kurulum kendiliğinden devam eder.\nKurulum ekranı kapandıysa aşağıdaki YÜKLE'ye bas."
	sol_btn.visible = true
	sol_btn.disabled = false
	sol_btn.text = "YÜKLE"
	sag_btn.visible = true
	sag_btn.text = "SONRA"
	kur_ac()


func _hata(m: String) -> void:
	mod = "hata"
	baslik_lbl.text = "Güncelleme olmadı"
	metin_lbl.text = m
	_cubuk_goster(false)
	sol_btn.visible = true
	sol_btn.text = "TEKRAR DENE"
	sag_btn.text = "DAHA SONRA"


func kur_ac() -> void:
	ana.kaydet_hepsi()
	var yol := ProjectSettings.globalize_path(APK_YOLU)
	kurulum_acildi += 1
	if eklenti_var():
		Engine.get_singleton(EKLENTI).apkKur(yol)
		return
	if OS.get_name() == "Android":
		# Godot'un kendi FileProvider'ı dosya yolunu content:// adresine çevirip kurulum ekranını açar
		if OS.shell_open(yol) == OK:
			return
		_hata("Kurulum ekranı açılamadı. Oyunun izinlerinde \"bilinmeyen uygulamaları yükle\" iznini açıp YÜKLE'ye tekrar bas.")
		sol_btn.text = "YÜKLE"
		mod = "bitti"
		return
	# masaüstü: indirme sayfasını aç
	OS.shell_open(apk_url)


# kurulum ekranından ya da izin ayarından oyuna dönülünce: hâlâ eski sürümdeysek YÜKLE'yi hatırlat
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		if mod == "bitti" and kurulum_acildi > 0:
			visible = true
			move_to_front()
			baslik_lbl.text = "Kurulum bitmedi"
			metin_lbl.text = "Güncellemeyi bitirmek için YÜKLE'ye bas, açılan ekranda da \"YÜKLE\"yi seç.\n(İzin istediyse izni açtıktan sonra geri dön.)"
