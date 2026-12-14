// SIMPAN DI: lib/services/test_service.dart
// Akses Cloud Firestore untuk koleksi test_results (Pre-Test & Post-Test).
// Dibuat sebagai service terpisah supaya provider yang sudah ada tidak perlu diubah.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/test_result.dart';

class TestService {
  TestService._();

  static CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('test_results');

  /// ID dokumen tetap: satu dokumen per pengguna per jenis tes.
  static String docId(String uid, TestType type) => '${uid}_${type.key}';

  /// Mengambil hasil Pre/Post milik pengguna.
  /// Mengembalikan null jika gagal dimuat (supaya UI tidak salah mengira "belum mengerjakan").
  static Future<Map<TestType, TestResult>?> fetchResults(String uid) async {
    try {
      final s = await _col.where('user_id', isEqualTo: uid).get();
      final map = <TestType, TestResult>{};
      for (final d in s.docs) {
        final r = TestResult.fromMap(d.data());
        map[r.type] = r;
      }
      return map;
    } catch (e) {
      debugPrint('=== ERROR AMBIL HASIL TES: $e ===');
      return null;
    }
  }

  /// Menyimpan hasil tes. Mengembalikan true jika berhasil.
  static Future<bool> save(TestResult r) async {
    try {
      await _col
          .doc(r.resultId)
          .set(r.toMap())
          .timeout(const Duration(seconds: 15));
      return true;
    } catch (e) {
      debugPrint('=== ERROR SIMPAN HASIL TES: $e ===');
      return false;
    }
  }
}
