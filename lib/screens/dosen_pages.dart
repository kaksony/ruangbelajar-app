// Halaman native tentang dosen: My Home, About Me, History, Reflection, Kontak (isi dari web).
import 'package:material_ui/material_ui.dart';

import '../glass.dart';
import '../layout.dart';
import '../menu_data.dart';
import '../theme.dart';
import 'menu_page.dart';
import 'web_page.dart';

// Setiap halaman native punya tombol "Versi web" ke halaman aslinya, agar isinya selalu bisa dicocokkan.
Widget dosenRoute(String route) => switch (route) {
      'about' => const _Page(title: 'About Me', sub: "Don't judge a book by its cover", web: '$kWeb/about.html', children: [AboutSection()]),
      'history' => const _Page(title: 'History', sub: 'Pendidikan & pengalaman', web: '$kWeb/resume.html', children: [HistorySection()]),
      'reflection' => const _Page(title: 'Reflection', sub: 'What our students have to say', web: '$kWeb/testimonials.html', children: [ReflectionSection()]),
      'contact' => const _Page(title: 'Kontak', sub: 'Do you have any problems with me?', web: kWeb, children: [ContactSection()]),
      _ => const _Page(title: 'My Home', sub: 'Profil dosen', web: '$kWeb/welcome.html', children: [ProfileCard(), SizedBox(height: 14), AboutSection()]),
    };

class _Page extends StatelessWidget {
  const _Page({required this.title, required this.sub, required this.web, required this.children});
  final String title;
  final String sub;
  final String web;
  final List<Widget> children;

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
              children: [for (final c in children) FadeSlideIn(child: c)],
            );
          }),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GlassTopBar(title: title, subtitle: sub, actions: [
              IconButton(
                tooltip: 'Versi web',
                icon: const Icon(Icons.public_rounded, color: kNavy),
                onPressed: () => Navigator.of(context).push(smoothRoute(WebPage(title: title, url: web))),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

Widget _h(String t) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(t, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: kNavy)),
    );

class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Glass(
      padding: const EdgeInsets.all(18),
      child: Row(children: [
        Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(colors: [kNavy, kBlue]),
            border: Border.all(color: Colors.white, width: 2.5),
          ),
          child: const Text('KS', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Marsono, M.B.A., CFP.', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kNavy)),
            Text('Kak Sony · Dosen Institut Teknologi dan Bisnis Tuban', style: TextStyle(color: kMuted)),
            SizedBox(height: 4),
            Text('Prodi Manajemen Ritel · Bidang Manajemen',
                style: TextStyle(color: kBlue, fontWeight: FontWeight.w700, fontSize: 12.5)),
          ]),
        ),
      ]),
    );
  }
}

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  static const _skills = {
    'Blogger': 0.95,
    'MS Office': 0.90,
    'SPSS': 0.85,
    'WordPress': 0.85,
    'Canva (edit foto)': 0.75,
    'CapCut & DaVinci Resolve': 0.70,
  };

  @override
  Widget build(BuildContext context) {
    Widget chips(List<String> l, Color c) => Wrap(spacing: 8, runSpacing: 8, children: [
          for (final s in l)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: c.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.withValues(alpha: 0.3)),
              ),
              child: Text(s, style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 12.5)),
            ),
        ]);
    return Column(children: [
      Glass(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _h('Keahlian'),
          chips(const ['Marketing', 'Management', 'Human Resource Management', 'Financial (Banking, Retail, UMKM)'], kBlue),
          const SizedBox(height: 16),
          _h('Minat Riset'),
          chips(const ['Marketing', 'Management', 'SDM', 'Keuangan', 'Credit Loans (Bank & Pinjol)'], kPurple),
        ]),
      ),
      const SizedBox(height: 14),
      Glass(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _h('Skills'),
          for (final e in _skills.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w700))),
                  Text('${(e.value * 100).round()}%', style: const TextStyle(color: kMuted)),
                ]),
                const SizedBox(height: 4),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: e.value),
                  duration: const Duration(milliseconds: 1100),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, __) => ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: LinearProgressIndicator(
                      value: v,
                      minHeight: 8,
                      color: kBlue,
                      backgroundColor: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 14),
      const _Links(),
    ]);
  }
}

class _Links extends StatelessWidget {
  const _Links();

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      MenuTile(
        m: const M('About Me di web',
            sub: 'Termasuk tautan Data PDDikti', icon: Icons.account_balance_rounded, color: kNavy, url: '$kWeb/about.html'),
      ),
      const SizedBox(height: 10),
      MenuTile(
        m: const M('LinkedIn',
            sub: 'Marsono, M.B.A., CFP.',
            icon: Icons.work_rounded,
            color: kBlue,
            url: 'https://www.linkedin.com/in/marsono-m-b-a-cfp-b6338431b/'),
      ),
    ]);
  }
}

class HistorySection extends StatelessWidget {
  const HistorySection({super.key});

  static const _edu = [
    ('2020 – 2023', 'Universitas Gadjah Mada', 'MBA · Management'),
    ('2012', 'STIE Totalwin Semarang', 'S.E. · Management'),
    ('2008 – 2012', 'STIE IEU Yogyakarta', 'A.Md. · Management'),
  ];
  static const _work = [
    ('2024 – sekarang', 'Institut Teknologi dan Bisnis Tuban', 'Dosen'),
    ('2015 – 2019', 'PT. Nusantara Sakti (dealer Honda)', 'Branch Head'),
    ('2013 – 2015', 'PT. Ruma (Mapan)', 'Branch Head (ritel)'),
  ];

  @override
  Widget build(BuildContext context) {
    Widget timeline(String title, IconData icon, Color c, List<(String, String, String)> items) => Glass(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [GlassIcon(icon: icon, color: c, size: 40), const SizedBox(width: 10), _h(title)]),
            const SizedBox(height: 6),
            for (var i = 0; i < items.length; i++)
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Column(children: [
                    Container(
                      width: 14,
                      height: 14,
                      margin: const EdgeInsets.only(top: 3),
                      decoration: BoxDecoration(
                          color: c, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                    ),
                    if (i < items.length - 1)
                      Expanded(child: Container(width: 2, color: c.withValues(alpha: 0.3))),
                  ]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(items[i].$1, style: TextStyle(color: c, fontWeight: FontWeight.w800, fontSize: 12)),
                        Text(items[i].$2, style: const TextStyle(fontWeight: FontWeight.w800, color: kNavy)),
                        Text(items[i].$3, style: const TextStyle(color: kMuted)),
                      ]),
                    ),
                  ),
                ]),
              ),
          ]),
        );
    return Column(children: [
      timeline('Pendidikan', Icons.school_rounded, kBlue, _edu),
      const SizedBox(height: 14),
      timeline('Pengalaman', Icons.work_history_rounded, kGold, _work),
    ]);
  }
}

class ReflectionSection extends StatelessWidget {
  const ReflectionSection({super.key});

  static const _names = ['Yuniar Prasista', 'Mei Pujawati', 'Sholikhul Umam', 'Anisa Manda Sari'];

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      for (final n in _names)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Glass(
            radius: 22,
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: kPurple.withValues(alpha: 0.15),
                child: Text(n[0], style: const TextStyle(color: kPurple, fontWeight: FontWeight.w900, fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(n, style: const TextStyle(fontWeight: FontWeight.w800, color: kNavy)),
                  const Text('Prodi Manajemen Ritel', style: TextStyle(color: kMuted, fontSize: 12.5)),
                ]),
              ),
              const Icon(Icons.format_quote_rounded, color: kPurple),
            ]),
          ),
        ),
      const SizedBox(height: 4),
      const MenuTile(
        m: M('Baca testimoni lengkap',
            sub: 'Halaman Reflection di web', icon: Icons.forum_rounded, color: kPurple, url: '$kWeb/testimonials.html'),
      ),
    ]);
  }
}

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    Widget tile(IconData i, Color c, String t, String s, Uri u) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Pressable(
            onTap: () => launchExternal(u),
            child: Glass(
              radius: 22,
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                GlassIcon(icon: i, color: c, size: 46),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t, style: const TextStyle(fontWeight: FontWeight.w800, color: kNavy)),
                    Text(s, style: const TextStyle(color: kMuted)),
                  ]),
                ),
                Icon(Icons.arrow_outward_rounded, color: kNavy.withValues(alpha: 0.45)),
              ]),
            ),
          ),
        );
    return Column(children: [
      tile(Icons.mail_rounded, kCoral, 'Email', 'marsono90@mail.ugm.ac.id', Uri.parse('mailto:marsono90@mail.ugm.ac.id')),
      tile(Icons.camera_alt_rounded, kPurple, 'Instagram', '@sony_ugm', Uri.parse('https://www.instagram.com/sony_ugm/')),
      Glass(
        radius: 22,
        padding: const EdgeInsets.all(14),
        child: const Row(children: [
          GlassIcon(icon: Icons.phone_rounded, color: kMint, size: 46),
          SizedBox(width: 14),
          Expanded(child: Text('Telepon: silakan kontak bagian akademik terlebih dahulu.')),
        ]),
      ),
      const SizedBox(height: 10),
      const MenuTile(
        m: M('Kirim pesan', sub: 'Formulir kontak di web', icon: Icons.send_rounded, color: kBlue, url: '$kWeb/contact.html'),
      ),
    ]);
  }
}
