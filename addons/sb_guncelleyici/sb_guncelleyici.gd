@tool
extends EditorPlugin
## Godot 4.3 Android eklentisi (v2). AAR dosyasını bin/ klasörüne koy, Proje Ayarları > Eklentiler'den aç.
## Dışa aktarırken Android ayarında "Use Gradle Build" açık olmalı.

var disa_aktarma: EditorExportPlugin


func _enter_tree() -> void:
	disa_aktarma = SBDisaAktarma.new()
	add_export_plugin(disa_aktarma)


func _exit_tree() -> void:
	remove_export_plugin(disa_aktarma)
	disa_aktarma = null


class SBDisaAktarma extends EditorExportPlugin:
	const AD := "SBGuncelleyici"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_android_libraries(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return PackedStringArray(["sb_guncelleyici/bin/SBGuncelleyici-release.aar"])

	func _get_android_dependencies(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return PackedStringArray(["androidx.core:core:1.9.0"])

	func _get_name() -> String:
		return AD
