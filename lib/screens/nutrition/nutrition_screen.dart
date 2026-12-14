// SIMPAN DI: lib/screens/nutrition/nutrition_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../models/food_recommendation.dart';
import '../../providers/child_provider.dart';
import '../../providers/auth_provider.dart';

class NutritionScreen extends StatefulWidget {
  final String? initialUsia;
  final String? initialKondisi;
  const NutritionScreen({super.key, this.initialUsia, this.initialKondisi});
  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  late String _usiaGrup;
  late String _kondisi;
  String _kategori  = 'semua';
  FoodItem? _selected;

  final _kategoris = ['semua', 'protein', 'karbohidrat', 'sayur', 'buah', 'lemak'];

  List<FoodItem> get _filtered {
    final base = FoodDatabase.filter(usiaGrup: _usiaGrup, kondisi: _kondisi);
    return FoodDatabase.filterKategori(base, _kategori);
  }

  @override
  void initState() {
    super.initState();
    _usiaGrup = widget.initialUsia    ?? '6-12';
    _kondisi  = widget.initialKondisi ?? 'normal';
    // Auto-set usia dari data anak pertama jika ada
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final children = context.read<ChildProvider>().children;
      if (children.isNotEmpty) {
        final bulan = children.first.ageInMonths;
        setState(() {
          if (bulan <= 6)       _usiaGrup = '0-6';
          else if (bulan <= 12) _usiaGrup = '6-12';
          else                  _usiaGrup = '12-24';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saran Makanan Bergizi')),
      body: _selected != null
          ? _DetailView(item: _selected!, onBack: () => setState(() => _selected = null))
          : _ListViewContent(
              usiaGrup:  _usiaGrup,
              kondisi:   _kondisi,
              kategori:  _kategori,
              kategoris: _kategoris,
              filtered:  _filtered,
              onUsiaChanged:    (v) => setState(() => _usiaGrup = v),
              onKondisiChanged: (v) => setState(() => _kondisi = v),
              onKategoriChanged:(v) => setState(() => _kategori = v),
              onSelect:         (f) => setState(() => _selected = f),
            ),
    );
  }
}

// ── List View ────────────────────────────────────────────────
class _ListViewContent extends StatelessWidget {
  final String usiaGrup, kondisi, kategori;
  final List<String> kategoris;
  final List<FoodItem> filtered;
  final ValueChanged<String> onUsiaChanged, onKondisiChanged, onKategoriChanged;
  final ValueChanged<FoodItem> onSelect;

  const _ListViewContent({
    required this.usiaGrup, required this.kondisi, required this.kategori,
    required this.kategoris, required this.filtered,
    required this.onUsiaChanged, required this.onKondisiChanged,
    required this.onKategoriChanged, required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      // Filter panel
      Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Usia
          const Text('Usia anak', style: TextStyle(
              fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              _FilterChip(label: '0–6 bln (Ibu menyusui)', value: '0-6',
                  selected: usiaGrup, onTap: onUsiaChanged),
              _FilterChip(label: '6–12 bln (MPASI)', value: '6-12',
                  selected: usiaGrup, onTap: onUsiaChanged),
              _FilterChip(label: '12–24 bln', value: '12-24',
                  selected: usiaGrup, onTap: onUsiaChanged),
            ]),
          ),
          const SizedBox(height: 8),
          // Kondisi
          const Text('Kondisi gizi', style: TextStyle(
              fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              _FilterChip(label: 'Normal', value: 'normal',
                  selected: kondisi, onTap: onKondisiChanged),
              _FilterChip(label: 'Gizi Kurang', value: 'gizi_kurang',
                  selected: kondisi, onTap: onKondisiChanged,
                  color: AppTheme.statusRisk),
              _FilterChip(label: 'Stunting', value: 'stunting',
                  selected: kondisi, onTap: onKondisiChanged,
                  color: AppTheme.statusStunting),
              _FilterChip(label: 'Gizi Lebih', value: 'gizi_lebih',
                  selected: kondisi, onTap: onKondisiChanged,
                  color: Colors.blue),
            ]),
          ),
        ]),
      ),

      // Kategori chips
      SizedBox(
        height: 48,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: kategoris.length,
          itemBuilder: (_, i) {
            final k = kategoris[i];
            final sel = k == kategori;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(_labelKategori(k)),
                selected: sel,
                onSelected: (_) => onKategoriChanged(k),
                selectedColor: AppTheme.primary,
                labelStyle: TextStyle(
                    color: sel ? Colors.white : null, fontSize: 12),
                padding: EdgeInsets.zero,
              ),
            );
          },
        ),
      ),

      // Hasil info
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(children: [
          Text('${filtered.length} makanan ditemukan',
              style: const TextStyle(
                  fontSize: 12, color: AppTheme.textSecondary)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(FoodDatabase.labelKondisi(kondisi),
                style: const TextStyle(
                    fontSize: 11, color: AppTheme.primary,
                    fontWeight: FontWeight.bold)),
          ),
        ]),
      ),

      // List makanan
      Expanded(
        child: filtered.isEmpty
            ? const Center(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('🍽️', style: TextStyle(fontSize: 40)),
                  SizedBox(height: 12),
                  Text('Tidak ada rekomendasi untuk\nfilter ini',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textSecondary)),
                ]))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filtered.length,
                itemBuilder: (_, i) => _FoodCard(
                    item: filtered[i], onTap: () => onSelect(filtered[i])),
              ),
      ),
    ]);
  }

  String _labelKategori(String k) {
    switch (k) {
      case 'semua':       return 'Semua';
      case 'protein':     return '🥩 Protein';
      case 'karbohidrat': return '🍚 Karbo';
      case 'sayur':       return '🥦 Sayur';
      case 'buah':        return '🍎 Buah';
      case 'lemak':       return '🫒 Lemak';
      default:            return k;
    }
  }
}

// ── Food Card ────────────────────────────────────────────────
class _FoodCard extends StatelessWidget {
  final FoodItem item;
  final VoidCallback onTap;
  const _FoodCard({required this.item, required this.onTap});

  Color get _catColor {
    switch (item.category) {
      case 'protein':     return const Color(0xFF1565C0);
      case 'karbohidrat': return const Color(0xFFE65100);
      case 'sayur':       return AppTheme.primary;
      case 'buah':        return const Color(0xFF6A1B9A);
      case 'lemak':       return const Color(0xFF558B2F);
      default:            return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            // Emoji
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: _catColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(item.emoji,
                    style: const TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(item.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14))),
                // Harga badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B5E20).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Rp ${_formatHarga(item.estimasiHarga)}',
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF1B5E20),
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ]),
              const SizedBox(height: 3),
              Text(item.satuanHarga,
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary)),
              const SizedBox(height: 5),
              Text(item.manfaat,
                  maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.textSecondary)),
              const SizedBox(height: 6),
              // Mini nutrisi chips
              Row(children: [
                _NutriBadge('⚡ ${item.nutrisi.kalori.toInt()} kkal'),
                const SizedBox(width: 6),
                _NutriBadge('🥩 ${item.nutrisi.protein}g protein'),
              ]),
            ])),
            const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
          ]),
        ),
      ),
    );
  }

  String _formatHarga(double h) {
    if (h >= 1000) return '${(h / 1000).toStringAsFixed(0)}k';
    return h.toStringAsFixed(0);
  }
}

class _NutriBadge extends StatelessWidget {
  final String label;
  const _NutriBadge(this.label);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppTheme.background,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Text(label,
            style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
      );
}

// ── Detail View ───────────────────────────────────────────────
class _DetailView extends StatelessWidget {
  final FoodItem item;
  final VoidCallback onBack;
  const _DetailView({required this.item, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          color: AppTheme.primary.withOpacity(0.08),
          child: Column(children: [
            Text(item.emoji, style: const TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            Text(item.name,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF1B5E20).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Rp ${item.estimasiHarga.toStringAsFixed(0)} ${item.satuanHarga}',
                style: const TextStyle(
                    fontSize: 13, color: Color(0xFF1B5E20),
                    fontWeight: FontWeight.bold),
              ),
            ),
          ]),
        ),

        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // Manfaat
            _SectionTitle('Manfaat Utama'),
            _InfoCard(
              icon: Icons.favorite, iconColor: Colors.red,
              content: item.manfaat,
            ),
            const SizedBox(height: 16),

            // Kandungan Gizi per 100gr
            _SectionTitle('Kandungan Gizi (per 100 gram)'),
            _NutrisiGrid(nutrisi: item.nutrisi),
            const SizedBox(height: 16),

            // Cocok untuk
            _SectionTitle('Cocok untuk usia'),
            Wrap(
              spacing: 8, runSpacing: 6,
              children: item.usiaCocok.map((u) => Chip(
                label: Text(FoodDatabase.labelUsia(u),
                    style: const TextStyle(fontSize: 11)),
                backgroundColor: AppTheme.primary.withOpacity(0.1),
                side: BorderSide.none,
              )).toList(),
            ),
            const SizedBox(height: 16),

            // Cara penyajian
            _SectionTitle('Cara Penyajian'),
            _InfoCard(
              icon: Icons.restaurant, iconColor: AppTheme.secondary,
              content: item.caraPenyajian,
            ),
            const SizedBox(height: 24),

            // Tombol kembali
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back),
                label: const Text('Kembali ke daftar'),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(
            fontSize: 14, fontWeight: FontWeight.bold)),
      );
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String content;
  const _InfoCard({required this.icon, required this.iconColor,
      required this.content});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(content,
              style: const TextStyle(fontSize: 13, height: 1.5))),
        ]),
      );
}

class _NutrisiGrid extends StatelessWidget {
  final NutrisiInfo nutrisi;
  const _NutrisiGrid({required this.nutrisi});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('⚡', 'Kalori', '${nutrisi.kalori.toInt()} kkal', const Color(0xFFE65100)),
      ('🥩', 'Protein', '${nutrisi.protein} g', const Color(0xFF1565C0)),
      ('🫒', 'Lemak', '${nutrisi.lemak} g', const Color(0xFF558B2F)),
      ('🌾', 'Karbo', '${nutrisi.karbo} g', const Color(0xFF6A1B9A)),
      ('🦴', 'Kalsium', '${nutrisi.kalsium} mg', AppTheme.primary),
      ('🩸', 'Zat Besi', '${nutrisi.zatBesi} mg', const Color(0xFFB71C1C)),
      ('👁️', 'Vit. A', '${nutrisi.vitaminA} mcg', const Color(0xFFFF8F00)),
      ('💪', 'Zinc', '${nutrisi.zink} mg', const Color(0xFF00695C)),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.85,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final (emoji, label, value, color) = items[i];
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.07),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 4),
              Text(value,
                  style: TextStyle(
                      fontSize: 11, fontWeight: FontWeight.bold, color: color),
                  textAlign: TextAlign.center),
              Text(label,
                  style: const TextStyle(
                      fontSize: 9, color: AppTheme.textSecondary),
                  textAlign: TextAlign.center),
            ],
          ),
        );
      },
    );
  }
}

// ── Filter Chip custom ────────────────────────────────────────
class _FilterChip extends StatelessWidget {
  final String label, value, selected;
  final ValueChanged<String> onTap;
  final Color? color;
  const _FilterChip({required this.label, required this.value,
      required this.selected, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final sel = value == selected;
    final c   = color ?? AppTheme.primary;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => onTap(value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: sel ? c : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: sel ? c : Colors.grey.shade300),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: sel ? Colors.white : AppTheme.textSecondary,
                  fontWeight: sel ? FontWeight.bold : FontWeight.normal)),
        ),
      ),
    );
  }
}