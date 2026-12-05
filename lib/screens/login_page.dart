// Login: Mahasiswa (NIM, nama, prodi, kelas + kode akses mahasiswa) atau Dosen (kode akses dosen).
// Cukup sekali — tersimpan di HP sampai menekan Keluar.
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
  final _kode = TextEditingController();
  Role _role = Role.mahasiswa;
  String _prodi = 'MR';
  String? _kelas;
  bool _hide = true;
  bool _busy = false;
  int _wrong = 0;

  bool get _dosen => _role == Role.dosen;

  @override
  void dispose() {
    _nim.dispose();
    _nama.dispose();
    _kode.dispose();
    super.dispose();
  }

  void _snack(String t) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t)));

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    if (!_dosen && _kelas == null) {
      _snack('Pilih kelas Anda.');
      return;
    }
    if (!checkAccess(_role, _kode.text)) {
      _wrong++;
      // Jeda makin lama setelah beberapa kali salah (mencegah tebak-tebakan).
      if (_wrong >= 3) {
        setState(() => _busy = true);
        await Future<void>.delayed(Duration(seconds: 2 * (_wrong - 2)));
        if (mounted) setState(() => _busy = false);
      }
      _snack(_dosen ? 'Kode akses dosen salah.' : 'Kode akses mahasiswa salah. Tanyakan ke Kak Sony / ketua kelas.');
      return;
    }
    setState(() => _busy = true);
    await Session.instance.login(_dosen
        ? Student.dosen
        : Student(nim: _nim.text.trim(), nama: tidyName(_nama.text), prodi: _prodi, kelas: _kelas!));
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
              FadeSlideIn(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(_dosen ? 'Halo, Kak Sony! 👋' : 'Halo, Mahasiswa! 👋',
                        key: ValueKey(_dosen),
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white)),
                  ),
                  const SizedBox(height: 4),
                  const Text('Login sekali saja — berikutnya langsung masuk.',
                      style: TextStyle(color: kNavy, fontWeight: FontWeight.w600)),
                ]),
              ),
              const SizedBox(height: 18),
              FadeSlideIn(
                delay: const Duration(milliseconds: 60),
                child: _RoleSwitch(
                  role: _role,
                  onChanged: (r) => setState(() {
                    _role = r;
                    _kode.clear();
                    _wrong = 0;
                  }),
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                delay: const Duration(milliseconds: 100),
                child: Glass(
                  blur: true,
                  radius: 30,
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _form,
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        if (!_dosen) ..._mahasiswaFields(),
                        if (_dosen)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 14),
                            child: Row(children: [
                              GlassIcon(icon: Icons.co_present_rounded, color: kNavy, size: 48),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text('Masuk sebagai Dosen\nMarsono, M.B.A., CFP.',
                                    style: TextStyle(fontWeight: FontWeight.w800, color: kNavy)),
                              ),
                            ]),
                          ),
                        TextFormField(
                          key: const Key('kode-akses'),
                          controller: _kode,
                          obscureText: _hide,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: _dosen ? 'Kode akses dosen' : 'Kode akses mahasiswa',
                            prefixIcon: const Icon(Icons.lock_rounded),
                            suffixIcon: IconButton(
                              tooltip: _hide ? 'Tampilkan' : 'Sembunyikan',
                              icon: Icon(_hide ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                              onPressed: () => setState(() => _hide = !_hide),
                            ),
                          ),
                          validator: (v) => (v ?? '').trim().isEmpty ? 'Kode akses wajib diisi' : null,
                        ),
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
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                                : const Text('Masuk',
                                    style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                          ),
                        ),
                      ]),
                    ),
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

  List<Widget> _mahasiswaFields() => [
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
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Nama lengkap', prefixIcon: Icon(Icons.person_rounded)),
          validator: (v) => validateNama(v ?? ''),
        ),
        const SizedBox(height: 16),
        const Text('Program Studi', style: TextStyle(fontWeight: FontWeight.w800, color: kNavy)),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: [for (final e in kProdi.entries) ButtonSegment(value: e.key, label: Text(e.value))],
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
            ChoiceChip(label: Text(k), selected: _kelas == k, onSelected: (_) => setState(() => _kelas = k)),
        ]),
        const SizedBox(height: 16),
      ];
}

/// Saklar kaca Mahasiswa | Dosen dengan "gelembung" yang meluncur.
class _RoleSwitch extends StatelessWidget {
  const _RoleSwitch({required this.role, required this.onChanged});
  final Role role;
  final ValueChanged<Role> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget opt(Role r, IconData i, String t) => Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(r),
            child: SizedBox(
              height: 48,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(i, size: 20, color: role == r ? kBlue : kNavy.withValues(alpha: 0.6)),
                const SizedBox(width: 6),
                Text(t,
                    style: TextStyle(
                        fontWeight: role == r ? FontWeight.w900 : FontWeight.w600,
                        color: role == r ? kBlue : kNavy.withValues(alpha: 0.7))),
              ]),
            ),
          ),
        );
    return Glass(
      blur: true,
      radius: 28,
      padding: const EdgeInsets.all(4),
      child: Stack(children: [
        AnimatedAlign(
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutBack,
          alignment: role == Role.mahasiswa ? Alignment.centerLeft : Alignment.centerRight,
          child: FractionallySizedBox(
            widthFactor: 0.5,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: kNavy.withValues(alpha: 0.12), blurRadius: 10, offset: const Offset(0, 4))],
              ),
            ),
          ),
        ),
        Row(children: [
          opt(Role.mahasiswa, Icons.school_rounded, 'Mahasiswa'),
          opt(Role.dosen, Icons.co_present_rounded, 'Dosen'),
        ]),
      ]),
    );
  }
}
