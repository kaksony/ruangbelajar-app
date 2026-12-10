// Halaman "menu di dalam menu": menampilkan isi sebuah menu, lalu isinya lagi, dan seterusnya.
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../glass.dart';
import '../layout.dart';
import '../meet/api.dart' show extractCode;
import '../meet/join_page.dart';
import '../menu_data.dart';
import '../menu_store.dart';
import '../theme.dart';
import 'dosen_pages.dart';
import 'web_page.dart';

/// Tautan Sony Meet (Kelas Live), mis. https://dosenmarsono.estate/sonymeet/?m=KODE.
bool isSonyMeetUrl(String url) {
  final u = Uri.tryParse(url);
  return u != null && u.host == 'dosenmarsono.estate' && u.pathSegments.firstOrNull == 'sonymeet';
}

/// Membuka sebuah menu sesuai jenisnya: grup → halaman menu, route → halaman native, url → halaman web.
void openMenu(BuildContext context, M m) {
  if (m.soon) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${m.title} segera hadir. Nantikan pembaruannya!')));
    return;
  }
  final Widget page;
  if (m.isGroup) {
    page = MenuPage(menu: m);
  } else if (m.route != null) {
    page = dosenRoute(m.route!);
  } else if (m.url != null) {
    // Pratinjau di browser (Flutter Web) tidak punya WebView → buka di tab baru. Di HP tetap di dalam aplikasi.
    if (kIsWeb) {
      MenuStore.instance.markOpened(m);
      launchExternal(Uri.parse(m.url!));
      return;
    }
    // Kelas Live: di Android native; iPhone/iPad tetap memakai web.
    final native = defaultTargetPlatform == TargetPlatform.android && isSonyMeetUrl(m.url!);
    final code = native ? extractCode(m.url!) : '';
    page = native ? MeetJoinPage(code: code == m.url ? '' : code) : WebPage(title: m.title, url: m.url!);
  } else {
    return;
  }
  if (!m.isGroup) MenuStore.instance.markOpened(m);
  Navigator.of(context).push(smoothRoute(page));
}

/// Kepala halaman berkaca dengan tombol kembali (dipakai semua halaman turunan).
class GlassTopBar extends StatelessWidget {
  const GlassTopBar({super.key, required this.title, this.subtitle = '', this.actions = const []});
  final String title;
  final String subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Glass(
      blur: true,
      radius: 0,
      opacity: 0.45,
      shadow: false,
      padding: EdgeInsets.fromLTRB(4, top + 4, 8, 8),
      child: Row(children: [
        IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kNavy),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: kNavy)),
            if (subtitle.isNotEmpty)
              Text(subtitle,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: kMuted)),
          ]),
        ),
        ...actions,
      ]),
    );
  }
}

class MenuPage extends StatelessWidget {
  const MenuPage({super.key, required this.menu});
  final M menu;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: LiquidBackground(
        child: Stack(children: [
          LayoutBuilder(builder: (context, c) {
            final side = sidePad(c.maxWidth);
            return ListView(
              padding: EdgeInsets.fromLTRB(side, top + 76, side, 32),
              children: [
                FadeSlideIn(child: _Hero(menu: menu)),
                const SizedBox(height: 16),
                AdaptiveTiles(children: [
                  for (var i = 0; i < menu.children.length; i++)
                    FadeSlideIn(delay: Duration(milliseconds: 40 * i), child: MenuTile(m: menu.children[i])),
                ]),
              ],
            );
          }),
          Positioned(top: 0, left: 0, right: 0, child: GlassTopBar(title: menu.title, subtitle: menu.sub)),
        ]),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.menu});
  final M menu;

  @override
  Widget build(BuildContext context) {
    return Glass(
      padding: const EdgeInsets.all(18),
      child: Row(children: [
        GlassIcon(icon: menu.icon, color: menu.color, size: 62),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(menu.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kNavy)),
            if (menu.sub.isNotEmpty) Text(menu.sub, style: const TextStyle(color: kMuted)),
            const SizedBox(height: 4),
            Text('${menu.children.length} menu', style: TextStyle(color: menu.color, fontWeight: FontWeight.w700)),
          ]),
        ),
      ]),
    );
  }
}

/// Satu baris menu berkaca.
class MenuTile extends StatelessWidget {
  const MenuTile({super.key, required this.m});
  final M m;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => openMenu(context, m),
      child: Opacity(
        opacity: m.soon ? 0.6 : 1,
        child: Glass(
          radius: 22,
          padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
          child: Row(children: [
            GlassIcon(icon: m.icon, color: m.color, size: 46),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(
                    child: Text(m.title,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: kNavy)),
                  ),
                  if (m.tag != null) ...[const SizedBox(width: 6), TagChip(m.tag!)],
                  if (m.soon) ...[const SizedBox(width: 6), const TagChip('SEGERA')],
                ]),
                if (m.sub.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(m.sub, style: const TextStyle(fontSize: 12.5, color: kMuted)),
                  ),
              ]),
            ),
            Icon(
              m.isGroup ? Icons.chevron_right_rounded : Icons.arrow_outward_rounded,
              color: kNavy.withValues(alpha: 0.45),
            ),
          ]),
        ),
      ),
    );
  }
}
