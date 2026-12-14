// SIMPAN DI: lib/screens/quiz/quiz_screen.dart
import 'package:flutter/material.dart';
import '../../core/theme.dart';
import 'package:provider/provider.dart';
import '../../data/quiz_data.dart';
import '../../models/quiz_history.dart';
import '../../providers/auth_provider.dart';
import '../../providers/education_provider.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final List<QuizQuestion> _questions = QuizData.questions;

  int     _currentIndex  = 0;
  int     _score         = 0;
  String? _selectedAnswer;
  bool    _answered      = false;
  bool    _quizDone      = false;

  // Rekam jawaban user untuk review
  final List<Map<String, String>> _userAnswers = [];

  QuizQuestion get _current => _questions[_currentIndex];

  void _selectAnswer(String answer) {
    if (_answered) return;
    setState(() {
      _selectedAnswer = answer;
      _answered       = true;
      if (answer == _current.answer) _score++;
      _userAnswers.add({
        'question': _current.question,
        'userAnswer': answer,
        'correctAnswer': _current.answer,
        'feedback': _current.feedback,
      });
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _answered       = false;
      });
    } else {
      setState(() => _quizDone = true);
      _simpanRiwayat();
    }
  }

  /// Simpan skor akhir ke quiz_histories (tamu tidak disimpan).
  Future<void> _simpanRiwayat() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    final ok = await context.read<EducationProvider>().saveQuizHistory(
          QuizHistory(
            historyId:      '${user.uid}_${DateTime.now().millisecondsSinceEpoch}',
            userId:         user.uid,
            score:          _score,
            totalQuestions: _questions.length,
            completedAt:    DateTime.now(),
          ),
        );
    if (!mounted || ok) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Riwayat kuis gagal disimpan. Periksa koneksi internet.')),
    );
  }

  void _restartQuiz() {
    setState(() {
      _currentIndex   = 0;
      _score          = 0;
      _selectedAnswer = null;
      _answered       = false;
      _quizDone       = false;
      _userAnswers.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kuis Edukasi Stunting'),
        actions: [
          if (!_quizDone)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${_currentIndex + 1} / ${_questions.length}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14),
                ),
              ),
            ),
        ],
      ),
      body: _quizDone
          ? _ResultView(
              score:       _score,
              total:       _questions.length,
              userAnswers: _userAnswers,
              onRestart:   _restartQuiz,
            )
          : _QuizView(
              question:       _current,
              currentIndex:   _currentIndex,
              total:          _questions.length,
              selectedAnswer: _selectedAnswer,
              answered:       _answered,
              onSelect:       _selectAnswer,
              onNext:         _nextQuestion,
            ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// QUIZ VIEW — tampil soal
// ════════════════════════════════════════════════════════════════
class _QuizView extends StatelessWidget {
  final QuizQuestion question;
  final int currentIndex, total;
  final String? selectedAnswer;
  final bool answered;
  final ValueChanged<String> onSelect;
  final VoidCallback onNext;

  const _QuizView({
    required this.question,
    required this.currentIndex,
    required this.total,
    required this.selectedAnswer,
    required this.answered,
    required this.onSelect,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // ── Progress bar ──────────────────────────────────────
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (currentIndex + 1) / total,
            minHeight: 8,
            backgroundColor: Colors.grey.shade200,
            valueColor:
                const AlwaysStoppedAnimation<Color>(AppTheme.primary),
          ),
        ),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(question.category,
              style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500)),
          Text('${currentIndex + 1} dari $total soal',
              style: const TextStyle(
                  fontSize: 11, color: AppTheme.textSecondary)),
        ]),
        const SizedBox(height: 20),

        // ── Badge tipe soal ───────────────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: question.type == 'true_false'
                ? Colors.purple.shade50
                : AppTheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            question.type == 'true_false'
                ? '✔ Benar / Salah'
                : '◉ Pilihan Ganda',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: question.type == 'true_false'
                  ? Colors.purple
                  : AppTheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 14),

        // ── Pertanyaan ────────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2)),
            ],
          ),
          child: Text(
            question.question,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600, height: 1.5),
          ),
        ),
        const SizedBox(height: 20),

        // ── Pilihan jawaban ───────────────────────────────────
        ...question.options.map((opt) => _OptionCard(
              option:          opt,
              selectedAnswer:  selectedAnswer,
              correctAnswer:   question.answer,
              answered:        answered,
              onTap:           () => onSelect(opt),
            )),
        const SizedBox(height: 16),

        // ── Feedback setelah jawab ────────────────────────────
        if (answered)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selectedAnswer == question.answer
                  ? const Color(0xFFE8F5E9)
                  : const Color(0xFFFFEBEE),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selectedAnswer == question.answer
                    ? AppTheme.statusNormal
                    : AppTheme.statusStunting,
              ),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(
                  selectedAnswer == question.answer
                      ? Icons.check_circle
                      : Icons.cancel,
                  color: selectedAnswer == question.answer
                      ? AppTheme.statusNormal
                      : AppTheme.statusStunting,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  selectedAnswer == question.answer
                      ? '✅ Jawaban Benar!'
                      : '❌ Jawaban Salah',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: selectedAnswer == question.answer
                        ? AppTheme.statusNormal
                        : AppTheme.statusStunting,
                  ),
                ),
              ]),
              const SizedBox(height: 8),
              if (selectedAnswer != question.answer) ...[
                Text(
                  'Jawaban yang benar: ${question.answer}',
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.statusNormal),
                ),
                const SizedBox(height: 6),
              ],
              Text(
                question.feedback,
                style: const TextStyle(fontSize: 12, height: 1.5),
              ),
            ]),
          ),
        const SizedBox(height: 20),

        // ── Tombol lanjut ─────────────────────────────────────
        if (answered)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onNext,
              icon: Icon(currentIndex < (10 - 1)
                  ? Icons.arrow_forward
                  : Icons.check),
              label: Text(
                currentIndex < (10 - 1) ? 'Soal Berikutnya' : 'Lihat Hasil',
                style: const TextStyle(fontSize: 15),
              ),
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ),
      ]),
    );
  }
}

// ── Option Card ───────────────────────────────────────────────
class _OptionCard extends StatelessWidget {
  final String option, correctAnswer;
  final String? selectedAnswer;
  final bool answered;
  final VoidCallback onTap;

  const _OptionCard({
    required this.option,
    required this.selectedAnswer,
    required this.correctAnswer,
    required this.answered,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor     = Colors.white;
    Color borderColor = Colors.grey.shade300;
    Color textColor   = AppTheme.textPrimary;
    Widget? trailing;

    if (answered) {
      if (option == correctAnswer) {
        // Jawaban benar — hijau
        bgColor     = const Color(0xFFE8F5E9);
        borderColor = AppTheme.statusNormal;
        textColor   = AppTheme.statusNormal;
        trailing    = const Icon(Icons.check_circle,
            color: AppTheme.statusNormal, size: 20);
      } else if (option == selectedAnswer) {
        // Jawaban dipilih tapi salah — merah
        bgColor     = const Color(0xFFFFEBEE);
        borderColor = AppTheme.statusStunting;
        textColor   = AppTheme.statusStunting;
        trailing    = const Icon(Icons.cancel,
            color: AppTheme.statusStunting, size: 20);
      }
    } else if (option == selectedAnswer) {
      bgColor     = AppTheme.primary.withOpacity(0.08);
      borderColor = AppTheme.primary;
    }

    return GestureDetector(
      onTap: answered ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(children: [
          Expanded(
            child: Text(option,
                style: TextStyle(
                    fontSize: 14,
                    color: textColor,
                    fontWeight: answered && option == correctAnswer
                        ? FontWeight.bold
                        : FontWeight.normal)),
          ),
          if (trailing != null) trailing,
        ]),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// RESULT VIEW — tampil skor akhir
// ════════════════════════════════════════════════════════════════
class _ResultView extends StatelessWidget {
  final int score, total;
  final List<Map<String, String>> userAnswers;
  final VoidCallback onRestart;

  const _ResultView({
    required this.score,
    required this.total,
    required this.userAnswers,
    required this.onRestart,
  });

  String get _grade {
    final pct = score / total * 100;
    if (pct >= 90) return 'Luar Biasa! 🏆';
    if (pct >= 70) return 'Bagus! 👏';
    if (pct >= 50) return 'Cukup Baik 👍';
    return 'Perlu Belajar Lagi 📚';
  }

  Color get _gradeColor {
    final pct = score / total * 100;
    if (pct >= 70) return AppTheme.statusNormal;
    if (pct >= 50) return AppTheme.statusRisk;
    return AppTheme.statusStunting;
  }

  String get _message {
    final pct = score / total * 100;
    if (pct >= 90) return 'Pemahaman kamu tentang stunting sudah sangat baik. Terus bagikan ilmu ini!';
    if (pct >= 70) return 'Kamu sudah memahami dasar-dasar pencegahan stunting dengan baik!';
    if (pct >= 50) return 'Kamu sudah cukup paham. Baca lagi materi edukasi untuk meningkatkan pemahaman!';
    return 'Jangan menyerah! Baca artikel dan tonton video edukasi lalu coba lagi.';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [

        // ── Skor utama ────────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_gradeColor, _gradeColor.withOpacity(0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(children: [
            Text(_grade,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            // Lingkaran skor
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('$score',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold)),
                    Text('dari $total',
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 13)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${(score / total * 100).toStringAsFixed(0)}% Benar',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(_message,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 13,
                    height: 1.5)),
          ]),
        ),
        const SizedBox(height: 24),

        // ── Tombol aksi ───────────────────────────────────────
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onRestart,
              icon: const Icon(Icons.refresh),
              label: const Text('Ulangi Kuis'),
              style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.home),
              label: const Text('Ke Beranda'),
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12)),
            ),
          ),
        ]),
        const SizedBox(height: 24),

        // ── Review jawaban ────────────────────────────────────
        const Align(
          alignment: Alignment.centerLeft,
          child: Text('Review Jawaban',
              style:
                  TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 12),
        ...userAnswers.asMap().entries.map((e) {
          final i       = e.key;
          final ans     = e.value;
          final correct = ans['userAnswer'] == ans['correctAnswer'];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: correct
                  ? const Color(0xFFE8F5E9)
                  : const Color(0xFFFFEBEE),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: correct
                    ? AppTheme.statusNormal
                    : AppTheme.statusStunting,
                width: 1,
              ),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(
                  correct ? Icons.check_circle : Icons.cancel,
                  color: correct
                      ? AppTheme.statusNormal
                      : AppTheme.statusStunting,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text('Soal ${i + 1}',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: correct
                            ? AppTheme.statusNormal
                            : AppTheme.statusStunting)),
              ]),
              const SizedBox(height: 6),
              Text(ans['question'] ?? '',
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text('Jawaban kamu: ${ans['userAnswer']}',
                  style: TextStyle(
                      fontSize: 12,
                      color: correct
                          ? AppTheme.statusNormal
                          : AppTheme.statusStunting)),
              if (!correct)
                Text('Jawaban benar: ${ans['correctAnswer']}',
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.statusNormal,
                        fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(ans['feedback'] ?? '',
                  style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                      height: 1.4)),
            ]),
          );
        }),
      ]),
    );
  }
}