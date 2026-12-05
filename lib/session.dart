// Sesi mahasiswa (login sekali, tersimpan di HP) + pengumuman dari hosting.
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const kProdi = {'MR': 'Manajemen Ritel', 'BD': 'Bisnis Digital'};
const kKelas = {
  'MR': ['MR-A', 'MR-B', 'MR-C', 'MR-D'],
  'BD': ['BD-A', 'BD-B', 'BD-C'],
};

// ───────────────────────── Kode akses ─────────────────────────
// Kode akses TIDAK ditulis terang di kode (repo GitHub publik). Yang disimpan hanya sidik SHA-256 dari
// "ruangbelajar:<kode>". Ganti kode = hitung sidik baru (lihat README "Ganti kode akses") lalu push.
const kHashDosen = '21da6149a4b1478254164fef9b88d20d35389cf81d2500e0304b7245e60a33ac';
const kHashMahasiswa = 'f151864ed9e05047a5fe5be008d74f2ad1fb150eacd41ed5510969e6d3b181d6';

enum Role { mahasiswa, dosen }

String accessHash(String code) => sha256.convert(utf8.encode('ruangbelajar:$code')).toString();

/// Cocokkan kode akses dengan peran. Spasi di awal/akhir diabaikan; huruf besar/kecil dibedakan.
bool checkAccess(Role role, String code) =>
    accessHash(code.trim()) == (role == Role.dosen ? kHashDosen : kHashMahasiswa);

class Student {
  const Student({
    required this.nim,
    required this.nama,
    required this.prodi,
    required this.kelas,
    this.role = Role.mahasiswa,
  });

  /// Akun dosen (Kak Sony).
  static const dosen =
      Student(nim: 'Dosen', nama: 'Marsono, M.B.A., CFP.', prodi: 'MR', kelas: 'Kak Sony', role: Role.dosen);

  final String nim;
  final String nama;
  final String prodi; // 'MR' / 'BD'
  final String kelas; // mis. 'MR-A'
  final Role role;

  bool get isDosen => role == Role.dosen;

  String get firstName => isDosen ? 'Kak Sony' : nama.trim().split(RegExp(r'\s+')).first;
  String get initials {
    if (isDosen) return 'KS';
    final p = nama.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (p.isEmpty) return '?';
    return (p.first[0] + (p.length > 1 ? p[1][0] : '')).toUpperCase();
  }

  String get prodiName => kProdi[prodi] ?? prodi;
}

/// NIM: 5–20 angka. Nama: minimal 3 huruf.
String? validateNim(String v) {
  final s = v.trim();
  if (s.isEmpty) return 'NIM wajib diisi';
  if (!RegExp(r'^\d{5,20}$').hasMatch(s)) return 'NIM hanya angka (5–20 digit)';
  return null;
}

String? validateNama(String v) {
  final s = v.trim();
  if (s.length < 3) return 'Tulis nama lengkap';
  return null;
}

/// Merapikan nama: "budi  santoso" -> "Budi Santoso".
String tidyName(String v) => v
    .trim()
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty)
    .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
    .join(' ');

class Session extends ChangeNotifier {
  Session._();
  static final Session instance = Session._();

  Student? student;
  bool loaded = false;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final nim = p.getString('nim');
    if (p.getString('role') == 'dosen') {
      student = Student.dosen;
    } else if (nim != null && nim.isNotEmpty) {
      student = Student(
        nim: nim,
        nama: p.getString('nama') ?? '',
        prodi: p.getString('prodi') ?? 'MR',
        kelas: p.getString('kelas') ?? '',
      );
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> login(Student s) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('nim', s.nim);
    await p.setString('nama', s.nama);
    await p.setString('prodi', s.prodi);
    await p.setString('kelas', s.kelas);
    await p.setString('role', s.role.name);
    student = s;
    notifyListeners();
  }

  Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    for (final k in ['nim', 'nama', 'prodi', 'kelas', 'role']) {
      await p.remove(k);
    }
    student = null;
    notifyListeners();
  }
}

// ───────────────────────── Pengumuman ─────────────────────────
// Dosen cukup mengubah satu berkas di hosting (lihat server/pengumuman.json) — tanpa build ulang aplikasi.

const kNewsUrl = 'https://dosenmarsono.estate/ruangbelajar/pengumuman.json';

class News {
  const News({required this.id, required this.title, required this.body, this.date = '', this.url});
  final int id;
  final String title;
  final String body;
  final String date;
  final String? url;
}

const kNewsFallback = [
  News(
    id: 1,
    title: 'Selamat datang di Ruang Belajar',
    body: 'Semua menu web Kak Sony kini ada di satu aplikasi: presensi, bahan ajar, tugas, ujian, '
        'nilai live, AI Course, dan arena ice breaking. Cukup login sekali.',
  ),
];

/// Ubah JSON {"items":[{id,title,body,date,url}]} menjadi daftar (terbaru di atas). Tidak pernah melempar galat.
List<News> parseNews(Object? json) {
  final list = json is Map ? json['items'] : json;
  if (list is! List) return const [];
  final out = <News>[];
  for (final e in list) {
    if (e is! Map) continue;
    final id = int.tryParse('${e['id']}');
    final t = (e['title'] ?? '').toString().trim();
    if (id == null || t.isEmpty) continue;
    final u = (e['url'] ?? '').toString().trim();
    out.add(News(
      id: id,
      title: t,
      body: (e['body'] ?? '').toString(),
      date: (e['date'] ?? '').toString(),
      url: u.startsWith('https://') ? u : null,
    ));
  }
  out.sort((a, b) => b.id.compareTo(a.id));
  return out;
}

class NewsController extends ChangeNotifier {
  NewsController._();
  static final NewsController instance = NewsController._();

  List<News> items = kNewsFallback;
  int _seen = 0;

  bool get hasUnread => items.isNotEmpty && items.first.id > _seen;

  Future<void> refresh() async {
    final p = await SharedPreferences.getInstance();
    _seen = p.getInt('news_seen') ?? 0;
    try {
      final r = await http.get(Uri.parse(kNewsUrl)).timeout(const Duration(seconds: 8));
      if (r.statusCode == 200) {
        final n = parseNews(jsonDecode(utf8.decode(r.bodyBytes)));
        if (n.isNotEmpty) items = n;
      }
    } catch (_) {
      // offline / berkas belum diunggah: pakai pengumuman bawaan
    }
    notifyListeners();
  }

  Future<void> markRead() async {
    if (items.isEmpty) return;
    _seen = items.first.id;
    final p = await SharedPreferences.getInstance();
    await p.setInt('news_seen', _seen);
    notifyListeners();
  }
}
