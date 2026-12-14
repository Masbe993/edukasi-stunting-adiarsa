import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/posyandu_schedule.dart';

class ScheduleProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<PosyanduSchedule> _schedules = [];
  bool _loading = false;
  String? _error;

  List<PosyanduSchedule> get schedules => _schedules;
  bool get loading => _loading;
  String? get error => _error;

  // ---------------------------------------------------------------------------
  // FETCH
  // ---------------------------------------------------------------------------
  Future<void> fetch([String villageId = '']) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final snap = await _db
          .collection('posyandu_schedules')
          .orderBy('schedule_date')
          .get();

      _schedules = snap.docs
          .map((d) => PosyanduSchedule.fromMap(d.data()))
          .toList();
    } catch (e) {
      _error = 'Gagal memuat jadwal: $e';
    }

    _loading = false;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // ADD
  // ---------------------------------------------------------------------------
  Future<bool> add(PosyanduSchedule s) async {
    try {
      await _db
          .collection('posyandu_schedules')
          .doc(s.scheduleId)
          .set(s.toMap());
      _schedules.add(s);
      // urutkan ulang berdasarkan tanggal
      _schedules.sort((a, b) => a.scheduleDate.compareTo(b.scheduleDate));
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal menambah jadwal: $e';
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // UPDATE
  // ---------------------------------------------------------------------------
  Future<bool> update(PosyanduSchedule s) async {
    try {
      await _db
          .collection('posyandu_schedules')
          .doc(s.scheduleId)
          .update(s.toMap());

      final idx = _schedules.indexWhere((x) => x.scheduleId == s.scheduleId);
      if (idx != -1) _schedules[idx] = s;
      _schedules.sort((a, b) => a.scheduleDate.compareTo(b.scheduleDate));
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal mengubah jadwal: $e';
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // DELETE
  // ---------------------------------------------------------------------------
  Future<bool> delete(String scheduleId) async {
    try {
      await _db
          .collection('posyandu_schedules')
          .doc(scheduleId)
          .delete();
      _schedules.removeWhere((x) => x.scheduleId == scheduleId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal menghapus jadwal: $e';
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // TODO: OneSignal reminder (aktifkan setelah OneSignal siap)
  // ---------------------------------------------------------------------------
  // Future<void> _sendH1Reminder(PosyanduSchedule s) async { ... }
}