import 'package:flutter_test/flutter_test.dart';

// File ini ditaruh di folder test/ (sejajar dengan calculator_test.dart).
// Import relatif dipakai agar tidak bergantung pada nama paket.
import '../lib/models/food_recommendation.dart';

List<String> ids(List<FoodItem> list) => list.map((f) => f.id).toList();

void main() {
  // ───────── filter (V(G) = 3) ─────────
  group('FoodDatabase.filter', () {
    test('FM1 usia 0-6, normal -> 2 makanan (daun katuk, kacang tanah)', () {
      final hasil = FoodDatabase.filter(usiaGrup: '0-6', kondisi: 'normal');
      expect(ids(hasil), unorderedEquals(['daun_katuk', 'kacang_tanah']));
    });

    test('FM2 usia 6-12, gizi_lebih -> 5 makanan', () {
      final hasil = FoodDatabase.filter(usiaGrup: '6-12', kondisi: 'gizi_lebih');
      expect(ids(hasil),
          unorderedEquals(['tahu', 'nasi_tim', 'ubi_jalar', 'wortel', 'labu_kuning']));
    });

    test('FM3 usia 0-6, gizi_lebih -> kosong', () {
      final hasil = FoodDatabase.filter(usiaGrup: '0-6', kondisi: 'gizi_lebih');
      expect(hasil, isEmpty);
    });

    test('FM4 usia 12-24, normal -> 13 makanan', () {
      final hasil = FoodDatabase.filter(usiaGrup: '12-24', kondisi: 'normal');
      expect(hasil.length, 13);
    });
  });

  // ───────── filterKategori (V(G) = 2) ─────────
  group('FoodDatabase.filterKategori', () {
    final dasar = FoodDatabase.filter(usiaGrup: '6-12', kondisi: 'normal');

    test('FK1 kategori semua -> daftar tidak berubah (13)', () {
      expect(FoodDatabase.filterKategori(dasar, 'semua').length, 13);
    });

    test('FK2 kategori protein -> 5 makanan', () {
      final hasil = FoodDatabase.filterKategori(dasar, 'protein');
      expect(hasil.length, 5);
      expect(hasil.every((f) => f.category == 'protein'), isTrue);
    });

    test('FK3 kategori buah -> 1 makanan (pisang)', () {
      final hasil = FoodDatabase.filterKategori(dasar, 'buah');
      expect(ids(hasil), ['pisang']);
    });

    test('FK4 kategori tidak dikenal -> kosong', () {
      expect(FoodDatabase.filterKategori(dasar, 'xyz'), isEmpty);
    });
  });

  // ───────── labelUsia (V(G) = 4) ─────────
  group('FoodDatabase.labelUsia', () {
    test('LU1 0-6', () =>
        expect(FoodDatabase.labelUsia('0-6'), '0–6 bulan (Ibu menyusui)'));
    test('LU2 6-12', () =>
        expect(FoodDatabase.labelUsia('6-12'), '6–12 bulan (MPASI awal)'));
    test('LU3 12-24', () =>
        expect(FoodDatabase.labelUsia('12-24'), '12–24 bulan (Makan keluarga)'));
    test('LU4 nilai tidak dikenal -> dikembalikan apa adanya', () =>
        expect(FoodDatabase.labelUsia('xyz'), 'xyz'));
  });

  // ───────── labelKondisi (V(G) = 5) ─────────
  group('FoodDatabase.labelKondisi', () {
    test('LK1 normal', () =>
        expect(FoodDatabase.labelKondisi('normal'), 'Status Normal'));
    test('LK2 stunting', () =>
        expect(FoodDatabase.labelKondisi('stunting'), 'Stunting / Sangat Pendek'));
    test('LK3 gizi_kurang', () =>
        expect(FoodDatabase.labelKondisi('gizi_kurang'), 'Gizi Kurang'));
    test('LK4 gizi_lebih', () =>
        expect(FoodDatabase.labelKondisi('gizi_lebih'), 'Gizi Lebih'));
    test('LK5 nilai tidak dikenal -> dikembalikan apa adanya', () =>
        expect(FoodDatabase.labelKondisi('xyz'), 'xyz'));
  });
}