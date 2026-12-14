// SIMPAN DI: lib/screens/dashboard/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../models/child_model.dart';
import '../../models/food_recommendation.dart';
import '../../providers/auth_provider.dart';
import '../../providers/child_provider.dart';
import '../auth/login_screen.dart';
import '../nutrition/nutrition_screen.dart';
import '../../services/growth_calculator.dart';
import 'growth_chart_screen.dart';
import '../home/home_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedChildIndex = 0;
  bool _initDone = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Dipanggil sekali saat dependencies siap
    if (!_initDone) {
      _initDone = true;
      _loadData();
    }
  }

  Future<void> _loadData() async {
    final uid = context.read<AuthProvider>().currentUser?.uid;
    debugPrint('=== DASHBOARD LOAD DATA, uid: $uid ===');

    if (uid == null) {
      debugPrint('=== UID NULL ===');
      context.read<ChildProvider>().forceStopLoading();
      return;
    }

    // Timeout 10 detik — kalau lebih dari itu paksa stop
    Future.delayed(const Duration(seconds: 10), () {
      if (!mounted) return;
      final cp = context.read<ChildProvider>();
      if (cp.loading) {
        debugPrint('=== TIMEOUT 10 DETIK — PAKSA STOP ===');
        cp.forceStopLoading();
      }
    });

    await context.read<ChildProvider>().fetch(uid);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cp = context.watch<ChildProvider>();
    final user = auth.currentUser;
    final children = cp.children;
    final anakHPK = children.where((c) => c.ageInDays <= 1000).toList();

    final selectedChild = children.isNotEmpty
        ? children[_selectedChildIndex.clamp(0, children.length - 1)]
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await auth.logout();
              if (!mounted) return;
              // Hapus seluruh riwayat halaman agar tombol back tidak kembali ke beranda
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
          ),
        ],
      ),

      body: cp.loading
          // ── Loading state ──────────────────────────────────
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  const Text('Memuat data...'),
                  const SizedBox(height: 12),
                  // Tombol skip loading kalau terlalu lama
                  TextButton(
                    onPressed: () => cp.forceStopLoading(),
                    child: const Text('Lewati'),
                  ),
                ],
              ),
            )
          // ── Konten utama ───────────────────────────────────
          : RefreshIndicator(
              onRefresh: () async {
                final uid = auth.currentUser?.uid;
                if (uid != null) await cp.fetch(uid);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Greeting ──────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.primary, AppTheme.primaryLight],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Halo, ${user?.name ?? ''}! 👋',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  user?.isKader == true
                                      ? 'Kader Posyandu'
                                      : 'Ibu Balita',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.85),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.child_care,
                            color: Colors.white,
                            size: 48,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Stat cards ────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: 'Total Anak',
                            icon: Icons.child_care,
                            value: '${children.length}',
                            color: AppTheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            label: 'Dalam 1000 HPK',
                            icon: Icons.favorite,
                            value: '${anakHPK.length}',
                            color: AppTheme.secondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ── Banner Kuis & UAT ──────────────────────
                    _BannerKuis(),
                    const SizedBox(height: 16),

                    // ── Pilih Anak (jika lebih dari 1) ────────
                    if (children.length > 1) ...[
                      const Text(
                        'Pilih anak:',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 40,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: children.length,
                          itemBuilder: (_, i) {
                            final sel = i == _selectedChildIndex;
                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedChildIndex = i),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: sel ? AppTheme.primary : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: sel
                                        ? AppTheme.primary
                                        : Colors.grey.shade300,
                                  ),
                                ),
                                child: Text(
                                  children[i].name,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: sel
                                        ? Colors.white
                                        : AppTheme.textSecondary,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // ── Info anak yang dipilih ─────────────────
                    if (selectedChild != null) ...[
                      _ChildInfoBanner(child: selectedChild),
                      const SizedBox(height: 16),
                    ],

                    // ── Rekomendasi Makanan ────────────────────
                    if (selectedChild != null &&
                        selectedChild.ageInDays <= 1000) ...[
                      _RekomendasiMakanan(anak: selectedChild),
                      const SizedBox(height: 20),
                    ],

                    // ── Daftar anak ───────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Data Anak',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _showAddSheet(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Tambah'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    if (children.isEmpty)
                      _EmptyState(onAdd: () => _showAddSheet(context))
                    else
                      ...children.asMap().entries.map(
                        (e) => _ChildCard(
                          child: e.value,
                          isSelected: e.key == _selectedChildIndex,
                          onTap: () =>
                              setState(() => _selectedChildIndex = e.key),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  void _showAddSheet(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _AddChildSheet(),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// Widget: Info banner anak yang dipilih
// ══════════════════════════════════════════════════════════════
class _ChildInfoBanner extends StatelessWidget {
  final ChildModel child;
  const _ChildInfoBanner({required this.child});

  @override
  Widget build(BuildContext context) {
    final hpkLeft = 1000 - child.ageInDays;
    final isInHPK = hpkLeft > 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isInHPK
            ? AppTheme.primary.withOpacity(0.07)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isInHPK
              ? AppTheme.primary.withOpacity(0.2)
              : Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 24,
            backgroundColor: AppTheme.primaryLight,
            child: Text(
              child.name[0].toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  child.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${child.ageLabel} · '
                  '${child.gender == 'L' ? 'Laki-laki' : 'Perempuan'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${child.weightKg} kg',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Text(
                      ' · ',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    Text(
                      '${child.heightCm} cm',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Badge HPK
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isInHPK ? AppTheme.primary : Colors.grey,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  isInHPK ? '$hpkLeft' : 'Selesai',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                if (isInHPK)
                  const Text(
                    'hari HPK',
                    style: TextStyle(color: Colors.white, fontSize: 9),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// Widget: Rekomendasi Makanan
// ══════════════════════════════════════════════════════════════
class _RekomendasiMakanan extends StatelessWidget {
  final ChildModel anak;
  const _RekomendasiMakanan({required this.anak});

  String get _usiaGrup {
    final m = anak.ageInMonths;
    if (m <= 6) return '0-6';
    if (m <= 12) return '6-12';
    return '12-24';
  }

  @override
  Widget build(BuildContext context) {
    final rekomen = FoodDatabase.filter(
      usiaGrup: _usiaGrup,
      kondisi: 'normal',
    ).take(4).toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🥗 Rekomendasi Makanan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'untuk ${anak.name} · ${anak.ageLabel}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NutritionScreen(
                      initialUsia: _usiaGrup,
                      initialKondisi: 'normal',
                    ),
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: const Text(
                  'Lihat semua →',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Mini card horizontal
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: rekomen.length,
              itemBuilder: (_, i) => _FoodMiniCard(
                item: rekomen[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NutritionScreen(
                      initialUsia: _usiaGrup,
                      initialKondisi: 'normal',
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Banner harga
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: AppTheme.secondary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.secondary.withOpacity(0.25)),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.savings_outlined,
                  color: AppTheme.secondary,
                  size: 16,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Semua makanan terjangkau — mulai Rp 1.500 per porsi',
                    style: TextStyle(fontSize: 11, color: AppTheme.secondary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Mini Card ─────────────────────────────────────────────────
class _FoodMiniCard extends StatelessWidget {
  final FoodItem item;
  final VoidCallback onTap;
  const _FoodMiniCard({required this.item, required this.onTap});

  String _fmt(double h) =>
      h >= 1000 ? '${(h / 1000).toStringAsFixed(0)}k' : h.toStringAsFixed(0);

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 100,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(item.emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 6),
          Text(
            item.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Rp ${_fmt(item.estimasiHarga)}',
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF2E7D32),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );
}

// ── Stat Card ─────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ],
      ),
    ),
  );
}

// ── Child Card ────────────────────────────────────────────────
class _ChildCard extends StatelessWidget {
  final ChildModel child;
  final bool isSelected;
  final VoidCallback onTap;

  const _ChildCard({
    required this.child,
    required this.isSelected,
    required this.onTap,
  });

  String _statusGizi(ChildModel child) {
    if (child.weightKg <= 0 || child.heightCm <= 0) {
      return 'Data Belum Lengkap';
    }

    final usiaBulan = child.ageInMonths < 0
        ? 0
        : child.ageInMonths > 24
        ? 24
        : child.ageInMonths;

    final waz = GrowthCalculator.calcWAZ(
      usiaBulan: usiaBulan,
      beratKg: child.weightKg,
      gender: child.gender,
    );

    final haz = GrowthCalculator.calcHAZ(
      usiaBulan: usiaBulan,
      tinggiCm: child.heightCm,
      gender: child.gender,
    );

    final statusBerat = GrowthCalculator.statusBerat(waz).toLowerCase();
    final statusTinggi = GrowthCalculator.statusTinggi(haz).toLowerCase();

    if (haz < -2 ||
        statusTinggi.contains('pendek') ||
        statusTinggi.contains('stunting')) {
      return 'Stunting';
    }

    if (waz > 2 ||
        statusBerat.contains('lebih') ||
        statusBerat.contains('obes')) {
      return 'Gizi Berlebih';
    }

    if (waz < -2 ||
        statusBerat.contains('kurang') ||
        statusBerat.contains('buruk')) {
      return 'Gizi Kurang';
    }

    return 'Normal';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Stunting':
        return Colors.red;
      case 'Gizi Kurang':
        return Colors.orange;
      case 'Gizi Berlebih':
        return Colors.blue;
      case 'Normal':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _statusGizi(child);
    final statusColor = _statusColor(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppTheme.primary : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: isSelected
                    ? AppTheme.primary
                    : AppTheme.primaryLight,
                child: Text(
                  child.name[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),

                    Text(
                      child.ageLabel +
                          ' · ' +
                          (child.gender == 'L' ? 'Laki-laki' : 'Perempuan'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Row(
                      children: [
                        _MiniChip('\u2696 ${child.weightKg} kg'),
                        const SizedBox(width: 6),
                        _MiniChip('\u{1F4CF} ${child.heightCm} cm'),
                      ],
                    ),

                    const SizedBox(height: 6),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: statusColor.withOpacity(0.35),
                        ),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.show_chart,
                      color: AppTheme.secondary,
                      size: 20,
                    ),
                    tooltip: 'Lihat grafik pertumbuhan',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => GrowthChartScreen(child: child),
                        ),
                      );
                    },
                  ),

                  IconButton(
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: AppTheme.primary,
                      size: 20,
                    ),
                    tooltip: 'Edit data anak',
                    onPressed: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      builder: (_) => _EditChildSheet(child: child),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final String label;
  const _MiniChip(this.label);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: AppTheme.primary.withOpacity(0.08),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      label,
      style: const TextStyle(fontSize: 10, color: AppTheme.primary),
    ),
  );
}

// ── Empty State ───────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.child_care, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          const Text(
            'Belum ada data anak',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Tambah Data Anak'),
          ),
        ],
      ),
    ),
  );
}

// ── Add Child Sheet ───────────────────────────────────────────
class _AddChildSheet extends StatefulWidget {
  const _AddChildSheet();
  @override
  State<_AddChildSheet> createState() => _AddChildSheetState();
}

class _AddChildSheetState extends State<_AddChildSheet> {
  final _nameCtrl = TextEditingController();
  final _beratCtrl = TextEditingController();
  final _tinggiCtrl = TextEditingController();
  DateTime? _tgl;
  String _gender = 'L';
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _beratCtrl.dispose();
    _tinggiCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty || _tgl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama dan tanggal lahir wajib diisi')),
      );
      return;
    }

    setState(() => _saving = true);

    final auth = context.read<AuthProvider>();
    final cp = context.read<ChildProvider>();

    final child = ChildModel(
      childId: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: auth.currentUser!.uid,
      name: _nameCtrl.text.trim(),
      birthDate: _tgl!,
      gender: _gender,
      weightKg: double.tryParse(_beratCtrl.text) ?? 0,
      heightCm: double.tryParse(_tinggiCtrl.text) ?? 0,
      updatedAt: DateTime.now(),
    );

    await cp.add(child);

    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Tambah Data Anak',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Nama anak'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('Jenis Kelamin: '),
              const SizedBox(width: 12),
              ChoiceChip(
                label: const Text('Laki-laki'),
                selected: _gender == 'L',
                onSelected: (_) => setState(() => _gender = 'L'),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Perempuan'),
                selected: _gender == 'P',
                onSelected: (_) => setState(() => _gender = 'P'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(DateTime.now().year - 3),
                lastDate: DateTime.now(),
              );
              if (d != null) setState(() => _tgl = d);
            },
            icon: const Icon(Icons.calendar_today),
            label: Text(
              _tgl == null
                  ? 'Pilih Tanggal Lahir'
                  : '${_tgl!.day}/${_tgl!.month}/${_tgl!.year}',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _beratCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Berat (kg)'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _tinggiCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Tinggi (cm)'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

// ── Edit Child Sheet ──────────────────────────────────────────
class _EditChildSheet extends StatefulWidget {
  final ChildModel child;

  const _EditChildSheet({required this.child});

  @override
  State<_EditChildSheet> createState() => _EditChildSheetState();
}

class _EditChildSheetState extends State<_EditChildSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _beratCtrl;
  late final TextEditingController _tinggiCtrl;

  late DateTime _tgl;
  late String _gender;
  bool _saving = false;

  @override
  void initState() {
    super.initState();

    _nameCtrl = TextEditingController(text: widget.child.name);
    _beratCtrl = TextEditingController(
      text: widget.child.weightKg == 0 ? '' : widget.child.weightKg.toString(),
    );
    _tinggiCtrl = TextEditingController(
      text: widget.child.heightCm == 0 ? '' : widget.child.heightCm.toString(),
    );

    _tgl = widget.child.birthDate;
    _gender = widget.child.gender;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _beratCtrl.dispose();
    _tinggiCtrl.dispose();
    super.dispose();
  }

  Future<void> _update() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Nama anak wajib diisi')));
      return;
    }

    final berat = double.tryParse(_beratCtrl.text.trim().replaceAll(',', '.'));
    final tinggi = double.tryParse(
      _tinggiCtrl.text.trim().replaceAll(',', '.'),
    );

    if (berat == null || tinggi == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Berat dan tinggi harus berupa angka')),
      );
      return;
    }

    setState(() => _saving = true);

    final updatedChild = ChildModel(
      childId: widget.child.childId,
      userId: widget.child.userId,
      name: _nameCtrl.text.trim(),
      birthDate: _tgl,
      gender: _gender,
      weightKg: berat,
      heightCm: tinggi,
      updatedAt: DateTime.now(),
    );

    final success = await context.read<ChildProvider>().update(updatedChild);

    if (!mounted) return;

    setState(() => _saving = false);

    if (success) {
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data anak berhasil diperbarui')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memperbarui data anak')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Edit Data Anak',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama anak'),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                const Text('Jenis Kelamin: '),
                const SizedBox(width: 12),

                ChoiceChip(
                  label: const Text('Laki-laki'),
                  selected: _gender == 'L',
                  onSelected: (_) {
                    setState(() => _gender = 'L');
                  },
                ),

                const SizedBox(width: 8),

                ChoiceChip(
                  label: const Text('Perempuan'),
                  selected: _gender == 'P',
                  onSelected: (_) {
                    setState(() => _gender = 'P');
                  },
                ),
              ],
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: () async {
                final selectedDate = await showDatePicker(
                  context: context,
                  initialDate: _tgl,
                  firstDate: DateTime(DateTime.now().year - 5),
                  lastDate: DateTime.now(),
                );

                if (selectedDate != null) {
                  setState(() => _tgl = selectedDate);
                }
              },
              icon: const Icon(Icons.calendar_today),
              label: Text('${_tgl.day}/${_tgl.month}/${_tgl.year}'),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _beratCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Berat (kg)'),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: TextFormField(
                    controller: _tinggiCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Tinggi (cm)'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _saving ? null : _update,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// Widget: Banner Kuis & UAT
// ══════════════════════════════════════════════════════════════
class _BannerKuis extends StatelessWidget {
  const _BannerKuis();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Pindah ke tab Edukasi (index 1) tempat kuis berada
        //  homeScreenKey.currentState?.jumpToTab(1);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6A1B9A), Color(0xFF9C27B0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6A1B9A).withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon animasi
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text('📝', style: TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(width: 14),

            // Teks info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Kuis & Penilaian Tersedia!',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'BARU',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Uji pemahaman stunting & nilai aplikasi ini',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Dua chip info
                  Row(
                    children: [
                      _ChipInfo(label: '🧠 10 Soal Kuis'),
                      const SizedBox(width: 6),
                      _ChipInfo(label: '⭐ 15 Pertanyaan UAT'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
          ],
        ),                                                                
      ),
    );
  }
}

class _ChipInfo extends StatelessWidget {
  final String label;
  const _ChipInfo({required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.2),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 10,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}
