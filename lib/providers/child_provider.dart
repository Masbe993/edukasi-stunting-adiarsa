// SIMPAN DI: lib/providers/child_provider.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/child_model.dart';
import '../models/growth_record.dart';
import '../services/growth_calculator.dart';

class ChildProvider extends ChangeNotifier {
  final _db = FirebaseFirestore.instance;

  List<ChildModel> _children = [];
  bool _loading = false;

  List<ChildModel> get children => _children;
  bool get loading => _loading;

  // Paksa stop loading (dipakai saat timeout)
  void forceStopLoading() {
    _loading = false;
    notifyListeners();
    debugPrint('=== FORCE STOP LOADING ===');
  }

  Future<void> fetch(String userId) async {
    _loading = true;
    notifyListeners();

    debugPrint('=== FETCH START, userId: $userId ===');

    try {
      // Query tanpa orderBy supaya tidak butuh composite index
      final s = await _db
          .collection('children')
          .where('user_id', isEqualTo: userId)
          .get()
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              debugPrint('=== FETCH TIMEOUT ===');
              throw Exception('Koneksi timeout');
            },
          );

      debugPrint('=== FETCH DONE, jumlah doc: ${s.docs.length} ===');

      _children = s.docs
          .map((d) => ChildModel.fromMap(d.data()))
          .toList();

      // Sort di Flutter — tidak butuh index Firestore
      _children.sort((a, b) => a.name.compareTo(b.name));

    } catch (e) {
      debugPrint('=== FETCH ERROR: $e ===');
      _children = [];
    } finally {
      _loading = false;
      notifyListeners();
      debugPrint('=== LOADING BERHENTI ===');
    }
  }

  Future<void> add(ChildModel child) async {
  try {
    await _db
        .collection('children')
        .doc(child.childId)
        .set(child.toMap());

    _children.add(child);
    _children.sort((a, b) => a.name.compareTo(b.name));
    notifyListeners();

    if (child.weightKg > 0 && child.heightCm > 0) {
      await saveRecord(
        childId: child.childId,
        usiaBulan: child.ageInMonths,
        gender: child.gender,
        berat: child.weightKg,
        tinggi: child.heightCm,
      );
    }

    debugPrint('=== ANAK DITAMBAH: ${child.name} ===');
  } catch (e) {
    debugPrint('=== ERROR TAMBAH ANAK: $e ===');
  }
}

  Future<bool> update(ChildModel child, {bool saveRiwayat = true}) async {
  try {
    debugPrint('=== UPDATE ANAK: ${child.name} ===');

    await _db
        .collection('children')
        .doc(child.childId)
        .update(child.toMap());

    final index = _children.indexWhere((c) => c.childId == child.childId);

    if (index != -1) {
      _children[index] = child;
      _children.sort((a, b) => a.name.compareTo(b.name));
      notifyListeners();
    }

    // Simpan riwayat pertumbuhan kalau BB/TB diedit
    if (saveRiwayat) {
      await saveRecord(
        childId: child.childId,
        usiaBulan: child.ageInMonths,
        gender: child.gender,
        berat: child.weightKg,
        tinggi: child.heightCm,
      );
    }

    debugPrint('=== UPDATE ANAK BERHASIL ===');
    return true;
  } catch (e) {
    debugPrint('=== ERROR UPDATE ANAK: $e ===');
    return false;
  }
}

  Future<void> saveRecord({
    required String childId,
    required int usiaBulan,
    required String gender,
    required double berat,
    required double tinggi,
  }) async {
    try {
      final waz = GrowthCalculator.calcWAZ(
          usiaBulan: usiaBulan, beratKg: berat, gender: gender);
      final haz = GrowthCalculator.calcHAZ(
          usiaBulan: usiaBulan, tinggiCm: tinggi, gender: gender);

      final rec = GrowthRecord(
        recordId:   DateTime.now().millisecondsSinceEpoch.toString(),
        childId:    childId,
        recordedAt: DateTime.now(),
        weightKg:   berat,
        heightCm:   tinggi,
        zScoreWAZ:  waz,
        zScoreHAZ:  haz,
        wfaStatus:  GrowthCalculator.statusBerat(waz),
        hfaStatus:  GrowthCalculator.statusTinggi(haz),
      );

      await _db
          .collection('children')
          .doc(childId)
          .collection('growth_records')
          .doc(rec.recordId)
          .set(rec.toMap());

      debugPrint('=== RIWAYAT DISIMPAN ===');
    } catch (e) {
      debugPrint('=== ERROR SIMPAN RIWAYAT: $e ===');
    }
  }

  Future<List<GrowthRecord>> records(String childId) async {
    try {
      final s = await _db
          .collection('children')
          .doc(childId)
          .collection('growth_records')
          .orderBy('recorded_at', descending: true)
          .limit(10)
          .get();
      return s.docs.map((d) => GrowthRecord.fromMap(d.data())).toList();
    } catch (e) {
      debugPrint('=== ERROR FETCH RECORDS: $e ===');
      return [];
    }
  }
}