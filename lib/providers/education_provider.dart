// SIMPAN DI: lib/providers/education_provider.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/education_content.dart';
import '../models/quiz_history.dart';

class EducationProvider extends ChangeNotifier {
  final _db = FirebaseFirestore.instance;

  List<EducationContent> _all = [];
  bool _loading = false;
  String _kategori = 'semua';

  List<EducationContent> get contents => _kategori == 'semua'
      ? _all
      : _all.where((c) => c.category == _kategori).toList();
  bool   get loading  => _loading;
  String get kategori => _kategori;

  void setKategori(String k) {
    _kategori = k;
    notifyListeners();
  }

  // ── Riwayat kuis ───────────────────────────────────────────
  /// Menyimpan hasil kuis ke koleksi quiz_histories.
  /// Dipanggil dari QuizScreen saat kuis selesai (hanya untuk pengguna terdaftar).
  Future<bool> saveQuizHistory(QuizHistory h) async {
    try {
      await _db.collection('quiz_histories').doc(h.historyId).set(h.toMap());
      return true;
    } catch (e) {
      debugPrint('=== ERROR SIMPAN RIWAYAT KUIS: $e ===');
      return false;
    }
  }

  /// Mengambil riwayat kuis milik pengguna (terbaru di atas).
  Future<List<QuizHistory>> quizHistories(String userId) async {
    try {
      final s = await _db
          .collection('quiz_histories')
          .where('user_id', isEqualTo: userId)
          .get();
      final list = s.docs.map((d) => QuizHistory.fromMap(d.data())).toList()
        ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
      return list;
    } catch (e) {
      debugPrint('=== ERROR AMBIL RIWAYAT KUIS: $e ===');
      return [];
    }
  }

  Future<void> fetch() async {
    _loading = true;
    notifyListeners();

    try {
      final s = await _db
          .collection('education_content')
          .orderBy('published_at', descending: true)
          .get()
          .timeout(const Duration(seconds: 8));

      if (s.docs.isNotEmpty) {
        _all = s.docs
            .map((d) => EducationContent.fromMap(d.data()))
            .toList();
        debugPrint('=== EDUKASI DARI FIRESTORE: ${_all.length} konten ===');
      } else {
        // Firestore kosong — pakai data dummy
        debugPrint('=== FIRESTORE KOSONG — pakai data dummy ===');
        _all = _dummyContents();
      }
    } catch (e) {
      // Error koneksi — tetap tampil dummy
      debugPrint('=== EDUKASI ERROR: $e — pakai data dummy ===');
      _all = _dummyContents();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ── Data dummy lengkap ────────────────────────────────────────
  // Muncul otomatis jika Firestore kosong atau tidak ada koneksi
  List<EducationContent> _dummyContents() {
    return [
      // ── VIDEO YOUTUBE ──────────────────────────────────────
      EducationContent(
        contentId:   'v001',
        title:       'Apa Itu Stunting? Kenali Tanda dan Pencegahannya',
        type:        'youtube',
        url:         'https://www.youtube.com/watch?v=M7lc1UVf-VE',
        thumbnail:   '',
        category:    'gizi',
        publishedAt: DateTime(2024, 1, 1),
      ),
      EducationContent(
        contentId:   'v002',
        title:       'Cara Membuat MPASI Bergizi untuk Bayi 6 Bulan',
        type:        'youtube',
        url:         'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        thumbnail:   '',
        category:    'gizi',
        publishedAt: DateTime(2024, 1, 2),
      ),
      EducationContent(
        contentId:   'v003',
        title:       'Stimulasi Tumbuh Kembang Bayi 0–12 Bulan',
        type:        'youtube',
        url:         'https://www.youtube.com/watch?v=M7lc1UVf-VE',
        thumbnail:   '',
        category:    'stimulasi',
        publishedAt: DateTime(2024, 1, 3),
      ),
      EducationContent(
        contentId:   'v004',
        title:       'Panduan Posyandu untuk Ibu Balita',
        type:        'youtube',
        url:         'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        thumbnail:   '',
        category:    'posyandu',
        publishedAt: DateTime(2024, 1, 4),
      ),

      // ── ARTIKEL ───────────────────────────────────────────
      EducationContent(
        contentId:   'a001',
        title:       'Panduan Gizi 1000 Hari Pertama Kehidupan (1000 HPK)',
        type:        'artikel',
        url:         '',
        thumbnail:   '',
        category:    'gizi',
        publishedAt: DateTime(2024, 2, 1),
        body:
            '1000 Hari Pertama Kehidupan (HPK) dimulai sejak masa kehamilan '
            'hingga anak berusia 2 tahun. Periode ini sangat kritis karena otak '
            'dan tubuh berkembang sangat pesat.\n\n'
            '🥗 Gizi Ibu Hamil\n'
            'Ibu hamil membutuhkan asupan protein, zat besi, asam folat, kalsium, '
            'dan yodium yang cukup setiap hari. Konsumsi sayuran hijau, ikan, '
            'telur, dan kacang-kacangan secara rutin.\n\n'
            '🤱 ASI Eksklusif (0–6 bulan)\n'
            'Berikan ASI eksklusif selama 6 bulan pertama tanpa tambahan makanan '
            'atau minuman apapun. ASI mengandung semua nutrisi yang dibutuhkan '
            'bayi dan antibodi untuk kekebalan tubuh.\n\n'
            '🍚 MPASI (6–24 bulan)\n'
            'Mulai usia 6 bulan, berikan Makanan Pendamping ASI (MPASI) yang '
            'bergizi seimbang. Variasikan sumber protein (telur, ikan, tempe), '
            'karbohidrat (beras, ubi), sayuran, dan buah.\n\n'
            '⚠️ Kekurangan gizi pada 1000 HPK bersifat permanen dan tidak '
            'dapat diperbaiki setelahnya. Pastikan gizi terpenuhi setiap hari.',
      ),
      EducationContent(
        contentId:   'a002',
        title:       'Pentingnya ASI Eksklusif untuk Mencegah Stunting',
        type:        'artikel',
        url:         '',
        thumbnail:   '',
        category:    'gizi',
        publishedAt: DateTime(2024, 2, 2),
        body:
            'ASI eksklusif adalah pemberian ASI saja tanpa tambahan makanan '
            'atau minuman lain selama 6 bulan pertama kehidupan bayi.\n\n'
            '✅ Manfaat ASI Eksklusif\n'
            '• Mengandung semua nutrisi yang dibutuhkan bayi\n'
            '• Kaya antibodi untuk melindungi dari infeksi\n'
            '• Menurunkan risiko stunting hingga 12%\n'
            '• Meningkatkan kecerdasan dan perkembangan otak\n'
            '• Menguatkan ikatan ibu dan bayi\n\n'
            '🌟 Colostrum (ASI Pertama)\n'
            'ASI pertama yang keluar berwarna kekuningan sangat kaya protein '
            'dan imunoglobulin. Jangan dibuang — berikan langsung ke bayi!\n\n'
            '💡 Tips Memperbanyak ASI\n'
            'Konsumsi daun katuk, kacang-kacangan, dan ikan. Minum air putih '
            'minimal 8 gelas per hari. Susui bayi sesering mungkin.',
      ),
      EducationContent(
        contentId:   'a003',
        title:       'Jadwal Imunisasi Lengkap Bayi 0–24 Bulan',
        type:        'artikel',
        url:         '',
        thumbnail:   '',
        category:    'posyandu',
        publishedAt: DateTime(2024, 2, 3),
        body:
            'Imunisasi melindungi bayi dari penyakit berbahaya dan mendukung '
            'tumbuh kembang yang optimal.\n\n'
            '📅 Jadwal Imunisasi Wajib\n'
            '• 0 bulan   : HB-0, BCG, Polio 0\n'
            '• 2 bulan   : DPT-HB-Hib 1, Polio 1, PCV 1\n'
            '• 3 bulan   : DPT-HB-Hib 2, Polio 2\n'
            '• 4 bulan   : DPT-HB-Hib 3, Polio 3, IPV, PCV 2\n'
            '• 9 bulan   : Campak/MR\n'
            '• 12 bulan  : PCV 3\n'
            '• 18 bulan  : DPT-HB-Hib Lanjutan, Campak/MR Lanjutan\n\n'
            '📋 Yang Perlu Dibawa ke Posyandu\n'
            '• Buku KIA (Kesehatan Ibu dan Anak)\n'
            '• Kartu imunisasi bayi\n'
            '• Bayi dalam kondisi sehat\n\n'
            '⚠️ Jangan lewatkan jadwal imunisasi meskipun bayi tampak sehat!',
      ),
      EducationContent(
        contentId:   'a004',
        title:       'Stimulasi Tumbuh Kembang Anak Sesuai Usia',
        type:        'artikel',
        url:         '',
        thumbnail:   '',
        category:    'stimulasi',
        publishedAt: DateTime(2024, 2, 4),
        body:
            'Stimulasi adalah rangsangan yang diberikan untuk mendukung '
            'perkembangan otak, motorik, dan sosial anak.\n\n'
            '👶 Usia 0–3 Bulan\n'
            '• Ajak bicara dan bernyanyi\n'
            '• Kontak mata saat menyusui\n'
            '• Tengkurapkan bayi 2x sehari\n\n'
            '🧒 Usia 3–6 Bulan\n'
            '• Tunjukkan benda berwarna cerah\n'
            '• Ajak tertawa dan bermain\n'
            '• Dukung bayi duduk dengan bantuan\n\n'
            '🌟 Usia 6–12 Bulan\n'
            '• Latihan merangkak dan berdiri\n'
            '• Bacakan buku bergambar\n'
            '• Ajarkan tepuk tangan dan da-da\n\n'
            '🏃 Usia 12–24 Bulan\n'
            '• Latihan berjalan dan berlari\n'
            '• Bermain balok dan puzzle sederhana\n'
            '• Kenalkan nama benda-benda sekitar\n\n'
            '💡 Lakukan stimulasi setiap hari dengan penuh kasih sayang!',
      ),
      EducationContent(
        contentId:   'a005',
        title:       'Mengenal Tanda-Tanda Stunting pada Balita',
        type:        'artikel',
        url:         '',
        thumbnail:   '',
        category:    'gizi',
        publishedAt: DateTime(2024, 2, 5),
        body:
            'Stunting adalah kondisi gagal tumbuh pada anak akibat kekurangan '
            'gizi kronis, terutama pada 1000 HPK.\n\n'
            '🔍 Tanda-Tanda Stunting\n'
            '• Tinggi badan di bawah -2 SD standar WHO\n'
            '• Pertumbuhan lambat dibanding teman sebaya\n'
            '• Wajah tampak lebih muda dari usianya\n'
            '• Berat badan kurang\n'
            '• Mudah sakit dan lesu\n\n'
            '📊 Cara Deteksi Dini\n'
            'Ukur berat dan tinggi badan anak setiap bulan di posyandu. '
            'Bandingkan dengan grafik pertumbuhan WHO di buku KIA.\n\n'
            '🏥 Apa yang Harus Dilakukan?\n'
            'Jika anak terdeteksi stunting, segera konsultasikan ke:\n'
            '• Kader posyandu\n'
            '• Bidan atau dokter puskesmas\n'
            '• Dokter spesialis anak\n\n'
            '⚠️ Stunting bukan hanya soal tinggi badan — tapi juga '
            'berpengaruh pada kecerdasan dan produktivitas anak di masa depan.',
      ),
    ];
  }
}