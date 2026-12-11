// Pemeriksaan & pemasangan pembaruan aplikasi ("Update Firmware") — pola yang sama dengan Sony Meet.
//
// Tiga jalur:
// 1. APK baru (rilis GitHub "v1.0.N", puluhan MB) — HANYA untuk APK yang dibagikan langsung (bukan Play Store).
// 2. Patch Shorebird (ukuran KB) — kode Dart saja; diunduh diam-diam, berlaku setelah aplikasi dibuka ulang.
//    Berjalan di Android (APK & Play Store) dan iPhone/iPad.
// 3. Versi Play Store / App Store: pembaruan besar lewat toko (aturan Google & Apple melarang pasang APK sendiri).
//    Dideteksi OTOMATIS saat berjalan (dari toko mana aplikasi dipasang), jadi kode Dart-nya sama persis
//    untuk APK langsung & Play Store — patch Shorebird berlaku untuk keduanya.
import 'dart:convert';
import 'dart:io' show Platform, exit;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:http/http.dart' as http;
import 'package:ota_update/ota_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

const String kRepo = 'kaksony/ruangbelajar-app';
const String kReleaseApi = 'https://api.github.com/repos/$kRepo/releases/latest';
const String kApk = 'https://github.com/$kRepo/releases/latest/download/RuangBelajar.apk';

/// RuangBelajar.apk berisi mesin 64-bit saja; HP lama (32-bit) memakai berkas terpisah.
const String kApkHpLama = 'https://github.com/$kRepo/releases/latest/download/RuangBelajar-HP-lama.apk';

/// [versiDart] = Platform.version, mis. `3.x (stable) ... on "android_arm64"`.
String apkUntuk(String versiDart) => versiDart.contains('"android_arm"') ? kApkHpLama : kApk;

/// Halaman aplikasi di Play Store (untuk yang memasang dari Google Play).
const String kPlayStore = 'https://play.google.com/store/apps/details?id=estate.dosenmarsono.ruangbelajar';

/// APK langsung boleh memasang APK baru sendiri; versi Play Store & iPhone/iPad tidak.
Future<bool> detectSideload() async {
  if (kIsWeb || !Platform.isAndroid) return false;
  try {
    final store = (await PackageInfo.fromPlatform()).installerStore;
    return store != 'com.android.vending'; // dipasang dari Google Play → bukan APK langsung
  } catch (_) {
    return true;
  }
}

/// "1.0.37" / "v1.0.37" / "1.0.37+37" -> 37. Format lain -> null.
int? buildFromVersion(String v) {
  final m = RegExp(r'^v?\d+\.\d+\.(\d+)(?:\+\d+)?$').firstMatch(v.trim());
  return m == null ? null : int.tryParse(m.group(1)!);
}

class ReleaseInfo {
  const ReleaseInfo({required this.build, required this.name, required this.publishedAt});
  final int build;
  final String name;
  final DateTime publishedAt;
}

ReleaseInfo? parseRelease(Object? json) {
  if (json is! Map) return null;
  if (json['draft'] == true || json['prerelease'] == true) return null;
  final tag = (json['tag_name'] ?? '').toString().trim();
  final build = buildFromVersion(tag);
  final pub = DateTime.tryParse((json['published_at'] ?? '').toString());
  if (build == null || pub == null) return null;
  return ReleaseInfo(build: build, name: tag.startsWith('v') ? tag.substring(1) : tag, publishedAt: pub.toUtc());
}

Future<ReleaseInfo?> fetchLatestRelease({http.Client? client}) async {
  final c = client ?? http.Client();
  try {
    final r = await c
        .get(Uri.parse(kReleaseApi), headers: const {'Accept': 'application/vnd.github+json'})
        .timeout(const Duration(seconds: 8));
    if (r.statusCode != 200) return null;
    return parseRelease(jsonDecode(utf8.decode(r.bodyBytes)));
  } catch (_) {
    return null;
  } finally {
    if (client == null) c.close();
  }
}

Future<String> loadInstalledVersion() async => (await PackageInfo.fromPlatform()).version;

enum InstallStage { idle, downloading, installing, error }

class InstallEvent {
  const InstallEvent(this.stage, {this.percent = 0, this.message = ''});
  final InstallStage stage;
  final int percent;
  final String message;
}

Stream<InstallEvent> otaInstall(String url) {
  return OtaUpdate().execute(url, destinationFilename: 'RuangBelajar.apk').map((e) {
    switch (e.status) {
      case OtaStatus.DOWNLOADING:
        return InstallEvent(InstallStage.downloading, percent: int.tryParse('${e.value}') ?? 0);
      case OtaStatus.INSTALLING:
        return const InstallEvent(InstallStage.installing);
      case OtaStatus.PERMISSION_NOT_GRANTED_ERROR:
        return const InstallEvent(InstallStage.error,
            message: 'Izin pemasangan belum diberikan. Aktifkan "Izinkan dari sumber ini" untuk Ruang Belajar, lalu coba lagi.');
      case OtaStatus.DOWNLOAD_ERROR:
        return const InstallEvent(InstallStage.error, message: 'Unduhan gagal. Periksa koneksi internet lalu coba lagi.');
      default:
        return const InstallEvent(InstallStage.error, message: 'Pemasangan tidak selesai. Coba lagi.');
    }
  });
}

enum PatchStatus { upToDate, outdated, restartRequired, unavailable }

abstract class PatchSource {
  bool get available;
  Future<PatchStatus> check();
  Future<void> download();
  Future<int?> currentPatch();
}

class ShorebirdPatches implements PatchSource {
  late final ShorebirdUpdater _u = ShorebirdUpdater();

  @override
  bool get available => _u.isAvailable;

  @override
  Future<PatchStatus> check() async {
    final s = await _u.checkForUpdate();
    if (s == UpdateStatus.outdated) return PatchStatus.outdated;
    if (s == UpdateStatus.restartRequired) return PatchStatus.restartRequired;
    if (s == UpdateStatus.upToDate) return PatchStatus.upToDate;
    return PatchStatus.unavailable;
  }

  @override
  Future<void> download() => _u.update();

  @override
  Future<int?> currentPatch() async => (await _u.readCurrentPatch())?.number;
}

enum PatchStage { none, downloading, ready, failed }

Future<void> closeAppForPatch() async {
  await SystemNavigator.pop();
  exit(0);
}

class UpdateController extends ChangeNotifier {
  UpdateController({
    Future<ReleaseInfo?> Function()? fetch,
    Future<String> Function()? version,
    Stream<InstallEvent> Function(String url)? installer,
    DateTime Function()? clock,
    PatchSource? patches,
    Future<void> Function()? restart,
    Future<bool> Function()? sideload,
  })  : _fetch = fetch ?? fetchLatestRelease,
        _version = version ?? loadInstalledVersion,
        _installer = installer ?? otaInstall,
        _clock = clock ?? DateTime.now,
        _patches = patches,
        _restart = restart ?? closeAppForPatch,
        _detectSideload = sideload ?? detectSideload;

  static UpdateController instance = UpdateController(patches: ShorebirdPatches());

  final Future<ReleaseInfo?> Function() _fetch;
  final Future<String> Function() _version;
  final Stream<InstallEvent> Function(String url) _installer;
  final DateTime Function() _clock;
  final PatchSource? _patches;
  final Future<void> Function() _restart;
  final Future<bool> Function() _detectSideload;

  /// true = APK langsung (boleh unduh & pasang APK baru). Diisi saat [check].
  bool sideload = false;

  int? patchNumber;
  PatchStage patchStage = PatchStage.none;
  bool _patchDismissed = false;
  bool get patchReady => patchStage == PatchStage.ready;

  String get installedLabel => patchNumber == null ? installedName : '$installedName (patch $patchNumber)';

  int installed = 0;
  String installedName = '';
  ReleaseInfo? latest;
  bool checking = false;
  bool failed = false;
  DateTime? _lastCheck;
  bool _dismissed = false;

  InstallStage stage = InstallStage.idle;
  int percent = 0;
  String installError = '';

  /// Ada APK baru yang siap dipasang (menyalakan tanda merah). Hanya untuk APK langsung.
  bool get available => sideload && latest != null && latest!.build > installed;

  /// true = dipasang dari Google Play (pembaruan besar lewat toko).
  bool get dariToko => !kIsWeb && defaultTargetPlatform == TargetPlatform.android && installed > 0 && !sideload;

  /// Tanda merah di Pengaturan: APK baru ATAU patch kecil siap diterapkan.
  bool get attention => available || patchReady;

  bool get busy => stage == InstallStage.downloading || stage == InstallStage.installing;

  Future<void> check({bool force = false}) async {
    if (checking) return;
    final t = _lastCheck;
    if (!force && t != null && _clock().difference(t) < const Duration(minutes: 5)) return;
    checking = true;
    failed = false;
    notifyListeners();
    try {
      installedName = await _version();
      installed = buildFromVersion(installedName) ?? 0;
      sideload = await _detectSideload();
      if (sideload) {
        final r = await _fetch();
        if (r == null) {
          failed = true;
        } else {
          latest = r;
        }
      }
      if (!failed) _lastCheck = _clock();
    } catch (_) {
      failed = true;
    }
    await _checkPatch();
    checking = false;
    notifyListeners();
  }

  Future<void> _checkPatch() async {
    final p = _patches;
    if (p == null || patchStage == PatchStage.downloading || patchStage == PatchStage.ready) return;
    try {
      if (!p.available) return;
      patchNumber = await p.currentPatch();
      final s = await p.check();
      if (s == PatchStatus.restartRequired) {
        patchStage = PatchStage.ready;
      } else if (s == PatchStatus.outdated) {
        patchStage = PatchStage.downloading;
        notifyListeners();
        await p.download();
        patchStage = PatchStage.ready;
      } else {
        patchStage = PatchStage.none;
      }
    } catch (_) {
      patchStage = PatchStage.failed;
    }
  }

  Future<void> onResume() async {
    if (stage == InstallStage.installing || stage == InstallStage.error) {
      stage = InstallStage.idle;
      notifyListeners();
    }
    await check();
  }

  /// Pop-up muncul setiap aplikasi dibuka selama update belum terpasang, kecuali sudah ditekan "Nanti".
  bool shouldAnnounce() => available && !_dismissed;
  bool shouldAnnouncePatch() => patchReady && !available && !_patchDismissed;

  void snooze() {
    _dismissed = true;
    _patchDismissed = true;
  }

  Future<void> applyPatch() => _restart();

  Future<void> install() async {
    if (busy || !sideload) return;
    stage = InstallStage.downloading;
    percent = 0;
    installError = '';
    notifyListeners();
    try {
      await for (final e in _installer(kIsWeb ? kApk : apkUntuk(Platform.version))) {
        stage = e.stage;
        percent = e.percent;
        if (e.stage == InstallStage.error) {
          installError = e.message;
          break;
        }
        notifyListeners();
      }
      if (stage == InstallStage.downloading) {
        stage = InstallStage.error;
        installError = 'Unduhan terhenti. Periksa koneksi internet lalu coba lagi.';
      }
    } catch (_) {
      stage = InstallStage.error;
      installError = 'Tidak bisa memulai pemasangan. Coba lagi.';
    }
    notifyListeners();
  }
}
