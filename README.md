# Ruang Belajar — Aplikasi Akademik Kak Sony (Android & iPhone/iPad)

Versi aplikasi dari **https://dosenmarsono.estate**. Mahasiswa cukup login sekali, tidak perlu mengetik
alamat web lagi. Ditulis dengan **Flutter**: satu kode untuk Android, iPhone, dan iPad.
Tampilan **Liquid Glass** (kaca buram ala iOS), gerak halus, dan gulir memantul.

## Peta menu (dari web → aplikasi)

| Aplikasi | Isi (diambil dari web) |
|---|---|
| **Layar pembuka** | Kata mutiara "Jagalah pikiranmu/lisanmu/hatimu", akses cepat tanpa login (Ujian, Nilai Live, Bahan Ajar, Arena, Kelas Live), tombol Login |
| **Beranda** | Kartu *Ruang Kuliah* (tab Materi/Tugas/Ujian/Nilai/Presensi) · *Menu Favorit* 10 ikon · banner *Spesial Untuk Anda* · geser *Layanan Akademik*, *Arena*, *Karya Dosen* · Mahasiswa Bandel · Pakta Integritas |
| **Belajar** | Bahan Ajar (Ganjil/Genap 2026/2027, Penelitian, Projek, TTD, Arsip) · Tugas · Ujian Class · AI Course · Semester Pendek · Bimbingan Projek · Absensi · Kelas Live |
| **Tombol tengah: Presensi** | Presensi Tuton · Presensi SP · Absensi AI Course |
| **Arena** | Panjat Pinang & Tarik Tambang · Dayung Sampan · Rangkai Kata · Leaderboard · Mahasiswa Bandel · Pakta |
| **Dosen** | My Home, About Me, History, My Works, Reflection, Kontak (native) |
| **Lihat Semua Menu** | 10 menu utama web persis seperti urutan di web, plus Kontak |
| Header | Pengumuman (titik merah bila ada yang baru) · Pengaturan (titik merah bila ada update) · Keluar |

**Menambah/mengubah menu:** cukup edit `lib/menu_data.dart` (petunjuk di bagian atas berkas), push ke GitHub →
terkirim ke HP mahasiswa sebagai patch kecil (KB).

Halaman yang memakai PHP + database di hosting (presensi, ujian, upload tugas, game) dibuka **di dalam aplikasi**
(WebView) — login di halaman itu tersimpan, unggah berkas tugas dari HP berfungsi, dan PDF/Google Docs/Instagram
dibuka di aplikasi bawaan HP. Data akademik tetap di server yang sudah ada; tidak ada server baru.

## Login: Mahasiswa & Dosen
- **Mahasiswa**: NIM, nama, prodi, kelas + *kode akses mahasiswa*.
- **Dosen**: *kode akses dosen* saja → muncul menu **Area Dosen** (dashboard ujian, live score, kelola kelas
  tutor, AI Course, admin Arena, Pakta, admin Mahasiswa Bandel, host Kelas Live).
- Kode akses tidak ditulis di kode (repo publik); yang disimpan hanya sidiknya di `lib/session.dart`.

**Ganti kode akses** (PowerShell; ganti `KODEBARU`), lalu tempel hasilnya ke `kHashDosen` atau
`kHashMahasiswa` di `lib/session.dart` dan push (sampai ke HP sebagai patch kecil):
```powershell
$b=[Text.Encoding]::UTF8.GetBytes("ruangbelajar:KODEBARU"); (([Security.Cryptography.SHA256]::Create().ComputeHash($b)) | % { $_.ToString('x2') }) -join ''
```

## Pengumuman tanpa build ulang
Unggah `server/pengumuman.json` ke hosting: **`https://dosenmarsono.estate/ruangbelajar/pengumuman.json`**.
Tambah pengumuman = tambah item dengan `id` lebih besar. Ikon surat di aplikasi langsung bertitik merah.

## Update Firmware (pop-up + titik merah di Pengaturan)
- Setiap aplikasi dibuka, aplikasi memeriksa pembaruan. Bila ada, muncul **pop-up kaca di tepi atas layar**
  ("Segera update firmware Anda") dan **titik merah** di ikon Pengaturan → *Update Firmware*.
- **Patch kecil (Shorebird)**: diunduh diam-diam → pop-up "Pembaruan kecil sudah siap" → *Terapkan*.
  Berlaku di APK langsung, Play Store, dan iPhone/iPad.
- **APK baru**: hanya untuk APK yang dibagikan langsung. Versi Play Store dideteksi otomatis dan tidak memasang
  APK sendiri (kebijakan Google) — pembaruan besar lewat Play Store.

## Langkah untuk Bapak (sekali saja)
1. github.com → **New repository** → nama **`ruangbelajar-app`** (akun `kaksony`) → **Public** → Create.
   (Nama ini dipakai aplikasi untuk mencari update: `lib/update.dart` → `kRepo`.)
2. Unggah seluruh isi folder ini (termasuk `.github`, **tanpa** folder `signing/`, `android/`, `ios/`, `build/`).
3. **Settings → Secrets and variables → Actions → New repository secret**:
   - `RB_KEYSTORE_B64` = isi berkas `signing/KUNCI-APK-RuangBelajar.txt`
   - `RB_KEY_PASSWORD` = isi berkas `signing/password.txt`
   - `SHOREBIRD_TOKEN` = (langkah Shorebird di bawah)
4. Shorebird (sekali): di folder ini jalankan `shorebird init` → tambahkan baris `auto_update: false` ke
   `shorebird.yaml` → commit `shorebird.yaml` + `pubspec.yaml`. Buat key di console.shorebird.dev →
   Settings → **Service accounts** (peran Developer) → simpan sebagai secret `SHOREBIRD_TOKEN`.
5. Push ke main → run pertama otomatis membuat **APK baru** (tag `v1.0.N`) di tab *Releases*.

**SIMPAN folder `signing/` baik-baik (cadangkan ke Google Drive pribadi).** Tanpa kunci yang sama, aplikasi
di HP mahasiswa tidak bisa diperbarui, dan kunci ini juga dipakai sebagai *upload key* di Google Play.

| Jenis perubahan | Cara |
|---|---|
| Kode Dart saja (`lib/`, menu, tampilan) | Push ke main → otomatis **patch** (KB) |
| Plugin/izin/`ci/`/aset/versi Flutter | Actions → Run workflow → **release** (APK baru) |
| Unggah ke Google Play | Actions → Run workflow → **playstore** → unduh `RuangBelajar-PlayStore.aab` dari Artifacts → Play Console |

## Google Play (setelah akun developer terverifikasi)
- Package name: **`estate.dosenmarsono.ruangbelajar`** (tidak bisa diganti setelah diunggah).
- Build `playstore` membuang izin pasang-APK (dilarang Play) dan memakai versi `2.0.N` agar tidak bentrok.
- Aktifkan *Play App Signing*; unggah `.aab` pertama ke jalur **Internal testing** dulu.
- Yang perlu disiapkan di Play Console: ikon 512×512, grafis fitur 1024×500, minimal 2 screenshot,
  kebijakan privasi (URL), dan formulir *Data safety* (aplikasi menyimpan NIM & nama hanya di HP).
- Patch Shorebird otomatis dari push ke main saat ini menyasar rilis APK `1.0.N`. Untuk mem-patch versi Play,
  jalankan `shorebird patch android --release-version=2.0.N+<versionCode>`.

## iPhone / iPad
Kode yang sama berjalan di iOS (WKWebView, unggah berkas, patch Shorebird). Untuk memasang di iPhone/iPad
dibutuhkan **Apple Developer Program** (berbayar per tahun) → TestFlight/App Store. Build tanpa tanda tangan:
Actions → Run workflow → centang *ios*.

## Belum ada / langkah berikutnya
- **Ikon & logo aplikasi** masih ikon bawaan Flutter. Kirim logo (PNG 1024×1024) untuk dipasang.
- **Login** saat ini menyimpan NIM/nama/kelas di HP (belum dicek ke server). Agar login tervalidasi ke data
  kampus dan otomatis masuk ke halaman presensi/ujian, perlu satu berkas API kecil di hosting (mis.
  `ruangbelajar/api/login.php`) yang membaca tabel mahasiswa yang sudah ada.
- Halaman berbasis PHP masih tampil versi web-nya di dalam aplikasi. Bila ingin tampil 100% native
  (misal daftar nilai/presensi), tiap halaman perlu endpoint JSON di hosting.
