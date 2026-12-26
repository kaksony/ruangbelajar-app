// Ruang Belajar — aplikasi akademik mahasiswa Kak Sony (ITB Tuban).
// Satu kode Flutter untuk Android, iPhone & iPad. Pembaruan kecil lewat Shorebird (lihat README).
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'glass.dart';
import 'intro/intro_screen.dart';
import 'menu_store.dart';
import 'screens/home_shell.dart';
import 'screens/welcome_page.dart';
import 'session.dart';
import 'theme.dart';
import 'update.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Tampilan menyatu sampai tepi layar (di balik status bar & garis navigasi), ikon status bar terang.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
  ));
  await Session.instance.load();
  runApp(const RuangBelajarApp());
  UpdateController.instance.check(); // cek update firmware begitu aplikasi dibuka
  NewsController.instance.refresh();
  Future<void>.delayed(const Duration(seconds: 9), GlassPerf.mulai); // pantau kelancaran setelah intro selesai
  MenuStore.instance.load(); // menu tersimpan dulu, lalu yang terbaru dari web
}

class RuangBelajarApp extends StatefulWidget {
  const RuangBelajarApp({super.key});
  @override
  State<RuangBelajarApp> createState() => _RuangBelajarAppState();
}

class _RuangBelajarAppState extends State<RuangBelajarApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) onAppResumed();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ruang Belajar',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      scrollBehavior: const SmoothScroll(),
      // Huruf besar dari pengaturan HP tetap diikuti, tetapi dibatasi 130% agar tata letak tidak terpotong.
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: mq.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.3)),
          child: child!,
        );
      },
      home: const IntroGate(home: WelcomePage()),
    );
  }
}
