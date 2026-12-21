extends Node
## v0.7 çevrim içi liderlik tablosu HAZIRLIĞI.
## Oyunun geri kalanı yalnızca şunları çağırır:
##   ana.cevrimici.puan_gonder()               -> oyuncunun puanını gönderir (şimdilik yerelde saklar)
##   ana.cevrimici.tablo_getir(cb)             -> cb.call(liste: Array, cevrimici_mi: bool, mesaj: String)
## SUNUCU_URL boş olduğu sürece her şey yerel çalışır: cihazdaki en iyi puanlar tutulur.
## Sunucu hazır olunca SUNUCU_URL doldurulur. Beklenen uçlar:
##   POST {SUNUCU_URL}/puan   gövde: {"id","ad","net","seviye","gun","surum","imza"}
##   GET  {SUNUCU_URL}/tablo?sezon=YYYY-AA   cevap: {"liste": [{"ad","net","seviye"}...]}
## Not: hile koruması sunucuda yapılmalı (puanın makul artış hızı, aynı id'den sık gönderim sınırı vb.).

const KAYIT_YOLU := "user://sb_cevrimici.json"
const SUNUCU_URL := ""
const GONDER_ARALIK := 300.0      # en fazla 5 dakikada bir gönder

var ana = null
var cihaz_id: String = ""
var yerel: Array = []             # [{tarih, net, seviye}] en iyi 10 yerel puan
var son_gonderim: float = -9999.0
var http_gonder: HTTPRequest
var http_tablo: HTTPRequest
var _tablo_cb: Callable = Callable()


func kur(a) -> void:
	ana = a
	_yukle()
	if cihaz_id == "":
		var r := RandomNumberGenerator.new()
		r.randomize()
		cihaz_id = "%08x%08x" % [r.randi(), r.randi()]
		_kaydet()
	http_gonder = HTTPRequest.new()
	http_gonder.timeout = 10.0
	add_child(http_gonder)
	http_tablo = HTTPRequest.new()
	http_tablo.timeout = 10.0
	add_child(http_tablo)
	http_tablo.request_completed.connect(_tablo_geldi)


func ayarli() -> bool:
	return SUNUCU_URL.begins_with("https://")


func sezon_kodu() -> String:
	var d := Time.get_date_dict_from_system()
	return "%04d-%02d" % [int(d["year"]), int(d["month"])]


func puan() -> Dictionary:
	var d = ana.dunya
	return {"id": cihaz_id, "ad": d.oyuncu_adi, "net": int(round(d.net_deger())), "seviye": ana.ilerleme.seviye,
		"gun": d.dunya_gun - 1, "surum": ana.guncelleme.SURUM, "sezon": sezon_kodu()}


func puan_gonder(zorla: bool = false) -> void:
	if ana == null:
		return
	var p := puan()
	_yerel_ekle(p)
	if not ayarli():
		return
	var simdi := Time.get_ticks_msec() / 1000.0
	if not zorla and simdi - son_gonderim < GONDER_ARALIK:
		return
	son_gonderim = simdi
	p["imza"] = str(hash(JSON.stringify(p) + cihaz_id))
	http_gonder.cancel_request()
	http_gonder.request(SUNUCU_URL + "/puan", PackedStringArray(["Content-Type: application/json"]), HTTPClient.METHOD_POST, JSON.stringify(p))


func tablo_getir(cb: Callable) -> void:
	if not ayarli():
		cb.call(yerel_tablo(), false, "Çevrim içi liderlik tablosu yakında! Şimdilik cihazındaki en iyi puanların görünüyor.")
		return
	_tablo_cb = cb
	http_tablo.cancel_request()
	if http_tablo.request(SUNUCU_URL + "/tablo?sezon=" + sezon_kodu()) != OK:
		cb.call(yerel_tablo(), false, "Sunucuya bağlanılamadı.")


func _tablo_geldi(sonuc: int, kod: int, _b: PackedStringArray, govde: PackedByteArray) -> void:
	var cb := _tablo_cb
	_tablo_cb = Callable()
	if not cb.is_valid():
		return
	if sonuc != HTTPRequest.RESULT_SUCCESS or kod != 200:
		cb.call(yerel_tablo(), false, "İnternet yok ya da sunucu cevap vermedi.")
		return
	var d = JSON.parse_string(govde.get_string_from_utf8())
	if typeof(d) != TYPE_DICTIONARY or typeof(d.get("liste")) != TYPE_ARRAY:
		cb.call(yerel_tablo(), false, "Liderlik bilgisi okunamadı.")
		return
	var l: Array = []
	for r in d["liste"]:
		if typeof(r) == TYPE_DICTIONARY:
			l.append({"ad": str(r.get("ad", "?")).substr(0, 16), "net": float(r.get("net", 0)), "seviye": int(r.get("seviye", 1)), "sen": str(r.get("id", "")) == cihaz_id})
	cb.call(l, true, "Bu ayın sıralaması (%s)" % sezon_kodu())


func yerel_tablo() -> Array:
	var l: Array = []
	for r in yerel:
		l.append({"ad": "%s · %s" % [ana.dunya.oyuncu_adi, str(r["tarih"])], "net": float(r["net"]), "seviye": int(r["seviye"]), "sen": true})
	return l


func _yerel_ekle(p: Dictionary) -> void:
	var bugun := Time.get_date_string_from_system()
	var bulundu := false
	for r in yerel:
		if str(r["tarih"]) == bugun:
			r["net"] = maxf(float(r["net"]), float(p["net"]))
			r["seviye"] = maxi(int(r["seviye"]), int(p["seviye"]))
			bulundu = true
	if not bulundu:
		yerel.append({"tarih": bugun, "net": float(p["net"]), "seviye": int(p["seviye"])})
	yerel.sort_custom(func(a, b): return float(a["net"]) > float(b["net"]))
	while yerel.size() > 10:
		yerel.pop_back()
	_kaydet()


func _kaydet() -> void:
	if ana == null or not ana.kayit_aktif:
		return
	var f := FileAccess.open(KAYIT_YOLU, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"cihaz_id": cihaz_id, "yerel": yerel}))
		f.close()


func _yukle() -> void:
	if ana == null or not ana.kayit_aktif or not FileAccess.file_exists(KAYIT_YOLU):
		return
	var f := FileAccess.open(KAYIT_YOLU, FileAccess.READ)
	if not f:
		return
	var d = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(d) != TYPE_DICTIONARY:
		return
	cihaz_id = str(d.get("cihaz_id", ""))
	yerel = []
	var l = d.get("yerel", [])
	if typeof(l) == TYPE_ARRAY:
		for r in l:
			if typeof(r) == TYPE_DICTIONARY:
				yerel.append({"tarih": str(r.get("tarih", "")), "net": float(r.get("net", 0.0)), "seviye": int(r.get("seviye", 1))})
