// Pengumuman dari dosen (diambil dari hosting; titik merah di ikon surat bila ada yang baru).
import 'package:material_ui/material_ui.dart';

import '../glass.dart';
import '../menu_data.dart';
import '../session.dart';
import '../theme.dart';
import 'menu_page.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});
  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  final _n = NewsController.instance;

  @override
  void initState() {
    super.initState();
    _n.refresh().then((_) => _n.markRead());
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: LiquidBackground(
        child: Stack(children: [
          ListenableBuilder(
            listenable: _n,
            builder: (c, _) => RefreshIndicator(
              edgeOffset: top + 70,
              onRefresh: _n.refresh,
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, top + 76, 16, 32),
                children: [
                  for (var i = 0; i < _n.items.length; i++)
                    FadeSlideIn(
                      delay: Duration(milliseconds: 50 * i),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _NewsCard(item: _n.items[i]),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GlassTopBar(title: 'Pengumuman', subtitle: 'Kabar terbaru dari Kak Sony'),
          ),
        ]),
      ),
    );
  }
}

class _NewsCard extends StatelessWidget {
  const _NewsCard({required this.item});
  final News item;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: item.url == null ? null : () => openMenu(context, M(item.title, url: item.url)),
      child: Glass(
        padding: const EdgeInsets.all(16),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const GlassIcon(icon: Icons.campaign_rounded, color: kCoral, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.title, style: const TextStyle(fontWeight: FontWeight.w900, color: kNavy, fontSize: 15.5)),
              if (item.date.isNotEmpty)
                Text(item.date, style: const TextStyle(color: kBlue, fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(item.body, style: const TextStyle(height: 1.35)),
              if (item.url != null)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text('Buka →', style: TextStyle(color: kBlue, fontWeight: FontWeight.w800)),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}
