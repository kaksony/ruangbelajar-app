// Kelas Live native (Sony Meet) di dalam Ruang Belajar — khusus Android.
// iPhone/iPad dan web tetap memakai dosenmarsono.estate/sonymeet.
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../session.dart';
import '../theme.dart';
import 'api.dart';
import 'host_page.dart';
import 'meeting_page.dart';

class MeetJoinPage extends StatefulWidget {
  const MeetJoinPage({super.key, this.code = ''});

  /// Kode rapat dari tautan undangan (bila ada).
  final String code;

  @override
  State<MeetJoinPage> createState() => _MeetJoinPageState();
}

class _MeetJoinPageState extends State<MeetJoinPage> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _pass = TextEditingController();
  String _server = kDefaultServer;
  bool _busy = false;
  bool _needPass = false;
  String? _err;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    final s = Session.instance.student;
    setState(() {
      // Nama diisi dari akun Ruang Belajar: "Nama - NIM".
      _name.text = p.getString('meet_name') ?? (s == null ? '' : (s.isDosen ? s.nama : '${s.nama} - ${s.nim}'));
      _code.text = widget.code.isNotEmpty ? widget.code : p.getString('meet_code') ?? '';
      _server = p.getString('meet_server') ?? kDefaultServer;
    });
    // Ikuti alamat server terbaru dari hosting (mis. setelah pindah VPS).
    final server = await fetchServerPointer();
    if (server != null && mounted) {
      await p.setString('meet_server', server);
      setState(() => _server = server);
    }
  }

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final code = extractCode(_code.text);
    final name = _name.text.trim();
    if (code.isEmpty || name.isEmpty) {
      setState(() => _err = 'Isi kode rapat dan nama Anda.');
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    final api = SmApi(_server);
    try {
      final info = await api.call('info', {'room': code});
      if (!mounted) return;
      if (info['needsPasscode'] == true && _pass.text.trim().isEmpty) {
        setState(() {
          _needPass = true;
          _err = 'Rapat "${info['title'] ?? code}" memerlukan kode sandi.';
        });
        return;
      }
      final p = await SharedPreferences.getInstance();
      await p.setString('meet_name', name);
      await p.setString('meet_code', code);
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => MeetingPage(server: _server, code: code, name: name, passcode: _pass.text.trim()),
      ));
    } on ApiError catch (e) {
      if (mounted) setState(() => _err = errorText(e.code));
    } finally {
      api.close();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openHost() async {
    // Gerbang password host, supaya mahasiswa tidak bisa membuat rapat.
    final pw = await askHostPassword(context, _server);
    if (pw == null || !mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => HostPage(server: _server, password: pw, defaultName: _name.text.trim()),
    ));
  }

  /// Judul tebal berwarna tepat di atas kolom isian.
  Widget _kolom(String judul, TextField isian) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(judul, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: kBlue)),
        ),
        isian,
      ]);

  InputDecoration _isian(String contoh) {
    OutlineInputBorder garis(double tebal) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: kBlue, width: tebal),
        );
    return InputDecoration(
      hintText: contoh,
      filled: true,
      fillColor: Colors.white,
      enabledBorder: garis(1.5),
      focusedBorder: garis(2.5),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelas Live')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Icon(Icons.videocam_rounded, color: kBlue, size: 64),
                const Text('Sony Meet',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: kNavy)),
                const SizedBox(height: 24),
                _kolom('Kode rapat atau tautan undangan', TextField(controller: _code, decoration: _isian('Contoh: 7009404162'))),
                const SizedBox(height: 12),
                _kolom(
                    'Nama Anda (Nama - NIM)',
                    TextField(
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        decoration: _isian('Contoh: Budi - 12345'))),
                if (_needPass) ...[
                  const SizedBox(height: 12),
                  _kolom('Kode sandi rapat', TextField(controller: _pass, obscureText: true, decoration: _isian('Tanyakan ke dosen'))),
                ],
                if (_err != null) ...[
                  const SizedBox(height: 12),
                  Text(_err!, style: const TextStyle(color: Colors.red)),
                ],
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _busy ? null : _join,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  icon: const Icon(Icons.login_rounded),
                  label: Text(_busy ? 'Menyambung…' : 'Gabung'),
                ),
                const SizedBox(height: 12),
                TextButton(onPressed: _busy ? null : _openHost, child: const Text('Masuk sebagai Host')),
                const Text('Mikrofon & kamera mati saat masuk.',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: kMuted)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
