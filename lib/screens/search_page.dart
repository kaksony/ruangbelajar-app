// Cari menu: ketik sebagian judul (mis. "forecast", "upload", "nilai") → langsung buka.
import 'package:material_ui/material_ui.dart';

import '../glass.dart';
import '../layout.dart';
import '../menu_data.dart';
import '../menu_store.dart';
import '../theme.dart';
import 'menu_page.dart';

/// Cocokkan [q] dengan judul, keterangan, dan jalur menu (tanpa membedakan huruf besar/kecil).
/// Semua kata harus ada, urutan bebas. Judul yang diawali kata kunci tampil lebih dulu.
List<(M, String)> searchMenus(Map<M, String> leaves, String q) {
  final words = q.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return const [];
  final hits = <(M, String, int)>[];
  for (final e in leaves.entries) {
    final m = e.key;
    final hay = '${m.title} ${m.sub} ${e.value}'.toLowerCase();
    if (!words.every(hay.contains)) continue;
    final t = m.title.toLowerCase();
    final score = t.startsWith(words.first) ? 0 : (t.contains(words.first) ? 1 : 2);
    hits.add((m, e.value, score));
  }
  hits.sort((a, b) => a.$3 != b.$3 ? a.$3.compareTo(b.$3) : a.$1.title.compareTo(b.$1.title));
  return [for (final h in hits) (h.$1, h.$2)];
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _q = TextEditingController();
  late final Map<M, String> _leaves = MenuStore.instance.leaves;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final hits = searchMenus(_leaves, _q.text);
    final recent = MenuStore.instance.recent;
    return Scaffold(
      body: LiquidBackground(
        child: Stack(children: [
          LayoutBuilder(builder: (context, c) {
            final side = sidePad(c.maxWidth);
            return ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(side, top + 76, side, 32),
              children: [
                Glass(
                  radius: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: TextField(
                    key: const Key('search-field'),
                    controller: _q,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      icon: const Icon(Icons.search_rounded, color: kBlue),
                      hintText: 'Cari menu, mis. "forecast", "upload", "nilai"',
                      suffixIcon: _q.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Hapus',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => setState(_q.clear),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_q.text.trim().isEmpty) ...[
                  if (recent.isNotEmpty) ...[
                    const _Label('Terakhir dibuka'),
                    AdaptiveTiles(children: [for (final m in recent.take(6)) MenuTile(m: m)]),
                  ],
                  _Label('${_leaves.length} menu tersedia'),
                ] else if (hits.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: Center(
                      child: Text('Menu tidak ditemukan. Coba kata lain.', style: TextStyle(color: kMuted)),
                    ),
                  )
                else ...[
                  _Label('${hits.length} hasil'),
                  AdaptiveTiles(children: [
                    for (final h in hits.take(60))
                      MenuTile(m: M(h.$1.title, sub: h.$2.isEmpty ? h.$1.sub : h.$2, icon: h.$1.icon, color: h.$1.color,
                          url: h.$1.url, route: h.$1.route, tag: h.$1.tag, soon: h.$1.soon)),
                  ]),
                ],
              ],
            );
          }),
          const Positioned(top: 0, left: 0, right: 0, child: GlassTopBar(title: 'Cari Menu', subtitle: 'Semua menu Ruang Belajar')),
        ]),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w900, color: kNavy, fontSize: 16)),
      );
}
