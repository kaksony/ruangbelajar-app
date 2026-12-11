// Tampilan berkas untuk peserta di Android: halaman penampil bekerja di balik layar dan mengirim tiap halaman
// sebagai gambar. WebView tidak ditampilkan sama sekali, sehingga tidak ada lagi kotak putih/hitam yang bergeser.
import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// Satu halaman: gambar beserta perbandingan lebar:tingginya.
typedef HalamanGambar = ({Uint8List data, double rasio});

/// Menampung pesan dari halaman penampil (kanal SmImg).
class SlideGambarController extends ChangeNotifier {
  String nama = 'Presentasi';
  String jenis = '';
  String pesan = 'Menyiapkan presentasi…';
  int hal = 1;
  int jumlah = 0;
  double? gulir; // posisi gulir dosen (0..1) untuk Word/Excel
  List<HalamanGambar?> halaman = const [];

  int _kunci = 0;
  int _banyak = 0;

  bool get dokumen => jenis == 'docx' || jenis == 'xlsx';

  void terima(String raw) {
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      switch (m['t']) {
        case 'msg':
          pesan = '${m['s'] ?? ''}';
        case 'sc':
          gulir = (m['v'] as num).toDouble().clamp(0.0, 1.0);
        case 'start':
          // Halaman lama tetap tampil sampai gambar baru pertama tiba (tidak berkedip).
          _kunci = (m['key'] as num).toInt();
          _banyak = (m['count'] as num).toInt();
          jenis = '${m['kind']}';
          nama = '${m['name'] ?? ''}';
          hal = (m['n'] as num).toInt();
          jumlah = (m['pages'] as num?)?.toInt() ?? 0;
          pesan = '';
        case 'img':
          if ((m['key'] as num).toInt() != _kunci) return;
          final i = (m['i'] as num).toInt();
          final src = '${m['src']}';
          if (i == 0) halaman = List<HalamanGambar?>.filled(_banyak, null);
          if (i >= halaman.length) return;
          halaman[i] = (
            data: base64Decode(src.substring(src.indexOf(',') + 1)),
            rasio: (m['w'] as num) / (m['h'] as num),
          );
        default:
          return;
      }
      notifyListeners();
    } catch (_) {}
  }
}

class SlideGambar extends StatefulWidget {
  const SlideGambar({super.key, required this.c});

  final SlideGambarController c;

  @override
  State<SlideGambar> createState() => _SlideGambarState();
}

class _SlideGambarState extends State<SlideGambar> {
  final TransformationController _geser = TransformationController();
  final ScrollController _gulir = ScrollController();
  double _zoom = 1;
  String _tampil = '';
  double? _gulirTerakhir;
  Size _ukuran = Size.zero;

  @override
  void initState() {
    super.initState();
    widget.c.addListener(_berubah);
  }

  @override
  void dispose() {
    widget.c.removeListener(_berubah);
    _geser.dispose();
    _gulir.dispose();
    super.dispose();
  }

  void _berubah() {
    final c = widget.c;
    final kunci = '${c.nama}:${c.hal}';
    final gantiHalaman = kunci != _tampil;
    if (gantiHalaman) {
      _tampil = kunci;
      _zoom = 1;
      _geser.value = Matrix4.identity();
      _gulirTerakhir = null;
    }
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_gulir.hasClients) return;
      if (gantiHalaman) _gulir.jumpTo(0);
      final v = c.gulir;
      if (v != null && v != _gulirTerakhir && c.halaman.every((h) => h != null)) {
        _gulirTerakhir = v;
        _gulir.jumpTo(v * _gulir.position.maxScrollExtent);
      }
    });
  }

  /// Tombol − / ▣ / + (d = 0 berarti kembali pas layar).
  void _ubahZoom(double d) {
    setState(() => _zoom = d == 0 ? 1 : (_zoom + d).clamp(1.0, 4.0));
    final k = _zoom;
    _geser.value = Matrix4.identity()
      ..translateByDouble(_ukuran.width * (1 - k) / 2, _ukuran.height * (1 - k) / 2, 0, 1)
      ..scaleByDouble(k, k, k, 1);
  }

  // Teks, bukan Icons: ikon baru tidak ikut terkirim lewat patch.
  Widget _tombol(String tanda, double d) => TextButton(
        style: TextButton.styleFrom(
          foregroundColor: Colors.white,
          minimumSize: const Size(40, 36),
          padding: EdgeInsets.zero,
        ),
        onPressed: () => _ubahZoom(d),
        child: Text(tanda, style: const TextStyle(fontSize: 20)),
      );

  Widget _gambar(HalamanGambar h) => AspectRatio(
        aspectRatio: h.rasio,
        child: Image.memory(h.data, fit: BoxFit.fill, gaplessPlayback: true, filterQuality: FilterQuality.medium),
      );

  Widget _isi() {
    final c = widget.c;
    final ada = c.halaman.whereType<HalamanGambar>().toList();
    if (ada.isEmpty) return const SizedBox.expand();
    return LayoutBuilder(builder: (context, batas) {
      _ukuran = batas.biggest;
      if (!c.dokumen) {
        // PPT / PDF: satu halaman pas layar, bisa dicubit untuk memperbesar.
        return InteractiveViewer(
          transformationController: _geser,
          maxScale: 5,
          child: SizedBox.fromSize(size: _ukuran, child: Center(child: _gambar(ada.first))),
        );
      }
      // Word / Excel: selebar layar, digulir ke bawah.
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: batas.maxWidth * _zoom,
          height: batas.maxHeight,
          child: ListView.builder(
            controller: _gulir,
            padding: EdgeInsets.zero,
            itemCount: ada.length,
            itemBuilder: (_, i) => _gambar(ada[i]),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return ColoredBox(
      color: const Color(0xFF0B0B0D),
      child: Column(children: [
        Container(
          height: 40,
          color: const Color(0xFF17171A),
          padding: const EdgeInsets.only(left: 10),
          child: Row(children: [
            Expanded(
              child: Text(c.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
            ),
            if (c.jenis.isNotEmpty && c.jenis != 'docx')
              Text('${c.hal} / ${c.jumlah}', style: const TextStyle(color: Colors.white, fontSize: 13)),
            _tombol('−', -0.5),
            _tombol('▣', 0),
            _tombol('+', 0.5),
          ]),
        ),
        Expanded(
          child: Stack(children: [
            Positioned.fill(child: _isi()),
            if (c.pesan.isNotEmpty)
              Center(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(12),
                  color: Colors.black87,
                  child: Text(c.pesan, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}
