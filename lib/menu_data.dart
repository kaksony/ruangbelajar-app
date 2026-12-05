// Peta menu Ruang Belajar — disalin dari https://dosenmarsono.estate (menu → isi → isi lagi).
//
// CARA MENAMBAH / MENGUBAH MENU (cukup di berkas ini, lalu push → patch Shorebird ±KB ke semua HP):
//   M('Judul', sub: 'keterangan', icon: Icons.xxx, color: kBlue, url: 'https://...')      // membuka halaman web
//   M('Judul', children: [ ... ])                                                         // menu di dalam menu
//   M('Judul', route: 'profil')                                                           // halaman native
//   Menu yang di web belum aktif → arahkan ke halaman web tempat menu itu berada (bukan "segera hadir"),
//   supaya aplikasi & web selalu sama. (soon: true tetap didukung bila benar-benar perlu.)
//   M('Judul', soon: true)                                                                // "Segera hadir"
//   tag: 'NEW' / 'HOT' / 'TRENDING' / 'ARSIP' memberi label kecil berwarna.
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

const kWeb = 'https://dosenmarsono.estate';
const kUjian = 'https://kelaskaksony.dosenmarsono.estate';

// Halaman web induk (dipakai menu yang isinya dikelola langsung di web).
const kBahanAjarWeb = '$kWeb/rangkuman/bahan_ajar.php';
const kPresensiWeb = '$kWeb/bimbingan/Presensi/presensi.php';
const kArenaWeb = '$kWeb/arena/arena/index.html';
const kPortalUjian = 'https://ujian.dosenmarsono.estate/';

class M {
  const M(
    this.title, {
    this.sub = '',
    this.icon = Icons.circle_outlined,
    this.color = kBlue,
    this.url,
    this.route,
    this.children = const [],
    this.tag,
    this.soon = false,
  });

  final String title;
  final String sub;
  final IconData icon;
  final Color color;
  final String? url;
  final String? route;
  final List<M> children;
  final String? tag;
  final bool soon;

  bool get isGroup => children.isNotEmpty;
}

// ───────────────────────── Layanan akademik (SERVICES) ─────────────────────────

const presensi = M('Absensi Kelas',
    sub: 'Portal Akademik & Presensi Tuton', icon: Icons.how_to_reg_rounded, color: kMint, children: [
      M('Cek Kehadiran Mahasiswa',
          sub: 'Cari presensi dengan Nama, NIM & Periode',
          icon: Icons.fact_check_rounded,
          color: kMint,
          url: '$kWeb/bimbingan/Presensi/presensi.php'),
      M('Contoh Proposal',
          sub: 'Format .docx · analisis SEM-PLS',
          icon: Icons.description_rounded,
          color: kBlue,
          url: 'https://docs.google.com/document/d/1VorIYcnxz87BaR4E3Zj_4cXoB8PKngwHlbkK9B32-9g/edit?usp=drive_web'),
      M('Bagan Logika',
          sub: 'Diagram keputusan topik penelitian',
          icon: Icons.account_tree_rounded,
          color: kPurple,
          url: 'https://docs.google.com/document/d/1-09yMfkZE8b0KdLITcAmVheOq8dv9QTz6hIKsexfeWY/edit?usp=drive_web'),
      M('Bank Kuesioner', sub: 'Indikator kuesioner', icon: Icons.quiz_rounded, color: kGold, url: kPresensiWeb),
      M('Panduan Parafrase', sub: 'Tips lolos Turnitin', icon: Icons.spellcheck_rounded, color: kCoral, url: kPresensiWeb),
    ]);

const bahanAjar = M('Bahan Ajar',
    sub: 'Pusat materi & dokumen perkuliahan', icon: Icons.menu_book_rounded, color: kBlue, children: [
      M('Ganjil 2026/2027', sub: 'TA aktif', icon: Icons.calendar_month_rounded, color: kBlue, tag: 'AKTIF', children: [
        M('Dasar Pemasaran', icon: Icons.campaign_rounded, color: kBlue, tag: 'NEW', url: '$kWeb/bimbingan/kelola_materi.php?matkul=dasar-pemasaran'),
        M('Manajemen Merek & Inovasi Produk', icon: Icons.lightbulb_rounded, color: kGold, tag: 'NEW', url: '$kWeb/bimbingan/kelola_materi.php?matkul=merk-inovasi'),
        M('Business Forecasting', icon: Icons.query_stats_rounded, color: kPurple, url: '$kWeb/bimbingan/kelola_materi.php?matkul=business-forecasting'),
        M('Manajemen Operasional Toko', icon: Icons.storefront_rounded, color: kMint, url: '$kWeb/bimbingan/kelola_materi.php?matkul=operasional-toko'),
      ]),
      M('Genap 2026/2027', sub: 'Semester genap', icon: Icons.event_note_rounded, color: kPurple, children: [
        M('Hubungan Pemasok', icon: Icons.handshake_rounded, color: kCoral, tag: 'TRENDING', url: '$kWeb/bimbingan/kelola_materi.php?matkul=hubungan-pemasok'),
        M('Sistem Manajemen Persediaan', icon: Icons.inventory_2_rounded, color: kBlue, url: '$kWeb/bimbingan/kelola_materi.php?matkul=sm-persediaan'),
        M('Manajemen Investasi & Portofolio', icon: Icons.pie_chart_rounded, color: kGold, url: '$kWeb/bimbingan/kelola_materi.php?matkul=mi-portofolio'),
        M('Layanan Prima', icon: Icons.volunteer_activism_rounded, color: kMint, url: '$kWeb/bimbingan/kelola_materi.php?matkul=layanan-prima'),
      ]),
      M('Penelitian', sub: 'Referensi, template & artikel', icon: Icons.science_rounded, color: kMint, children: [
        M('Referensi Judul Penelitian', icon: Icons.title_rounded, color: kBlue, url: '$kWeb/bimbingan/kelola_materi.php?matkul=referensi-judul'),
        M('Template Jurnal', icon: Icons.article_rounded, color: kPurple, url: '$kWeb/bimbingan/kelola_materi.php?matkul=template-jurnal'),
        M('Artikel Hubungan Pemasok', icon: Icons.feed_rounded, color: kCoral, tag: 'HOT', url: '$kWeb/bimbingan/kelola_materi.php?matkul=artikel-hub-pemasok'),
        M('Artikel SMP', icon: Icons.feed_rounded, color: kMint, url: '$kWeb/bimbingan/kelola_materi.php?matkul=artikel-smp'),
        M('Artikel MIP', icon: Icons.feed_rounded, color: kGold, url: '$kWeb/bimbingan/kelola_materi.php?matkul=artikel-mip'),
      ]),
      M('Projek & Program', icon: Icons.rocket_launch_rounded, color: kGold, children: [
        M('Certification Supplier', icon: Icons.verified_rounded, color: kMint, tag: 'NEW', url: kBahanAjarWeb),
        M('Magang Berdampak', icon: Icons.work_rounded, color: kBlue, url: kBahanAjarWeb),
        M('Studi Kasus 1 (M. Ritel)', icon: Icons.cases_rounded, color: kPurple, url: kBahanAjarWeb),
        M('Makalah Kelompok', icon: Icons.groups_rounded, color: kCoral, tag: 'HOT', url: kBahanAjarWeb),
        M('Projek Akhir 5', icon: Icons.flag_rounded, color: kGold, url: kBahanAjarWeb),
      ]),
      M('TTD Kak Sony', icon: Icons.draw_rounded, color: kCoral, children: [
        M('Semester 5', icon: Icons.draw_rounded, color: kMint, tag: 'NEW', url: kBahanAjarWeb),
        M('Semester 3', icon: Icons.draw_rounded, color: kCoral, tag: 'HOT', url: kBahanAjarWeb),
        M('P 4', icon: Icons.draw_rounded, color: kPurple, tag: 'TRENDING', url: kBahanAjarWeb),
        M('P 5', icon: Icons.draw_rounded, color: kBlue, url: kBahanAjarWeb),
        M('P 6', icon: Icons.draw_rounded, color: kCoral, tag: 'HOT', url: kBahanAjarWeb),
      ]),
      M('Arsip 2024/2025', icon: Icons.inventory_rounded, color: kMuted, children: [
        M('Materi Manajemen Lama', icon: Icons.archive_rounded, color: kMuted, tag: 'ARSIP', url: kBahanAjarWeb),
        M('Pengantar Bisnis 2024', icon: Icons.archive_rounded, color: kMuted, tag: 'ARSIP', url: kBahanAjarWeb),
        M('Data Praktikum Lama', icon: Icons.archive_rounded, color: kMuted, tag: 'ARSIP', url: kBahanAjarWeb),
      ]),
    ]);

const tugas = M('Tugas', sub: 'Tugas kelas, upload & pengumpulan', icon: Icons.assignment_rounded, color: kCoral, children: [
  M('Blog Tugas Kelas',
      sub: 'Daftar tugas per kelas & aturan pengiriman',
      icon: Icons.web_rounded,
      color: kCoral,
      url: 'https://dosenmarsono3.blogspot.com/'),
  M('Tugas Semester Pendek',
      sub: 'Tugas Analisis Kasus (PDF)',
      icon: Icons.assignment_late_rounded,
      color: kGold,
      url: '$kWeb/sp/Tugas/tugas_terpadu.php'),
  M('Upload Tugas Terpadu',
      sub: 'Unggah, riwayat, status nilai & catatan dosen',
      icon: Icons.cloud_upload_rounded,
      color: kBlue,
      url: '$kWeb/sp/upload_mahasiswa/upload_terpadu.php'),
  M('Pengumpulan Laporan Bimbingan',
      sub: 'Draf tugas akhir / dokumen pendukung',
      icon: Icons.drive_folder_upload_rounded,
      color: kMint,
      url: '$kWeb/bimbingan/laporan/laporan_bimbingan.php'),
]);

const ujian = M('Ujian Class', sub: 'Kuis, UTS/UAS, Matrikulasi & nilai', icon: Icons.edit_note_rounded, color: kPurple, children: [
  M('Portal Ujian', sub: 'Mulai ujian · nilai · area dosen', icon: Icons.school_rounded, color: kNavy, url: kPortalUjian),
  M('Mata Kuliah Umum',
      sub: 'Kuis, UTS/UAS & Matrikulasi seluruh mata kuliah',
      icon: Icons.quiz_rounded,
      color: kPurple,
      url: '$kUjian/login.php'),
  M('Business Forecasting',
      sub: 'Studi kasus hitungan · soal beda tiap mahasiswa',
      icon: Icons.functions_rounded,
      color: kBlue,
      url: '$kUjian/bf/bf/bf_login.php'),
  M('Dashboard Nilai (Live Score)',
      sub: 'Leaderboard CAT · Panggung Juara',
      icon: Icons.emoji_events_rounded,
      color: kGold,
      url: '$kUjian/live_score.php'),
]);

const liveScore = M('Nilai Live', sub: 'Leaderboard CAT', icon: Icons.leaderboard_rounded, color: kGold, url: '$kUjian/live_score.php');

const aiCourse = M('AI Course', sub: 'Pelatihan Excel · ITB Tuban', icon: Icons.auto_awesome_rounded, color: kPurple, children: [
  M('Beranda AI Course', icon: Icons.home_rounded, color: kPurple, url: '$kWeb/bimbingan/AI_Course/index.php'),
  M('Materi Pelatihan', sub: 'Baca & unduh materi serta lembar latihan', icon: Icons.menu_book_rounded, color: kBlue, url: '$kWeb/bimbingan/AI_Course/materi.php'),
  M('Absensi Class', sub: 'Hadir · Absen · Izin · Pindah Class', icon: Icons.how_to_reg_rounded, color: kMint, url: '$kWeb/bimbingan/AI_Course/absensi.php'),
  M('Rumus Excel', sub: 'Butuh kata sandi dari Kak Sony', icon: Icons.functions_rounded, color: kGold, url: '$kWeb/bimbingan/AI_Course/rumus.php'),
  M('Laporan Monitoring', sub: 'Kuesioner evaluasi pelatihan', icon: Icons.monitor_heart_rounded, color: kCoral, url: '$kWeb/bimbingan/AI_Course/monitoring.php'),
]);

const semesterPendek = M('Semester Pendek', sub: 'Presensi, materi, tugas & nilai SP', icon: Icons.timer_rounded, color: kGold, children: [
  M('Presensi Kehadiran', sub: 'Wajib hadir sebelum materi terbuka', icon: Icons.how_to_reg_rounded, color: kMint, url: '$kWeb/sp/index.php#presensi'),
  M('Materi Perkuliahan', icon: Icons.slideshow_rounded, color: kBlue, url: '$kWeb/sp/index.php#materi'),
  M('Halaman Tugas', icon: Icons.assignment_rounded, color: kCoral, url: '$kWeb/sp/Tugas/tugas_terpadu.php'),
  M('Upload Terpadu', icon: Icons.cloud_upload_rounded, color: kPurple, url: '$kWeb/sp/upload_mahasiswa/upload_terpadu.php'),
  M('Rekap Nilai Sementara', icon: Icons.grading_rounded, color: kGold, url: '$kWeb/sp/index.php#rekap'),
]);

const bimbingan = M('Bimbingan Projek', sub: 'KRS, template TA & pengumpulan', icon: Icons.school_rounded, color: kMint, children: [
  M('File Bimbingan (KRS)', sub: 'Cari & unduh lembar KRS', icon: Icons.folder_shared_rounded, color: kBlue, url: '$kWeb/bimbingan/bimbingan_krs.php'),
  M('Template Proposal & Laporan TA', sub: 'Outline proposal tugas akhir', icon: Icons.description_rounded, color: kPurple, url: '$kWeb/bimbingan/laporan%20TA/login.php'),
  M('Pengumpulan', sub: 'Draf TA / dokumen yang disetujui pembimbing', icon: Icons.drive_folder_upload_rounded, color: kMint, url: '$kWeb/bimbingan/laporan/laporan_bimbingan.php'),
]);

const zoom = M('Kelas Live', sub: 'Sony Meet (Zoom kelas)', icon: Icons.videocam_rounded, color: kBlue, url: '$kWeb/sonymeet');

const layanan = M('Layanan Akademik',
    sub: 'Silakan dipilih sesuai kebutuhan Anda',
    icon: Icons.apps_rounded,
    color: kBlue,
    children: [presensi, bahanAjar, tugas, aiCourse, zoom]);

// ───────────────────────── Arena, Pakta, Hiburan ─────────────────────────

const arena = M('Arena Ice Breaking', sub: 'ARE YOU READY? Game belajar seru', icon: Icons.sports_esports_rounded, color: kCoral, children: [
  M('Panjat Pinang & Tarik Tambang',
      sub: 'Adu cepat menjawab soal matematika',
      icon: Icons.calculate_rounded,
      color: kCoral,
      url: '$kWeb/arena/icebreaking/index.php'),
  M('Dayung Sampan', sub: 'Berpasangan · sinkronisasi angka', icon: Icons.rowing_rounded, color: kBlue, url: '$kWeb/arena/dayung/index.php'),
  M('Rangkai Kata', sub: 'Berpasangan · susun kata bahasa Inggris', icon: Icons.abc_rounded, color: kMint, url: '$kWeb/arena/kata/index.php'),
  M('Leaderboard Ice Breaking', icon: Icons.emoji_events_rounded, color: kGold, url: '$kWeb/arena/icebreaking/leaderboard.php'),
  M('Menu 4', sub: 'Game baru', icon: Icons.casino_rounded, color: kPurple, url: kArenaWeb),
]);

const pakta = M('Pakta Integritas', sub: 'Arsip pakta integritas ITB Tuban', icon: Icons.verified_user_rounded, color: kNavy, children: [
  M('Arsip Pakta Integritas', sub: 'PDF & foto kelas per rombel', icon: Icons.picture_as_pdf_rounded, color: kCoral, url: '$kWeb/pakta_integritas/index.php'),
  M('Login Dosen / Ketua Kelas', sub: 'NIM / NIDN & password', icon: Icons.login_rounded, color: kBlue, url: '$kWeb/pakta_integritas/login.php'),
]);

const bandel = M('Mahasiswa Bandel', sub: 'Hiburan · Bintang Kelas Hari Ini', icon: Icons.celebration_rounded, color: kGold, url: '$kWeb/bandel/index.php');

const works = M('My Works', sub: 'Silakan disesuaikan kebutuhan Anda', icon: Icons.work_history_rounded, color: kPurple, children: [
  semesterPendek,
  M('Mengajar', sub: 'Layanan akademik', icon: Icons.co_present_rounded, color: kBlue, children: [presensi, bahanAjar, tugas, aiCourse, zoom]),
  M('Penelitian / Publikasi',
      sub: 'Google Scholar',
      icon: Icons.biotech_rounded,
      color: kMint,
      url: 'https://scholar.google.com/citations?view_op=list_works&hl=id&user=FksDktoAAAAJ'),
  M('Pengabdian Masyarakat',
      sub: 'Google Scholar',
      icon: Icons.diversity_3_rounded,
      color: kGold,
      url: 'https://scholar.google.com/citations?view_op=list_works&hl=id&user=FksDktoAAAAJ'),
  bimbingan,
]);

/// Khusus akun Dosen: pintu masuk halaman kelola/admin yang ada di web.
const areaDosen = M('Area Dosen', sub: 'Kelola ujian, presensi, materi & game', icon: Icons.admin_panel_settings_rounded, color: kNavy, children: [
  M('Dashboard Ujian', sub: 'Kelola soal & hasil ujian CAT', icon: Icons.dashboard_customize_rounded, color: kPurple, url: '$kUjian/dashboard.php'),
  M('Live Score CAT', sub: 'Pantau skor mahasiswa', icon: Icons.leaderboard_rounded, color: kGold, url: '$kUjian/live_score.php'),
  M('Kelola Kelas Tutor', sub: 'Login Tutor · Presensi Tuton', icon: Icons.fact_check_rounded, color: kMint, url: '$kWeb/bimbingan/Presensi/presensi.php'),
  M('AI Course — Login Dosen', sub: 'Kelola pelatihan Excel', icon: Icons.auto_awesome_rounded, color: kBlue, url: '$kWeb/bimbingan/AI_Course/login.php?next=index.php'),
  M('Admin Arena', sub: 'Token login & soal ice breaking', icon: Icons.sports_esports_rounded, color: kCoral, url: '$kWeb/arena/icebreaking/admin/login.php'),
  M('Pakta Integritas — Login', sub: 'Dosen / Ketua Kelas', icon: Icons.verified_user_rounded, color: kNavy, url: '$kWeb/pakta_integritas/login.php'),
  M('Admin Mahasiswa Bandel', sub: 'Bintang kelas & video', icon: Icons.celebration_rounded, color: kGold, url: '$kWeb/bandel/index.php'),
  M('Kelas Live (Host)', sub: 'Sony Meet', icon: Icons.videocam_rounded, color: kBlue, url: '$kWeb/sonymeet'),
]);

/// Sepuluh menu utama halaman depan web, urutan sama seperti di web.
const webMenu = M('Semua Menu', sub: 'Sama seperti di web dosenmarsono.estate', icon: Icons.apps_rounded, children: [
  M('Are You Ready', sub: 'Arena ice breaking', icon: Icons.sports_esports_rounded, color: kCoral, children: [
    M('Panjat Pinang & Tarik Tambang', icon: Icons.calculate_rounded, color: kCoral, url: '$kWeb/arena/icebreaking/index.php'),
    M('Dayung Sampan', icon: Icons.rowing_rounded, color: kBlue, url: '$kWeb/arena/dayung/index.php'),
    M('Rangkai Kata', icon: Icons.abc_rounded, color: kMint, url: '$kWeb/arena/kata/index.php'),
    M('Menu 4', icon: Icons.casino_rounded, color: kPurple, url: kArenaWeb),
  ]),
  M('My Home', sub: 'Profil dosen', icon: Icons.home_rounded, color: kBlue, route: 'profil'),
  M('About Me', sub: 'Keahlian & minat riset', icon: Icons.person_rounded, color: kMint, route: 'about'),
  pakta,
  layanan,
  M('History', sub: 'Pendidikan & pengalaman', icon: Icons.history_edu_rounded, color: kGold, route: 'history'),
  works,
  bandel,
  M('Reflection', sub: 'Kata mahasiswa', icon: Icons.format_quote_rounded, color: kPurple, route: 'reflection'),
  ujian,
  M('Kontak', sub: 'Email & Instagram', icon: Icons.mail_rounded, color: kCoral, route: 'contact'),
]);

/// Menu favorit di Beranda (grid 5 kolom, ala "Transaksi Favorit").
const favorit = <M>[presensi, bahanAjar, tugas, ujian, liveScore, aiCourse, semesterPendek, bimbingan, zoom];

/// Pilihan tombol tengah "Presensi".
const presensiCepat = <M>[
  M('Presensi Tuton', sub: 'Portal Akademik & Presensi', icon: Icons.fact_check_rounded, color: kMint, url: '$kWeb/bimbingan/Presensi/presensi.php'),
  M('Presensi Semester Pendek', sub: 'Hadir sekarang', icon: Icons.timer_rounded, color: kGold, url: '$kWeb/sp/index.php#presensi'),
  M('Absensi AI Course', sub: 'Hadir · Izin · Pindah Class', icon: Icons.auto_awesome_rounded, color: kPurple, url: '$kWeb/bimbingan/AI_Course/absensi.php'),
];

/// Kotak besar di tab Belajar.
const belajarGrid = <M>[bahanAjar, tugas, ujian, aiCourse, semesterPendek, bimbingan, presensi, zoom];

/// Daftar menu di tab Dosen.
const profilDosen = <M>[
  M('About Me', sub: 'Keahlian, minat riset & skills', icon: Icons.person_rounded, color: kMint, route: 'about'),
  M('History', sub: 'Pendidikan & pengalaman', icon: Icons.history_edu_rounded, color: kGold, route: 'history'),
  works,
  M('Reflection', sub: 'Kata mahasiswa', icon: Icons.format_quote_rounded, color: kPurple, route: 'reflection'),
  M('Kontak', sub: 'Email & Instagram', icon: Icons.mail_rounded, color: kCoral, route: 'contact'),
];

/// Tahun ajaran yang tampil di kartu "Ruang Kuliah".
const kTahunAjar = 'TA 2026/2027';

/// Akses cepat di layar pembuka (sebelum login) — alamatnya sama dengan tombol di halaman depan web.
const aksesCepat = <M>[
  M('Ujian', icon: Icons.edit_note_rounded, color: kPurple, url: kPortalUjian),
  M('Nilai Live', icon: Icons.leaderboard_rounded, color: kGold, url: '$kUjian/live_score.php'),
  M('Bahan Ajar', icon: Icons.menu_book_rounded, color: kBlue, url: kBahanAjarWeb),
  M('Arena', icon: Icons.sports_esports_rounded, color: kCoral, url: kArenaWeb),
  M('Kelas Live', icon: Icons.videocam_rounded, color: kMint, url: '$kWeb/sonymeet'),
];

/// Banner "Spesial Untuk Anda" di Beranda (judul, keterangan, warna, tujuan).
const bannerBeranda = <M>[
  M('Kelas Live kapan & di mana saja', sub: 'Gabung kelas lewat Sony Meet', icon: Icons.videocam_rounded, color: kBlue, url: '$kWeb/sonymeet'),
  M('Jagalah pikiranmu, lisanmu, hatimu', sub: 'Pesan Kak Sony untuk generasi Z', icon: Icons.home_rounded, color: kPurple, route: 'profil'),
  M('Ujian CAT & Panggung Juara', sub: 'Cek skor live di leaderboard', icon: Icons.emoji_events_rounded, color: kGold, url: '$kUjian/live_score.php'),
  M('Belajar sambil main', sub: 'Arena Ice Breaking: ARE YOU READY?', icon: Icons.sports_esports_rounded, color: kMint, url: kArenaWeb),
];

/// Kata mutiara dari halaman depan web (banner "Spesial Untuk Anda").
const motto = ['JAGALAH PIKIRANMU', 'JAGALAH LISANMU', 'JAGALAH HATIMU'];

/// Semua tautan di pohon menu (untuk pengujian).
Iterable<M> allNodes(M root) sync* {
  yield root;
  for (final c in root.children) {
    yield* allNodes(c);
  }
}
