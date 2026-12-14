// SIMPAN DI: lib/data/quiz_data.dart

class QuizQuestion {
  final String id;
  final String category;
  final String question;
  final List<String> options;
  final String answer;
  final String feedback;
  final String type; // 'multiple_choice' | 'true_false'

  const QuizQuestion({
    required this.id,
    required this.category,
    required this.question,
    required this.options,
    required this.answer,
    required this.feedback,
    required this.type,
  });
}

class QuizData {
  static const List<QuizQuestion> questions = [

    // ══════════════════════════════════════════════════
    // KATEGORI A: Pengertian Stunting (2 soal)
    // ══════════════════════════════════════════════════

    QuizQuestion(
      id:       'q01',
      category: 'Pengertian Stunting',
      type:     'multiple_choice',
      question: 'Apa yang dimaksud dengan stunting pada anak?',
      options: [
        'Kondisi anak yang terlalu gemuk karena makan berlebih',
        'Kondisi gagal tumbuh akibat kekurangan gizi kronis sejak dalam kandungan',
        'Penyakit menular yang menyerang anak di bawah 5 tahun',
      ],
      answer:   'Kondisi gagal tumbuh akibat kekurangan gizi kronis sejak dalam kandungan',
      feedback: 'Stunting adalah kondisi gagal tumbuh pada anak akibat kekurangan gizi '
                'kronis, terutama pada 1000 Hari Pertama Kehidupan (HPK). '
                'Anak stunting memiliki tinggi badan di bawah standar WHO.',
    ),

    QuizQuestion(
      id:       'q02',
      category: 'Pengertian Stunting',
      type:     'true_false',
      question: 'Benar atau Salah: Stunting hanya berdampak pada tinggi badan anak '
                'dan tidak mempengaruhi kecerdasan atau kemampuan belajar.',
      options: [
        'Benar',
        'Salah',
      ],
      answer:   'Salah',
      feedback: 'Stunting tidak hanya berdampak pada tinggi badan, tetapi juga '
                'berpengaruh pada perkembangan otak, kecerdasan, kemampuan belajar, '
                'dan produktivitas anak di masa depan.',
    ),

    // ══════════════════════════════════════════════════
    // KATEGORI B: Nutrisi dan Pola Asuh (3 soal)
    // ══════════════════════════════════════════════════

    QuizQuestion(
      id:       'q03',
      category: 'Nutrisi dan Pola Asuh',
      type:     'multiple_choice',
      question: 'Berapa lama ASI eksklusif sebaiknya diberikan kepada bayi?',
      options: [
        '3 bulan pertama',
        '6 bulan pertama',
        '12 bulan pertama',
      ],
      answer:   '6 bulan pertama',
      feedback: 'ASI eksklusif diberikan selama 6 bulan pertama tanpa tambahan '
                'makanan atau minuman apapun. ASI mengandung semua nutrisi dan '
                'antibodi yang dibutuhkan bayi untuk tumbuh sehat.',
    ),

    QuizQuestion(
      id:       'q04',
      category: 'Nutrisi dan Pola Asuh',
      type:     'multiple_choice',
      question: 'Makanan berikut yang paling baik sebagai sumber protein '
                'terjangkau untuk bayi usia 6–12 bulan adalah...',
      options: [
        'Biskuit dan minuman susu kemasan',
        'Telur, tempe, dan ikan teri',
        'Mie instan dan kerupuk',
      ],
      answer:   'Telur, tempe, dan ikan teri',
      feedback: 'Telur, tempe, dan ikan teri adalah sumber protein berkualitas tinggi '
                'dengan harga terjangkau. Ketiganya kaya protein, zat besi, dan '
                'kalsium yang penting untuk tumbuh kembang bayi.',
    ),

    QuizQuestion(
      id:       'q05',
      category: 'Nutrisi dan Pola Asuh',
      type:     'true_false',
      question: 'Benar atau Salah: Ibu hamil boleh melakukan diet ketat '
                'untuk menjaga berat badan selama kehamilan.',
      options: [
        'Benar',
        'Salah',
      ],
      answer:   'Salah',
      feedback: 'Ibu hamil TIDAK boleh diet ketat karena janin membutuhkan nutrisi '
                'yang cukup untuk berkembang. Kekurangan gizi selama kehamilan '
                'adalah salah satu penyebab utama stunting pada anak.',
    ),

    // ══════════════════════════════════════════════════
    // KATEGORI C: 1000 HPK (2 soal)
    // ══════════════════════════════════════════════════

    QuizQuestion(
      id:       'q06',
      category: '1000 Hari Pertama Kehidupan',
      type:     'multiple_choice',
      question: '1000 Hari Pertama Kehidupan (HPK) dihitung mulai dari kapan?',
      options: [
        'Sejak anak lahir hingga usia 3 tahun',
        'Sejak anak masuk sekolah',
        'Sejak masa kehamilan hingga anak berusia 2 tahun',
      ],
      answer:   'Sejak masa kehamilan hingga anak berusia 2 tahun',
      feedback: '1000 HPK dimulai sejak masa kehamilan (270 hari) ditambah '
                '730 hari atau 2 tahun pertama kehidupan anak. '
                'Periode ini adalah "jendela emas" yang paling kritis untuk gizi anak.',
    ),

    QuizQuestion(
      id:       'q07',
      category: '1000 Hari Pertama Kehidupan',
      type:     'true_false',
      question: 'Benar atau Salah: Kekurangan gizi pada masa 1000 HPK '
                'masih bisa diperbaiki sepenuhnya setelah anak berusia 5 tahun.',
      options: [
        'Benar',
        'Salah',
      ],
      answer:   'Salah',
      feedback: 'Kekurangan gizi pada 1000 HPK bersifat permanen dan tidak dapat '
                'diperbaiki sepenuhnya setelah periode tersebut. '
                'Inilah mengapa pencegahan sejak dini sangat penting.',
    ),

    // ══════════════════════════════════════════════════
    // KATEGORI D: Praktik Pencegahan & Pemantauan (3 soal)
    // ══════════════════════════════════════════════════

    QuizQuestion(
      id:       'q08',
      category: 'Pencegahan dan Pemantauan',
      type:     'multiple_choice',
      question: 'Seberapa sering sebaiknya berat dan tinggi badan balita dipantau '
                'di posyandu untuk mendeteksi stunting sejak dini?',
      options: [
        'Setahun sekali saat imunisasi saja',
        'Setiap bulan secara rutin',
        'Hanya saat anak terlihat kurus',
      ],
      answer:   'Setiap bulan secara rutin',
      feedback: 'Pemantauan berat dan tinggi badan setiap bulan di posyandu '
                'sangat penting untuk mendeteksi gangguan pertumbuhan sejak dini. '
                'Semakin cepat terdeteksi, semakin mudah ditangani.',
    ),

    QuizQuestion(
      id:       'q09',
      category: 'Pencegahan dan Pemantauan',
      type:     'multiple_choice',
      question: 'Jika hasil pengukuran tinggi badan anak menunjukkan z-score '
                'di bawah -2 SD standar WHO, apa yang sebaiknya dilakukan?',
      options: [
        'Tidak perlu khawatir, tunggu anak tumbuh sendiri',
        'Segera konsultasikan ke kader posyandu atau tenaga kesehatan',
        'Beri anak suplemen vitamin yang dijual bebas',
      ],
      answer:   'Segera konsultasikan ke kader posyandu atau tenaga kesehatan',
      feedback: 'Z-score di bawah -2 SD menunjukkan anak berisiko stunting. '
                'Penanganan dini oleh tenaga kesehatan dapat mencegah kondisi '
                'semakin memburuk dan membantu anak mengejar pertumbuhan.',
    ),

    QuizQuestion(
      id:       'q10',
      category: 'Pencegahan dan Pemantauan',
      type:     'true_false',
      question: 'Benar atau Salah: Mencuci tangan dengan sabun sebelum '
                'menyiapkan makanan bayi termasuk salah satu cara '
                'mencegah stunting.',
      options: [
        'Benar',
        'Salah',
      ],
      answer:   'Benar',
      feedback: 'Kebersihan dan sanitasi yang baik — termasuk cuci tangan dengan sabun — '
                'mencegah infeksi dan diare berulang pada anak. Infeksi berulang '
                'mengganggu penyerapan gizi dan menjadi salah satu penyebab stunting.',
    ),
  ];
}

/*
═══════════════════════════════════════════════════════════════
FORMAT JSON (untuk dokumentasi skripsi / Firebase)
═══════════════════════════════════════════════════════════════

[
  {
    "id": "q01",
    "category": "Pengertian Stunting",
    "type": "multiple_choice",
    "question": "Apa yang dimaksud dengan stunting pada anak?",
    "options": [
      "Kondisi anak yang terlalu gemuk karena makan berlebih",
      "Kondisi gagal tumbuh akibat kekurangan gizi kronis sejak dalam kandungan",
      "Penyakit menular yang menyerang anak di bawah 5 tahun"
    ],
    "answer": "Kondisi gagal tumbuh akibat kekurangan gizi kronis sejak dalam kandungan",
    "feedback": "Stunting adalah kondisi gagal tumbuh pada anak akibat kekurangan gizi kronis, terutama pada 1000 HPK."
  },
  {
    "id": "q02",
    "category": "Pengertian Stunting",
    "type": "true_false",
    "question": "Benar atau Salah: Stunting hanya berdampak pada tinggi badan anak dan tidak mempengaruhi kecerdasan.",
    "options": ["Benar", "Salah"],
    "answer": "Salah",
    "feedback": "Stunting juga berpengaruh pada perkembangan otak, kecerdasan, dan produktivitas anak di masa depan."
  },
  {
    "id": "q03",
    "category": "Nutrisi dan Pola Asuh",
    "type": "multiple_choice",
    "question": "Berapa lama ASI eksklusif sebaiknya diberikan kepada bayi?",
    "options": ["3 bulan pertama", "6 bulan pertama", "12 bulan pertama"],
    "answer": "6 bulan pertama",
    "feedback": "ASI eksklusif diberikan selama 6 bulan pertama tanpa tambahan makanan apapun."
  },
  {
    "id": "q04",
    "category": "Nutrisi dan Pola Asuh",
    "type": "multiple_choice",
    "question": "Makanan terjangkau terbaik sebagai sumber protein untuk bayi 6-12 bulan adalah...",
    "options": ["Biskuit dan susu kemasan", "Telur, tempe, dan ikan teri", "Mie instan dan kerupuk"],
    "answer": "Telur, tempe, dan ikan teri",
    "feedback": "Telur, tempe, dan ikan teri adalah sumber protein berkualitas tinggi dengan harga terjangkau."
  },
  {
    "id": "q05",
    "category": "Nutrisi dan Pola Asuh",
    "type": "true_false",
    "question": "Benar atau Salah: Ibu hamil boleh melakukan diet ketat untuk menjaga berat badan.",
    "options": ["Benar", "Salah"],
    "answer": "Salah",
    "feedback": "Ibu hamil tidak boleh diet ketat karena janin membutuhkan nutrisi yang cukup untuk berkembang."
  },
  {
    "id": "q06",
    "category": "1000 Hari Pertama Kehidupan",
    "type": "multiple_choice",
    "question": "1000 HPK dihitung mulai dari kapan?",
    "options": [
      "Sejak anak lahir hingga usia 3 tahun",
      "Sejak anak masuk sekolah",
      "Sejak masa kehamilan hingga anak berusia 2 tahun"
    ],
    "answer": "Sejak masa kehamilan hingga anak berusia 2 tahun",
    "feedback": "1000 HPK dimulai sejak kehamilan (270 hari) ditambah 730 hari atau 2 tahun pertama kehidupan."
  },
  {
    "id": "q07",
    "category": "1000 Hari Pertama Kehidupan",
    "type": "true_false",
    "question": "Benar atau Salah: Kekurangan gizi pada 1000 HPK bisa diperbaiki sepenuhnya setelah anak usia 5 tahun.",
    "options": ["Benar", "Salah"],
    "answer": "Salah",
    "feedback": "Kekurangan gizi pada 1000 HPK bersifat permanen dan tidak dapat diperbaiki sepenuhnya."
  },
  {
    "id": "q08",
    "category": "Pencegahan dan Pemantauan",
    "type": "multiple_choice",
    "question": "Seberapa sering berat dan tinggi badan balita dipantau di posyandu?",
    "options": [
      "Setahun sekali saat imunisasi",
      "Setiap bulan secara rutin",
      "Hanya saat anak terlihat kurus"
    ],
    "answer": "Setiap bulan secara rutin",
    "feedback": "Pemantauan setiap bulan di posyandu penting untuk mendeteksi gangguan pertumbuhan sejak dini."
  },
  {
    "id": "q09",
    "category": "Pencegahan dan Pemantauan",
    "type": "multiple_choice",
    "question": "Jika z-score tinggi badan anak di bawah -2 SD, apa yang harus dilakukan?",
    "options": [
      "Tunggu anak tumbuh sendiri",
      "Konsultasikan ke kader posyandu atau tenaga kesehatan",
      "Beri suplemen vitamin bebas"
    ],
    "answer": "Konsultasikan ke kader posyandu atau tenaga kesehatan",
    "feedback": "Z-score di bawah -2 SD menunjukkan risiko stunting. Penanganan dini oleh tenaga kesehatan sangat penting."
  },
  {
    "id": "q10",
    "category": "Pencegahan dan Pemantauan",
    "type": "true_false",
    "question": "Benar atau Salah: Mencuci tangan dengan sabun termasuk cara mencegah stunting.",
    "options": ["Benar", "Salah"],
    "answer": "Benar",
    "feedback": "Kebersihan yang baik mencegah infeksi dan diare berulang yang mengganggu penyerapan gizi anak."
  }
]
*/