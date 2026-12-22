extends Node
## v0.7 ses efektleri: hiçbir ses dosyası yok, hepsi açılışta kodla üretilir (küçük PCM dalgaları).
## ana.ses.cal("para") gibi çağrılır. Ayarlardan kapatılabilir.

const HZ := 22050
const HAVUZ := 6

var ana = null
var sesler := {}
var oyuncular: Array = []
var sira: int = 0
var son_cal := {}                 # aynı ses çok sık çalmasın


func kur(a) -> void:
	ana = a
	for i in range(HAVUZ):
		var p := AudioStreamPlayer.new()
		p.volume_db = -8.0
		add_child(p)
		oyuncular.append(p)
	sesler["tik"] = _ton([[1100.0, 0.035]], 0.35, "sin")
	sesler["para"] = _ton([[1318.5, 0.07], [1760.0, 0.16]], 0.40, "zil")
	sesler["mukemmel"] = _ton([[1046.5, 0.07], [1318.5, 0.07], [1568.0, 0.07], [2093.0, 0.22]], 0.38, "zil")
	sesler["guzel"] = _ton([[880.0, 0.06], [1318.5, 0.14]], 0.35, "zil")
	sesler["hata"] = _ton([[196.0, 0.09], [155.6, 0.14]], 0.30, "kare")
	sesler["seviye"] = _ton([[523.3, 0.10], [659.3, 0.10], [784.0, 0.10], [1046.5, 0.12], [784.0, 0.08], [1046.5, 0.35]], 0.40, "zil")
	sesler["kesim"] = _gurultu(0.09, 0.30)
	sesler["yanik"] = _gurultu(0.30, 0.25)
	sesler["kapi"] = _ton([[1568.0, 0.08], [1174.7, 0.20]], 0.30, "zil")


func acik() -> bool:
	return ana != null and bool(ana.ilerleme.ayar.get("ses", true))


func cal(ad: String) -> void:
	if not acik() or not sesler.has(ad):
		return
	var simdi := Time.get_ticks_msec()
	if simdi - int(son_cal.get(ad, 0)) < 45:
		return
	son_cal[ad] = simdi
	var p: AudioStreamPlayer = oyuncular[sira]
	sira = (sira + 1) % HAVUZ
	p.stream = sesler[ad]
	p.pitch_scale = randf_range(0.97, 1.03)
	p.play()


# notalar: [[frekans, süre], ...] arka arkaya
func _ton(notalar: Array, ses: float, dalga: String) -> AudioStreamWAV:
	var veri := PackedByteArray()
	for n in notalar:
		var f := float(n[0])
		var sure := float(n[1])
		var adet := int(sure * HZ)
		for i in range(adet):
			var t := float(i) / HZ
			var zarf := minf(1.0, t / 0.004) * exp(-t * (6.0 if dalga == "zil" else 18.0) / maxf(sure * 4.0, 0.2))
			var v := 0.0
			match dalga:
				"kare":
					v = 1.0 if sin(TAU * f * t) > 0.0 else -1.0
					v *= 0.5
				"zil":
					v = sin(TAU * f * t) * 0.7 + sin(TAU * f * 2.0 * t) * 0.2 + sin(TAU * f * 3.01 * t) * 0.1
				_:
					v = sin(TAU * f * t)
			_yaz(veri, v * zarf * ses)
	return _wav(veri)


func _gurultu(sure: float, ses: float) -> AudioStreamWAV:
	var veri := PackedByteArray()
	var adet := int(sure * HZ)
	var onceki := 0.0
	for i in range(adet):
		var t := float(i) / HZ
		var zarf := exp(-t * 4.0 / sure)
		onceki = lerpf(onceki, randf_range(-1.0, 1.0), 0.35)
		_yaz(veri, onceki * zarf * ses)
	return _wav(veri)


func _yaz(veri: PackedByteArray, v: float) -> void:
	var s := clampi(int(v * 32767.0), -32768, 32767)
	veri.append(s & 0xFF)
	veri.append((s >> 8) & 0xFF)


func _wav(veri: PackedByteArray) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = HZ
	w.stereo = false
	w.data = veri
	return w
