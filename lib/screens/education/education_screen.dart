import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../core/theme.dart';
import '../../models/education_content.dart';
import '../../providers/auth_provider.dart';
import '../../providers/education_provider.dart';
import '../quiz/quiz_hub_screen.dart';
import '../quiz/uat_screen.dart';

class EducationScreen extends StatefulWidget {
  const EducationScreen({super.key});
  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EducationProvider>().fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ep = context.watch<EducationProvider>();
    final categories = ['semua', 'gizi', 'stimulasi', 'posyandu'];

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Edukasi Stunting')),
      body: Column(children: [
        // ── Filter chips ─────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              itemBuilder: (_, i) {
                final cat = categories[i];
                final sel = cat == ep.kategori;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    child: FilterChip(
                      label: Text(
                        cat[0].toUpperCase() + cat.substring(1),
                        style: TextStyle(
                          color: sel ? Colors.white : AppTheme.textSecondary,
                          fontSize: 12,
                          fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      selected: sel,
                      onSelected: (_) => ep.setKategori(cat),
                      selectedColor: AppTheme.primary,
                      backgroundColor: Colors.grey.shade100,
                      side: BorderSide(
                        color: sel ? AppTheme.primary : Colors.grey.shade300,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // ── Konten ───────────────────────────────────────────────
        Expanded(
          child: ep.loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: () => context.read<EducationProvider>().fetch(),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    children: [
                      if (ep.contents.isEmpty)
                        const _EmptyState()
                      else ...[
                        // Video section
                        if (ep.contents.any((c) => c.type == 'youtube')) ...[
                          _SectionHeader(
                            icon: Icons.play_circle_filled,
                            label: 'Video Edukasi',
                            color: Colors.red.shade600,
                          ),
                          const SizedBox(height: 10),
                          ...ep.contents
                              .where((c) => c.type == 'youtube')
                              .map((c) => _VideoCard(
                                    content: c,
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              _DetailScreen(content: c)),
                                    ),
                                  )),
                          const SizedBox(height: 8),
                        ],

                        // Artikel section
                        if (ep.contents.any((c) => c.type == 'artikel')) ...[
                          _SectionHeader(
                            icon: Icons.article_rounded,
                            label: 'Artikel',
                            color: AppTheme.primary,
                          ),
                          const SizedBox(height: 10),
                          ...ep.contents
                              .where((c) => c.type == 'artikel')
                              .map((c) => _ArtikelCard(
                                    content: c,
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              _DetailScreen(content: c)),
                                    ),
                                  )),
                        ],
                      ],

                      // ── Kuis & UAT ─────────────────────────────
                      // Tamu (ibu hamil) hanya membaca materi: kuis & UAT disembunyikan.
                      if (!context.watch<AuthProvider>().isGuest) ...[
                      const SizedBox(height: 8),
                      const Divider(height: 32),
                      const _SectionHeader(
                        icon: Icons.quiz_rounded,
                        label: 'Kuis & Penilaian',
                        color: AppTheme.primary,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Uji pemahaman atau berikan penilaian terhadap aplikasi.',
                        style: TextStyle(
                            fontSize: 12, color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 12),
                      _KuisCard(
                        title: 'Kuis & Tes Pengetahuan',
                        subtitle: 'Pre-test, kuis edukasi, dan post-test',
                        icon: Icons.quiz_rounded,
                        color: AppTheme.primary,
                        label: '3 Bagian',
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(
                                builder: (_) => const QuizHubScreen())),
                      ),
                      const SizedBox(height: 10),
                      _KuisCard(
                        title: 'Penilaian Aplikasi (UAT)',
                        subtitle: '15 pertanyaan skala 1–5',
                        icon: Icons.rate_review_rounded,
                        color: AppTheme.secondary,
                        label: '15 Pertanyaan',
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(
                                builder: (_) => const UATScreen())),
                      ),
                      const SizedBox(height: 16),
                      ],
                    ],
                  ),
                ),
        ),
      ]),
    );
  }
}

// =============================================================================
// SECTION HEADER
// =============================================================================
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _SectionHeader({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary)),
      ]);
}

// =============================================================================
// VIDEO CARD — desain cinematic dengan thumbnail besar
// =============================================================================
class _VideoCard extends StatelessWidget {
  final EducationContent content;
  final VoidCallback onTap;
  const _VideoCard({required this.content, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final videoId = content.youtubeVideoId;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(children: [
            // Thumbnail
            videoId != null
                ? Image.network(
                    'https://img.youtube.com/vi/$videoId/maxresdefault.jpg',
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Image.network(
                      'https://img.youtube.com/vi/$videoId/hqdefault.jpg',
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _ThumbPlaceholder(isYt: true),
                    ),
                  )
                : _ThumbPlaceholder(isYt: true),

            // Gradient overlay bawah
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.75),
                    ],
                    stops: const [0.4, 1.0],
                  ),
                ),
              ),
            ),

            // Tombol play tengah
            Positioned.fill(
              child: Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.red.shade600,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.5),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.play_arrow_rounded,
                      color: Colors.white, size: 32),
                ),
              ),
            ),

            // Badge kategori kanan atas
            Positioned(
              top: 12,
              right: 12,
              child: _Badge(
                content.category.toUpperCase(),
                AppTheme.primary,
                light: false,
              ),
            ),

            // Judul bawah
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Row(children: [
                    Icon(Icons.play_circle_filled,
                        size: 12, color: Colors.redAccent),
                    SizedBox(width: 4),
                    Text('VIDEO',
                        style: TextStyle(
                            color: Colors.redAccent,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1)),
                  ]),
                  const SizedBox(height: 4),
                  Text(content.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          height: 1.3)),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// =============================================================================
// ARTIKEL CARD — desain editorial bersih
// =============================================================================
class _ArtikelCard extends StatelessWidget {
  final EducationContent content;
  final VoidCallback onTap;
  const _ArtikelCard({required this.content, required this.onTap});

  // Warna per kategori
  Color _catColor() {
    switch (content.category) {
      case 'gizi':
        return AppTheme.primary;
      case 'stimulasi':
        return Colors.purple.shade600;
      case 'posyandu':
        return AppTheme.secondary;
      default:
        return AppTheme.primary;
    }
  }

  IconData _catIcon() {
    switch (content.category) {
      case 'gizi':
        return Icons.restaurant_rounded;
      case 'stimulasi':
        return Icons.child_care_rounded;
      case 'posyandu':
        return Icons.local_hospital_rounded;
      default:
        return Icons.article_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _catColor();
    // Preview 2 baris dari body
    final preview = content.body.isNotEmpty
        ? content.body.replaceAll('\n', ' ').trim()
        : 'Baca artikel selengkapnya...';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Strip warna kiri + ikon
          Container(
            width: 72,
            height: 90,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                bottomLeft: Radius.circular(14),
              ),
            ),
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(_catIcon(), color: color, size: 28),
              const SizedBox(height: 6),
              Text(
                content.category.toUpperCase(),
                style: TextStyle(
                    fontSize: 8,
                    color: color,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5),
              ),
            ]),
          ),

          // Konten
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.article_rounded,
                      size: 11, color: AppTheme.textSecondary),
                  const SizedBox(width: 4),
                  const Text('ARTIKEL',
                      style: TextStyle(
                          fontSize: 10,
                          color: AppTheme.textSecondary,
                          letterSpacing: 0.5)),
                  const Spacer(),
                  Icon(Icons.arrow_forward_ios_rounded,
                      size: 12, color: color),
                ]),
                const SizedBox(height: 6),
                Text(content.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                        height: 1.3)),
                const SizedBox(height: 4),
                Text(preview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                        height: 1.4)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

// =============================================================================
// DETAIL SCREEN
// =============================================================================
class _DetailScreen extends StatefulWidget {
  final EducationContent content;
  const _DetailScreen({required this.content});

  @override
  State<_DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<_DetailScreen> {
  YoutubePlayerController? _ytController;

  @override
  void initState() {
    super.initState();
    final videoId = widget.content.youtubeVideoId;
    if (widget.content.type == 'youtube' && videoId != null) {
      _ytController = YoutubePlayerController(
        initialVideoId: videoId,
        flags: const YoutubePlayerFlags(
          autoPlay: false,
          mute: false,
          enableCaption: true,
          forceHD: true,
        ),
      );
    }
  }

  @override
  void dispose() {
    _ytController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isYt = widget.content.type == 'youtube';

    if (isYt && _ytController != null) {
      return YoutubePlayerBuilder(
        player: YoutubePlayer(
          controller: _ytController!,
          showVideoProgressIndicator: true,
          progressIndicatorColor: Colors.red,
          progressColors: const ProgressBarColors(
            playedColor: Colors.red,
            handleColor: Colors.redAccent,
          ),
          bottomActions: [
            CurrentPosition(),
            ProgressBar(isExpanded: true),
            RemainingDuration(),
            const PlaybackSpeedButton(),
            FullScreenButton(),
          ],
        ),
        builder: (ctx, player) => _buildBody(ctx, player),
      );
    }

    return _buildBody(context, null);
  }

  Widget _buildBody(BuildContext context, Widget? player) {
    final isYt = widget.content.type == 'youtube';
    final color = isYt ? Colors.red.shade600 : AppTheme.primary;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(isYt ? 'Video Edukasi' : 'Artikel',
            style: const TextStyle(fontSize: 16)),
        backgroundColor: isYt ? Colors.black : AppTheme.primary,
      ),
      body: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // ── Player / Header artikel ─────────────────────────
          if (isYt && player != null)
            Container(color: Colors.black, child: player)
          else if (!isYt)
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primary, AppTheme.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(children: [
                // Pattern dekoratif
                Positioned(
                  right: -20,
                  top: -20,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.08),
                    ),
                  ),
                ),
                Positioned(
                  right: 30,
                  bottom: -30,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.06),
                    ),
                  ),
                ),
                Center(
                  child: Icon(
                    _artikelIcon(widget.content.category),
                    size: 48,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ]),
            ),

          // ── Body konten ─────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [

              // Badge baris
              Row(children: [
                _Badge(widget.content.category.toUpperCase(), color,
                    light: true),
                const SizedBox(width: 8),
                _Badge(isYt ? '▶ VIDEO' : '📄 ARTIKEL',
                    isYt ? Colors.red.shade600 : Colors.blueGrey,
                    light: true),
              ]),
              const SizedBox(height: 14),

              // Judul
              Text(widget.content.title,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                      height: 1.3)),
              const SizedBox(height: 20),

              // Divider tipis
              Divider(color: Colors.grey.shade200),
              const SizedBox(height: 16),

              // ── Artikel body ────────────────────────────────
              if (!isYt) ...[
                if (widget.content.body.isNotEmpty)
                  _ArticleBody(body: widget.content.body)
                else
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text('Konten artikel belum tersedia.',
                        style: TextStyle(color: AppTheme.textSecondary)),
                  ),
              ],

              // ── Video info ──────────────────────────────────
              if (isYt) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.shade100),
                  ),
                  child: const Row(children: [
                    Icon(Icons.tips_and_updates_rounded,
                        color: Colors.red, size: 18),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Putar video di atas. Rotate layar untuk fullscreen.',
                        style: TextStyle(fontSize: 13, color: Colors.red),
                      ),
                    ),
                  ]),
                ),
              ],
            ]),
          ),
        ]),
      ),
    );
  }

  IconData _artikelIcon(String category) {
    switch (category) {
      case 'gizi':       return Icons.restaurant_rounded;
      case 'stimulasi':  return Icons.child_care_rounded;
      case 'posyandu':   return Icons.local_hospital_rounded;
      default:           return Icons.article_rounded;
    }
  }
}

// =============================================================================
// ARTICLE BODY — render teks dengan emoji header
// =============================================================================
class _ArticleBody extends StatelessWidget {
  final String body;
  const _ArticleBody({required this.body});

  @override
  Widget build(BuildContext context) {
    final paragraphs = body.split('\n\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: paragraphs.map((p) {
        final trimmed = p.trim();
        if (trimmed.isEmpty) return const SizedBox(height: 8);

        // Paragraf yang diawali emoji → header section
        final isHeader = trimmed.isNotEmpty &&
            trimmed.codeUnitAt(0) > 127; // emoji = unicode > 127

        if (isHeader) {
          return Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.07),
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(color: AppTheme.primary, width: 3),
                ),
              ),
              child: Text(trimmed,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                      height: 1.4)),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(trimmed,
              style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textPrimary,
                  height: 1.7)),
        );
      }).toList(),
    );
  }
}

// =============================================================================
// KUIS CARD
// =============================================================================
class _KuisCard extends StatelessWidget {
  final String title, subtitle, label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _KuisCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.12),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withOpacity(0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppTheme.textPrimary)),
              const SizedBox(height: 3),
              Text(subtitle,
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.textSecondary)),
            ]),
          ),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(label,
                  style: TextStyle(
                      fontSize: 10,
                      color: color,
                      fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 6),
            Icon(Icons.arrow_forward_ios_rounded, size: 13, color: color),
          ]),
        ]),
      ),
    );
  }
}

// =============================================================================
// HELPERS
// =============================================================================
class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 64),
        child: Center(
          child: Column(children: [
            Icon(Icons.menu_book_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('Belum ada konten edukasi',
                style: TextStyle(color: Colors.grey, fontSize: 14)),
          ]),
        ),
      );
}

class _ThumbPlaceholder extends StatelessWidget {
  final bool isYt;
  const _ThumbPlaceholder({required this.isYt});
  @override
  Widget build(BuildContext context) => Container(
        height: 200,
        width: double.infinity,
        color: isYt ? Colors.grey.shade900 : Colors.green.shade50,
        child: Icon(
          isYt ? Icons.play_circle_outline : Icons.article_outlined,
          size: 64,
          color: isYt ? Colors.white24 : Colors.green.shade200,
        ),
      );
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  final bool light;
  const _Badge(this.text, this.color, {this.light = false});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: light ? color.withOpacity(0.1) : color,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(text,
            style: TextStyle(
                fontSize: 10,
                color: light ? color : Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.3)),
      );
}