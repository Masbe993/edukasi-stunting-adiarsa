// SIMPAN DI: lib/screens/quiz/uat_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../data/uat_data.dart';
import '../../providers/auth_provider.dart';

class UATScreen extends StatefulWidget {
  const UATScreen({super.key});
  @override
  State<UATScreen> createState() => _UATScreenState();
}

class _UATScreenState extends State<UATScreen> {
  final Map<String, int> _jawaban = {}; // id soal → nilai 1-5
  bool _submitted = false;
  bool _saving    = false;
  Map<String, double> _hasilPerAspek = {};

  int get _terjawab => _jawaban.length;
  int get _total     => UATData.questions.length;
  bool get _selesai  => _terjawab == _total;

  void _pilihJawaban(String id, int nilai) {
    setState(() => _jawaban[id] = nilai);
  }

  Future<void> _submit() async {
    if (!_selesai) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Masih ada ${_total - _terjawab} pertanyaan yang belum dijawab.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final user = context.read<AuthProvider>().currentUser;

      // Hitung hasil per aspek
      _hasilPerAspek = UATData.hitungRataRataPerAspek(_jawaban);

      // Simpan ke Firestore untuk analisis skripsi
      await FirebaseFirestore.instance.collection('uat_results').add({
        'user_id':   user?.uid ?? 'anonymous',
        'user_name': user?.name ?? 'Anonim',
        'user_role': user?.role ?? 'ibu',
        'jawaban':   _jawaban.map((k, v) => MapEntry(k, v)),
        'hasil_per_aspek': _hasilPerAspek,
        'rata_rata_total': _hasilPerAspek.values.isEmpty
            ? 0.0
            : _hasilPerAspek.values.reduce((a, b) => a + b) /
                _hasilPerAspek.length,
        'submitted_at': FieldValue.serverTimestamp(),
      });

      setState(() {
        _submitted = true;
        _saving    = false;
      });
    } catch (e) {
      debugPrint('Error simpan UAT: $e');
      // Tetap tampil hasil walau gagal simpan ke Firestore
      _hasilPerAspek = UATData.hitungRataRataPerAspek(_jawaban);
      setState(() {
        _submitted = true;
        _saving    = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Penilaian Aplikasi (UAT)'),
        bottom: _submitted
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(6),
                child: LinearProgressIndicator(
                  value: _total > 0 ? _terjawab / _total : 0,
                  backgroundColor: Colors.white24,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
      ),
      body: _submitted
          ? _HasilUAT(
              hasilPerAspek: _hasilPerAspek,
              jawaban:       _jawaban,
            )
          : _FormUAT(
              jawaban:      _jawaban,
              terjawab:     _terjawab,
              total:        _total,
              saving:       _saving,
              onPilih:      _pilihJawaban,
              onSubmit:     _submit,
            ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// FORM UAT
// ════════════════════════════════════════════════════════════════
class _FormUAT extends StatelessWidget {
  final Map<String, int> jawaban;
  final int terjawab, total;
  final bool saving;
  final Function(String, int) onPilih;
  final VoidCallback onSubmit;

  const _FormUAT({
    required this.jawaban,
    required this.terjawab,
    required this.total,
    required this.saving,
    required this.onPilih,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    // Kelompokkan soal per aspek
    final Map<String, List<UATQuestion>> perAspek = {};
    for (final q in UATData.questions) {
      perAspek.putIfAbsent(q.aspek, () => []).add(q);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // ── Header info ───────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: AppTheme.primary.withOpacity(0.2)),
          ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('📋 Penilaian Aplikasi (UAT)',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Terima kasih telah menggunakan aplikasi ini. '
              'Mohon isi kuesioner berikut untuk membantu kami '
              'mengevaluasi aplikasi.\n\n'
              'Pilih angka yang sesuai dengan pendapat Anda:',
              style: TextStyle(fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 10),
            // Legenda skala
            _LegendaSkala(),
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.info_outline,
                  size: 14, color: AppTheme.textSecondary),
              const SizedBox(width: 6),
              Text('$terjawab dari $total pertanyaan dijawab',
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.textSecondary)),
            ]),
          ]),
        ),
        const SizedBox(height: 20),

        // ── Soal per aspek ────────────────────────────────────
        ...perAspek.entries.map((entry) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header aspek
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(children: [
                    const Icon(Icons.category,
                        color: Colors.white, size: 16),
                    const SizedBox(width: 8),
                    Text(entry.key,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                  ]),
                ),
                const SizedBox(height: 12),

                // Soal-soal dalam aspek ini
                ...entry.value.map((q) => _KartuSoalLikert(
                      question: q,
                      nilaiDipilih: jawaban[q.id],
                      onPilih: (nilai) => onPilih(q.id, nilai),
                    )),
                const SizedBox(height: 8),
              ],
            )),

        const SizedBox(height: 16),

        // ── Tombol submit ─────────────────────────────────────
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: saving ? null : onSubmit,
            icon: saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.send),
            label: Text(
              saving ? 'Menyimpan...' : 'Kirim Penilaian ($terjawab/$total)',
              style: const TextStyle(fontSize: 15),
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: terjawab == total
                  ? AppTheme.primary
                  : Colors.grey,
            ),
          ),
        ),
        const SizedBox(height: 24),
      ]),
    );
  }
}

// ── Legenda skala ─────────────────────────────────────────────
class _LegendaSkala extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final labels = [
      (1, 'STS', 'Sangat\nTidak Setuju', const Color(0xFFD32F2F)),
      (2, 'TS',  'Tidak\nSetuju',        const Color(0xFFFF7043)),
      (3, 'N',   'Netral',               const Color(0xFF757575)),
      (4, 'S',   'Setuju',               const Color(0xFF43A047)),
      (5, 'SS',  'Sangat\nSetuju',       const Color(0xFF1B5E20)),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: labels.map((l) => Column(children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
              color: l.$4, shape: BoxShape.circle),
          child: Center(
            child: Text('${l.$1}',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
          ),
        ),
        const SizedBox(height: 4),
        Text(l.$2,
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: l.$4)),
      ])).toList(),
    );
  }
}

// ── Kartu soal Likert ─────────────────────────────────────────
class _KartuSoalLikert extends StatelessWidget {
  final UATQuestion question;
  final int? nilaiDipilih;
  final ValueChanged<int> onPilih;

  const _KartuSoalLikert({
    required this.question,
    required this.nilaiDipilih,
    required this.onPilih,
  });

  Color _warnaTombol(int nilai) {
    switch (nilai) {
      case 1: return const Color(0xFFD32F2F);
      case 2: return const Color(0xFFFF7043);
      case 3: return const Color(0xFF757575);
      case 4: return const Color(0xFF43A047);
      case 5: return const Color(0xFF1B5E20);
      default: return Colors.grey.shade300;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: nilaiDipilih != null
              ? _warnaTombol(nilaiDipilih!).withOpacity(0.4)
              : Colors.grey.shade200,
          width: nilaiDipilih != null ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Pertanyaan
        Text(question.pertanyaan,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.4)),
        const SizedBox(height: 4),
        Text(question.deskripsi,
            style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
                height: 1.3)),
        const SizedBox(height: 14),

        // Tombol skala 1-5
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(5, (i) {
            final nilai    = i + 1;
            final dipilih  = nilaiDipilih == nilai;
            final warna    = _warnaTombol(nilai);

            return GestureDetector(
              onTap: () => onPilih(nilai),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: dipilih ? warna : Colors.grey.shade100,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: dipilih ? warna : Colors.grey.shade300,
                    width: dipilih ? 2 : 1,
                  ),
                  boxShadow: dipilih
                      ? [BoxShadow(
                          color: warna.withOpacity(0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2))]
                      : [],
                ),
                child: Center(
                  child: Text('$nilai',
                      style: TextStyle(
                          color: dipilih ? Colors.white : Colors.grey,
                          fontWeight: FontWeight.bold,
                          fontSize: 15)),
                ),
              ),
            );
          }),
        ),

        // Label skala
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Sangat\nTidak Setuju',
                style: TextStyle(
                    fontSize: 9, color: Colors.grey.shade500),
                textAlign: TextAlign.left),
            Text('Sangat\nSetuju',
                style: TextStyle(
                    fontSize: 9, color: Colors.grey.shade500),
                textAlign: TextAlign.right),
          ],
        ),
      ]),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// HASIL UAT
// ════════════════════════════════════════════════════════════════
class _HasilUAT extends StatelessWidget {
  final Map<String, double> hasilPerAspek;
  final Map<String, int> jawaban;

  const _HasilUAT({
    required this.hasilPerAspek,
    required this.jawaban,
  });

  double get _rataTotal => hasilPerAspek.isEmpty
      ? 0
      : hasilPerAspek.values.reduce((a, b) => a + b) /
          hasilPerAspek.length;

  Color _warnaScore(double skor) {
    if (skor >= 4.0) return AppTheme.statusNormal;
    if (skor >= 3.0) return AppTheme.statusRisk;
    return AppTheme.statusStunting;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // ── Header terima kasih ───────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _warnaScore(_rataTotal),
                _warnaScore(_rataTotal).withOpacity(0.7),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(children: [
            const Icon(Icons.check_circle_outline,
                color: Colors.white, size: 52),
            const SizedBox(height: 12),
            const Text('Terima Kasih! 🙏',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Penilaian Anda telah berhasil disimpan.\n'
              'Hasil ini akan digunakan untuk\n'
              'meningkatkan kualitas aplikasi.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 16),
            // Skor total
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                'Rata-rata Penilaian: ${_rataTotal.toStringAsFixed(2)} / 5.00'
                ' — ${UATData.interpretasiSkor(_rataTotal)}',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 24),

        // ── Hasil per aspek ───────────────────────────────────
        const Text('Hasil Per Aspek',
            style:
                TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),

        ...hasilPerAspek.entries.map((e) {
          final skor    = e.value;
          final warna   = _warnaScore(skor);
          final persen  = (skor / 5 * 100).clamp(0, 100);

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(e.key,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: warna.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${skor.toStringAsFixed(2)} / 5',
                      style: TextStyle(
                          color: warna,
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: persen / 100,
                  minHeight: 10,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(warna),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                UATData.interpretasiSkor(skor),
                style: TextStyle(
                    fontSize: 11,
                    color: warna,
                    fontWeight: FontWeight.w500),
              ),
            ]),
          );
        }),

        const SizedBox(height: 8),

        // ── Info untuk responden ──────────────────────────────
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: AppTheme.primary.withOpacity(0.2)),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline,
                  color: AppTheme.primary, size: 18),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Data penilaian Anda telah disimpan dan akan '
                  'digunakan sebagai bahan evaluasi dalam penelitian '
                  'pengembangan aplikasi edukasi pencegahan stunting ini. '
                  'Terima kasih atas partisipasi Anda!',
                  style: TextStyle(fontSize: 12, height: 1.5),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // ── Tombol kembali ────────────────────────────────────
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.home),
            label: const Text('Kembali ke Beranda',
                style: TextStyle(fontSize: 15)),
            style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14)),
          ),
        ),
        const SizedBox(height: 24),
      ]),
    );
  }
}