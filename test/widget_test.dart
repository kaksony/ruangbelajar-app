// Uji menu, login, pengumuman, update firmware, dan tampilan layar pembuka.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruangbelajar/glass.dart';
import 'package:ruangbelajar/main.dart';
import 'package:ruangbelajar/menu_data.dart';
import 'package:ruangbelajar/screens/home_shell.dart';
import 'package:ruangbelajar/screens/phone_duo.dart';
import 'package:ruangbelajar/theme.dart';
import 'package:ruangbelajar/screens/web_page.dart';
import 'package:ruangbelajar/session.dart';
import 'package:ruangbelajar/update.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePatches implements PatchSource {
  _FakePatches(this.status);
  PatchStatus status;
  @override
  bool get available => true;
  @override
  Future<PatchStatus> check() async => status;
  @override
  Future<void> download() async => status = PatchStatus.restartRequired;
  @override
  Future<int?> currentPatch() async => 2;
}

void main() {
  group('peta menu', () {
    final roots = [webMenu, layanan, works, arena, ...favorit, ...presensiCepat];
    final nodes = {for (final r in roots) ...allNodes(r)};

    test('setiap menu punya tujuan: isi, halaman native, tautan, atau "segera"', () {
      for (final m in nodes) {
        final kinds = [m.isGroup, m.route != null, m.url != null].where((b) => b).length;
        expect(kinds <= 1, isTrue, reason: '${m.title} punya lebih dari satu tujuan');
        expect(kinds == 1 || m.soon, isTrue, reason: '${m.title} tidak punya tujuan');
      }
    });

    test('semua tautan memakai https', () {
      for (final m in nodes.where((m) => m.url != null)) {
        expect(m.url!.startsWith('https://'), isTrue, reason: m.url);
      }
    });

    test('10 menu utama web + kontak ada di "Semua Menu"', () {
      expect(webMenu.children.length, 11);
    });

    test('halaman native dikenal', () {
      for (final m in nodes.where((m) => m.route != null)) {
        expect(['profil', 'about', 'history', 'reflection', 'contact'], contains(m.route));
      }
    });
  });

  group('tautan dibuka di luar aplikasi', () {
    test('berkas, Docs, Instagram, mailto → luar', () {
      expect(opensExternally(Uri.parse('https://dosenmarsono.estate/a/b.PDF')), isTrue);
      expect(opensExternally(Uri.parse('https://docs.google.com/document/d/x')), isTrue);
      expect(opensExternally(Uri.parse('https://www.instagram.com/sony_ugm/')), isTrue);
      expect(opensExternally(Uri.parse('mailto:a@b.c')), isTrue);
      expect(opensExternally(Uri.parse('intent://x#Intent;end')), isTrue);
    });
    test('halaman akademik biasa → di dalam aplikasi', () {
      expect(opensExternally(Uri.parse('$kWeb/sp/index.php#presensi')), isFalse);
      expect(opensExternally(Uri.parse('$kUjian/login.php')), isFalse);
      expect(opensExternally(Uri.parse('about:blank')), isFalse);
    });
  });

  group('login', () {
    test('validasi NIM & nama', () {
      expect(validateNim(''), isNotNull);
      expect(validateNim('12ab5'), isNotNull);
      expect(validateNim('2301234'), isNull);
      expect(validateNama('ab'), isNotNull);
      expect(validateNama('Budi'), isNull);
    });
    test('nama dirapikan & inisial', () {
      expect(tidyName('  budi   SANTOSO '), 'Budi Santoso');
      const s = Student(nim: '1', nama: 'Budi Santoso', prodi: 'MR', kelas: 'MR-A');
      expect(s.initials, 'BS');
      expect(s.firstName, 'Budi');
      expect(s.prodiName, 'Manajemen Ritel');
    });
  });

  // Kode akses asli sengaja TIDAK ditulis di sini (repo publik). Yang diuji: rumus sidik sama dengan
  // rumus yang dipakai untuk membuat kHashDosen/kHashMahasiswa (PowerShell SHA-256 "ruangbelajar:<kode>").
  group('kode akses login', () {
    test('rumus sidik cocok dengan pembuat sidik', () {
      expect(accessHash('contoh123'), '1513124ca05ad1966e6f2b27deb270cf241929453b0941f4273b063f1100db60');
    });
    test('sidik dosen & mahasiswa berbeda dan berformat benar', () {
      expect(kHashDosen, isNot(kHashMahasiswa));
      expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(kHashDosen), isTrue);
      expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(kHashMahasiswa), isTrue);
    });
    test('kode kosong / acak ditolak', () {
      expect(checkAccess(Role.dosen, ''), isFalse);
      expect(checkAccess(Role.mahasiswa, 'contoh123'), isFalse);
    });
    test('akun dosen', () {
      expect(Student.dosen.isDosen, isTrue);
      expect(Student.dosen.initials, 'KS');
      expect(Student.dosen.firstName, 'Kak Sony');
    });
    test('area dosen berisi tautan https', () {
      for (final m in areaDosen.children) {
        expect(m.url!.startsWith('https://'), isTrue);
      }
    });
  });

  group('pengumuman', () {
    test('JSON diurutkan terbaru di atas; data rusak dilewati; url hanya https', () {
      final n = parseNews({
        'items': [
          {'id': 1, 'title': 'Lama', 'body': 'x'},
          {'id': 3, 'title': 'Baru', 'body': 'y', 'url': 'https://dosenmarsono.estate'},
          {'id': 'x', 'title': 'Rusak'},
          {'id': 2, 'title': 'Tengah', 'url': 'http://tidak-aman'},
        ]
      });
      expect(n.map((e) => e.id), [3, 2, 1]);
      expect(n.first.url, 'https://dosenmarsono.estate');
      expect(n[1].url, isNull);
      expect(parseNews('bukan json'), isEmpty);
    });
  });

  group('update firmware', () {
    final rel = ReleaseInfo(build: 9, name: '1.0.9', publishedAt: DateTime.utc(2026, 12, 5));

    test('APK langsung: versi baru → tanda merah', () async {
      final u = UpdateController(fetch: () async => rel, version: () async => '1.0.8', sideload: () async => true);
      await u.check();
      expect(u.available, isTrue);
      expect(u.attention, isTrue);
      expect(u.shouldAnnounce(), isTrue);
      u.snooze();
      expect(u.shouldAnnounce(), isFalse);
    });

    test('Play Store / iPhone: tidak menawarkan APK, tetapi patch Shorebird tetap jalan', () async {
      var fetched = false;
      final u = UpdateController(
        fetch: () async {
          fetched = true;
          return rel;
        },
        version: () async => '1.0.8',
        sideload: () async => false,
        patches: _FakePatches(PatchStatus.outdated),
      );
      await u.check();
      expect(fetched, isFalse);
      expect(u.available, isFalse);
      expect(u.patchReady, isTrue);
      expect(u.attention, isTrue);
      expect(u.shouldAnnouncePatch(), isTrue);
      expect(u.installedLabel, '1.0.8 (patch 2)');
    });

    test('sudah terbaru → tanpa tanda merah', () async {
      final u = UpdateController(fetch: () async => rel, version: () async => '1.0.9', sideload: () async => true);
      await u.check();
      expect(u.attention, isFalse);
    });
  });

  testWidgets('layar pembuka tampil dengan tombol Login & akses cepat', (tester) async {
    SharedPreferences.setMockInitialValues({});
    UpdateController.instance =
        UpdateController(fetch: () async => null, version: () async => '1.0.1', sideload: () async => false);
    await Session.instance.load();
    await tester.pumpWidget(const RuangBelajarApp());
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Ruang Belajar'), findsWidgets); // judul + layar HP lipat
    expect(find.byKey(const Key('login-button')), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Nilai Live'), findsOneWidget);
    expect(find.byType(LiquidBackground), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('tidak ada lagi menu "segera hadir": semua diarahkan ke halaman web', () {
    final roots = [webMenu, layanan, works, arena, areaDosen, ...favorit, ...aksesCepat, ...bannerBeranda];
    for (final r in roots) {
      for (final m in allNodes(r)) {
        expect(m.soon, isFalse, reason: m.title);
      }
    }
  });

  test('HP lipat: tertutup di awal & akhir, terbuka di tengah', () {
    expect(duoOpenness(0), 0);
    expect(duoOpenness(0.5), 1);
    expect(duoOpenness(0.99), 0);
    expect(duoLogoProgress(0.1), 0);
    expect(duoLogoProgress(0.9), 1);
  });

  for (final w in const [320.0, 420.0, 900.0]) {
    testWidgets('HP lipat tampil mulus tanpa galat di lebar ${w.toInt()}', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Center(
          child: SizedBox(width: w, height: w * 0.82, child: PhoneDuoBanner(items: webMenu.children)),
        ),
      ));
      // Lewati satu putaran penuh: tutup → buka → logo → tutup.
      for (var i = 0; i < 32; i++) {
        await tester.pump(kDuoCycle ~/ 32);
      }
      expect(find.byType(PhoneDuoBanner), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final size in const [Size(360, 780), Size(780, 360), Size(1280, 800)]) {
    testWidgets('layar pembuka rapi di ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      UpdateController.instance =
          UpdateController(fetch: () async => null, version: () async => '1.0.1', sideload: () async => false);
      await Session.instance.load();
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const RuangBelajarApp());
      await tester.pump(const Duration(seconds: 2));
      expect(find.byKey(const Key('login-button')), findsOneWidget);
      expect(find.byKey(const Key('phone-duo')), findsOneWidget);
      for (var i = 0; i < 16; i++) {
        await tester.pump(kDuoCycle ~/ 16); // satu putaran buka-tutup tanpa galat
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  // Responsif: HP tegak, HP miring, tablet, huruf besar — tanpa garis kuning-hitam (overflow).
  for (final (size, scale) in const [
    (Size(360, 780), 1.0),
    (Size(780, 360), 1.0),
    (Size(1280, 800), 1.0),
    (Size(360, 780), 1.3),
  ]) {
    testWidgets('beranda tampil rapi di layar ${size.width.toInt()}x${size.height.toInt()} huruf ${scale}x', (tester) async {
      SharedPreferences.setMockInitialValues({});
      UpdateController.instance =
          UpdateController(fetch: () async => null, version: () async => '1.0.1', sideload: () async => false);
      await Session.instance.login(const Student(nim: '2301234', nama: 'Budi Santoso', prodi: 'MR', kelas: 'MR-A'));
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: const HomeShell()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byKey(const Key('presensi-button')), findsOneWidget);
      expect(find.byKey(const Key('search-bar')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await Session.instance.logout();
    });
  }
}
