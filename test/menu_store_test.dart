// Uji menu sinkron (menu.json) + pembuat berkas server/menu.json.
//
// Membuat ulang server/menu.json dari menu_data.dart (bila menu bawaan diubah):
//   PowerShell:  $env:MENU_EXPORT=1; flutter test test/menu_store_test.dart; Remove-Item Env:MENU_EXPORT
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ruangbelajar/menu_data.dart';
import 'package:ruangbelajar/menu_store.dart';
import 'package:ruangbelajar/screens/search_page.dart';

void main() {
  test('menu bawaan → JSON → menu: isinya sama persis', () {
    final json = jsonDecode(jsonEncode(menusToJson()));
    final back = parseMenus(json, const {});
    for (final e in kMenuDefaults.entries) {
      expect(_dump(back[e.key]), _dump(e.value), reason: 'bagian ${e.key}');
    }
  });

  test('JSON memakai {"ref"} untuk menu yang dipakai ulang', () {
    final s = (menusToJson()['sections'] as Map)['layanan'] as Map;
    expect((s['children'] as List).first, {'ref': 'presensi'});
  });

  test('bagian yang tidak ada / rusak memakai menu bawaan', () {
    final m = parseMenus({
      'sections': {
        'tugas': {'title': 'Tugas Baru', 'icon': 'assignment', 'color': 'coral', 'children': [
          {'title': 'Tautan', 'url': 'https://dosenmarsono.estate/x'},
          {'title': 'Tidak aman', 'url': 'http://x'}, // dilewati
          {'title': ''}, // dilewati
        ]},
        'ujian': 'rusak',
      }
    });
    final tugasBaru = m['tugas'] as M;
    expect(tugasBaru.title, 'Tugas Baru');
    expect(tugasBaru.children.map((c) => c.title), ['Tautan']);
    expect(identical(m['ujian'], ujian), isTrue);
    expect(identical(m['arena'], arena), isTrue);
  });

  test('perubahan satu bagian ikut terlihat di bagian yang merujuknya', () {
    final raw = jsonDecode(jsonEncode(menusToJson())) as Map;
    (raw['sections'] as Map)['presensi'] = {'title': 'Presensi Baru', 'url': 'https://dosenmarsono.estate/p'};
    final m = parseMenus(raw);
    expect((m['layanan'] as M).children.first.title, 'Presensi Baru');
    expect((m['favorit'] as List<M>).first.title, 'Presensi Baru');
  });

  test('rujukan melingkar tidak membuat aplikasi macet', () {
    final m = parseMenus({
      'sections': {
        'tugas': {'title': 'A', 'children': [{'ref': 'tugas'}]},
      }
    });
    expect(m['tugas'], isNotNull);
  });

  test('cari menu: tanpa beda huruf besar/kecil, semua kata harus cocok, tanpa duplikat', () {
    final leaves = MenuStore.instance.leaves;
    final bf = searchMenus(leaves, 'FORECAST');
    expect(bf.map((h) => h.$1.title), contains('Business Forecasting'));
    expect(searchMenus(leaves, 'upload terpadu').every((h) => '${h.$1.title} ${h.$1.sub} ${h.$2}'.toLowerCase().contains('upload')), isTrue);
    expect(searchMenus(leaves, 'zzzz-tidak-ada'), isEmpty);
    expect(searchMenus(leaves, '   '), isEmpty);
    final urls = [for (final m in leaves.keys) menuKey(m)];
    expect(urls.toSet().length, urls.length);
  });

  test('server/menu.json sama dengan menu bawaan', () {
    final f = File('server/menu.json');
    final want = '${const JsonEncoder.withIndent('  ').convert(menusToJson())}\n';
    if (Platform.environment['MENU_EXPORT'] == '1') f.writeAsStringSync(want);
    expect(f.readAsStringSync().replaceAll('\r\n', '\n'), want,
        reason: 'Jalankan ulang dengan MENU_EXPORT=1 untuk memperbarui server/menu.json');
  });
}

String _dump(Object? v) {
  if (v is List) return '[${v.map(_dump).join(',')}]';
  if (v is! M) return '$v';
  return '${v.title}|${v.sub}|${v.icon.codePoint}|${v.color.toARGB32()}|${v.url}|${v.route}|${v.tag}|${v.soon}'
      '{${v.children.map(_dump).join(',')}}';
}
