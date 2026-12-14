// SIMPAN DI: lib/screens/quiz/quiz_hub_screen.dart
// Halaman induk kuis dengan 3 bagian: Pre-Test -> Kuis Edukasi (yang sudah ada) -> Post-Test,
// ditambah daftar riwayat. QuizScreen yang lama dipakai apa adanya.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../data/test_data.dart';
import '../../models/quiz_history.dart';
import '../../models/test_result.dart';
import '../../providers/auth_provider.dart';
import '../../providers/education_provider.dart';
import '../../services/test_service.dart';
import 'quiz_screen.dart';
import 'test_screen.dart';

class QuizHubScreen extends StatefulWidget {
  const QuizHubScreen({super.key});

  @override
  State<QuizHubScreen> createState() => _QuizHubScreenState();
}

class _QuizHubScreenState extends State<QuizHubScreen> {
  bool _loading = true;
  bool _error = false;
  Map<TestType, TestResult> _results = {};
  List<QuizHistory> _quizHistories = [];

  final _dateFmt = DateFormat('d MMM yyyy, HH:mm', 'id');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final uid = context.read<AuthProvider>().currentUser?.uid;
    if (uid == null) {
      setState(() {
        _loading = false;
        _error = true;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = false;
    });
    final edu = context.read<EducationProvider>();
    final res = await Future.wait<Object?>([
      TestService.fetchResults(uid),
      edu.quizHistories(uid),
    ]);
    if (!mounted) return;
    final results = res[0] as Map<TestType, TestResult>?;
    setState(() {
      _loading = false;
      _error = results == null;
      _results = results ?? {};
      _quizHistories = (res[1] as List<QuizHistory>?) ?? [];
    });
  }

  // ── Status Post-Test ──────────────────────────────────────
  DateTime? get _postOpensAt {
    final pre = _results[TestType.pre];
    return pre?.completedAt.add(TestConfig.postTestMinDelay);
  }

  bool get _postUnlocked {
    final opens = _postOpensAt;
    return opens != null && !DateTime.now().isBefore(opens);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _openTest(TestType t) async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => TestScreen(type: t)));
    if (mounted) _load();
  }

  Future<void> _openQuiz() async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => const QuizScreen()));
    if (mounted) _load();
  }

  String _scoreText(TestResult r) => TestConfig.showScoreAfterTest
      ? '${r.score}/${r.totalQuestions} (${r.percentage.toStringAsFixed(0)}%)'
      : 'Jawaban tersimpan';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kuis & Tes Pengetahuan')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error
              ? _ErrorView(onRetry: _load)
              : RefreshIndicator(
                  onRefresh: _load, child: _buildContent()),
    );
  }

  Widget _buildContent() {
    final pre = _results[TestType.pre];
    final post = _results[TestType.post];
    final totalSoal = TestData.preQuestions.length;

    // ── Step 1: Pre-Test ──
    final step1 = _StepCard(
      number: 1,
      title: 'Pre-Test',
      subtitle: pre != null
          ? 'Dikerjakan ${_dateFmt.format(pre.completedAt)} • ${_scoreText(pre)}'
          : '$totalSoal soal • hanya bisa dikerjakan satu kali',
      chip: pre != null ? 'Selesai' : 'Belum',
      color: pre != null ? AppTheme.statusNormal : AppTheme.statusRisk,
      icon: Icons.edit_note_rounded,
      onTap: pre != null
          ? () => _snack('Pre-Test sudah dikerjakan. Hasilnya ada di riwayat.')
          : () => _openTest(TestType.pre),
    );

    // ── Step 2: Kuis Edukasi (yang sudah ada) ──
    final step2 = _StepCard(
      number: 2,
      title: 'Kuis Edukasi Stunting',
      subtitle: '10 soal pilihan ganda & benar/salah • boleh diulang',
      chip: 'Latihan',
      color: AppTheme.primary,
      icon: Icons.quiz_rounded,
      onTap: _openQuiz,
    );

    // ── Step 3: Post-Test ──
    final String postSubtitle;
    final String postChip;
    final Color postColor;
    final VoidCallback postTap;
    if (post != null) {
      postSubtitle =
          'Dikerjakan ${_dateFmt.format(post.completedAt)} • ${_scoreText(post)}';
      postChip = 'Selesai';
      postColor = AppTheme.statusNormal;
      postTap = () => _snack('Post-Test sudah dikerjakan. Hasilnya ada di riwayat.');
    } else if (pre == null) {
      postSubtitle = 'Kerjakan Pre-Test terlebih dahulu';
      postChip = 'Terkunci';
      postColor = AppTheme.textSecondary;
      postTap = () => _snack('Kerjakan Pre-Test terlebih dahulu.');
    } else if (!_postUnlocked) {
      postSubtitle = 'Dibuka ${_dateFmt.format(_postOpensAt!)}';
      postChip = 'Terkunci';
      postColor = AppTheme.textSecondary;
      postTap = () =>
          _snack('Post-Test dibuka ${_dateFmt.format(_postOpensAt!)}.');
    } else {
      postSubtitle = '$totalSoal soal • hanya bisa dikerjakan satu kali';
      postChip = 'Tersedia';
      postColor = AppTheme.statusRisk;
      postTap = () => _openTest(TestType.post);
    }
    final step3 = _StepCard(
      number: 3,
      title: 'Post-Test',
      subtitle: postSubtitle,
      chip: postChip,
      color: postColor,
      icon: Icons.fact_check_rounded,
      onTap: postTap,
    );

    // ── Riwayat gabungan ──
    final history = <_HistoryItem>[
      for (final r in _results.values)
        _HistoryItem(
          title: r.type.label,
          detail: _scoreText(r),
          date: r.completedAt,
          icon: r.type == TestType.pre
              ? Icons.edit_note_rounded
              : Icons.fact_check_rounded,
          color: AppTheme.secondary,
        ),
      for (final h in _quizHistories)
        _HistoryItem(
          title: 'Kuis Edukasi',
          detail:
              '${h.score}/${h.totalQuestions} (${h.percentage.toStringAsFixed(0)}%)',
          date: h.completedAt,
          icon: Icons.quiz_rounded,
          color: AppTheme.primary,
        ),
    ]..sort((a, b) => b.date.compareTo(a.date));

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Ikuti tiga tahap berikut secara berurutan.',
          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 12),
        step1,
        const SizedBox(height: 10),
        step2,
        const SizedBox(height: 10),
        step3,
        const SizedBox(height: 24),
        const Text('Riwayat',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        if (history.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Text('Belum ada riwayat.',
                  style: TextStyle(
                      fontSize: 13, color: AppTheme.textSecondary)),
            ),
          )
        else
          ...history.map((h) => _HistoryTile(item: h, fmt: _dateFmt)),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════
// WIDGET PENDUKUNG
// ════════════════════════════════════════════════════════════════
class _StepCard extends StatelessWidget {
  final int number;
  final String title, subtitle, chip;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  const _StepCard({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.chip,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withValues(alpha: 0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Bagian $number',
                  style: const TextStyle(
                      fontSize: 10, color: AppTheme.textSecondary)),
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppTheme.textPrimary)),
              const SizedBox(height: 3),
              Text(subtitle,
                  style: const TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: AppTheme.textSecondary)),
            ]),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(chip,
                style: TextStyle(
                    fontSize: 10,
                    color: color,
                    fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
    );
  }
}

class _HistoryItem {
  final String title, detail;
  final DateTime date;
  final IconData icon;
  final Color color;

  const _HistoryItem({
    required this.title,
    required this.detail,
    required this.date,
    required this.icon,
    required this.color,
  });
}

class _HistoryTile extends StatelessWidget {
  final _HistoryItem item;
  final DateFormat fmt;
  const _HistoryTile({required this.item, required this.fmt});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(children: [
        Icon(item.icon, color: item.color, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.title,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(fmt.format(item.date),
                style: const TextStyle(
                    fontSize: 11, color: AppTheme.textSecondary)),
          ]),
        ),
        Text(item.detail,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: item.color)),
      ]),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.cloud_off_rounded,
              size: 48, color: AppTheme.textSecondary),
          const SizedBox(height: 12),
          const Text(
            'Data tes gagal dimuat. Periksa koneksi internet lalu coba lagi.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
        ]),
      ),
    );
  }
}
