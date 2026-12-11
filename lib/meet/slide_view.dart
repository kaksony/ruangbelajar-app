// Tampilan presentasi FILE (PDF / Word / Excel / PowerPoint) yang dibagikan host dari versi web.
// Berkas diunduh sekali lalu dirender di HP (bukan video). Peserta Android melihatnya sebagai gambar (slide_gambar.dart).
// Halaman rapat mengirim status slide ke sini (ruang → page) dan halaman yang berpindah seketika (data-packet).
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import 'slide_gambar.dart';
import 'slide_host_html.dart';

/// Word/Excel lebih lebar daripada layar HP: kecilkan #doc agar pas selebar layar (min. 45%).
/// Tombol + / − milik halaman tetap bekerja (mengatur zoom elemen di dalamnya).
const _kPasLebarJs = r'''
(function () {
  var d = document.getElementById('doc'), b = document.getElementById('body');
  if (!d || !b || window.smPas) return;
  function pas() {
    var c = d.firstElementChild; if (!c || d.hidden) return;
    var z = c.style.zoom; d.style.zoom = 1; c.style.zoom = 1;
    var lebar = c.scrollWidth;
    var isi = c.querySelectorAll('table');
    for (var i = 0; i < isi.length; i++) lebar = Math.max(lebar, isi[i].offsetWidth + 40);
    c.style.zoom = z;
    d.style.zoom = Math.max(0.45, Math.min(1, (b.clientWidth - 16) / lebar));
  }
  window.smPas = pas;
  new MutationObserver(function () { setTimeout(pas, 50); }).observe(d, { childList: true });
  window.addEventListener('resize', function () { setTimeout(pas, 50); });
  pas();
})();
''';

class SlideView extends StatefulWidget {
  const SlideView({
    super.key,
    required this.base,
    required this.auth,
    required this.slide,
    this.host = false,
    this.onHostEvent,
  });

  /// Alamat server berakhiran '/', mis. https://dosenmarsono.estate/sonymeet/
  final String base;

  /// {room, pid, token} milik peserta ini.
  final Map<String, dynamic> auth;

  /// Status slide dari server: {id, name, page, pages}.
  final Map<String, dynamic> slide;

  /// Mode host: bisa memilih berkas, mengunggah, memindah halaman dan menghentikan presentasi.
  final bool host;

  /// Kabar dari halaman host: {t:'pg', d:{id,page[,sc]}} atau {t:'off'}.
  final void Function(Map<String, dynamic> event)? onHostEvent;

  @override
  State<SlideView> createState() => SlideViewState();
}

class SlideViewState extends State<SlideView> {
  late final WebViewController _c;
  bool _ready = false;

  /// Peserta Android: WebView hanya bekerja di balik layar, yang ditampilkan gambarnya.
  SlideGambarController? _gambar;
  @override
  void initState() {
    super.initState();
    final a = widget.auth;
    final frag = 'room=${Uri.encodeComponent('${a['room'] ?? ''}')}'
        '&pid=${Uri.encodeComponent('${a['pid'] ?? ''}')}'
        '&token=${Uri.encodeComponent('${a['token'] ?? ''}')}';
    _c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF0B0B0D))
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) {
        _ready = true;
        if (_gambar == null) _run(_kPasLebarJs);
        _push(widget.slide);
      }));
    if (!widget.host && _c.platform is AndroidWebViewController) {
      final g = _gambar = SlideGambarController();
      _c.addJavaScriptChannel('SmImg', onMessageReceived: (m) {
        if (mounted) g.terima(m.message);
      });
      unawaited(_c.loadHtmlString(kSlideHostHtml.replaceAll('__QS__', frag), baseUrl: '${widget.base}slideview.html'));
    } else if (widget.host) {
      _c.addJavaScriptChannel('SmHost', onMessageReceived: (m) {
        try {
          final d = jsonDecode(m.message);
          if (d is Map) widget.onHostEvent?.call(Map<String, dynamic>.from(d));
        } catch (_) {}
      });
      final pc = _c.platform;
      if (pc is AndroidWebViewController) {
        unawaited(pc.setOnShowFileSelector(_pickFile));
      }
      unawaited(_c.loadHtmlString(kSlideHostHtml.replaceAll('__QS__', '$frag&host=1'), baseUrl: '${widget.base}slideview.html'));
    } else {
      unawaited(_c.loadRequest(Uri.parse('${widget.base}slideview.html#$frag')));
    }
  }

  @override
  void dispose() {
    _gambar?.dispose();
    unawaited(_c.loadRequest(Uri.parse('about:blank')).catchError((Object _) {}));
    super.dispose();
  }

  /// Pemilih berkas untuk <input type=file> di halaman host.
  Future<List<String>> _pickFile(FileSelectorParams params) async {
    try {
      final r = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'docx', 'xlsx', 'pptx'],
      );
      final path = r?.files.single.path;
      if (path == null) return const [];
      return [Uri.file(path).toString()];
    } catch (_) {
      return const [];
    }
  }

  @override
  void didUpdateWidget(SlideView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_ready && !mapEquals(oldWidget.slide, widget.slide)) _push(widget.slide);
  }

  void _run(String js) {
    unawaited(_c.runJavaScript(js).catchError((Object _) {}));
  }

  void _push(Map<String, dynamic> s) => _run('window.smSync&&window.smSync(${jsonEncode(s)});');

  /// Paket halaman/gulir yang diterima seketika dari host (topic 'sm-slide').
  void pushData(String raw) {
    if (!_ready) return;
    _run('window.smData&&window.smData(${jsonEncode(raw)});');
  }

  @override
  Widget build(BuildContext context) {
    final g = _gambar;
    if (g != null) return SlideGambar(c: g);
    final pc = _c.platform;
    // Android: tanpa hybrid composition, potongan layar tidak tergambar ulang (kotak hitam/putih bergeser).
    if (pc is AndroidWebViewController) {
      return WebViewWidget.fromPlatformCreationParams(
        params: AndroidWebViewWidgetCreationParams(controller: pc, displayWithHybridComposition: true),
      );
    }
    return WebViewWidget(controller: _c);
  }
}
