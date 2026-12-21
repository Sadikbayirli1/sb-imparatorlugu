package com.sb.guncelleyici;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import android.util.Log;

import androidx.annotation.NonNull;
import androidx.core.content.FileProvider;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.UsedByGodot;

import java.io.File;

/**
 * S.B İmparatorluğu oyun içi güncelleme eklentisi.
 * GDScript: Engine.get_singleton("SBGuncelleyici").apkKur(ProjectSettings.globalize_path("user://guncelleme.apk"))
 */
public class SBGuncelleyici extends GodotPlugin {

    private static final String ETIKET = "SBGuncelleyici";

    public SBGuncelleyici(Godot godot) {
        super(godot);
    }

    @NonNull
    @Override
    public String getPluginName() {
        return "SBGuncelleyici";
    }

    /** Android 8+ için "bu kaynaktan yükleme" izni var mı? */
    @UsedByGodot
    public boolean kurulumIzniVar() {
        Activity a = getActivity();
        if (a == null) return false;
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return true;
        return a.getPackageManager().canRequestPackageInstalls();
    }

    /** İndirilen APK için Android'in kurulum ekranını açar. İzin yoksa önce izin ayarını açar. */
    @UsedByGodot
    public void apkKur(final String yol) {
        final Activity a = getActivity();
        if (a == null) return;
        a.runOnUiThread(() -> {
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O
                        && !a.getPackageManager().canRequestPackageInstalls()) {
                    Intent izin = new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                            Uri.parse("package:" + a.getPackageName()));
                    izin.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                    a.startActivity(izin);
                    return;
                }
                File dosya = new File(yol);
                if (!dosya.exists()) {
                    Log.e(ETIKET, "APK bulunamadı: " + yol);
                    return;
                }
                Uri uri = FileProvider.getUriForFile(a, a.getPackageName() + ".sbguncelle", dosya);
                Intent kur = new Intent(Intent.ACTION_VIEW);
                kur.setDataAndType(uri, "application/vnd.android.package-archive");
                kur.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_ACTIVITY_NEW_TASK);
                a.startActivity(kur);
            } catch (Exception e) {
                Log.e(ETIKET, "Kurulum ekranı açılamadı", e);
            }
        });
    }
}
