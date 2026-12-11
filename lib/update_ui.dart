// "Update Firmware": tombol Pengaturan bertitik merah, pop-up kaca ala Dynamic Island, dan lembar Pengaturan.
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'glass.dart';
import 'session.dart';
import 'theme.dart';
import 'update.dart';

/// Tombol roda gigi — bertitik merah bila ada update firmware.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key, this.color = Colors.white, this.onLogout});
  final Color color;

  /// Bila diisi, lembar Pengaturan menampilkan tombol "Keluar dari akun".
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final u = UpdateController.instance;
    return ListenableBuilder(
      listenable: u,
      builder: (context, _) => IconButton(
        tooltip: 'Pengaturan',
        icon: RedDot(show: u.attention, child: Icon(Icons.settings_outlined, size: 26, color: color)),
        onPressed: () => showSettingsSheet(context, onLogout: onLogout),
      ),
    );
  }
}

/// Lembar kaca "Pengaturan" dari bawah layar.
Future<void> showSettingsSheet(BuildContext context, {VoidCallback? onLogout}) {
  final u = UpdateController.instance;
  u.check();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: kNavy.withValues(alpha: 0.25),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      child: SafeArea(
        child: Glass(
          blur: true,
          radius: 32,
          opacity: 0.72,
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: ListenableBuilder(
            listenable: u,
            builder: (ctx, _) => _SettingsBody(
              u: u,
              onLogout: onLogout == null
                  ? null
                  : () {
                      Navigator.pop(ctx);
                      onLogout();
                    },
            ),
          ),
        ),
      ),
    ),
  );
}

class _SettingsBody extends StatelessWidget {
  const _SettingsBody({required this.u, this.onLogout});
  final UpdateController u;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final l = u.latest;
    final has = u.available;
    final String sub;
    if (has && l != null) {
      sub = 'Versi baru ${l.name} tersedia (terpasang: ${u.installedLabel}).';
    } else if (u.patchStage == PatchStage.downloading) {
      sub = 'Mengunduh pembaruan kecil…';
    } else if (u.patchReady) {
      sub = 'Pembaruan kecil sudah diunduh. Buka ulang aplikasi untuk menerapkannya.';
    } else if (u.checking) {
      sub = 'Memeriksa pembaruan…';
    } else if (u.failed) {
      sub = 'Belum bisa memeriksa. Periksa koneksi internet lalu coba lagi.';
    } else if (u.dariToko) {
      sub = 'Versi terpasang: ${u.installedLabel}. Pembaruan besar lewat Play Store.';
    } else {
      sub = 'Aplikasi sudah versi terbaru${u.installedLabel.isEmpty ? '' : ' (${u.installedLabel})'}.';
    }
    final s = Session.instance.student;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Center(
        child: Container(
          width: 42,
          height: 5,
          decoration: BoxDecoration(color: kNavy.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(9)),
        ),
      ),
      const SizedBox(height: 12),
      const Text('Pengaturan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kNavy)),
      if (s != null)
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text('${s.nama} · ${s.nim} · ${s.kelas}', style: const TextStyle(color: kMuted)),
        ),
      const SizedBox(height: 12),
      Glass(
        radius: 22,
        opacity: 0.5,
        shadow: false,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: RedDot(
            show: u.attention,
            child: const GlassIcon(icon: Icons.system_update_alt_rounded, color: kBlue, size: 46),
          ),
          title: const Text('Update Firmware', style: TextStyle(fontWeight: FontWeight.w800, color: kNavy)),
          subtitle: Text(sub),
          trailing: u.checking
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
              : IconButton(
                  tooltip: 'Periksa pembaruan',
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () => u.check(force: true),
                ),
        ),
      ),
      if (has) ...[
        const SizedBox(height: 12),
        if (u.stage == InstallStage.downloading) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: LinearProgressIndicator(minHeight: 8, value: u.percent > 0 ? u.percent / 100 : null),
          ),
          const SizedBox(height: 8),
          Text('Mengunduh pembaruan… ${u.percent}%', style: const TextStyle(fontWeight: FontWeight.w700)),
        ] else if (u.stage == InstallStage.installing) ...[
          const Text('Layar pemasang Android terbuka — ketuk "Instal", lalu buka lagi Ruang Belajar.',
              style: TextStyle(fontWeight: FontWeight.w700)),
        ] else ...[
          if (u.stage == InstallStage.error)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(u.installError, style: const TextStyle(color: Colors.red)),
            ),
          _BigButton(icon: Icons.download_rounded, label: 'Update sekarang', onTap: u.install),
        ],
        const SizedBox(height: 8),
        const Text(
          'Pertama kali, Android meminta izin "Izinkan dari sumber ini" — aktifkan, lalu ketuk Instal. '
          'Tanda merah hilang otomatis setelah terpasang.',
          style: TextStyle(fontSize: 12, color: kMuted),
        ),
      ],
      if (!has && u.patchReady) ...[
        const SizedBox(height: 12),
        _BigButton(icon: Icons.restart_alt_rounded, label: 'Terapkan sekarang', onTap: u.applyPatch),
        const SizedBox(height: 8),
        const Text('Aplikasi akan tertutup. Buka lagi — pembaruan langsung aktif, tanpa unduh ulang aplikasi.',
            style: TextStyle(fontSize: 12, color: kMuted)),
      ],
      if (u.dariToko) ...[
        const SizedBox(height: 12),
        _BigButton(
          icon: Icons.download_rounded,
          label: 'Buka di Play Store',
          onTap: () => launchUrl(Uri.parse(kPlayStore), mode: LaunchMode.externalApplication),
        ),
      ],
      if (onLogout != null) ...[
        const SizedBox(height: 12),
        Glass(
          radius: 22,
          opacity: 0.5,
          shadow: false,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            key: const Key('logout-tile'),
            contentPadding: EdgeInsets.zero,
            leading: const GlassIcon(icon: Icons.logout_rounded, color: kCoral, size: 46),
            title: const Text('Keluar dari akun', style: TextStyle(fontWeight: FontWeight.w800, color: kNavy)),
            subtitle: const Text('Ganti akun atau login sebagai pengguna lain'),
            onTap: onLogout,
          ),
        ),
      ],
    ]);
  }
}

class _BigButton extends StatelessWidget {
  const _BigButton({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(colors: [kNavy, Color(0xFF2347A8)]),
            boxShadow: [BoxShadow(color: kNavy.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 8))],
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
          ]),
        ),
      );
}

/// Pop-up kaca ala Dynamic Island: turun dari tepi atas layar, otomatis hilang setelah [stay].
/// Tampil setiap aplikasi dibuka selama update belum dipasang. Letakkan sebagai anak TERAKHIR sebuah Stack.
class UpdateIsland extends StatefulWidget {
  const UpdateIsland({super.key, required this.onOpen, this.stay = const Duration(seconds: 15)});
  final VoidCallback onOpen;
  final Duration stay;

  @override
  State<UpdateIsland> createState() => _UpdateIslandState();
}

class _UpdateIslandState extends State<UpdateIsland> with SingleTickerProviderStateMixin {
  late final AnimationController _ctl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
    reverseDuration: const Duration(milliseconds: 300),
  );
  late final Animation<double> _scale =
      CurvedAnimation(parent: _ctl, curve: Curves.elasticOut, reverseCurve: Curves.easeIn);
  UpdateController get _u => UpdateController.instance;
  bool _announced = false;
  Timer? _hide;

  @override
  void initState() {
    super.initState();
    _u.addListener(_maybeShow);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShow());
  }

  @override
  void dispose() {
    _u.removeListener(_maybeShow);
    _hide?.cancel();
    _ctl.dispose();
    super.dispose();
  }

  void _maybeShow() {
    if (_announced || !(_u.shouldAnnounce() || _u.shouldAnnouncePatch()) || !mounted) return;
    _announced = true;
    _ctl.forward();
    _hide?.cancel();
    _hide = Timer(widget.stay, _close);
  }

  void _close() {
    _hide?.cancel();
    if (mounted) _ctl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: _ctl,
        builder: (context, _) {
          if (_ctl.isDismissed) return const SizedBox.shrink();
          final name = _u.latest?.name ?? '';
          final full = _u.available;
          return IgnorePointer(
            ignoring: _ctl.status == AnimationStatus.reverse,
            child: Padding(
              padding: EdgeInsets.fromLTRB(14, top + 6, 14, 0),
              child: Center(
                child: FadeTransition(
                  opacity: _ctl,
                  // "Meleleh" keluar dari Dynamic Island: melebar dari tengah atas.
                  child: ScaleTransition(
                    alignment: Alignment.topCenter,
                    scale: Tween(begin: 0.4, end: 1.0).animate(_scale),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Glass(
                        blur: true,
                        radius: 30,
                        tint: const Color(0xFF0B1430),
                        opacity: 0.72,
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            onTap: () {
                              _close();
                              widget.onOpen();
                            },
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                              child: Row(children: [
                                const RedDot(
                                  show: true,
                                  child: Icon(Icons.system_update_alt_rounded, color: Colors.white, size: 26),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(full ? 'Segera update firmware Anda' : 'Pembaruan kecil sudah siap',
                                          style: const TextStyle(
                                              color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                                      Text(
                                        full ? 'Versi $name tersedia · ketuk untuk memperbarui' : 'Ketuk Terapkan, lalu buka lagi aplikasi',
                                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    _u.snooze();
                                    _close();
                                  },
                                  child: const Text('Nanti', style: TextStyle(color: Colors.white70)),
                                ),
                                FilledButton(
                                  onPressed: () {
                                    _close();
                                    if (full) {
                                      _u.install();
                                      widget.onOpen();
                                    } else {
                                      _u.applyPatch();
                                    }
                                  },
                                  style: FilledButton.styleFrom(
                                      backgroundColor: Colors.red, visualDensity: VisualDensity.compact),
                                  child: Text(full ? 'Update' : 'Terapkan'),
                                ),
                              ]),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
