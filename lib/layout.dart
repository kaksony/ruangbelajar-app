// Tata letak responsif: HP tegak, HP miring, tablet, lipat (foldable) & Chromebook.
//
// - Lebar < 720 dp  : navigasi bawah, menu satu kolom (tampilan HP).
// - Lebar >= 720 dp : navigasi pindah ke samping kiri, menu jadi 2–3 kolom.
// - Isi halaman tidak pernah melebar lebih dari [kMaxContent] agar tetap nyaman dibaca.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

const kWideBreakpoint = 720.0;
const kMaxContent = 1040.0;

bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= kWideBreakpoint;

/// Padding kiri/kanan agar isi berada di tengah dan lebarnya paling banyak [kMaxContent].
double sidePad(double available, {double min = 16}) => math.max(min, (available - kMaxContent) / 2);

/// Jumlah kolom grid menurut lebar ruang yang tersedia.
int gridColumns(double width, {required double tile, int min = 1, int max = 8}) =>
    (width / tile).floor().clamp(min, max);

/// Daftar kartu menu: satu kolom di HP, 2–3 kolom di layar lebar.
class AdaptiveTiles extends StatelessWidget {
  const AdaptiveTiles({super.key, required this.children, this.gap = 10});
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth >= 1000 ? 3 : (c.maxWidth >= 640 ? 2 : 1);
      if (cols == 1) {
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final w in children) Padding(padding: EdgeInsets.only(bottom: gap), child: w),
        ]);
      }
      final w = (c.maxWidth - gap * (cols - 1)) / cols;
      return Padding(
        padding: EdgeInsets.only(bottom: gap),
        child: Wrap(spacing: gap, runSpacing: gap, children: [
          for (final child in children) SizedBox(width: w, child: child),
        ]),
      );
    });
  }
}
