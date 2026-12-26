import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruangbelajar/intro/intro_screen.dart';

void main() {
  testWidgets('intro berjalan 6,4 detik lalu menampilkan home', (tester) async {
    IntroGate.paksaDiTes = true;
    IntroGate.ulang();
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const MaterialApp(home: IntroGate(home: Scaffold(body: Text('HOME-OK')))));
    expect(find.text('HOME-OK'), findsNothing);
    for (var ms = 0; ms <= 6500; ms += 100) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: 'error pada $ms ms');
    }
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('HOME-OK'), findsOneWidget);
    IntroGate.paksaDiTes = false;
  });

  testWidgets('ketuk sebelum 1 detik tidak melewati, setelahnya melewati', (tester) async {
    IntroGate.paksaDiTes = true;
    IntroGate.ulang();
    await tester.pumpWidget(const MaterialApp(home: IntroGate(home: Scaffold(body: Text('HOME-OK')))));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tapAt(const Offset(100, 100));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('HOME-OK'), findsNothing);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.tapAt(const Offset(100, 100));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('HOME-OK'), findsOneWidget);
    IntroGate.paksaDiTes = false;
  });
}
