// SIMPAN DI: lib/models/education_content.dart
class EducationContent {
  final String contentId;
  final String title;
  final String type;      // 'youtube' | 'artikel'
  final String url;
  final String thumbnail;
  final String category;  // 'gizi' | 'stimulasi' | 'posyandu'
  final DateTime publishedAt;
  final String body;      // isi artikel (untuk type 'artikel')

  EducationContent({
    required this.contentId,
    required this.title,
    required this.type,
    required this.url,
    this.thumbnail = '',
    required this.category,
    required this.publishedAt,
    this.body = '',
  });

  // Ambil YouTube video ID dari URL
  String? get youtubeVideoId {
    if (type != 'youtube') return null;
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    if (uri.host.contains('youtu.be')) return uri.pathSegments.first;
    return uri.queryParameters['v'];
  }

  factory EducationContent.fromMap(Map<String, dynamic> m) => EducationContent(
        contentId:   m['content_id'] ?? '',
        title:       m['title'] ?? '',
        type:        m['type'] ?? 'artikel',
        url:         m['url'] ?? '',
        thumbnail:   m['thumbnail'] ?? '',
        category:    m['category'] ?? 'gizi',
        publishedAt: (m['published_at'] as dynamic)?.toDate() ?? DateTime.now(),
        body:        m['body'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'content_id':   contentId,
        'title':        title,
        'type':         type,
        'url':          url,
        'thumbnail':    thumbnail,
        'category':     category,
        'published_at': publishedAt,
        'body':         body,
      };
}