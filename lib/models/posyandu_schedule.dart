class PosyanduSchedule {
  final String scheduleId;
  final String villageId;
  final DateTime scheduleDate;
  final String location;
  final bool reminderSent;
  final String notes;

  PosyanduSchedule({
    required this.scheduleId,
    required this.villageId,
    required this.scheduleDate,
    required this.location,
    this.reminderSent = false,
    this.notes = '',
  });

  factory PosyanduSchedule.fromMap(Map<String, dynamic> m) => PosyanduSchedule(
        scheduleId:   m['schedule_id'] ?? '',
        villageId:    m['village_id'] ?? '',
        scheduleDate: (m['schedule_date'] as dynamic)?.toDate() ?? DateTime.now(),
        location:     m['location'] ?? '',
        reminderSent: m['reminder_sent'] ?? false,
        notes:        m['notes'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'schedule_id':   scheduleId,
        'village_id':    villageId,
        'schedule_date': scheduleDate,
        'location':      location,
        'reminder_sent': reminderSent,
        'notes':         notes,
      };
}