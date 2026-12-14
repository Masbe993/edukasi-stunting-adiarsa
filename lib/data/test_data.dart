// SIMPAN DI: lib/data/test_data.dart
// Bank soal Pre-Test & Post-Test (untuk penelitian).
//
// >>> ISI SOAL DI BAWAH MASIH DUMMY. Ganti dengan soal asli penelitian. <<<
// Cara ganti: edit pertanyaan, options, dan correctIndex (nomor jawaban benar,
// dihitung dari 0: opsi pertama = 0, kedua = 1, dst).
// Jangan ubah 'id' soal setelah ada data masuk, karena id dipakai untuk analisis per butir.

import '../models/test_result.dart';

class TestQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;

  const TestQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}

class TestConfig {
  /// true  = skor ditampilkan ke responden setelah selesai.
  /// false = hanya tampil "jawaban tersimpan" (skor tidak diperlihatkan).
  static const bool showScoreAfterTest = true;

  /// Jeda minimal antara Pre-Test selesai dan Post-Test boleh dibuka.
  /// Duration.zero = Post-Test langsung terbuka setelah Pre-Test.
  /// Contoh untuk jeda 7 hari: Duration(days: 7)
  static const Duration postTestMinDelay = Duration.zero;
}

class TestData {
  /// Soal Pre-Test.
  static const List<TestQuestion> preQuestions = [
    TestQuestion(
      id: 't01',
      question: 'Penyebab langsung stunting pada anak adalah.',
      options: [
        'Anak kurang bergerak dan jarang berolahraga',
        'Anak dalam kondisi baik karena berat badannya normal',
        'Kondisi ekonomi keluarga yang kurang mampu',
        'Kurang gizi dalam waktu lama dan sering sakit infeksi',
      ],
      correctIndex: 3,
    ),
    TestQuestion(
      id: 't02',
      question: 'Selain tubuh lebih pendek, tanda lain yang dapat menyertai anak stunting adalah.',
      options: [
        'Lebih aktif bergerak, lebih cepat merangkak, dan tidur lebih lama',
        'Tumbuh lebih lambat dari teman sebaya, wajah tampak lebih muda, dan mudah sakit',
        'Gigi tumbuh lebih cepat, rambut lebat, dan lebih cepat berbicara',
        'Nafsu makan berlebih, berat badan cepat naik, dan jarang sakit',
      ],
      correctIndex: 1,
    ),
    TestQuestion(
      id: 't03',
      question: 'Stunting perlu dicegah sejak dini karena.',
      options: [
        'Stunting dapat menurunkan kecerdasan dan produktivitas anak di masa depan',
        'Anak stunting akan mengejar tinggi badannya dengan sendirinya saat remaja',
        'Stunting hanya memengaruhi penampilan anak, tidak berpengaruh pada kemampuan belajar',
        'Stunting dapat menular kepada anak lain yang sering bermain bersama',
      ],
      correctIndex: 0,
    ),
    TestQuestion(
      id: 't04',
      question: 'Zat gizi yang perlu dicukupi ibu hamil setiap hari menurut anjuran adalah.',
      options: [
        'Protein saja, tanpa perlu sayuran dan buah',
        'Karbohidrat dan lemak dalam jumlah banyak agar janin besar',
        'Protein, zat besi, asam folat, kalsium, dan yodium',
        'Vitamin C saja, karena cukup untuk pertumbuhan janin',
      ],
      correctIndex: 2,
    ),
    TestQuestion(
      id: 't05',
      question: 'Kekurangan gizi pada periode 1000 HPK perlu dicegah sejak masa kehamilan karena.',
      options: [
        'Dampaknya dapat bersifat permanen dan sulit diperbaiki setelah periode tersebut',
        'Setelah lahir, anak tidak lagi memerlukan gizi khusus',
        'Dampaknya dapat diperbaiki sepenuhnya dengan susu formula setelah anak lahir',
        'Kekurangan gizi saat hamil hanya berdampak pada kesehatan ibu',
      ],
      correctIndex: 0,
    ),
    TestQuestion(
      id: 't06',
      question: 'Menu makan siang yang paling tepat untuk memenuhi kebutuhan gizi ibu hamil dan mendukung pertumbuhan janin adalah.',
      options: [
        'Nasi, sayur bening, dan kerupuk',
        'Nasi, ikan, tempe, sayur bayam, dan pepaya',
        'Roti dan susu ibu hamil sebagai pengganti makan',
        'Mi instan, telur, dan teh manis',
      ],
      correctIndex: 1,
    ),
    TestQuestion(
      id: 't07',
      question: 'Bayi berusia 3 bulan yang mendapat ASI eksklusif tampak haus karena cuaca panas. Tindakan yang tepat adalah.',
      options: [
        'Memberikan air teh manis atau madu agar bayi lebih segar',
        'Menambahkan susu formula di sela waktu menyusui',
        'Menyusui bayi lebih sering tanpa memberikan minuman lain',
        'Memberikan sedikit air putih agar bayi tidak kekurangan cairan',
      ],
      correctIndex: 2,
    ),
    TestQuestion(
      id: 't08',
      question: 'Kolostrum adalah ASI pertama yang keluar setelah melahirkan dan berwarna kekuningan. Apa yang sebaiknya Ibu lakukan terhadap kolostrum tersebut?',
      options: [
        'Dibuang karena dianggap ASI basi',
        'Diganti madu atau air gula sampai ASI berwarna putih keluar',
        'Diberikan kepada bayi karena kaya protein dan zat kekebalan tubuh',
        'Diperah dan disimpan untuk diberikan setelah bayi berusia 1 bulan',
      ],
      correctIndex: 2,
    ),
    TestQuestion(
      id: 't09',
      question: 'Apa yang perlu dipantau secara rutin di posyandu untuk mengetahui risiko stunting pada anak sejak dini?',
      options: [
        'Berat badan anak saja',
        'Berat badan dan panjang atau tinggi badan anak',
        'Imunisasi saja, tanpa perlu ditimbang dan diukur',
        'Lingkar kepala anak saja',
      ],
      correctIndex: 1,
    ),
    TestQuestion(
      id: 't10',
      question: 'Kapan saja ibu atau pengasuh perlu mencuci tangan menggunakan sabun agar anak terhindar dari penyakit?',
      options: [
        'Setelah bangun tidur dan sebelum mandi',
        'Setelah menyapu dan sebelum menonton TV',
        'Sebelum menyuapi anak dan setelah menceboki anak',
        'Hanya saat tangan terlihat kotor',
      ],
      correctIndex: 2,
    ),
    TestQuestion(
      id: 't11',
      question: 'Sesuai jadwal imunisasi, imunisasi yang diberikan pada bayi baru lahir (usia 0 bulan) adalah.',
      options: [
        'Campak/MR dan PCV 1',
        'DPT-HB-Hib lanjutan dan Campak/MR lanjutan',
        'DPT-HB-Hib 1, Polio 1, dan PCV 1',
        'HB-0, BCG, dan Polio 0',
      ],
      correctIndex: 3,
    ),
    TestQuestion(
      id: 't12',
      question: 'Stimulasi yang sesuai untuk bayi usia 0–3 bulan adalah.',
      options: [
        'Mengajak bayi bermain balok dan puzzle serta mengenalkan huruf',
        'Membiarkan bayi lebih banyak tidur di ayunan dan jarang diajak berinteraksi agar cepat besar',
        'Melatih bayi berdiri di pangkuan dan menegakkan badannya agar cepat berjalan',
        'Mengajak bicara, bernyanyi, melakukan kontak mata saat menyusui, dan menengkurapkan bayi',
      ],
      correctIndex: 3
      ,
    ),
    TestQuestion(
      id: 't13',
      question: 'Kegiatan stimulasi yang sesuai untuk bayi usia 6–12 bulan adalah.',
      options: [
        'Melatih merangkak dan berdiri, membacakan buku bergambar, serta mengajarkan tepuk tangan',
        'Meletakkan bayi di baby walker sepanjang hari agar cepat berjalan',
        'Mengajari menulis huruf dan angka serta menghafal lagu',
        'Menggendong bayi terus-menerus dan melarangnya merangkak agar tidak jatuh',
      ],
      correctIndex: 0,
    ),
    TestQuestion(
      id: 't14',
      question: 'Anjuran menengkurapkan bayi usia 0–3 bulan sebagai stimulasi adalah.',
      options: [
        'Cukup sekali seminggu',
        'Dua kali sehari saat bayi bangun, dengan pengawasan orang tua',
        'Tidak boleh dilakukan sama sekali sebelum bayi berusia 6 bulan',
        'Sepanjang malam saat bayi tidur',
      ],
      correctIndex: 1,
    ),
    TestQuestion(
      id: 't15',
      question: 'Kebiasaan mencuci tangan yang tepat bagi ibu atau pengasuh untuk mencegah anak sakit adalah.',
      options: [
        'Hanya saat tangan terlihat kotor',
        'Sebelum menyuapi anak dan setelah menceboki anak',
        'Setelah menyapu dan sebelum menonton TV',
        'Setelah bangun tidur dan sebelum mandi',
      ],
      correctIndex: 1,
    ),
  ];

  /// Soal Post-Test. Default: sama dengan Pre-Test (instrumen yang sama).
  /// Kalau penelitianmu memakai soal berbeda, isi daftar sendiri di sini.
  static const List<TestQuestion> postQuestions = preQuestions;

  static List<TestQuestion> forType(TestType type) =>
      type == TestType.pre ? preQuestions : postQuestions;
}
