#!/usr/bin/env python3
"""Menyesuaikan folder android/ & ios/ hasil `flutter create` untuk Ruang Belajar.

Dijalankan otomatis oleh GitHub Actions setelah `flutter create` (juga aman dijalankan di laptop; idempoten).
Variabel lingkungan:
  STORE=play   -> build Google Play: izin REQUEST_INSTALL_PACKAGES DIHAPUS (dilarang kebijakan Play;
                  pembaruan besar lewat Play Store, pembaruan kecil tetap lewat Shorebird).
"""
import os
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
MARK = "RUANGBELAJAR-PATCHED"
APP_NAME = "Ruang Belajar"
PLAY = os.environ.get("STORE", "") == "play"


def fail(msg: str) -> None:
    print("PATCH GAGAL:", msg)
    sys.exit(1)


def patch_manifest() -> None:
    f = ROOT / "android/app/src/main/AndroidManifest.xml"
    s = f.read_text(encoding="utf-8")
    if MARK in s:
        print("manifest: sudah")
        return
    if 'xmlns:tools=' not in s:
        s = s.replace('xmlns:android="http://schemas.android.com/apk/res/android"',
                      'xmlns:android="http://schemas.android.com/apk/res/android"\n    '
                      'xmlns:tools="http://schemas.android.com/tools"', 1)
    block = f"    <!-- {MARK} -->\n"
    block += '    <uses-permission android:name="android.permission.INTERNET" />\n'
    block += '    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />\n'
    if PLAY:
        # Paket ota_update membawa izin ini; Play Store melarangnya untuk aplikasi seperti ini.
        block += ('    <uses-permission android:name="android.permission.REQUEST_INSTALL_PACKAGES" '
                  'tools:node="remove" />\n')
    else:
        block += '    <uses-permission android:name="android.permission.REQUEST_INSTALL_PACKAGES" />\n'
    if "<application" not in s:
        fail("tag <application> tidak ditemukan di AndroidManifest.xml")
    s = s.replace("<application", block + "    <application", 1)
    s, n = re.subn(r'android:label="[^"]*"', f'android:label="{APP_NAME}"', s, count=1)
    if n != 1:
        fail("android:label tidak ditemukan")
    # Visibilitas paket (Android 11+) agar tautan email/browser/PDF bisa dibuka di aplikasi bawaan.
    queries = (
        "        <intent><action android:name=\"android.intent.action.VIEW\" />"
        "<data android:scheme=\"https\" /></intent>\n"
        "        <intent><action android:name=\"android.intent.action.SENDTO\" />"
        "<data android:scheme=\"mailto\" /></intent>\n"
        "        <intent><action android:name=\"android.intent.action.VIEW\" />"
        "<data android:mimeType=\"application/pdf\" /></intent>\n"
    )
    if "<queries>" in s:
        s = s.replace("<queries>", "<queries>\n" + queries, 1)
    else:
        s = s.replace("</manifest>", "    <queries>\n" + queries + "    </queries>\n</manifest>", 1)
    f.write_text(s, encoding="utf-8")
    print(f"manifest: OK ({'Play Store' if PLAY else 'APK langsung'})")


def patch_gradle() -> None:
    kts = ROOT / "android/app/build.gradle.kts"
    groovy = ROOT / "android/app/build.gradle"
    f = kts if kts.exists() else groovy
    if not f.exists():
        fail("build.gradle(.kts) aplikasi tidak ditemukan")
    s = f.read_text(encoding="utf-8")
    if MARK in s:
        print("gradle: sudah")
        return
    if f.suffix != ".kts":
        fail("hanya build.gradle.kts yang didukung (Flutter baru selalu membuat .kts)")
    # minSdk 24 (Android 7.0): WebView modern & unggah berkas berjalan stabil.
    s, n = re.subn(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 24", s)
    if n == 0 and not re.search(r"minSdk\s*=\s*\d+", s):
        fail("baris minSdk tidak ditemukan")
    # Kunci tanda tangan: signing/ruangbelajar.jks (TIDAK di repo). Kata sandi dari env RB_KEY_PASSWORD
    # (GitHub Secret) atau berkas signing/password.txt di laptop.
    signing = (
        f"    // {MARK}\n"
        "    signingConfigs {\n"
        '        create("release") {\n'
        '            val pw = System.getenv("RB_KEY_PASSWORD")\n'
        '                ?: rootProject.file("../signing/password.txt").takeIf { it.exists() }?.readText()?.trim()\n'
        '                ?: ""\n'
        '            storeFile = rootProject.file("../signing/ruangbelajar.jks")\n'
        "            storePassword = pw\n"
        '            keyAlias = "ruangbelajar"\n'
        "            keyPassword = pw\n"
        "        }\n"
        "    }\n\n"
    )
    rel = (
        'signingConfig = signingConfigs.getByName("release")\n'
        "            isMinifyEnabled = true\n"
        "            isShrinkResources = true"
    )
    s, n = re.subn(r'signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)', rel, s, count=1)
    if n != 1:
        fail("baris signingConfig debug pada buildTypes.release tidak ditemukan")
    idx = s.find("    buildTypes {")
    if idx < 0:
        fail("blok buildTypes tidak ditemukan")
    s = s[:idx] + signing + s[idx:]
    # ota_update (menu Update Firmware) mewajibkan core library desugaring.
    if "isCoreLibraryDesugaringEnabled" not in s:
        s, n = re.subn(r"compileOptions\s*\{", "compileOptions {\n        isCoreLibraryDesugaringEnabled = true", s, count=1)
        if n != 1:
            fail("blok compileOptions tidak ditemukan (desugaring)")
        s += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")\n}\n'
    f.write_text(s, encoding="utf-8")
    print("gradle: OK")


def patch_meet() -> None:
    """Izin & syarat Kelas Live native (Sony Meet). Penanda sendiri, agar folder android lama ikut disesuaikan."""
    mark = "RUANGBELAJAR-MEET"
    f = ROOT / "android/app/src/main/AndroidManifest.xml"
    s = f.read_text(encoding="utf-8")
    if mark not in s:
        block = f"    <!-- {mark} -->\n"
        block += '    <uses-feature android:name="android.hardware.camera" android:required="false" />\n'
        block += '    <uses-feature android:name="android.hardware.camera.autofocus" android:required="false" />\n'
        for p in ("CAMERA", "RECORD_AUDIO", "MODIFY_AUDIO_SETTINGS", "CHANGE_NETWORK_STATE",
                  "BLUETOOTH_CONNECT", "WAKE_LOCK"):
            block += f'    <uses-permission android:name="android.permission.{p}" />\n'
        block += '    <uses-permission android:name="android.permission.BLUETOOTH" android:maxSdkVersion="30" />\n'
        s = s.replace("<application", block + "    <application", 1)
        f.write_text(s, encoding="utf-8")
    g = ROOT / "android/app/build.gradle.kts"
    s = g.read_text(encoding="utf-8")
    # permission_handler terbaru mensyaratkan compileSdk 37.
    s2 = re.sub(r"compileSdk\s*=\s*flutter\.compileSdkVersion", "compileSdk = 37", s)
    if s2 != s:
        g.write_text(s2, encoding="utf-8")
    print("kelas live: OK")


def patch_r8() -> None:
    """Aktifkan R8 (syarat Play: obfuscation DEX minimal 25%). Juga memperbaiki folder android/ lama."""
    g = ROOT / "android/app/build.gradle.kts"
    s = g.read_text(encoding="utf-8")
    s = s.replace("isMinifyEnabled = false", "isMinifyEnabled = true")
    s = s.replace("isShrinkResources = false", "isShrinkResources = true")
    if '"proguard-rules.pro"' not in s:
        s, n = re.subn(
            r"isShrinkResources = true",
            'isShrinkResources = true\n            proguardFiles(\n'
            '                getDefaultProguardFile("proguard-android-optimize.txt"),\n'
            '                "proguard-rules.pro",\n            )',
            s, count=1)
        if n != 1:
            fail("baris isShrinkResources tidak ditemukan (R8)")
    g.write_text(s, encoding="utf-8")
    r = ROOT / "android/app/proguard-rules.pro"
    rules = r.read_text(encoding="utf-8") if r.exists() else ""
    if "RUANGBELAJAR-R8" not in rules:
        rules += (
            "\n# RUANGBELAJAR-R8\n"
            "# Kelas Live: kelas WebRTC dipanggil dari kode native, jangan diganti nama.\n"
            "-keep class org.webrtc.** { *; }\n"
            "-keep class com.cloudwebrtc.webrtc.** { *; }\n"
            "# Pengaturan > Update Firmware (ota_update)\n"
            "-keep class sk.fourq.otaupdate.** { *; }\n"
        )
        r.write_text(rules, encoding="utf-8")
    print("R8: OK")


def patch_ikon_splash() -> None:
    """Ikon peluncur (logo liquid glass) + splash sistem gelap tanpa logo (agar tidak ada logo ganda sebelum intro)."""
    import shutil
    res = ROOT / "android/app/src/main/res"
    sumber = ROOT / "ci/ikon"
    if not sumber.exists():
        print("ikon: dilewati (ci/ikon tidak ada)")
        return
    for d in sumber.glob("mipmap-*"):
        (res / d.name).mkdir(parents=True, exist_ok=True)
        for f in d.glob("*.png"):
            shutil.copy2(f, res / d.name / f.name)
    warna = (sumber / "warna.txt").read_text().strip() or "#1456D8"
    (res / "mipmap-anydpi-v26").mkdir(parents=True, exist_ok=True)
    (res / "mipmap-anydpi-v26/ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background" />\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
        '</adaptive-icon>\n', encoding="utf-8")
    (res / "values/ic_launcher_background.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        f'    <color name="ic_launcher_background">{warna}</color>\n</resources>\n', encoding="utf-8")
    # Splash sistem: latar gelap (sama dengan awal intro), tanpa logo.
    gelap = ('<?xml version="1.0" encoding="utf-8"?>\n'
             '<layer-list xmlns:android="http://schemas.android.com/apk/res/android">\n'
             '    <item android:drawable="@color/splash_gelap" />\n</layer-list>\n')
    for d in ("drawable", "drawable-v21"):
        (res / d).mkdir(parents=True, exist_ok=True)
        (res / d / "launch_background.xml").write_text(gelap, encoding="utf-8")
    (res / "values/splash_warna.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        '    <color name="splash_gelap">#FF050A1F</color>\n</resources>\n', encoding="utf-8")
    (res / "drawable/splash_transparan.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">\n'
        '    <solid android:color="#00000000" />\n    <size android:width="1dp" android:height="1dp" />\n</shape>\n',
        encoding="utf-8")
    (res / "values-v31").mkdir(parents=True, exist_ok=True)
    (res / "values-v31/styles.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        '    <style name="LaunchTheme" parent="@android:style/Theme.Black.NoTitleBar">\n'
        '        <item name="android:windowBackground">@drawable/launch_background</item>\n'
        '        <item name="android:windowSplashScreenBackground">@color/splash_gelap</item>\n'
        '        <item name="android:windowSplashScreenAnimatedIcon">@drawable/splash_transparan</item>\n'
        '    </style>\n'
        '    <style name="NormalTheme" parent="@android:style/Theme.Black.NoTitleBar">\n'
        '        <item name="android:windowBackground">?android:colorBackground</item>\n'
        '    </style>\n</resources>\n', encoding="utf-8")
    print("ikon + splash: OK")

def patch_ios() -> None:
    f = ROOT / "ios/Runner/Info.plist"
    if not f.exists():
        print("ios: dilewati (folder ios tidak ada)")
        return
    s = f.read_text(encoding="utf-8")
    if MARK not in s:
        add = (
            f"\t<!-- {MARK} -->\n"
            "\t<key>NSPhotoLibraryUsageDescription</key>\n"
            "\t<string>Ruang Belajar memakai galeri untuk mengunggah foto/berkas tugas.</string>\n"
            "\t<key>NSCameraUsageDescription</key>\n"
            "\t<string>Ruang Belajar memakai kamera untuk memotret tugas yang akan diunggah.</string>\n"
            "\t<key>LSApplicationQueriesSchemes</key>\n"
            "\t<array>\n\t\t<string>https</string>\n\t\t<string>mailto</string>\n\t</array>\n"
        )
        i = s.rfind("</dict>")
        if i < 0:
            fail("</dict> tidak ditemukan di Info.plist")
        s = s[:i] + add + s[i:]
        s = re.sub(r"(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)", rf"\g<1>{APP_NAME}\2", s, count=1)
        f.write_text(s, encoding="utf-8")
        print("ios Info.plist: OK")
    pod = ROOT / "ios/Podfile"
    if pod.exists():
        p = pod.read_text(encoding="utf-8")
        p2 = re.sub(r"^#?\s*platform :ios, '[0-9.]+'", "platform :ios, '13.0'", p, count=1, flags=re.M)
        if p2 != p:
            pod.write_text(p2, encoding="utf-8")
        print("ios Podfile: OK")


if __name__ == "__main__":
    patch_manifest()
    patch_gradle()
    patch_meet()
    patch_r8()
    patch_ikon_splash()
    patch_ios()
    print("Semua penyesuaian platform selesai.")
