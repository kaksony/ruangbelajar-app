// Login mahasiswa: cukup sekali, data tersimpan di HP.
import 'package:material_ui/material_ui.dart';

import '../glass.dart';
import '../session.dart';
import '../theme.dart';
import 'home_shell.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _nim = TextEditingController();
  final _nama = TextEditingController();
  String _prodi = 'MR';
  String? _kelas;
  bool _busy = false;

  @override
  void dispose() {
    _nim.dispose();
    _nama.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_kelas == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih kelas Anda.')));
      return;
    }
    setState(() => _busy = true);
    await Session.instance.login(Student(
      nim: _nim.text.trim(),
      nama: tidyName(_nama.text),
      prodi: _prodi,
      kelas: _kelas!,
    ));
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(smoothRoute(const HomeShell()), (r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: LiquidBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'Kembali',
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kNavy),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
              const SizedBox(height: 8),
              const FadeSlideIn(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Halo, Mahasiswa! 👋',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white)),
                  SizedBox(height: 4),
                  Text('Login sekali saja — berikutnya langsung masuk.',
                      style: TextStyle(color: kNavy, fontWeight: FontWeight.w600)),
                ]),
              ),
              const SizedBox(height: 22),
              FadeSlideIn(
                delay: const Duration(milliseconds: 100),
                child: Glass(
                  blur: true,
                  radius: 30,
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _form,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      TextFormField(
                        controller: _nim,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'NIM', prefixIcon: Icon(Icons.badge_rounded)),
                        validator: (v) => validateNim(v ?? ''),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nama,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(labelText: 'Nama lengkap', prefixIcon: Icon(Icons.person_rounded)),
                        validator: (v) => validateNama(v ?? ''),
                      ),
                      const SizedBox(height: 16),
                      const Text('Program Studi', style: TextStyle(fontWeight: FontWeight.w800, color: kNavy)),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        segments: [
                          for (final e in kProdi.entries) ButtonSegment(value: e.key, label: Text(e.value)),
                        ],
                        selected: {_prodi},
                        showSelectedIcon: false,
                        onSelectionChanged: (s) => setState(() {
                          _prodi = s.first;
                          _kelas = null;
                        }),
                      ),
                      const SizedBox(height: 16),
                      const Text('Kelas', style: TextStyle(fontWeight: FontWeight.w800, color: kNavy)),
                      const SizedBox(height: 8),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        for (final k in kKelas[_prodi]!)
                          ChoiceChip(
                            label: Text(k),
                            selected: _kelas == k,
                            onSelected: (_) => setState(() => _kelas = k),
                          ),
                      ]),
                      const SizedBox(height: 22),
                      Pressable(
                        onTap: _busy ? null : _submit,
                        child: Container(
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            gradient: const LinearGradient(colors: [kNavy, Color(0xFF233F9C)]),
                            boxShadow: [
                              BoxShadow(color: kNavy.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 8)),
                            ],
                          ),
                          child: _busy
                              ? const SizedBox(
                                  width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                              : const Text('Masuk',
                                  style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Data login disimpan hanya di HP ini. Login di halaman ujian/presensi tetap memakai akun '
                'masing-masing halaman, dan cukup sekali karena tersimpan di aplikasi.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: kMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
