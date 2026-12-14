// SIMPAN DI: lib/data/uat_data.dart

class UATQuestion {
  final String id;
  final String aspek;       // aspek yang diukur
  final String pertanyaan;
  final List<String> opsi;  // skala Likert 1-5
  final String deskripsi;   // penjelasan singkat untuk user

  const UATQuestion({
    required this.id,
    required this.aspek,
    required this.pertanyaan,
    required this.opsi,
    required this.deskripsi,
  });
}

class UATData {
  // Skala Likert 1-5 yang dipakai di semua soal
  static const List<String> skalaLikert = [
    '1 - Sangat Tidak Setuju',
    '2 - Tidak Setuju',
    '3 - Netral',
    '4 - Setuju',
    '5 - Sangat Setuju',
  ];

  static const List<UATQuestion> questions = [

    // ══════════════════════════════════════════════════════
    // ASPEK 1: Kemudahan Penggunaan (Usability) — 4 soal
    // ══════════════════════════════════════════════════════

    UATQuestion(
      id:          'u01',
      aspek:       'Kemudahan Penggunaan',
      pertanyaan:  'Aplikasi ini mudah digunakan tanpa perlu bantuan orang lain.',
      opsi:        skalaLikert,
      deskripsi:   'Apakah Anda bisa mengoperasikan aplikasi ini secara mandiri?',
    ),

    UATQuestion(
      id:          'u02',
      aspek:       'Kemudahan Penggunaan',
      pertanyaan:  'Menu dan tombol dalam aplikasi mudah ditemukan dan dipahami.',
      opsi:        skalaLikert,
      deskripsi:   'Apakah letak menu, tombol, dan navigasi mudah dipahami?',
    ),

    UATQuestion(
      id:          'u03',
      aspek:       'Kemudahan Penggunaan',
      pertanyaan:  'Saya dapat dengan mudah memasukkan data anak (nama, usia, '
                   'berat, dan tinggi badan) ke dalam aplikasi.',
      opsi:        skalaLikert,
      deskripsi:   'Apakah proses input data anak terasa mudah dan tidak membingungkan?',
    ),

    UATQuestion(
      id:          'u04',
      aspek:       'Kemudahan Penggunaan',
      pertanyaan:  'Fitur kalkulator berat dan tinggi badan ideal mudah digunakan '
                   'dan hasilnya mudah dipahami.',
      opsi:        skalaLikert,
      deskripsi:   'Apakah hasil kalkulator status gizi anak mudah dipahami?',
    ),

    // ══════════════════════════════════════════════════════
    // ASPEK 2: Daya Tarik Tampilan (UI/UX) — 3 soal
    // ══════════════════════════════════════════════════════

    UATQuestion(
      id:          'u05',
      aspek:       'Daya Tarik Tampilan',
      pertanyaan:  'Tampilan aplikasi ini menarik dan enak dilihat.',
      opsi:        skalaLikert,
      deskripsi:   'Apakah desain, warna, dan tampilan visual aplikasi terasa menarik?',
    ),

    UATQuestion(
      id:          'u06',
      aspek:       'Daya Tarik Tampilan',
      pertanyaan:  'Ukuran tulisan dan warna dalam aplikasi mudah dibaca.',
      opsi:        skalaLikert,
      deskripsi:   'Apakah ukuran teks, kontras warna, dan tata letak nyaman dibaca?',
    ),

    UATQuestion(
      id:          'u07',
      aspek:       'Daya Tarik Tampilan',
      pertanyaan:  'Tampilan aplikasi sesuai dengan kebutuhan ibu balita '
                   'dan kader posyandu.',
      opsi:        skalaLikert,
      deskripsi:   'Apakah desain aplikasi terasa relevan dengan kebutuhan pengguna?',
    ),

    // ══════════════════════════════════════════════════════
    // ASPEK 3: Relevansi Konten Edukasi — 4 soal
    // ══════════════════════════════════════════════════════

    UATQuestion(
      id:          'u08',
      aspek:       'Relevansi Konten Edukasi',
      pertanyaan:  'Konten edukasi dalam aplikasi (artikel dan video) mudah '
                   'dipahami oleh saya.',
      opsi:        skalaLikert,
      deskripsi:   'Apakah bahasa dan isi konten edukasi mudah dimengerti?',
    ),

    UATQuestion(
      id:          'u09',
      aspek:       'Relevansi Konten Edukasi',
      pertanyaan:  'Informasi tentang makanan bergizi terjangkau yang disajikan '
                   'dalam aplikasi bermanfaat bagi saya.',
      opsi:        skalaLikert,
      deskripsi:   'Apakah rekomendasi makanan bergizi terjangkau terasa berguna?',
    ),

    UATQuestion(
      id:          'u10',
      aspek:       'Relevansi Konten Edukasi',
      pertanyaan:  'Informasi jadwal posyandu dalam aplikasi membantu saya '
                   'untuk tidak melewatkan kunjungan posyandu.',
      opsi:        skalaLikert,
      deskripsi:   'Apakah fitur jadwal posyandu terasa membantu?',
    ),

    UATQuestion(
      id:          'u11',
      aspek:       'Relevansi Konten Edukasi',
      pertanyaan:  'Konten edukasi dalam aplikasi relevan dan sesuai dengan '
                   'upaya pencegahan stunting yang saya butuhkan.',
      opsi:        skalaLikert,
      deskripsi:   'Apakah isi konten aplikasi sesuai kebutuhan pencegahan stunting?',
    ),

    // ══════════════════════════════════════════════════════
    // ASPEK 4: Manfaat & Kepuasan — 4 soal
    // ══════════════════════════════════════════════════════

    UATQuestion(
      id:          'u12',
      aspek:       'Manfaat dan Kepuasan',
      pertanyaan:  'Aplikasi ini membantu saya lebih memahami cara mencegah '
                   'stunting pada anak.',
      opsi:        skalaLikert,
      deskripsi:   'Apakah aplikasi meningkatkan pemahaman Anda tentang pencegahan stunting?',
    ),

    UATQuestion(
      id:          'u13',
      aspek:       'Manfaat dan Kepuasan',
      pertanyaan:  'Saya merasa puas dengan fitur-fitur yang tersedia '
                   'dalam aplikasi ini.',
      opsi:        skalaLikert,
      deskripsi:   'Secara keseluruhan, apakah Anda puas dengan fitur aplikasi?',
    ),

    UATQuestion(
      id:          'u14',
      aspek:       'Manfaat dan Kepuasan',
      pertanyaan:  'Saya bersedia menggunakan aplikasi ini secara rutin '
                   'untuk memantau tumbuh kembang anak.',
      opsi:        skalaLikert,
      deskripsi:   'Apakah Anda ingin menggunakan aplikasi ini secara berkelanjutan?',
    ),

    UATQuestion(
      id:          'u15',
      aspek:       'Manfaat dan Kepuasan',
      pertanyaan:  'Saya akan merekomendasikan aplikasi ini kepada ibu balita '
                   'atau kader posyandu lainnya.',
      opsi:        skalaLikert,
      deskripsi:   'Apakah Anda mau merekomendasikan aplikasi ini kepada orang lain?',
    ),
  ];

  // Hitung rata-rata per aspek (untuk analisis UAT di skripsi)
  static Map<String, double> hitungRataRataPerAspek(
      Map<String, int> jawaban) {
    final Map<String, List<int>> perAspek = {};

    for (final q in questions) {
      if (!perAspek.containsKey(q.aspek)) {
        perAspek[q.aspek] = [];
      }
      if (jawaban.containsKey(q.id)) {
        perAspek[q.aspek]!.add(jawaban[q.id]!);
      }
    }

    return perAspek.map((aspek, nilai) {
      final rata = nilai.isEmpty
          ? 0.0
          : nilai.reduce((a, b) => a + b) / nilai.length;
      return MapEntry(aspek, rata);
    });
  }

  // Interpretasi skor rata-rata (skala Likert 1-5)
  static String interpretasiSkor(double skor) {
    if (skor >= 4.5) return 'Sangat Baik';
    if (skor >= 3.5) return 'Baik';
    if (skor >= 2.5) return 'Cukup';
    if (skor >= 1.5) return 'Kurang';
    return 'Sangat Kurang';
  }
}