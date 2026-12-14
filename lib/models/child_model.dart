class ChildModel {
  final String childId;
  final String userId;
  final String name;
  final DateTime birthDate;
  final String gender; // 'L' | 'P'
  final double weightKg;
  final double heightCm;
  final DateTime updatedAt;

  ChildModel({
    required this.childId,
    required this.userId,
    required this.name,
    required this.birthDate,
    required this.gender,
    required this.weightKg,
    required this.heightCm,
    required this.updatedAt,
  });

  int get ageInDays    => DateTime.now().difference(birthDate).inDays;
  int get ageInMonths {
    final n = DateTime.now();
    return (n.year - birthDate.year) * 12 + n.month - birthDate.month;
  }

  String get ageLabel {
    final m = ageInMonths;
    if (m < 1)  return '$ageInDays hari';
    if (m < 12) return '$m bulan';
    final y = m ~/ 12, rm = m % 12;
    return rm == 0 ? '$y tahun' : '$y tahun $rm bulan';
  }

  factory ChildModel.fromMap(Map<String, dynamic> m) => ChildModel(
        childId:   m['child_id'] ?? '',
        userId:    m['user_id'] ?? '',
        name:      m['name'] ?? '',
        birthDate: (m['birth_date'] as dynamic)?.toDate() ?? DateTime.now(),
        gender:    m['gender'] ?? 'L',
        weightKg:  (m['weight_kg'] ?? 0).toDouble(),
        heightCm:  (m['height_cm'] ?? 0).toDouble(),
        updatedAt: (m['updated_at'] as dynamic)?.toDate() ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'child_id':   childId,
        'user_id':    userId,
        'name':       name,
        'birth_date': birthDate,
        'gender':     gender,
        'weight_kg':  weightKg,
        'height_cm':  heightCm,
        'updated_at': updatedAt,
      };
}