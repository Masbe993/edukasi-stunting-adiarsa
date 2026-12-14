import 'package:flutter/material.dart';

class GrowthCalculator {
  static double calcWAZ({required int usiaBulan, required double beratKg, required String gender}) {
    final r = _wfaRef(usiaBulan, gender);
    if (r == null) return 0;
    return (beratKg - r['median']!) / r['sd']!;
  }

  static double calcHAZ({required int usiaBulan, required double tinggiCm, required String gender}) {
    final r = _hfaRef(usiaBulan, gender);
    if (r == null) return 0;
    return (tinggiCm - r['median']!) / r['sd']!;
  }

  static String statusBerat(double waz) {
    if (waz < -3) return 'Gizi Buruk';
    if (waz < -2) return 'Gizi Kurang';
    if (waz <  2) return 'Gizi Baik';
    return 'Gizi Lebih';
  }

  static String statusTinggi(double haz) {
    if (haz < -3) return 'Sangat Pendek';
    if (haz < -2) return 'Pendek (Stunting)';
    if (haz <  2) return 'Normal';
    return 'Tinggi';
  }

  static String saran(double haz) {
    if (haz < -3) return 'Segera bawa ke puskesmas. Anak mengalami stunting berat dan memerlukan penanganan medis segera.';
    if (haz < -2) return 'Anak berisiko stunting. Perbaiki asupan gizi dan rutin kontrol ke posyandu setiap bulan.';
    return 'Pertumbuhan anak normal. Pertahankan pola makan bergizi dan rutin ke posyandu setiap bulan.';
  }

  static Color warnaStatus(double haz) {
    if (haz < -3) return const Color(0xFFD32F2F);
    if (haz < -2) return const Color(0xFFFF8F00);
    return const Color(0xFF2E7D32);
  }

  // ── Tabel WHO ───────────────────────────────────────────────
  static const _wL = {
    0:(m:3.3,s:0.45),  1:(m:4.47,s:0.55), 2:(m:5.57,s:0.63),
    3:(m:6.37,s:0.68), 4:(m:7.0,s:0.72),  5:(m:7.51,s:0.75),
    6:(m:7.93,s:0.78), 7:(m:8.30,s:0.81), 8:(m:8.62,s:0.83),
    9:(m:8.90,s:0.86),10:(m:9.16,s:0.88),11:(m:9.40,s:0.90),
   12:(m:9.62,s:0.92),18:(m:10.9,s:1.01),24:(m:12.2,s:1.13),
  };
  static const _wP = {
    0:(m:3.2,s:0.41),  1:(m:4.18,s:0.52), 2:(m:5.12,s:0.60),
    3:(m:5.82,s:0.65), 4:(m:6.40,s:0.69), 5:(m:6.90,s:0.72),
    6:(m:7.30,s:0.75), 7:(m:7.65,s:0.78), 8:(m:7.95,s:0.80),
    9:(m:8.23,s:0.83),10:(m:8.48,s:0.85),11:(m:8.71,s:0.87),
   12:(m:8.95,s:0.89),18:(m:10.2,s:1.00),24:(m:11.5,s:1.10),
  };
  static const _hL = {
    0:(m:49.9,s:1.89), 1:(m:54.7,s:2.10), 2:(m:58.4,s:2.25),
    3:(m:61.4,s:2.36), 4:(m:63.9,s:2.43), 5:(m:65.9,s:2.48),
    6:(m:67.6,s:2.52), 7:(m:69.2,s:2.56), 8:(m:70.6,s:2.59),
    9:(m:72.0,s:2.62),10:(m:73.3,s:2.65),11:(m:74.5,s:2.68),
   12:(m:75.7,s:2.70),18:(m:82.3,s:2.90),24:(m:87.8,s:3.10),
  };
  static const _hP = {
    0:(m:49.1,s:1.86), 1:(m:53.7,s:2.08), 2:(m:57.1,s:2.22),
    3:(m:59.8,s:2.31), 4:(m:62.1,s:2.39), 5:(m:64.0,s:2.44),
    6:(m:65.7,s:2.49), 7:(m:67.3,s:2.53), 8:(m:68.7,s:2.57),
    9:(m:70.1,s:2.60),10:(m:71.5,s:2.63),11:(m:72.8,s:2.66),
   12:(m:74.0,s:2.68),18:(m:80.7,s:2.88),24:(m:86.4,s:3.08),
  };

  static Map<String, double>? _wfaRef(int b, String g) => _nearest(g == 'L' ? _wL : _wP, b);
  static Map<String, double>? _hfaRef(int b, String g) => _nearest(g == 'L' ? _hL : _hP, b);

  static Map<String, double>? _nearest(
      Map<int, ({double m, double s})> t, int b) {
    if (t.containsKey(b)) return {'median': t[b]!.m, 'sd': t[b]!.s};
    final keys = t.keys.toList()..sort();
    for (int i = 0; i < keys.length - 1; i++) {
      if (b >= keys[i] && b <= keys[i + 1]) return {'median': t[keys[i]]!.m, 'sd': t[keys[i]]!.s};
    }
    return null;
  }
}