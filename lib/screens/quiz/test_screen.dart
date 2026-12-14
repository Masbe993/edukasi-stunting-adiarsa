// SIMPAN DI: lib/screens/quiz/test_screen.dart
// Layar Pre-Test / Post-Test (penelitian): intro -> 15 soal -> hasil tersimpan.
// Berbeda dari kuis edukasi: tidak ada jawaban benar/salah selama tes, hanya bisa 1x.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../data/test_data.dart';
import '../../models/test_result.dart';
import '../../providers/auth_provider.dart';
import '../../services/test_service.dart';

enum _Phase { intro, running, done }

class TestScreen extends StatefulWidget {
  final TestType type;
  const TestScreen({super.key, required this.type});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  late final List<TestQuestion> _questions = TestData.forType(widget.type);
  late final List<int?> _selected =
      List<int?>.filled(_questions.length, null);

  _Phase _phase = _Phase.intro;
  int _index = 0;
  DateTime? _startedAt;

  TestResult? _result;
  bool _saving = false;
  bool _saved = false;

  void _start() {
    setState(() {
      _phase = _Phase.running;
      _startedAt = DateTime.now();
    });
  }

  void _select(int optionIndex) {
    setState(() => _selected[_index] = optionIndex);
  }

  void _prev() {
    if (_index > 0) setState(() => _index--);
  }

  Future<void> _next() async {
    if (_selected[_index] == null) return;
    if (_index < _questions.length - 1) {
      setState(() => _index++);
      return;
    }
    // Soal terakhir: minta konfirmasi sebelum dikirim
    final send = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kirim jawaban?'),
        content: const Text(
            'Setelah dikirim, jawaban tidak bisa diubah dan tes tidak bisa diulang.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Periksa lagi')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Kirim')),
        ],
      ),
    );
    if (send == true) await _finish();
  }

  Future<void> _finish() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) {
      if (mounted) Navigator.pop(context);
      return;
    }
    final now = DateTime.now();
    var score = 0;
    final answers = <TestAnswer>[];
    for (var i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      final sel = _selected[i] ?? -1;
      if (sel == q.correctIndex) score++;
      answers.add(TestAnswer(
        questionId: q.id,
        selectedIndex: sel,
        correctIndex: q.correctIndex,
      ));
    }
    final started = _startedAt ?? now;
    setState(() {
      _result = TestResult(
        resultId: TestService.docId(user.uid, widget.type),
        userId: user.uid,
        userName: user.name,
        type: widget.type,
        score: score,
        totalQuestions: _questions.length,
        answers: answers,
        durationSeconds: now.difference(started).inSeconds,
        startedAt: started,
        completedAt: now,
      );
      _phase = _Phase.done;
    });
    await _save();
  }

  Future<void> _save() async {
    final r = _result;
    if (r == null) return;
    setState(() => _saving = true);
    final ok = await TestService.save(r);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saved = ok;
    });
  }

  Future<void> _confirmExit() async {
    final running = _phase == _Phase.running;
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(running ? 'Keluar dari tes?' : 'Hasil belum tersimpan'),
        content: Text(running
            ? 'Jawaban yang sudah diisi akan hilang dan tes harus diulang dari awal.'
            : 'Hasil tes belum berhasil disimpan ke server. Jika keluar sekarang, tes harus diulang.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(running ? 'Lanjut mengerjakan' : 'Tetap di sini')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Keluar')),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // Bebas keluar saat intro atau saat hasil sudah tersimpan.
    final canPop =
        _phase == _Phase.intro || (_phase == _Phase.done && _saved);

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.type.label),
          actions: [
            if (_phase == _Phase.running)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    '${_index + 1} / ${_questions.length}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14),
                  ),
                ),
              ),
          ],
        ),
        body: switch (_phase) {
          _Phase.intro => _IntroView(
              type: widget.type,
              total: _questions.length,
              onStart: _start,
            ),
          _Phase.running => _QuestionView(
              question: _questions[_index],
              index: _index,
              total: _questions.length,
              selected: _selected[_index],
              onSelect: _select,
              onPrev: _index > 0 ? _prev : null,
              onNext: _selected[_index] == null ? null : _next,
            ),
          _Phase.done => _DoneView(
              result: _result!,
              saving: _saving,
              saved: _saved,
              onRetry: _save,
              onClose: () => Navigator.pop(context),
            ),
        },
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// INTRO
// ════════════════════════════════════════════════════════════════
class _IntroView extends StatelessWidget {
  final TestType type;
  final int total;
  final VoidCallback onStart;

  const _IntroView({
    required this.type,
    required this.total,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final isPre = type == TestType.pre;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primary,
                AppTheme.primary.withValues(alpha: 0.7),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: [
            Icon(isPre ? Icons.edit_note_rounded : Icons.fact_check_rounded,
                color: Colors.white, size: 44),
            const SizedBox(height: 10),
            Text(type.label,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(
              isPre
                  ? 'Mengukur pengetahuanmu tentang stunting sebelum mempelajari materi di aplikasi.'
                  : 'Mengukur pengetahuanmu tentang stunting setelah mempelajari materi di aplikasi.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontSize: 13,
                  height: 1.5),
            ),
          ]),
        ),
        const SizedBox(height: 20),
        const Text('Sebelum mulai',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        _Rule(Icons.list_alt_rounded, '$total soal pilihan ganda'),
        const _Rule(Icons.looks_one_rounded,
            'Hanya bisa dikerjakan satu kali dan jawaban tidak bisa diubah setelah dikirim'),
        const _Rule(Icons.visibility_off_rounded,
            'Jawaban benar tidak ditampilkan selama tes berlangsung'),
        const _Rule(Icons.psychology_rounded,
            'Jawab sesuai pengetahuanmu sendiri, tanpa membuka materi atau mencari di internet'),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Mulai Tes', style: TextStyle(fontSize: 15)),
          ),
        ),
      ]),
    );
  }
}

class _Rule extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Rule(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 20, color: AppTheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text,
              style: const TextStyle(fontSize: 13, height: 1.5)),
        ),
      ]),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// TAMPIL SOAL
// ════════════════════════════════════════════════════════════════
class _QuestionView extends StatelessWidget {
  final TestQuestion question;
  final int index, total;
  final int? selected;
  final ValueChanged<int> onSelect;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  const _QuestionView({
    required this.question,
    required this.index,
    required this.total,
    required this.selected,
    required this.onSelect,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final isLast = index == total - 1;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (index + 1) / total,
            minHeight: 8,
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
          ),
        ),
        const SizedBox(height: 6),
        Text('Soal ${index + 1} dari $total',
            style: const TextStyle(
                fontSize: 11, color: AppTheme.textSecondary)),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2)),
            ],
          ),
          child: Text(question.question,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, height: 1.5)),
        ),
        const SizedBox(height: 16),
        ...List.generate(question.options.length, (i) {
          final isSel = selected == i;
          return GestureDetector(
            onTap: () => onSelect(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(bottom: 10),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: isSel
                    ? AppTheme.primary.withValues(alpha: 0.08)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: isSel ? AppTheme.primary : Colors.grey.shade300,
                    width: 1.5),
              ),
              child: Row(children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSel ? AppTheme.primary : Colors.grey.shade200,
                  ),
                  child: Text(
                    String.fromCharCode(65 + i),
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isSel ? Colors.white : AppTheme.textSecondary),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(question.options[i],
                      style: TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: AppTheme.textPrimary,
                          fontWeight:
                              isSel ? FontWeight.w600 : FontWeight.normal)),
                ),
              ]),
            ),
          );
        }),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onPrev,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Sebelumnya'),
              style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: onNext,
              icon: Icon(isLast ? Icons.check : Icons.arrow_forward),
              label: Text(isLast ? 'Selesai' : 'Berikutnya'),
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ),
        ]),
      ]),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// HASIL
// ════════════════════════════════════════════════════════════════
class _DoneView extends StatelessWidget {
  final TestResult result;
  final bool saving, saved;
  final VoidCallback onRetry, onClose;

  const _DoneView({
    required this.result,
    required this.saving,
    required this.saved,
    required this.onRetry,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primary,
                AppTheme.primary.withValues(alpha: 0.7),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(children: [
            const Icon(Icons.check_circle_rounded,
                color: Colors.white, size: 48),
            const SizedBox(height: 10),
            Text('${result.type.label} selesai',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Terima kasih sudah mengerjakan.',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13)),
            if (TestConfig.showScoreAfterTest) ...[
              const SizedBox(height: 18),
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${result.score}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.bold)),
                      Text('dari ${result.totalQuestions}',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 13)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text('${result.percentage.toStringAsFixed(0)}% benar',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
            ],
          ]),
        ),
        const SizedBox(height: 20),
        if (saving)
          const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2)),
            SizedBox(width: 10),
            Text('Menyimpan hasil...', style: TextStyle(fontSize: 13)),
          ])
        else if (saved) ...[
          const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.cloud_done_rounded,
                color: AppTheme.statusNormal, size: 20),
            SizedBox(width: 8),
            Text('Hasil tersimpan di riwayat.',
                style: TextStyle(fontSize: 13)),
          ]),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onClose,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Kembali'),
            ),
          ),
        ] else ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.statusRisk),
            ),
            child: const Text(
              'Hasil belum berhasil disimpan. Periksa koneksi internet lalu coba simpan lagi. '
              'Jangan tutup halaman ini sebelum hasil tersimpan.',
              style: TextStyle(fontSize: 12, height: 1.5),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Simpan Lagi'),
            ),
          ),
        ],
      ]),
    );
  }
}
