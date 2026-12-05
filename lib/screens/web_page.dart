// Halaman web akademik (presensi, ujian, upload tugas, game) dibuka DI DALAM aplikasi.
// Mahasiswa tidak perlu mengetik alamat. Login di halaman web tersimpan (cookie) sehingga cukup sekali.
// - Unggah berkas (<input type=file>) didukung → upload tugas langsung dari HP.
// - PDF/Word/Google Docs/Instagram/WhatsApp/email dibuka di aplikasi bawaan HP.
import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../glass.dart';
import '../theme.dart';
import 'menu_page.dart';

const _fileExt = ['.pdf', '.doc', '.docx', '.xls', '.xlsx', '.ppt', '.pptx', '.zip', '.rar', '.apk'];
const _externalHosts = [
  'docs.google.com',
  'drive.google.com',
  'instagram.com',
  'www.instagram.com',
  'youtube.com',
  'www.youtube.com',
  'youtu.be',
  'linkedin.com',
  'www.linkedin.com',
  'wa.me',
  'api.whatsapp.com',
  'teams.microsoft.com',
];

/// true bila tautan lebih baik dibuka di aplikasi bawaan HP (berkas, Docs, media sosial, skema non-web).
bool opensExternally(Uri u) {
  if (u.scheme != 'http' && u.scheme != 'https') {
    return !const ['about', 'data', 'blob', 'javascript', 'file'].contains(u.scheme);
  }
  final path = u.path.toLowerCase();
  if (_fileExt.any(path.endsWith)) return true;
  return _externalHosts.contains(u.host.toLowerCase());
}

Future<bool> launchExternal(Uri u) async {
  try {
    return await launchUrl(u, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

class WebPage extends StatefulWidget {
  const WebPage({super.key, required this.title, required this.url});
  final String title;
  final String url;

  @override
  State<WebPage> createState() => _WebPageState();
}

class _WebPageState extends State<WebPage> {
  late final WebViewController _c;
  int _progress = 0;
  bool _error = false;
  bool _openedOutside = false;

  @override
  void initState() {
    super.initState();
    final start = Uri.parse(widget.url);
    _c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFEAF2FF))
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
        onPageStarted: (_) {
          if (mounted) setState(() => _error = false);
        },
        onWebResourceError: (e) {
          if (e.isForMainFrame == true && mounted) setState(() => _error = true);
        },
        onNavigationRequest: (req) {
          final u = Uri.tryParse(req.url);
          if (u != null && opensExternally(u)) {
            unawaited(launchExternal(u));
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ));
    final pc = _c.platform;
    if (pc is AndroidWebViewController) {
      unawaited(pc.setMediaPlaybackRequiresUserGesture(false));
      unawaited(pc.setOnShowFileSelector(_pickFiles));
    }
    // Tautan awal yang memang berkas/Docs: langsung buka di aplikasi bawaan.
    if (opensExternally(start)) {
      _openedOutside = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await launchExternal(start);
        if (mounted) Navigator.of(context).maybePop();
      });
    } else {
      unawaited(_c.loadRequest(start));
    }
  }

  Future<List<String>> _pickFiles(FileSelectorParams params) async {
    try {
      final r = await FilePicker.platform.pickFiles(allowMultiple: params.mode == FileSelectorMode.openMultiple);
      if (r == null) return const [];
      return [
        for (final f in r.files)
          if (f.path != null) Uri.file(f.path!).toString(),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> _back() async {
    if (await _c.canGoBack()) {
      await _c.goBack();
    } else if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFEAF2FF),
        body: Stack(children: [
          Positioned.fill(
            top: top + 64,
            child: _openedOutside
                ? const Center(child: Text('Membuka di aplikasi bawaan…'))
                : _error
                    ? _ErrorView(onRetry: () {
                        setState(() => _error = false);
                        _c.reload();
                      })
                    : WebViewWidget(controller: _c),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Column(children: [
              GlassTopBar(
                title: widget.title,
                subtitle: Uri.parse(widget.url).host,
                actions: [
                  IconButton(
                    tooltip: 'Muat ulang',
                    icon: const Icon(Icons.refresh_rounded, color: kNavy),
                    onPressed: () => _c.reload(),
                  ),
                  IconButton(
                    tooltip: 'Buka di browser',
                    icon: const Icon(Icons.open_in_browser_rounded, color: kNavy),
                    onPressed: () async {
                      final cur = await _c.currentUrl();
                      await launchExternal(Uri.parse(cur ?? widget.url));
                    },
                  ),
                ],
              ),
              AnimatedOpacity(
                opacity: _progress < 100 && !_openedOutside ? 1 : 0,
                duration: const Duration(milliseconds: 250),
                child: LinearProgressIndicator(
                  value: _progress == 0 ? null : _progress / 100,
                  minHeight: 3,
                  backgroundColor: Colors.transparent,
                  color: kGold,
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => LiquidBackground(
        animate: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Glass(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const GlassIcon(icon: Icons.wifi_off_rounded, color: kCoral, size: 64),
                const SizedBox(height: 12),
                const Text('Halaman belum bisa dimuat',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: kNavy)),
                const SizedBox(height: 4),
                const Text('Periksa koneksi internet Anda, lalu coba lagi.', textAlign: TextAlign.center),
                const SizedBox(height: 14),
                FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Coba lagi')),
              ]),
            ),
          ),
        ),
      );
}
