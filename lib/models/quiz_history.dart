// SIMPAN DI: lib/models/quiz_history.dart
// Riwayat pengerjaan kuis edukasi (koleksi quiz_histories di Cloud Firestore).
class QuizHistory {
  final String historyId;
  final String userId;
  final int score;           // jumlah jawaban benar
  final int totalQuestions;  // jumlah soal
  final DateTime completedAt;

  QuizHistory({
    required this.historyId,
    required this.userId,
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
  });

  /// Persentase jawaban benar (0–100).
  double get percentage =>
      totalQuestions == 0 ? 0 : score / totalQuestions * 100;

  factory QuizHistory.fromMap(Map<String, dynamic> m) => QuizHistory(
        historyId:      m['history_id'] ?? '',
        userId:         m['user_id'] ?? '',
        score:          (m['score'] ?? 0) as int,
        totalQuestions: (m['total_questions'] ?? 0) as int,
        completedAt:    (m['completed_at'] as dynamic)?.toDate() ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'history_id':      historyId,
        'user_id':         userId,
        'score':           score,
        'total_questions': totalQuestions,
        'percentage':      percentage,
        'completed_at':    completedAt,
      };
}
