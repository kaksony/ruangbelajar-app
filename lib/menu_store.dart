// Menu yang SINKRON dengan web: dibaca dari https://dosenmarsono.estate/ruangbelajar/menu.json.
//
// - Ubah menu cukup dengan mengedit berkas server/menu.json lalu unggah ke hosting (folder /ruangbelajar).
//   Semua HP ikut berubah saat aplikasi dibuka berikutnya — tanpa build, tanpa patch.
// - Menu terakhir yang berhasil diunduh disimpan di HP → tetap tampil saat offline.
// - Bila berkas belum ada / rusak, dipakai menu bawaan dari menu_data.dart (bagian per bagian).
//
// Format menu.json:
//   {"version": 1, "sections": {"presensi": {node}, "favorit": [node, ...], ...}}
//   node = {"title", "sub", "icon", "color", "url" | "route" | "children": [...], "tag", "soon"}
//        atau {"ref": "namaBagian"} untuk memakai ulang bagian lain (mis. presensi di dalam Layanan).
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'menu_data.dart';
import 'theme.dart';

const kMenuUrl = 'https://dosenmarsono.estate/ruangbelajar/menu.json';
const _kCacheKey = 'menu_json';
const _kRecentKey = 'menu_recent';

/// Identitas sebuah menu yang dapat dibuka (alamat web atau halaman native).
String menuKey(M m) => m.url ?? (m.route != null ? 'route:${m.route}' : 'title:${m.title}');

// ───────────────────────── Ikon & warna yang boleh dipakai di menu.json ─────────────────────────

const kMenuIcons = <String, IconData>{
  'abc': Icons.abc_rounded,
  'account_tree': Icons.account_tree_rounded,
  'admin_panel_settings': Icons.admin_panel_settings_rounded,
  'apps': Icons.apps_rounded,
  'archive': Icons.archive_rounded,
  'article': Icons.article_rounded,
  'assignment': Icons.assignment_rounded,
  'assignment_late': Icons.assignment_late_rounded,
  'auto_awesome': Icons.auto_awesome_rounded,
  'auto_stories': Icons.auto_stories_rounded,
  'biotech': Icons.biotech_rounded,
  'book': Icons.book_rounded,
  'calculate': Icons.calculate_rounded,
  'calendar_month': Icons.calendar_month_rounded,
  'campaign': Icons.campaign_rounded,
  'cases': Icons.cases_rounded,
  'casino': Icons.casino_rounded,
  'celebration': Icons.celebration_rounded,
  'chat': Icons.chat_rounded,
  'circle': Icons.circle_outlined,
  'cloud_upload': Icons.cloud_upload_rounded,
  'co_present': Icons.co_present_rounded,
  'dashboard_customize': Icons.dashboard_customize_rounded,
  'description': Icons.description_rounded,
  'diversity_3': Icons.diversity_3_rounded,
  'download': Icons.download_rounded,
  'draw': Icons.draw_rounded,
  'drive_folder_upload': Icons.drive_folder_upload_rounded,
  'edit_note': Icons.edit_note_rounded,
  'emoji_events': Icons.emoji_events_rounded,
  'event': Icons.event_rounded,
  'event_note': Icons.event_note_rounded,
  'fact_check': Icons.fact_check_rounded,
  'feed': Icons.feed_rounded,
  'flag': Icons.flag_rounded,
  'folder_shared': Icons.folder_shared_rounded,
  'format_quote': Icons.format_quote_rounded,
  'functions': Icons.functions_rounded,
  'grading': Icons.grading_rounded,
  'groups': Icons.groups_rounded,
  'handshake': Icons.handshake_rounded,
  'history_edu': Icons.history_edu_rounded,
  'home': Icons.home_rounded,
  'how_to_reg': Icons.how_to_reg_rounded,
  'info': Icons.info_rounded,
  'inventory': Icons.inventory_rounded,
  'inventory_2': Icons.inventory_2_rounded,
  'leaderboard': Icons.leaderboard_rounded,
  'library_books': Icons.library_books_rounded,
  'lightbulb': Icons.lightbulb_rounded,
  'link': Icons.link_rounded,
  'login': Icons.login_rounded,
  'mail': Icons.mail_rounded,
  'menu_book': Icons.menu_book_rounded,
  'monitor_heart': Icons.monitor_heart_rounded,
  'notifications': Icons.notifications_rounded,
  'person': Icons.person_rounded,
  'picture_as_pdf': Icons.picture_as_pdf_rounded,
  'pie_chart': Icons.pie_chart_rounded,
  'play_circle': Icons.play_circle_rounded,
  'public': Icons.public_rounded,
  'query_stats': Icons.query_stats_rounded,
  'quiz': Icons.quiz_rounded,
  'rocket_launch': Icons.rocket_launch_rounded,
  'rowing': Icons.rowing_rounded,
  'school': Icons.school_rounded,
  'science': Icons.science_rounded,
  'slideshow': Icons.slideshow_rounded,
  'spellcheck': Icons.spellcheck_rounded,
  'sports_esports': Icons.sports_esports_rounded,
  'star': Icons.star_rounded,
  'storefront': Icons.storefront_rounded,
  'timer': Icons.timer_rounded,
  'title': Icons.title_rounded,
  'verified': Icons.verified_rounded,
  'verified_user': Icons.verified_user_rounded,
  'videocam': Icons.videocam_rounded,
  'volunteer_activism': Icons.volunteer_activism_rounded,
  'web': Icons.web_rounded,
  'work': Icons.work_rounded,
  'work_history': Icons.work_history_rounded,
};

const kMenuColors = <String, Color>{
  'navy': kNavy,
  'blue': kBlue,
  'sky': kSky,
  'gold': kGold,
  'mint': kMint,
  'coral': kCoral,
  'purple': kPurple,
  'muted': kMuted,
};

String? _keyOf<T>(Map<String, T> map, T v) {
  for (final e in map.entries) {
    if (e.value == v) return e.key;
  }
  return null;
}

// ───────────────────────── Bagian menu ─────────────────────────

/// Menu bawaan (dipakai bila menu.json belum ada atau rusak). Nama kunci = nama bagian di menu.json.
const Map<String, Object> kMenuDefaults = {
  'presensi': presensi,
  'bahanAjar': bahanAjar,
  'tugas': tugas,
  'ujian': ujian,
  'liveScore': liveScore,
  'aiCourse': aiCourse,
  'semesterPendek': semesterPendek,
  'bimbingan': bimbingan,
  'zoom': zoom,
  'layanan': layanan,
  'arena': arena,
  'pakta': pakta,
  'bandel': bandel,
  'works': works,
  'areaDosen': areaDosen,
  'webMenu': webMenu,
  'favorit': favorit,
  'presensiCepat': presensiCepat,
  'belajar': belajarGrid,
  'profilDosen': profilDosen,
  'akses': aksesCepat,
  'banner': bannerBeranda,
};

// ───────────────────────── JSON → menu ─────────────────────────

class _Parser {
  _Parser(this.raw, this.fallback);
  final Map raw;
  final Map<String, Object> fallback;
  final _done = <String, Object>{};
  final _busy = <String>{};

  Object? section(String name) {
    if (_done.containsKey(name)) return _done[name];
    if (_busy.contains(name)) return null; // rujukan melingkar
    _busy.add(name);
    Object? out;
    final v = raw[name];
    if (v is List) {
      final l = [for (final e in v) node(e)].whereType<M>().toList();
      if (l.isNotEmpty) out = l;
    } else if (v != null) {
      out = node(v);
    }
    _busy.remove(name);
    out ??= fallback[name];
    if (out != null) _done[name] = out;
    return out;
  }

  M? node(Object? v) {
    if (v is! Map) return null;
    final ref = v['ref'];
    if (ref is String) {
      final s = section(ref);
      return s is M ? s : null;
    }
    final title = (v['title'] ?? '').toString().trim();
    if (title.isEmpty) return null;
    final url = (v['url'] ?? '').toString().trim();
    final route = (v['route'] ?? '').toString().trim();
    final kids = v['children'] is List ? [for (final c in v['children'] as List) node(c)].whereType<M>().toList() : <M>[];
    final tag = (v['tag'] ?? '').toString().trim();
    final soon = v['soon'] == true;
    final hasUrl = url.startsWith('https://');
    final hasRoute = kNativeRoutes.contains(route);
    if (kids.isEmpty && !hasUrl && !hasRoute && !soon) return null; // menu tanpa tujuan dilewati
    return M(
      title,
      sub: (v['sub'] ?? '').toString(),
      icon: kMenuIcons[v['icon']] ?? Icons.circle_outlined,
      color: kMenuColors[v['color']] ?? kBlue,
      url: kids.isEmpty && hasUrl ? url : null,
      route: kids.isEmpty && !hasUrl && hasRoute ? route : null,
      children: kids,
      tag: tag.isEmpty ? null : tag.toUpperCase(),
      soon: soon,
    );
  }
}

/// Halaman native yang dikenal aplikasi (lihat dosen_pages.dart).
const kNativeRoutes = {'profil', 'about', 'history', 'reflection', 'contact'};

/// Ubah isi menu.json menjadi bagian-bagian menu. Bagian yang tidak ada / rusak memakai [fallback].
/// Tidak pernah melempar galat.
Map<String, Object> parseMenus(Object? json, [Map<String, Object>? fallback]) {
  final fb = fallback ?? kMenuDefaults;
  final raw = json is Map && json['sections'] is Map ? json['sections'] as Map : const {};
  final p = _Parser(raw, fb);
  final out = <String, Object>{};
  for (final k in {...fb.keys, ...raw.keys.whereType<String>()}) {
    final v = p.section(k);
    if (v != null) out[k] = v;
  }
  return out;
}

// ───────────────────────── menu → JSON (untuk membuat server/menu.json) ─────────────────────────

Map<String, Object?> menusToJson([Map<String, Object>? sections]) {
  final s = sections ?? kMenuDefaults;
  Object? enc(M m, String? self) {
    for (final e in s.entries) {
      if (e.key != self && identical(e.value, m)) return {'ref': e.key};
    }
    final icon = _keyOf(kMenuIcons, m.icon);
    final color = _keyOf(kMenuColors, m.color);
    if (icon == null) throw ArgumentError('Ikon menu "${m.title}" belum terdaftar di kMenuIcons');
    if (color == null) throw ArgumentError('Warna menu "${m.title}" belum terdaftar di kMenuColors');
    return {
      'title': m.title,
      if (m.sub.isNotEmpty) 'sub': m.sub,
      'icon': icon,
      'color': color,
      if (m.url != null) 'url': m.url,
      if (m.route != null) 'route': m.route,
      if (m.tag != null) 'tag': m.tag,
      if (m.soon) 'soon': true,
      if (m.isGroup) 'children': [for (final c in m.children) enc(c, null)],
    };
  }

  return {
    'version': 1,
    'tahunAjar': kTahunAjar,
    'sections': {
      for (final e in s.entries)
        e.key: e.value is List ? [for (final m in e.value as List<M>) enc(m, null)] : enc(e.value as M, e.key),
    },
  };
}

// ───────────────────────── Penyimpan menu ─────────────────────────

class MenuStore extends ChangeNotifier {
  MenuStore._();
  static final MenuStore instance = MenuStore._();

  Map<String, Object> _s = kMenuDefaults;

  /// Label tahun ajaran (kunci "tahunAjar" di menu.json).
  String tahunAjar = kTahunAjar;

  /// true bila menu sedang memakai data dari web (bukan bawaan aplikasi).
  bool fromWeb = false;

  M one(String name) => (_s[name] ?? kMenuDefaults[name]) as M;
  List<M> list(String name) => (_s[name] ?? kMenuDefaults[name]) as List<M>;

  M get presensi => one('presensi');
  M get bahanAjar => one('bahanAjar');
  M get tugas => one('tugas');
  M get ujian => one('ujian');
  M get liveScore => one('liveScore');
  M get aiCourse => one('aiCourse');
  M get zoom => one('zoom');
  M get layanan => one('layanan');
  M get arena => one('arena');
  M get pakta => one('pakta');
  M get bandel => one('bandel');
  M get works => one('works');
  M get areaDosen => one('areaDosen');
  M get webMenu => one('webMenu');
  List<M> get favorit => list('favorit');
  List<M> get presensiCepat => list('presensiCepat');
  List<M> get belajar => list('belajar');
  List<M> get profilDosen => list('profilDosen');
  List<M> get akses => list('akses');
  List<M> get banner => list('banner');

  /// Semua menu yang bisa dibuka (bukan grup), tanpa duplikat — untuk pencarian & "Terakhir Dibuka".
  /// Nilai map = jalur menu, mis. "Layanan Akademik › Bahan Ajar".
  Map<M, String> get leaves {
    final out = <String, (M, String)>{};
    void walk(M m, String path) {
      if (m.isGroup) {
        final p = path.isEmpty ? m.title : '$path › ${m.title}';
        for (final c in m.children) {
          walk(c, p);
        }
      } else {
        out.putIfAbsent(menuKey(m), () => (m, path));
      }
    }

    for (final v in _s.values) {
      if (v is M) walk(v, '');
      if (v is List<M>) {
        for (final m in v) {
          walk(m, '');
        }
      }
    }
    return {for (final e in out.values) e.$1: e.$2};
  }

  // ───── Terakhir dibuka (tersimpan di HP) ─────
  List<String> _recent = const [];

  List<M> get recent {
    final byKey = {for (final m in leaves.keys) menuKey(m): m};
    return [for (final k in _recent) byKey[k]].whereType<M>().toList();
  }

  Future<void> markOpened(M m) async {
    if (m.isGroup || m.soon) return;
    final k = menuKey(m);
    _recent = [k, ..._recent.where((e) => e != k)].take(8).toList();
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_kRecentKey, _recent);
  }

  bool _apply(String body) {
    try {
      final j = jsonDecode(body);
      if (j is! Map || j['sections'] is! Map) return false;
      _s = parseMenus(j);
      final ta = (j['tahunAjar'] ?? '').toString().trim();
      tahunAjar = ta.isEmpty ? kTahunAjar : ta;
      fromWeb = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Muat menu tersimpan (cepat, tanpa internet) lalu perbarui dari web di latar belakang.
  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _recent = p.getStringList(_kRecentKey) ?? const [];
    final cached = p.getString(_kCacheKey);
    if (cached != null && _apply(cached)) notifyListeners();
    refresh();
  }

  Future<void> refresh() async {
    try {
      final r = await http.get(Uri.parse(kMenuUrl)).timeout(const Duration(seconds: 8));
      if (r.statusCode != 200) return;
      final body = utf8.decode(r.bodyBytes);
      if (!_apply(body)) return;
      final p = await SharedPreferences.getInstance();
      await p.setString(_kCacheKey, body);
      notifyListeners();
    } catch (_) {
      // offline / berkas belum diunggah: tetap pakai menu tersimpan atau bawaan
    }
  }
}
