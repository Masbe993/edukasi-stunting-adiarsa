// SIMPAN DI: lib/models/test_result.dart
// Hasil Pre-Test / Post-Test untuk penelitian (koleksi test_results di Cloud Firestore).
// Dokumen dibuat SEKALI per pengguna per jenis tes: ID = "<uid>_pre" atau "<uid>_post".

enum TestType {
  pre('pre', 'Pre-Test'),
  post('post', 'Post-Test');

  const TestType(this.key, this.label);
  final String key;
  final String label;

  static TestType fromKey(String k) =>
      TestType.values.firstWhere((t) => t.key == k, orElse: () => TestType.pre);
}

/// Jawaban per butir soal (disimpan lengkap supaya bisa dianalisis per soal).
class TestAnswer {
  final String questionId;
  final int selectedIndex; // -1 jika tidak terjawab
  final int correctIndex;

  const TestAnswer({
    required this.questionId,
    required this.selectedIndex,
    required this.correctIndex,
  });

  bool get isCorrect => selectedIndex == correctIndex;

  factory TestAnswer.fromMap(Map<String, dynamic> m) => TestAnswer(
        questionId:    m['question_id'] ?? '',
        selectedIndex: (m['selected_index'] ?? -1) as int,
        correctIndex:  (m['correct_index'] ?? -1) as int,
      );

  Map<String, dynamic> toMap() => {
        'question_id':    questionId,
        'selected_index': selectedIndex,
        'correct_index':  correctIndex,
        'is_correct':     isCorrect,
      };
}

class TestResult {
  final String resultId;
  final String userId;
  final String userName;
  final TestType type;
  final int score;            // jumlah jawaban benar
  final int totalQuestions;
  final List<TestAnswer> answers;
  final int durationSeconds;  // lama mengerjakan
  final DateTime startedAt;
  final DateTime completedAt;

  TestResult({
    required this.resultId,
    required this.userId,
    required this.userName,
    required this.type,
    required this.score,
    required this.totalQuestions,
    required this.answers,
    required this.durationSeconds,
    required this.startedAt,
    required this.completedAt,
  });

  /// Persentase jawaban benar (0-100).
  double get percentage =>
      totalQuestions == 0 ? 0 : score / totalQuestions * 100;

  factory TestResult.fromMap(Map<String, dynamic> m) => TestResult(
        resultId:        m['result_id'] ?? '',
        userId:          m['user_id'] ?? '',
        userName:        m['user_name'] ?? '',
        type:            TestType.fromKey(m['test_type'] ?? 'pre'),
        score:           (m['score'] ?? 0) as int,
        totalQuestions:  (m['total_questions'] ?? 0) as int,
        answers: ((m['answers'] as List?) ?? [])
            .map((e) => TestAnswer.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        durationSeconds: (m['duration_seconds'] ?? 0) as int,
        startedAt:       (m['started_at'] as dynamic)?.toDate() ?? DateTime.now(),
        completedAt:     (m['completed_at'] as dynamic)?.toDate() ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'result_id':        resultId,
        'user_id':          userId,
        'user_name':        userName,
        'test_type':        type.key,
        'score':            score,
        'total_questions':  totalQuestions,
        'percentage':       percentage,
        'answers':          answers.map((a) => a.toMap()).toList(),
        'duration_seconds': durationSeconds,
        'started_at':       startedAt,
        'completed_at':     completedAt,
      };
}
