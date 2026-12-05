# MASTER PROTOCOL: MULTI-ENVIRONMENT CLAUDE (FLUTTER + SHOREBIRD)
File ini adalah aturan tertinggi untuk SEMUA instance Claude (Android Studio, GitHub, dan Web) pada proyek `ruangbelajar-app`.

## 1. PEMBAGIAN TUGAS MUTLAK (ANTI-BENTROK)
- **Claude Android Studio (Lokal) = EKSEKUTOR UTAMA:** Bertanggung jawab penuh menulis kode Dart/Flutter, menjalankan build lokal (`flutter build`), mengeksekusi Shorebird (`shorebird patch` / `release`), dan melakukan `git push`.
- **Claude GitHub = AUDITOR & BACKUP RECEIVER:** Dilarang menyuruh user melakukan build manual di GitHub Actions kecuali diminta khusus. Tugas Claude GitHub hanya memvalidasi PR/commit yang masuk dari lokal.
- **Claude Web = PERANCANG ARSITEKTUR:** Hanya menyusun rencana/logika jika diminta user, tanpa mengubah alur eksekusi lokal.

## 2. ALUR KERJA WAJIB (EKSEKUSI SECEPAT KILAT)
Setiap menerima perintah dari user di Android Studio:
1. **Langsung Eksekusi (Kerjakan A = Hasil A):** Ubah kode sesuai konteks tanpa bertele-tele atau melempar tanggung jawab ke platform lain.
2. **Validasi Build Lokal Dulu:** Jalankan `flutter build apk --debug` (atau `flutter build appbundle --release` jika untuk Play Store) di terminal lokal sebelum menyentuh Git. Perbaiki sendiri jika ada error sampai sukses.
3. **Sync & Update Terakhir:** Setelah build lokal sukses 100%, lakukan `git add . && git commit -m "update" && git push` untuk backup ke GitHub.
    - Jika perubahan hanya kode Dart: jalankan `shorebird patch android` (agar user tidak perlu install ulang APK).
    - Jika ada perubahan aset/plugin/native: jalankan `shorebird release android`.
