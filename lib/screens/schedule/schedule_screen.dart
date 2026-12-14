import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../models/posyandu_schedule.dart';
import '../../providers/auth_provider.dart';
import '../../providers/schedule_provider.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});
  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final villageId =
          context.read<AuthProvider>().currentUser?.villageId ?? 'default';
      context.read<ScheduleProvider>().fetch(villageId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<ScheduleProvider>();
    final isKader = context.watch<AuthProvider>().currentUser?.isKader ?? false;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Jadwal Posyandu')),
      body: sp.loading
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              // ── Header banner ──────────────────────────────────
              _HeaderBanner(total: sp.schedules.length),

              // ── List ───────────────────────────────────────────
              Expanded(
                child: sp.schedules.isEmpty
                    ? const _EmptyState()
                    : RefreshIndicator(
                        onRefresh: () {
                          final villageId = context
                                  .read<AuthProvider>()
                                  .currentUser
                                  ?.villageId ??
                              'default';
                          return context
                              .read<ScheduleProvider>()
                              .fetch(villageId);
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                          itemCount: sp.schedules.length,
                          itemBuilder: (_, i) {
                            final s = sp.schedules[i];
                            final isUpcoming =
                                s.scheduleDate.isAfter(DateTime.now());
                            return _ScheduleCard(
                              schedule: s,
                              isKader: isKader,
                              isUpcoming: isUpcoming,
                              index: i,
                              onEdit: isKader
                                  ? () => _showFormSheet(context, existing: s)
                                  : null,
                              onDelete: isKader
                                  ? () => _confirmDelete(context, s)
                                  : null,
                            );
                          },
                        ),
                      ),
              ),
            ]),
      floatingActionButton: isKader
          ? FloatingActionButton.extended(
              onPressed: () => _showFormSheet(context),
              backgroundColor: AppTheme.primary,
              elevation: 4,
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text('Tambah Jadwal',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
            )
          : null,
    );
  }

  void _showFormSheet(BuildContext ctx, {PosyanduSchedule? existing}) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ScheduleFormSheet(existing: existing),
    );
  }

  void _confirmDelete(BuildContext ctx, PosyanduSchedule s) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [
          Icon(Icons.warning_amber_rounded, color: Colors.red, size: 22),
          SizedBox(width: 8),
          Text('Hapus Jadwal?', style: TextStyle(fontSize: 17)),
        ]),
        content: Text(
          'Jadwal tanggal ${DateFormat('d MMMM yyyy', 'id').format(s.scheduleDate)} '
          'di ${s.location} akan dihapus permanen.',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final ok =
                  await ctx.read<ScheduleProvider>().delete(s.scheduleId);
              if (!ok && ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('Gagal menghapus jadwal')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// HEADER BANNER
// =============================================================================
class _HeaderBanner extends StatelessWidget {
  final int total;
  const _HeaderBanner({required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Jadwal Kegiatan',
                style: TextStyle(
                    color: Colors.white70, fontSize: 12, letterSpacing: 0.5)),
            const SizedBox(height: 2),
            const Text('Posyandu',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$total jadwal tersedia',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w500),
              ),
            ),
          ]),
        ),
        // Ilustrasi dekoratif
        Stack(children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.15),
            ),
          ),
          Positioned.fill(
            child: Center(
              child: Icon(Icons.calendar_month_rounded,
                  color: Colors.white.withOpacity(0.9), size: 36),
            ),
          ),
        ]),
      ]),
    );
  }
}

// =============================================================================
// SCHEDULE CARD
// =============================================================================
class _ScheduleCard extends StatelessWidget {
  final PosyanduSchedule schedule;
  final bool isKader;
  final bool isUpcoming;
  final int index;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _ScheduleCard({
    required this.schedule,
    required this.isKader,
    required this.isUpcoming,
    required this.index,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMMM yyyy', 'id');
    final fmtDay = DateFormat('EEE', 'id');
    final fmtNum = DateFormat('d', 'id');
    final fmtMonth = DateFormat('MMM yyyy', 'id');

    final color = isUpcoming ? AppTheme.primary : AppTheme.textSecondary;
    final now = DateTime.now();
    final isToday = schedule.scheduleDate.year == now.year &&
        schedule.scheduleDate.month == now.month &&
        schedule.scheduleDate.day == now.day;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isUpcoming
                ? AppTheme.primary.withOpacity(0.08)
                : Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: isToday
              ? AppTheme.secondary
              : isUpcoming
                  ? AppTheme.primary.withOpacity(0.15)
                  : Colors.grey.shade200,
          width: isToday ? 2 : 1,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(children: [
          // ── Kalender mini kiri ──────────────────────────────
          Container(
            width: 64,
            decoration: BoxDecoration(
              color: isUpcoming
                  ? AppTheme.primary.withOpacity(0.08)
                  : Colors.grey.shade50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                bottomLeft: Radius.circular(15),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(
                fmtDay.format(schedule.scheduleDate).toUpperCase(),
                style: TextStyle(
                    fontSize: 10,
                    color: color,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5),
              ),
              const SizedBox(height: 2),
              Text(
                fmtNum.format(schedule.scheduleDate),
                style: TextStyle(
                    fontSize: 26,
                    color: color,
                    fontWeight: FontWeight.bold,
                    height: 1),
              ),
              const SizedBox(height: 2),
              Text(
                fmtMonth.format(schedule.scheduleDate),
                style: TextStyle(
                    fontSize: 9,
                    color: color.withOpacity(0.7),
                    fontWeight: FontWeight.w500),
                textAlign: TextAlign.center,
              ),
            ]),
          ),

          // Divider vertikal
          Container(
            width: 1,
            color: isUpcoming
                ? AppTheme.primary.withOpacity(0.15)
                : Colors.grey.shade200,
          ),

          // ── Konten kanan ────────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Baris atas: badge + aksi kader
                Row(children: [
                  if (isToday)
                    _StatusBadge('Hari Ini', AppTheme.secondary)
                  else if (isUpcoming)
                    _StatusBadge('Akan Datang', AppTheme.primary)
                  else
                    _StatusBadge('Selesai', AppTheme.textSecondary),
                  const Spacer(),
                  if (isKader) ...[
                    _IconBtn(
                        icon: Icons.edit_outlined,
                        color: AppTheme.primary,
                        onTap: onEdit),
                    const SizedBox(width: 2),
                    _IconBtn(
                        icon: Icons.delete_outline,
                        color: Colors.red,
                        onTap: onDelete),
                  ],
                ]),
                const SizedBox(height: 8),

                // Lokasi
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.location_on_rounded,
                      size: 15,
                      color: isUpcoming
                          ? AppTheme.primary
                          : AppTheme.textSecondary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(schedule.location,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isUpcoming
                                ? AppTheme.textPrimary
                                : AppTheme.textSecondary)),
                  ),
                ]),

                // Catatan
                if (schedule.notes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
                    decoration: BoxDecoration(
                      color: AppTheme.secondary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: AppTheme.secondary.withOpacity(0.2)),
                    ),
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline_rounded,
                              size: 13, color: AppTheme.secondary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(schedule.notes,
                                style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.secondary,
                                    height: 1.4)),
                          ),
                        ]),
                  ),
                ],
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

// =============================================================================
// HELPER WIDGETS
// =============================================================================
class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusBadge(this.label, this.color);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 10, color: color, fontWeight: FontWeight.w600)),
      );
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  const _IconBtn({required this.icon, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.07),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.event_busy_rounded,
                size: 52, color: AppTheme.primary),
          ),
          const SizedBox(height: 16),
          const Text('Belum ada jadwal posyandu',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary)),
          const SizedBox(height: 6),
          const Text('Jadwal akan muncul di sini',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        ]),
      );
}

// =============================================================================
// FORM SHEET
// =============================================================================
class _ScheduleFormSheet extends StatefulWidget {
  final PosyanduSchedule? existing;
  const _ScheduleFormSheet({this.existing});

  @override
  State<_ScheduleFormSheet> createState() => _ScheduleFormSheetState();
}

class _ScheduleFormSheetState extends State<_ScheduleFormSheet> {
  final _lokasiCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime? _tgl;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _lokasiCtrl.text = widget.existing!.location;
      _notesCtrl.text = widget.existing!.notes;
      _tgl = widget.existing!.scheduleDate;
    }
  }

  @override
  void dispose() {
    _lokasiCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_lokasiCtrl.text.trim().isEmpty || _tgl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal dan lokasi wajib diisi')),
      );
      return;
    }
    setState(() => _saving = true);

    final auth = context.read<AuthProvider>();
    final sp = context.read<ScheduleProvider>();
    bool ok;

    if (_isEdit) {
      final updated = PosyanduSchedule(
        scheduleId: widget.existing!.scheduleId,
        villageId: widget.existing!.villageId,
        scheduleDate: _tgl!,
        location: _lokasiCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        reminderSent: widget.existing!.reminderSent,
      );
      ok = await sp.update(updated);
    } else {
      final s = PosyanduSchedule(
        scheduleId: DateTime.now().millisecondsSinceEpoch.toString(),
        villageId: auth.currentUser?.villageId ?? 'default',
        scheduleDate: _tgl!,
        location: _lokasiCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
      );
      ok = await sp.add(s);
    }

    if (!mounted) return;
    setState(() => _saving = false);

    if (ok) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                _isEdit ? 'Gagal mengubah jadwal' : 'Gagal menambah jadwal')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
          24, 0, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        // Handle bar
        Center(
          child: Container(
            margin: const EdgeInsets.only(top: 12, bottom: 20),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),

        // Judul
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _isEdit ? Icons.edit_calendar_rounded : Icons.add_box_rounded,
              color: AppTheme.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _isEdit ? 'Edit Jadwal' : 'Tambah Jadwal',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ]),
        const SizedBox(height: 20),

        // Pilih tanggal
        GestureDetector(
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: _tgl ?? DateTime.now(),
              firstDate: DateTime.now().subtract(const Duration(days: 1)),
              lastDate: DateTime(DateTime.now().year + 2),
            );
            if (d != null) setState(() => _tgl = d);
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _tgl != null
                  ? AppTheme.primary.withOpacity(0.06)
                  : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _tgl != null
                    ? AppTheme.primary.withOpacity(0.4)
                    : Colors.grey.shade300,
              ),
            ),
            child: Row(children: [
              Icon(Icons.calendar_today_rounded,
                  size: 18,
                  color: _tgl != null ? AppTheme.primary : Colors.grey),
              const SizedBox(width: 10),
              Text(
                _tgl == null
                    ? 'Pilih Tanggal *'
                    : DateFormat('EEEE, d MMMM yyyy', 'id').format(_tgl!),
                style: TextStyle(
                    fontSize: 14,
                    color: _tgl != null
                        ? AppTheme.textPrimary
                        : AppTheme.textSecondary,
                    fontWeight: _tgl != null
                        ? FontWeight.w600
                        : FontWeight.normal),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),

        // Lokasi
        TextFormField(
          controller: _lokasiCtrl,
          decoration: const InputDecoration(
            labelText: 'Lokasi *',
            prefixIcon: Icon(Icons.location_on_rounded),
          ),
        ),
        const SizedBox(height: 12),

        // Catatan
        TextFormField(
          controller: _notesCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Catatan (opsional)',
            prefixIcon: Icon(Icons.notes_rounded),
          ),
        ),
        const SizedBox(height: 20),

        // Tombol simpan
        ElevatedButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Jadwal'),
        ),
      ]),
    );
  }
}