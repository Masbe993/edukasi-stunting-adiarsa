// SIMPAN DI: lib/models/food_recommendation.dart

class FoodItem {
  final String id;
  final String name;
  final String emoji;
  final String category;      // 'protein' | 'karbohidrat' | 'sayur' | 'buah' | 'lemak'
  final String manfaat;
  final double estimasiHarga; // dalam rupiah per porsi/satuan
  final String satuanHarga;   // 'per butir', 'per ikat', '100gr', dll
  final NutrisiInfo nutrisi;
  final List<String> usiaCocok;    // ['0-6', '6-12', '12-24']
  final List<String> kondisiCocok; // ['normal', 'stunting', 'gizi_kurang', 'gizi_lebih']
  final String caraPenyajian;

  const FoodItem({
    required this.id,
    required this.name,
    required this.emoji,
    required this.category,
    required this.manfaat,
    required this.estimasiHarga,
    required this.satuanHarga,
    required this.nutrisi,
    required this.usiaCocok,
    required this.kondisiCocok,
    required this.caraPenyajian,
  });
}

class NutrisiInfo {
  final double kalori;    // kkal per 100gr
  final double protein;  // gram
  final double lemak;    // gram
  final double karbo;    // gram
  final double kalsium;  // mg
  final double zatBesi;  // mg
  final double vitaminA; // mcg
  final double zink;     // mg

  const NutrisiInfo({
    required this.kalori,
    required this.protein,
    required this.lemak,
    required this.karbo,
    this.kalsium  = 0,
    this.zatBesi  = 0,
    this.vitaminA = 0,
    this.zink     = 0,
  });
}

// ── Database makanan bergizi terjangkau untuk 1000 HPK ───────
class FoodDatabase {
  static const List<FoodItem> semua = [

    // ── PROTEIN HEWANI ────────────────────────────────────────
    FoodItem(
      id: 'telur',
      name: 'Telur Ayam',
      emoji: '🥚',
      category: 'protein',
      manfaat: 'Sumber protein lengkap, kolin untuk perkembangan otak, dan vitamin B12.',
      estimasiHarga: 2500,
      satuanHarga: 'per butir',
      nutrisi: NutrisiInfo(
        kalori: 155, protein: 13.0, lemak: 11.0, karbo: 1.1,
        kalsium: 50, zatBesi: 1.8, vitaminA: 149, zink: 1.3,
      ),
      usiaCocok: ['6-12', '12-24'],
      kondisiCocok: ['normal', 'stunting', 'gizi_kurang'],
      caraPenyajian: 'Rebus atau orak-arik. Untuk bayi 6-8 bln: haluskan kuning telur rebus '
          'campur ASI. Untuk 9 bln+: telur orak-arik tanpa garam.',
    ),

    FoodItem(
      id: 'ikan_teri',
      name: 'Ikan Teri',
      emoji: '🐟',
      category: 'protein',
      manfaat: 'Tinggi kalsium dan protein. Mendukung pertumbuhan tulang dan gigi.',
      estimasiHarga: 5000,
      satuanHarga: '100 gram',
      nutrisi: NutrisiInfo(
        kalori: 77, protein: 16.0, lemak: 1.0, karbo: 0,
        kalsium: 500, zatBesi: 2.0, vitaminA: 0, zink: 1.5,
      ),
      usiaCocok: ['6-12', '12-24'],
      kondisiCocok: ['normal', 'stunting', 'gizi_kurang'],
      caraPenyajian: 'Haluskan bersama nasi tim. Bisa juga digoreng kering lalu dihaluskan '
          'jadi bubuk taburan makanan bayi.',
    ),

    FoodItem(
      id: 'tempe',
      name: 'Tempe',
      emoji: '🫘',
      category: 'protein',
      manfaat: 'Protein nabati tinggi, probiotik baik, zat besi, dan zinc untuk imunitas.',
      estimasiHarga: 2000,
      satuanHarga: 'per potong (100gr)',
      nutrisi: NutrisiInfo(
        kalori: 201, protein: 20.7, lemak: 8.8, karbo: 13.5,
        kalsium: 155, zatBesi: 4.0, vitaminA: 0, zink: 1.7,
      ),
      usiaCocok: ['6-12', '12-24'],
      kondisiCocok: ['normal', 'stunting', 'gizi_kurang'],
      caraPenyajian: 'Kukus lalu haluskan untuk bayi 6 bln+. Untuk 12 bln+: potong dadu '
          'kecil, tumis dengan sedikit minyak dan bawang.',
    ),

    FoodItem(
      id: 'tahu',
      name: 'Tahu Putih',
      emoji: '🟡',
      category: 'protein',
      manfaat: 'Protein nabati, kalsium tinggi, mudah dicerna oleh bayi.',
      estimasiHarga: 1500,
      satuanHarga: 'per potong (100gr)',
      nutrisi: NutrisiInfo(
        kalori: 76, protein: 8.1, lemak: 4.8, karbo: 1.9,
        kalsium: 124, zatBesi: 1.3, vitaminA: 0, zink: 0.8,
      ),
      usiaCocok: ['6-12', '12-24'],
      kondisiCocok: ['normal', 'stunting', 'gizi_kurang', 'gizi_lebih'],
      caraPenyajian: 'Kukus atau rebus. Haluskan bersama sayuran untuk bayi 6 bln+. '
          'Untuk 12 bln+: potong dadu, tumis ringan.',
    ),

    FoodItem(
      id: 'kacang_hijau',
      name: 'Kacang Hijau',
      emoji: '🫛',
      category: 'protein',
      manfaat: 'Kaya protein, zat besi, folat, dan serat. Baik untuk mencegah anemia.',
      estimasiHarga: 3000,
      satuanHarga: '100 gram',
      nutrisi: NutrisiInfo(
        kalori: 347, protein: 22.9, lemak: 1.2, karbo: 62.9,
        kalsium: 125, zatBesi: 6.7, vitaminA: 9, zink: 2.9,
      ),
      usiaCocok: ['6-12', '12-24'],
      kondisiCocok: ['normal', 'stunting', 'gizi_kurang'],
      caraPenyajian: 'Rebus hingga lunak, haluskan. Bisa dijadikan bubur kacang hijau '
          'dengan sedikit gula merah untuk anak 12 bln+.',
    ),

    // ── KARBOHIDRAT ───────────────────────────────────────────
    FoodItem(
      id: 'nasi_tim',
      name: 'Nasi Tim / Bubur Beras',
      emoji: '🍚',
      category: 'karbohidrat',
      manfaat: 'Sumber energi utama, mudah dicerna, cocok sebagai MPASI pertama.',
      estimasiHarga: 1000,
      satuanHarga: 'per porsi',
      nutrisi: NutrisiInfo(
        kalori: 130, protein: 2.7, lemak: 0.3, karbo: 28.2,
        kalsium: 3, zatBesi: 0.2, vitaminA: 0, zink: 0.5,
      ),
      usiaCocok: ['6-12', '12-24'],
      kondisiCocok: ['normal', 'stunting', 'gizi_kurang', 'gizi_lebih'],
      caraPenyajian: 'Masak beras dengan air 1:10 untuk bubur. Campurkan dengan lauk '
          'protein dan sayuran. Untuk 6-8 bln: tekstur sangat halus (puree).',
    ),

    FoodItem(
      id: 'ubi_jalar',
      name: 'Ubi Jalar',
      emoji: '🍠',
      category: 'karbohidrat',
      manfaat: 'Kaya beta-karoten (vitamin A), serat, dan energi. Mendukung kesehatan mata.',
      estimasiHarga: 3000,
      satuanHarga: '250 gram',
      nutrisi: NutrisiInfo(
        kalori: 86, protein: 1.6, lemak: 0.1, karbo: 20.1,
        kalsium: 30, zatBesi: 0.6, vitaminA: 961, zink: 0.3,
      ),
      usiaCocok: ['6-12', '12-24'],
      kondisiCocok: ['normal', 'stunting', 'gizi_kurang', 'gizi_lebih'],
      caraPenyajian: 'Kukus atau rebus, haluskan. Untuk 6-8 bln: pure ubi campur ASI. '
          'Untuk 12 bln+: potong dadu kukus, sajikan sebagai camilan.',
    ),

    FoodItem(
      id: 'pisang',
      name: 'Pisang Kepok / Ambon',
      emoji: '🍌',
      category: 'buah',
      manfaat: 'Kaya kalium, vitamin B6, dan karbohidrat alami. MPASI pertama yang ideal.',
      estimasiHarga: 2000,
      satuanHarga: 'per sisir kecil',
      nutrisi: NutrisiInfo(
        kalori: 89, protein: 1.1, lemak: 0.3, karbo: 23.0,
        kalsium: 5, zatBesi: 0.3, vitaminA: 3, zink: 0.2,
      ),
      usiaCocok: ['6-12', '12-24'],
      kondisiCocok: ['normal', 'stunting', 'gizi_kurang'],
      caraPenyajian: 'Haluskan langsung untuk bayi 6 bln+. Campur dengan bubur atau '
          'oatmeal. Untuk 12 bln+: iris tipis sebagai camilan.',
    ),

    // ── SAYURAN ───────────────────────────────────────────────
    FoodItem(
      id: 'bayam',
      name: 'Bayam',
      emoji: '🥬',
      category: 'sayur',
      manfaat: 'Zat besi tinggi, folat, kalsium. Penting untuk mencegah anemia dan stunting.',
      estimasiHarga: 2000,
      satuanHarga: 'per ikat',
      nutrisi: NutrisiInfo(
        kalori: 23, protein: 2.9, lemak: 0.4, karbo: 3.6,
        kalsium: 99, zatBesi: 2.7, vitaminA: 469, zink: 0.5,
      ),
      usiaCocok: ['6-12', '12-24'],
      kondisiCocok: ['normal', 'stunting', 'gizi_kurang'],
      caraPenyajian: 'Rebus singkat (2-3 menit) agar nutrisi tidak hilang. Haluskan '
          'campur nasi tim. Jangan simpan bayam yang sudah dimasak lebih dari 2 jam.',
    ),

    FoodItem(
      id: 'wortel',
      name: 'Wortel',
      emoji: '🥕',
      category: 'sayur',
      manfaat: 'Sangat kaya beta-karoten (vitamin A) untuk kesehatan mata dan imunitas.',
      estimasiHarga: 3000,
      satuanHarga: '250 gram',
      nutrisi: NutrisiInfo(
        kalori: 41, protein: 0.9, lemak: 0.2, karbo: 9.6,
        kalsium: 33, zatBesi: 0.3, vitaminA: 835, zink: 0.2,
      ),
      usiaCocok: ['6-12', '12-24'],
      kondisiCocok: ['normal', 'stunting', 'gizi_kurang', 'gizi_lebih'],
      caraPenyajian: 'Kukus hingga lunak, haluskan untuk bayi 6 bln+. '
          'Untuk 12 bln+: potong dadu kecil, masak dalam sup.',
    ),

    FoodItem(
      id: 'labu_kuning',
      name: 'Labu Kuning',
      emoji: '🎃',
      category: 'sayur',
      manfaat: 'Kaya vitamin A dan C, rendah kalori, tekstur lembut cocok untuk bayi.',
      estimasiHarga: 2000,
      satuanHarga: '200 gram',
      nutrisi: NutrisiInfo(
        kalori: 26, protein: 1.0, lemak: 0.1, karbo: 6.5,
        kalsium: 21, zatBesi: 0.8, vitaminA: 426, zink: 0.3,
      ),
      usiaCocok: ['6-12', '12-24'],
      kondisiCocok: ['normal', 'stunting', 'gizi_kurang', 'gizi_lebih'],
      caraPenyajian: 'Kukus atau rebus. Sangat mudah dihaluskan. '
          'Cocok dicampur bubur atau dijadikan pure MPASI pertama.',
    ),

    // ── LEMAK SEHAT ───────────────────────────────────────────
    FoodItem(
      id: 'minyak_kelapa',
      name: 'Minyak Kelapa / Santan',
      emoji: '🥥',
      category: 'lemak',
      manfaat: 'Lemak sehat MCT untuk energi otak. Membantu penyerapan vitamin A, D, E, K.',
      estimasiHarga: 2000,
      satuanHarga: 'per 100ml',
      nutrisi: NutrisiInfo(
        kalori: 862, protein: 0, lemak: 100.0, karbo: 0,
        kalsium: 0, zatBesi: 0, vitaminA: 0, zink: 0,
      ),
      usiaCocok: ['6-12', '12-24'],
      kondisiCocok: ['normal', 'stunting', 'gizi_kurang'],
      caraPenyajian: 'Tambahkan 1 sdt minyak kelapa ke bubur atau nasi tim bayi untuk '
          'menambah kalori. Santan encer bisa dicampur dalam sup.',
    ),

    FoodItem(
      id: 'alpukat',
      name: 'Alpukat',
      emoji: '🥑',
      category: 'lemak',
      manfaat: 'Lemak tak jenuh untuk perkembangan otak, kalium, folat, dan vitamin K.',
      estimasiHarga: 5000,
      satuanHarga: 'per buah kecil',
      nutrisi: NutrisiInfo(
        kalori: 160, protein: 2.0, lemak: 14.7, karbo: 8.5,
        kalsium: 12, zatBesi: 0.6, vitaminA: 7, zink: 0.6,
      ),
      usiaCocok: ['6-12', '12-24'],
      kondisiCocok: ['normal', 'stunting', 'gizi_kurang'],
      caraPenyajian: 'Haluskan langsung tanpa dimasak. Campur dengan pisang atau '
          'bubur untuk menambah kalori secara alami.',
    ),

    // ── IBU HAMIL & MENYUSUI (0-6 bulan) ─────────────────────
    FoodItem(
      id: 'daun_katuk',
      name: 'Daun Katuk',
      emoji: '🌿',
      category: 'sayur',
      manfaat: 'Meningkatkan produksi ASI, kaya zat besi, kalsium, dan vitamin C.',
      estimasiHarga: 2000,
      satuanHarga: 'per ikat',
      nutrisi: NutrisiInfo(
        kalori: 59, protein: 6.4, lemak: 1.0, karbo: 9.9,
        kalsium: 233, zatBesi: 2.7, vitaminA: 385, zink: 0,
      ),
      usiaCocok: ['0-6'],
      kondisiCocok: ['normal', 'stunting', 'gizi_kurang'],
      caraPenyajian: 'Untuk IBU MENYUSUI: masak sebagai sayur bening atau tumis. '
          'Konsumsi rutin 3-4x seminggu untuk meningkatkan kualitas dan kuantitas ASI.',
    ),

    FoodItem(
      id: 'kacang_tanah',
      name: 'Kacang Tanah',
      emoji: '🥜',
      category: 'protein',
      manfaat: 'Tinggi protein, lemak sehat, niasin, dan folat penting untuk ibu hamil.',
      estimasiHarga: 5000,
      satuanHarga: '100 gram',
      nutrisi: NutrisiInfo(
        kalori: 567, protein: 25.8, lemak: 49.2, karbo: 16.1,
        kalsium: 92, zatBesi: 4.6, vitaminA: 0, zink: 3.3,
      ),
      usiaCocok: ['0-6'],
      kondisiCocok: ['normal', 'stunting', 'gizi_kurang'],
      caraPenyajian: 'Untuk IBU HAMIL/MENYUSUI: konsumsi sebagai camilan rebus atau '
          'selai kacang. PERHATIAN: untuk bayi 12 bln+, haluskan dulu jadi pasta.',
    ),
  ];

  // ── Filter berdasarkan usia + kondisi ────────────────────────
  static List<FoodItem> filter({
    required String usiaGrup, // '0-6' | '6-12' | '12-24'
    required String kondisi,  // 'normal' | 'stunting' | 'gizi_kurang' | 'gizi_lebih'
  }) {
    return semua.where((f) =>
      f.usiaCocok.contains(usiaGrup) &&
      f.kondisiCocok.contains(kondisi)
    ).toList();
  }

  // ── Filter per kategori ──────────────────────────────────────
  static List<FoodItem> filterKategori(List<FoodItem> list, String kategori) {
    if (kategori == 'semua') return list;
    return list.where((f) => f.category == kategori).toList();
  }

  // ── Label usia yang ramah ────────────────────────────────────
  static String labelUsia(String grup) {
    switch (grup) {
      case '0-6':   return '0–6 bulan (Ibu menyusui)';
      case '6-12':  return '6–12 bulan (MPASI awal)';
      case '12-24': return '12–24 bulan (Makan keluarga)';
      default:      return grup;
    }
  }

  // ── Label kondisi ────────────────────────────────────────────
  static String labelKondisi(String kondisi) {
    switch (kondisi) {
      case 'normal':      return 'Status Normal';
      case 'stunting':    return 'Stunting / Sangat Pendek';
      case 'gizi_kurang': return 'Gizi Kurang';
      case 'gizi_lebih':  return 'Gizi Lebih';
      default:            return kondisi;
    }
  }
}