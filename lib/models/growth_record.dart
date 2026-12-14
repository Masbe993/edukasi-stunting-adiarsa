class GrowthRecord {
  final String recordId;
  final String childId;
  final DateTime recordedAt;
  final double weightKg;
  final double heightCm;
  final double zScoreWAZ;
  final double zScoreHAZ;
  final String wfaStatus;
  final String hfaStatus;

  GrowthRecord({
    required this.recordId,
    required this.childId,
    required this.recordedAt,
    required this.weightKg,
    required this.heightCm,
    required this.zScoreWAZ,
    required this.zScoreHAZ,
    required this.wfaStatus,
    required this.hfaStatus,
  });

  factory GrowthRecord.fromMap(Map<String, dynamic> m) => GrowthRecord(
        recordId:   m['record_id'] ?? '',
        childId:    m['child_id'] ?? '',
        recordedAt: (m['recorded_at'] as dynamic)?.toDate() ?? DateTime.now(),
        weightKg:   (m['weight_kg'] ?? 0).toDouble(),
        heightCm:   (m['height_cm'] ?? 0).toDouble(),
        zScoreWAZ:  (m['z_score_waz'] ?? 0).toDouble(),
        zScoreHAZ:  (m['z_score_haz'] ?? 0).toDouble(),
        wfaStatus:  m['wfa_status'] ?? '',
        hfaStatus:  m['hfa_status'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'record_id':   recordId,
        'child_id':    childId,
        'recorded_at': recordedAt,
        'weight_kg':   weightKg,
        'height_cm':   heightCm,
        'z_score_waz': zScoreWAZ,
        'z_score_haz': zScoreHAZ,
        'wfa_status':  wfaStatus,
        'hfa_status':  hfaStatus,
      };
}