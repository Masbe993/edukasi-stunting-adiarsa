class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role; // 'ibu' | 'kader'
  final String villageId;
  final String fcmToken;
  final String kaderToken; // kode token yang dipakai saat daftar sebagai kader
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.villageId = '',
    this.fcmToken = '',
    this.kaderToken = '',
    required this.createdAt,
  });

  bool get isKader => role == 'kader';

  factory UserModel.fromMap(Map<String, dynamic> m) => UserModel(
        uid:       m['uid'] ?? '',
        name:      m['name'] ?? '',
        email:     m['email'] ?? '',
        role:      m['role'] ?? 'ibu',
        villageId: m['village_id'] ?? '',
        fcmToken:  m['fcm_token'] ?? '',
        kaderToken: m['kader_token'] ?? '',
        createdAt: (m['created_at'] as dynamic)?.toDate() ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'uid':        uid,
        'name':       name,
        'email':      email,
        'role':       role,
        'village_id': villageId,
        'fcm_token':  fcmToken,
        'kader_token': kaderToken,
        'created_at': createdAt,
      };
}