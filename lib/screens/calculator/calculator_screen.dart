import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ─── WHO Child Growth Standards (2006) ───────────────────────────────────────
// Parameter LMS per bulan (0–24) diambil dari tabel resmi WHO:
//   - Weight-for-age, Birth to 5 years (z-scores), laki-laki & perempuan
//   - Length-for-age, Birth to 2 years (z-scores), laki-laki & perempuan
// Standar yang sama diadopsi Permenkes No. 2 Tahun 2020.

class WHO {
  /// Berat badan menurut umur: [L, M, S] untuk usia 0–24 bulan.
  static const wfa = {
    'L': [
      [0.3487, 3.3464, 0.14602],
      [0.2297, 4.4709, 0.13395],
      [0.1970, 5.5675, 0.12385],
      [0.1738, 6.3762, 0.11727],
      [0.1553, 7.0023, 0.11316],
      [0.1395, 7.5105, 0.11080],
      [0.1257, 7.9340, 0.10958],
      [0.1134, 8.2970, 0.10902],
      [0.1021, 8.6151, 0.10882],
      [0.0917, 8.9014, 0.10881],
      [0.0820, 9.1649, 0.10891],
      [0.0730, 9.4122, 0.10906],
      [0.0644, 9.6479, 0.10925],
      [0.0563, 9.8749, 0.10949],
      [0.0487, 10.0953, 0.10976],
      [0.0413, 10.3108, 0.11007],
      [0.0343, 10.5228, 0.11041],
      [0.0275, 10.7319, 0.11079],
      [0.0211, 10.9385, 0.11119],
      [0.0148, 11.1430, 0.11164],
      [0.0087, 11.3462, 0.11211],
      [0.0029, 11.5486, 0.11261],
      [-0.0028, 11.7504, 0.11314],
      [-0.0083, 11.9514, 0.11369],
      [-0.0137, 12.1515, 0.11426],
    ],
    'P': [
      [0.3809, 3.2322, 0.14171],
      [0.1714, 4.1873, 0.13724],
      [0.0962, 5.1282, 0.13000],
      [0.0402, 5.8458, 0.12619],
      [-0.0050, 6.4237, 0.12402],
      [-0.0430, 6.8985, 0.12274],
      [-0.0756, 7.2970, 0.12204],
      [-0.1039, 7.6422, 0.12178],
      [-0.1288, 7.9487, 0.12181],
      [-0.1507, 8.2254, 0.12199],
      [-0.1700, 8.4800, 0.12223],
      [-0.1872, 8.7192, 0.12247],
      [-0.2024, 8.9481, 0.12268],
      [-0.2158, 9.1699, 0.12283],
      [-0.2278, 9.3870, 0.12294],
      [-0.2384, 9.6008, 0.12299],
      [-0.2478, 9.8124, 0.12303],
      [-0.2562, 10.0226, 0.12306],
      [-0.2637, 10.2315, 0.12309],
      [-0.2703, 10.4393, 0.12315],
      [-0.2762, 10.6464, 0.12323],
      [-0.2815, 10.8534, 0.12335],
      [-0.2862, 11.0608, 0.12350],
      [-0.2903, 11.2688, 0.12369],
      [-0.2941, 11.4775, 0.12390],
    ],
  };

  /// Panjang badan menurut umur: [M, S] untuk usia 0–24 bulan (L = 1).
  static const lfa = {
    'L': [
      [49.8842, 0.03795],
      [54.7244, 0.03557],
      [58.4249, 0.03424],
      [61.4292, 0.03328],
      [63.8860, 0.03257],
      [65.9026, 0.03204],
      [67.6236, 0.03165],
      [69.1645, 0.03139],
      [70.5994, 0.03124],
      [71.9687, 0.03117],
      [73.2812, 0.03118],
      [74.5388, 0.03125],
      [75.7488, 0.03137],
      [76.9186, 0.03154],
      [78.0497, 0.03174],
      [79.1458, 0.03197],
      [80.2113, 0.03222],
      [81.2487, 0.03250],
      [82.2587, 0.03279],
      [83.2418, 0.03310],
      [84.1996, 0.03342],
      [85.1348, 0.03376],
      [86.0477, 0.03410],
      [86.9410, 0.03445],
      [87.8161, 0.03479],
    ],
    'P': [
      [49.1477, 0.03790],
      [53.6872, 0.03640],
      [57.0673, 0.03568],
      [59.8029, 0.03520],
      [62.0899, 0.03486],
      [64.0301, 0.03463],
      [65.7311, 0.03448],
      [67.2873, 0.03441],
      [68.7498, 0.03440],
      [70.1435, 0.03444],
      [71.4818, 0.03452],
      [72.7710, 0.03464],
      [74.0150, 0.03479],
      [75.2176, 0.03496],
      [76.3817, 0.03514],
      [77.5099, 0.03534],
      [78.6055, 0.03555],
      [79.6710, 0.03576],
      [80.7079, 0.03598],
      [81.7182, 0.03620],
      [82.7036, 0.03643],
      [83.6654, 0.03666],
      [84.6040, 0.03688],
      [85.5202, 0.03711],
      [86.4153, 0.03734],
    ],
  };

  /// Z-score BB/U dengan metode LMS: z = ((x / M)^L - 1) / (L * S).
  static double calcWAZ(int usia, double berat, String gender) {
    final p = wfa[gender]![usia.clamp(0, 24)];
    final l = p[0], m = p[1], s = p[2];
    return (math.pow(berat / m, l).toDouble() - 1) / (l * s);
  }

  /// Z-score PB/U. Karena L = 1, rumus LMS menjadi z = (x - M) / (M * S).
  static double calcHAZ(int usia, double tinggi, String gender) {
    final p = lfa[gender]![usia.clamp(0, 24)];
    final m = p[0], s = p[1];
    return (tinggi - m) / (m * s);
  }
}

// ─── Status Helpers ──────────────────────────────────────────────────────────

class Zstatus {
  final String label;
  final Color bg;
  final Color border;
  final Color text;
  final Color needle;

  const Zstatus({
    required this.label,
    required this.bg,
    required this.border,
    required this.text,
    required this.needle,
  });

  /// Kategori status gizi menurut Permenkes No. 2 Tahun 2020.
  /// BB/U : z < -3 sangat kurang | -3 s.d. < -2 kurang | -2 s.d. +1 normal | > +1 risiko berat badan lebih
  /// PB/U : z < -3 sangat pendek | -3 s.d. < -2 pendek | -2 s.d. +3 normal | > +3 tinggi
  static Zstatus fromZ(double z, {bool isHeight = false}) {
    final batasAtas = isHeight ? 3.0 : 1.0;
    if (z < -3) return Zstatus(
      label: isHeight ? 'Sangat pendek' : 'Berat badan sangat kurang',
      bg: const Color(0xFFFCEBEB),
      border: const Color(0xFFE24B4A),
      text: const Color(0xFFA32D2D),
      needle: const Color(0xFFE24B4A),
    );
    if (z < -2) return Zstatus(
      label: isHeight ? 'Pendek (stunting)' : 'Berat badan kurang',
      bg: const Color(0xFFFAEEDA),
      border: const Color(0xFFEF9F27),
      text: const Color(0xFF854F0B),
      needle: const Color(0xFFEF9F27),
    );
    if (z <= batasAtas) return Zstatus(
      label: isHeight ? 'Normal' : 'Berat badan normal',
      bg: const Color(0xFFEAF3DE),
      border: const Color(0xFF97C459),
      text: const Color(0xFF3B6D11),
      needle: const Color(0xFF1D9E75),
    );
    return Zstatus(
      label: isHeight ? 'Tinggi' : 'Risiko berat badan lebih',
      bg: const Color(0xFFFBEAF0),
      border: const Color(0xFFED93B1),
      text: const Color(0xFF993556),
      needle: const Color(0xFFD4537E),
    );
  }

  /// Saran berdasarkan z-score PB/U (batas mengikuti kategori PB/U Permenkes 2/2020).
  static (String title, String body) saran(double hz) {
    if (hz < -3) return ('Perlu perhatian segera', 'Segera kunjungi dokter atau puskesmas terdekat. Anak berisiko stunting berat — pastikan asupan gizi tinggi kalori dan protein setiap hari.');
    if (hz < -2) return ('Pantau lebih ketat', 'Rutin ke posyandu tiap bulan. Perbanyak asupan telur, ikan, sayur, dan buah. Hindari jajanan rendah gizi.');
    if (hz <= 3) return ('Tumbuh kembang baik', 'Pertahankan pola makan bergizi seimbang dan ASI/MPASI yang tepat sesuai usia. Terus pantau setiap bulan.');
    return ('Evaluasi lanjutan', 'Konsultasikan dengan dokter anak untuk evaluasi lebih lanjut. Perhatikan pola makan dan aktivitas fisik anak.');
  }
}

// ─── Theme ───────────────────────────────────────────────────────────────────

class _T {
  static const teal600  = Color(0xFF0F6E56);
  static const teal400  = Color(0xFF1D9E75);
  static const teal50   = Color(0xFFE1F5EE);
  static const teal100  = Color(0xFF9FE1CB);
  static const textPri  = Color(0xFF1A1A1A);
  static const textSec  = Color(0xFF888780);
  static const border   = Color(0xFFD3D1C7);
  static const surface  = Color(0xFFF7F6F2);
}

// ─── Main Screen ─────────────────────────────────────────────────────────────

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen>
    with TickerProviderStateMixin {
  int _step = 0; // 0=identitas, 1=antropometri, 2=hasil
  String _gender = 'L';
  int _usia = 6;

  final _beratCtrl  = TextEditingController();
  final _tinggiCtrl = TextEditingController();
  final _beratFocus  = FocusNode();
  final _tinggiFocus = FocusNode();

  double? _waz, _haz;

  late AnimationController _needleBBCtrl;
  late AnimationController _needleTBCtrl;
  late Animation<double> _needleBBAnim;
  late Animation<double> _needleTBAnim;

  @override
  void initState() {
  super.initState();
    _needleBBCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _needleTBCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  
  // Inisialisasi langsung dengan nilai tetap, bukan Tween
    _needleBBAnim = const AlwaysStoppedAnimation(0.5);
    _needleTBAnim = const AlwaysStoppedAnimation(0.5);
  }

  @override
  void dispose() {
    _beratCtrl.dispose();
    _tinggiCtrl.dispose();
    _beratFocus.dispose();
    _tinggiFocus.dispose();
    _needleBBCtrl.dispose();
    _needleTBCtrl.dispose();
    super.dispose();
  }

  double _zToFraction(double z) => ((z + 3) / 6).clamp(0.0, 1.0);

  void _animateNeedles() {
  final targetBB = _zToFraction(_waz!);
  final targetTB = _zToFraction(_haz!);

  _needleBBAnim = Tween<double>(begin: 0.5, end: targetBB)
      .animate(CurvedAnimation(parent: _needleBBCtrl, curve: Curves.elasticOut));
  _needleTBAnim = Tween<double>(begin: 0.5, end: targetTB)
      .animate(CurvedAnimation(parent: _needleTBCtrl, curve: Curves.elasticOut));

  _needleBBCtrl
    ..reset()
    ..forward();
  _needleTBCtrl
    ..reset()
    ..forward();
}

  void _hitung() {
    final b = double.tryParse(_beratCtrl.text);
    final t = double.tryParse(_tinggiCtrl.text);
    if (b == null || t == null || b <= 0 || t <= 0) {
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Isi berat dan tinggi dengan benar'),
          backgroundColor: const Color(0xFFE24B4A),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }
    setState(() {
      _waz = WHO.calcWAZ(_usia, b, _gender);
      _haz = WHO.calcHAZ(_usia, t, _gender);
      _step = 2;
    });
    _animateNeedles();
  }

  void _reset() {
    setState(() {
      _step = 0;
      _waz = null;
      _haz = null;
      _beratCtrl.clear();
      _tinggiCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Tumbuh Kembang',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _T.textPri),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(),
              const SizedBox(height: 24),
              // Step indicator
              _buildStepIndicator(),
              const SizedBox(height: 28),
              // Content
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero)
                        .animate(anim),
                    child: child,
                  ),
                ),
                child: _step == 0
                    ? _buildStep1(key: const ValueKey(0))
                    : _step == 1
                        ? _buildStep2(key: const ValueKey(1))
                        : _buildStep3(key: const ValueKey(2)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _T.teal50,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.eco_rounded, size: 13, color: _T.teal600),
              const SizedBox(width: 5),
              Text(
                '1000 HPK',
                style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w600,
                  color: _T.teal600, letterSpacing: .5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Kalkulator\ntumbuh kembang',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600,
              color: _T.textPri, height: 1.2),
        ),
        const SizedBox(height: 6),
        const Text(
          'Standar z-score WHO · usia 0–24 bulan',
          style: TextStyle(fontSize: 13, color: _T.textSec),
        ),
      ],
    );
  }

  // ── Step Indicator ────────────────────────────────────────────────────────

  Widget _buildStepIndicator() {
    return Row(
      children: [
        _stepDot(0, 'Identitas'),
        _stepLine(0),
        _stepDot(1, 'Data'),
        _stepLine(1),
        _stepDot(2, 'Hasil'),
      ],
    );
  }

  Widget _stepDot(int idx, String label) {
    final done   = _step > idx;
    final active = _step == idx;
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 28, height: 28,
          decoration: BoxDecoration(
            color: done ? _T.teal50 : active ? _T.teal400 : Colors.white,
            border: Border.all(
              color: done ? _T.teal600 : active ? _T.teal400 : _T.border,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Center(
            child: done
                ? Icon(Icons.check_rounded, size: 14, color: _T.teal600)
                : Text(
                    '${idx + 1}',
                    style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600,
                      color: active ? Colors.white : _T.textSec,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
          style: TextStyle(
            fontSize: 10, fontWeight: FontWeight.w500,
            color: active || done ? _T.teal600 : _T.textSec,
          ),
        ),
      ],
    );
  }

  Widget _stepLine(int idx) {
    return Expanded(
      child: Container(
        height: 1.5,
        margin: const EdgeInsets.only(bottom: 16),
        color: _step > idx ? _T.teal400 : _T.border,
      ),
    );
  }

  // ── Step 1: Identitas ─────────────────────────────────────────────────────

  Widget _buildStep1({Key? key}) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Jenis kelamin'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _GenderButton(
              label: 'Laki-laki', icon: Icons.man_rounded,
              selected: _gender == 'L', gender: 'L',
              onTap: () => setState(() => _gender = 'L'),
            )),
            const SizedBox(width: 12),
            Expanded(child: _GenderButton(
              label: 'Perempuan', icon: Icons.woman_rounded,
              selected: _gender == 'P', gender: 'P',
              onTap: () => setState(() => _gender = 'P'),
            )),
          ],
        ),
        const SizedBox(height: 24),
        _sectionLabel('Usia anak'),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('$_usia',
              style: const TextStyle(
                fontSize: 40, fontWeight: FontWeight.w600, color: _T.textPri,
              ),
            ),
            const SizedBox(width: 6),
            const Text('bulan',
              style: TextStyle(fontSize: 15, color: _T.textSec),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: _T.teal400,
            inactiveTrackColor: _T.border,
            thumbColor: _T.teal400,
            overlayColor: _T.teal400.withOpacity(.12),
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
          ),
          child: Slider(
            value: _usia.toDouble(), min: 0, max: 24, divisions: 24,
            onChanged: (v) => setState(() => _usia = v.round()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['0','6','12','18','24'].map((e) =>
              Text(e, style: const TextStyle(fontSize: 10, color: _T.textSec)),
            ).toList(),
          ),
        ),
        const SizedBox(height: 28),
        _nextButton(
          label: 'Lanjut',
          icon: Icons.arrow_forward_rounded,
          onTap: () => setState(() => _step = 1),
        ),
      ],
    );
  }

  // ── Step 2: Antropometri ──────────────────────────────────────────────────

  Widget _buildStep2({Key? key}) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Data antropometri'),
        const SizedBox(height: 14),
        _InputField(
          controller: _beratCtrl,
          focusNode: _beratFocus,
          label: 'Berat badan',
          icon: Icons.monitor_weight_outlined,
          unit: 'kg',
        ),
        const SizedBox(height: 14),
        _InputField(
          controller: _tinggiCtrl,
          focusNode: _tinggiFocus,
          label: 'Tinggi badan',
          icon: Icons.height_rounded,
          unit: 'cm',
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            _backButton(onTap: () => setState(() => _step = 0)),
            const SizedBox(width: 12),
            Expanded(child: _nextButton(
              label: 'Hitung sekarang',
              icon: Icons.calculate_rounded,
              onTap: _hitung,
            )),
          ],
        ),
      ],
    );
  }

  // ── Step 3: Hasil ─────────────────────────────────────────────────────────

  Widget _buildStep3({Key? key}) {
    if (_waz == null || _haz == null) return const SizedBox.shrink(key: ValueKey(2));

    final sb = Zstatus.fromZ(_waz!);
    final sh = Zstatus.fromZ(_haz!, isHeight: true);
    final (saranTitle, saranBody) = Zstatus.saran(_haz!);

    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Hasil penilaian'),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: _ResultCard(
              label: 'Berat badan',
              icon: Icons.monitor_weight_outlined,
              status: sb.label,
              zscore: _waz!,
              style: sb,
            )),
            const SizedBox(width: 12),
            Expanded(child: _ResultCard(
              label: 'Tinggi badan',
              icon: Icons.height_rounded,
              status: sh.label,
              zscore: _haz!,
              style: sh,
            )),
          ],
        ),
        const SizedBox(height: 22),
        _sectionLabel('Posisi z-score'),
        const SizedBox(height: 14),
        AnimatedBuilder(
          animation: _needleBBAnim,
          builder: (_, __) => _ZScoreBar(
            label: 'Berat badan',
            isHeight: false,
            fraction: _needleBBAnim.value,
            needleColor: sb.needle,
          ),
        ),
        const SizedBox(height: 16),
        AnimatedBuilder(
          animation: _needleTBAnim,
          builder: (_, __) => _ZScoreBar(
            label: 'Tinggi badan',
            isHeight: true,
            fraction: _needleTBAnim.value,
            needleColor: sh.needle,
          ),
        ),
        const SizedBox(height: 22),
        _SaranCard(
          title: saranTitle,
          body: saranBody,
          style: sh,
        ),
        const SizedBox(height: 16),
        _resetButton(onTap: _reset),
      ],
    );
  }

  // ── Shared Widgets ────────────────────────────────────────────────────────

  Widget _sectionLabel(String text) => Text(
    text.toUpperCase(),
    style: const TextStyle(
      fontSize: 11, fontWeight: FontWeight.w600,
      color: _T.textSec, letterSpacing: .6,
    ),
  );

  Widget _nextButton({required String label, required IconData icon, required VoidCallback onTap}) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        style: FilledButton.styleFrom(
          backgroundColor: _T.teal400,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _backButton({required VoidCallback onTap}) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        side: const BorderSide(color: _T.border, width: 1.5),
        foregroundColor: _T.textSec,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: const Icon(Icons.arrow_back_rounded, size: 18),
    );
  }

  Widget _resetButton({required VoidCallback onTap}) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.refresh_rounded, size: 16),
        label: const Text('Hitung ulang', style: TextStyle(fontSize: 14)),
        style: OutlinedButton.styleFrom(
          foregroundColor: _T.textSec,
          side: const BorderSide(color: _T.border),
          padding: const EdgeInsets.symmetric(vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

// ─── Reusable Widgets ─────────────────────────────────────────────────────────

class _GenderButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final String gender;
  final VoidCallback onTap;

  const _GenderButton({
    required this.label, required this.icon,
    required this.selected, required this.gender, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLaki  = gender == 'L';
    final selBg   = isLaki ? const Color(0xFFE1F5EE) : const Color(0xFFFBEAF0);
    final selBrd  = isLaki ? const Color(0xFF1D9E75)  : const Color(0xFFD4537E);
    final selText = isLaki ? const Color(0xFF0F6E56)  : const Color(0xFF993556);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: selected ? selBg : Colors.white,
          border: Border.all(
            color: selected ? selBrd : _T.border, width: 1.5,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 28, color: selected ? selText : _T.textSec),
            const SizedBox(height: 6),
            Text(label,
              style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w500,
                color: selected ? selText : _T.textSec,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final IconData icon;
  final String unit;

  const _InputField({
    required this.controller, required this.focusNode,
    required this.label, required this.icon, required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _T.textSec),
        ),
        const SizedBox(height: 6),
        Focus(
          focusNode: focusNode,
          child: Builder(builder: (ctx) {
            final focused = Focus.of(ctx).hasFocus;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: focused ? _T.teal400 : _T.border,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(icon, size: 18, color: _T.textSec),
                  ),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: '0.0',
                        hintStyle: TextStyle(color: _T.border),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 13),
                      ),
                      style: const TextStyle(fontSize: 15, color: _T.textPri),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    decoration: const BoxDecoration(
                      color: _T.teal50,
                      border: Border(left: BorderSide(color: _T.teal100, width: 1)),
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(9),
                        bottomRight: Radius.circular(9),
                      ),
                    ),
                    child: Text(unit,
                      style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600, color: _T.teal600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String label, status;
  final IconData icon;
  final double zscore;
  final Zstatus style;

  const _ResultCard({
    required this.label, required this.status, required this.icon,
    required this.zscore, required this.style,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: style.bg,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: style.border, width: 1.5),
    ),
    child: Column(
      children: [
        Icon(icon, size: 24, color: style.text),
        const SizedBox(height: 8),
        Text(label.toUpperCase(),
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
              color: _T.textSec, letterSpacing: .4),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(status,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: style.text),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text('z = ${zscore.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 11, color: style.text.withOpacity(.7),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );
}

class _ZScoreBar extends StatelessWidget {
  final String label;
  final double fraction;
  final Color needleColor;
  final bool isHeight;

  const _ZScoreBar({
    required this.label, required this.fraction, required this.needleColor,
    this.isHeight = false,
  });

  // Enam segmen dari -3 s.d. +3 SD, diwarnai sesuai kategori Permenkes 2/2020.
  static const _orange = Color(0xFFFAEEDA);
  static const _green  = Color(0xFFEAF3DE);
  static const _pink   = Color(0xFFFBEAF0);
  static const _zonesBB = [_orange, _green, _green, _green, _pink, _pink];   // normal -2 s.d. +1
  static const _zonesTB = [_orange, _green, _green, _green, _green, _green]; // normal -2 s.d. +3

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
          style: const TextStyle(fontSize: 11, color: _T.textSec),
        ),
        const SizedBox(height: 6),
        LayoutBuilder(builder: (_, c) {
          final w = c.maxWidth;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: SizedBox(
                  height: 8,
                  child: Row(
                    children: (isHeight ? _zonesTB : _zonesBB).map((color) =>
                      Expanded(child: ColoredBox(color: color)),
                    ).toList(),
                  ),
                ),
              ),
              Positioned(
                left: w * fraction - 1.5,
                top: -5,
                child: Container(
                  width: 3, height: 18,
                  decoration: BoxDecoration(
                    color: needleColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          );
        }),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['-3', '-2', '-1', '0', '+1', '+2', '+3'].map((e) =>
              Text(e, style: const TextStyle(fontSize: 9, color: _T.textSec,
                  fontFeatures: [FontFeature.tabularFigures()])),
            ).toList(),
          ),
        ),
      ],
    );
  }
}

class _SaranCard extends StatelessWidget {
  final String title, body;
  final Zstatus style;

  const _SaranCard({required this.title, required this.body, required this.style});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: style.bg,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: style.border, width: 1.5),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.lightbulb_outline_rounded, size: 18, color: style.text),
            const SizedBox(width: 8),
            Text(title,
              style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w600, color: style.text,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(body,
          style: TextStyle(fontSize: 13, color: style.text, height: 1.6),
        ),
      ],
    ),
  );
}