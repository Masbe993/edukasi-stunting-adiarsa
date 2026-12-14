import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// File ini ditaruh di folder test/ (sejajar dengan food_test.dart).
import '../lib/screens/calculator/calculator_screen.dart';

void main() {
  // ───────── fromZ (V(G) = 4) — kategori Permenkes No. 2 Tahun 2020 ─────────
  group('Zstatus.fromZ', () {
    String bb(double z) => Zstatus.fromZ(z).label;
    String tb(double z) => Zstatus.fromZ(z, isHeight: true).label;

    test('F1 BB/U z = -3.5 -> Berat badan sangat kurang',
        () => expect(bb(-3.5), 'Berat badan sangat kurang'));
    test('F2 PB/U z = -3.5 -> Sangat pendek',
        () => expect(tb(-3.5), 'Sangat pendek'));
    test('F3 BB/U z = -3.0 (batas) -> Berat badan kurang',
        () => expect(bb(-3.0), 'Berat badan kurang'));
    test('F4 PB/U z = -2.5 -> Pendek (stunting)',
        () => expect(tb(-2.5), 'Pendek (stunting)'));
    test('F5 BB/U z = -2.0 (batas) -> Berat badan normal',
        () => expect(bb(-2.0), 'Berat badan normal'));
    test('F6 BB/U z = 1.0 (batas atas) -> Berat badan normal',
        () => expect(bb(1.0), 'Berat badan normal'));
    test('F7 BB/U z = 1.01 -> Risiko berat badan lebih',
        () => expect(bb(1.01), 'Risiko berat badan lebih'));
    test('F8 PB/U z = 3.0 (batas atas) -> Normal',
        () => expect(tb(3.0), 'Normal'));
    test('F9 PB/U z = 3.01 -> Tinggi',
        () => expect(tb(3.01), 'Tinggi'));
  });

  // ───────── saran (V(G) = 4) ─────────
  group('Zstatus.saran', () {
    test('S1 hz = -3.5 -> Perlu perhatian segera',
        () => expect(Zstatus.saran(-3.5).$1, 'Perlu perhatian segera'));
    test('S2 hz = -2.5 -> Pantau lebih ketat',
        () => expect(Zstatus.saran(-2.5).$1, 'Pantau lebih ketat'));
    test('S3 hz = 0 -> Tumbuh kembang baik',
        () => expect(Zstatus.saran(0).$1, 'Tumbuh kembang baik'));
    test('S4 hz = 3.5 -> Evaluasi lanjutan',
        () => expect(Zstatus.saran(3.5).$1, 'Evaluasi lanjutan'));
  });

  // ───────── calcWAZ & calcHAZ (V(G) = 1, metode LMS WHO) ─────────
  group('WHO.calcWAZ / calcHAZ', () {
    test('W1 BB 6,0 kg, L, 6 bln -> z = -2.51 (Berat badan kurang)', () {
      final z = WHO.calcWAZ(6, 6.0, 'L');
      expect(z, closeTo(-2.51, 0.01));
      expect(Zstatus.fromZ(z).label, 'Berat badan kurang');
    });
    test('W2 BB 7,934 kg, L, 6 bln (median) -> z = 0', () {
      expect(WHO.calcWAZ(6, 7.934, 'L'), closeTo(0, 0.001));
    });
    test('H1 PB 60 cm, L, 6 bln -> z = -3.56 (Sangat pendek)', () {
      final z = WHO.calcHAZ(6, 60, 'L');
      expect(z, closeTo(-3.56, 0.01));
      expect(Zstatus.fromZ(z, isHeight: true).label, 'Sangat pendek');
    });
    test('H2 PB 73 cm, L, 6 bln -> z = 2.51 (Normal)', () {
      final z = WHO.calcHAZ(6, 73, 'L');
      expect(z, closeTo(2.51, 0.01));
      expect(Zstatus.fromZ(z, isHeight: true).label, 'Normal');
    });
    test('K1 usia 30 bln di-clamp ke 24 -> median 12,1515 kg memberi z = 0', () {
      expect(WHO.calcWAZ(30, 12.1515, 'L'), closeTo(0, 0.001));
    });
    test('K2 usia -1 bln di-clamp ke 0 -> median 3,3464 kg memberi z = 0', () {
      expect(WHO.calcWAZ(-1, 3.3464, 'L'), closeTo(0, 0.001));
    });
  });

  // ───────── _hitung (V(G) = 5) — widget test ─────────
  group('CalculatorScreen._hitung', () {
    Future<void> hitung(WidgetTester tester, String berat, String tinggi) async {
      await tester.pumpWidget(const MaterialApp(home: CalculatorScreen()));
      await tester.ensureVisible(find.text('Lanjut'));
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextField);
      if (berat.isNotEmpty) await tester.enterText(fields.at(0), berat);
      if (tinggi.isNotEmpty) await tester.enterText(fields.at(1), tinggi);
      await tester.ensureVisible(find.text('Hitung sekarang'));
      await tester.tap(find.text('Hitung sekarang'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
    }

    const pesanError = 'Isi berat dan tinggi dengan benar';

    testWidgets('T1 berat kosong, tinggi 7 -> SnackBar kesalahan', (tester) async {
      await hitung(tester, '', '7');
      expect(find.text(pesanError), findsOneWidget);
    });
    testWidgets('T2 berat 7, tinggi kosong -> SnackBar kesalahan', (tester) async {
      await hitung(tester, '7', '');
      expect(find.text(pesanError), findsOneWidget);
    });
    testWidgets('T3 berat 0, tinggi 70 -> SnackBar kesalahan', (tester) async {
      await hitung(tester, '0', '70');
      expect(find.text(pesanError), findsOneWidget);
    });
    testWidgets('T4 berat 7, tinggi 0 -> SnackBar kesalahan', (tester) async {
      await hitung(tester, '7', '0');
      expect(find.text(pesanError), findsOneWidget);
    });
    testWidgets('T5 berat 7,9, tinggi 67 -> halaman hasil tampil', (tester) async {
      await hitung(tester, '7.9', '67');
      await tester.pumpAndSettle();
      expect(find.text(pesanError), findsNothing);
      expect(find.text('HASIL PENILAIAN'), findsOneWidget);
      expect(find.text('Berat badan normal'), findsOneWidget);
    });
  });
}