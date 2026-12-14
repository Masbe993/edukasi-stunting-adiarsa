import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  UserModel? _user;
  bool _loading = false;
  bool _isGuest = false;
  String? _error;

  UserModel? get currentUser => _user;
  bool get isLoading => _loading;
  bool get isGuest => _isGuest;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  // Masuk sebagai tamu (tanpa login/daftar)
  void loginAsGuest() {
    _isGuest = true;
    _user = null; // tamu tidak punya data akun
    _error = null;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final c = await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
      await _load(c.user!.uid);
      _isGuest = false;
      _loading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _msg(e.code);
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Gagal memuat data akun. Periksa koneksi internet.';
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  /// Memeriksa kode token kader pada koleksi kader_tokens.
  /// ID dokumen = kode token (huruf besar), field `active` harus bernilai true.
  Future<bool> validateKaderToken(String token) async {
    final t = token.trim().toUpperCase();
    if (t.isEmpty) return false;
    try {
      final d = await _db.collection('kader_tokens').doc(t).get();
      return d.exists && d.data()?['active'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String kaderToken = '',
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    final token = kaderToken.trim().toUpperCase();

    // 1. Khusus peran kader: token harus valid sebelum akun dibuat.
    if (role == 'kader' && !await validateKaderToken(token)) {
      _error = 'Kode token kader tidak valid.';
      _loading = false;
      notifyListeners();
      return false;
    }

    UserCredential? c;
    try {
      // 2. Buat akun di Firebase Authentication.
      c = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);

      // 3. Simpan profil ke koleksi users (dicek ulang oleh Security Rules).
      final u = UserModel(
        uid: c.user!.uid,
        name: name,
        email: email.trim(),
        role: role,
        kaderToken: role == 'kader' ? token : '',
        createdAt: DateTime.now(),
      );
      await _db.collection('users').doc(u.uid).set(u.toMap());

      _user = u;
      _isGuest = false;
      _loading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _msg(e.code);
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      // Profil gagal disimpan: hapus akun Auth agar tidak ada akun tanpa profil.
      try {
        await c?.user?.delete();
      } catch (_) {}
      _error = 'Registrasi gagal. Coba lagi.';
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  // Dipakai juga untuk keluar dari mode tamu
  Future<void> logout() async {
    await _auth.signOut();
    _user = null;
    _isGuest = false;
    notifyListeners();
  }

  Future<void> _load(String uid) async {
    final d = await _db.collection('users').doc(uid).get();
    if (d.exists) _user = UserModel.fromMap(d.data()!);
  }

  String _msg(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Email tidak terdaftar.';
      case 'wrong-password':
        return 'Password salah.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'email-already-in-use':
        return 'Email sudah dipakai akun lain.';
      case 'weak-password':
        return 'Password minimal 6 karakter.';
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      default:
        return 'Error: $code'; // penting untuk debug
    }
  }

  Future<void> checkAuth() async {
    _loading = true;
    notifyListeners();

    final user = _auth.currentUser;

    if (user != null) {
      await _load(user.uid);
    }

    _loading = false;
    notifyListeners();
  }
}