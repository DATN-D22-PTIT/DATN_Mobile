class NewsArticleModel {
  final String id;
  final String source;
  final String title;
  final String summary;

  final Uri link;

  final String? imageUrl;

  final DateTime? publishedAt;

  const NewsArticleModel({
    required this.id,
    required this.source,
    required this.title,
    required this.summary,
    required this.link,
    this.imageUrl,
    this.publishedAt,
  });

  static const int _maxSummaryLength = 280;

  static NewsArticleModel? tryParse(Map<String, dynamic> json) {
    final String title = _clean(json['title']);
    final Uri? link = _httpUri(json['link']);
    if (title.isEmpty || link == null) return null;
    String summary = _clean(json['summary']);
    if (summary.length > _maxSummaryLength) {
      summary = '${summary.substring(0, _maxSummaryLength).trimRight()}…';
    }
    final String rawImage = _clean(json['imageUrl']);
    final String source = _clean(json['source']);
    return NewsArticleModel(
      id: _clean(json['id']).isNotEmpty ? _clean(json['id']) : link.toString(),
      source: source.isNotEmpty ? source : link.host,
      title: title,
      summary: summary,
      link: link,
      imageUrl: _supportedImage(rawImage) ? rawImage : null,
      publishedAt: DateTime.tryParse(_clean(json['publishedAt']))?.toLocal(),
    );
  }

  static String _clean(dynamic value) =>
      value is String ? value.replaceAll(RegExp(r'\s+'), ' ').trim() : '';

  static Uri? _httpUri(dynamic value) {
    final Uri? uri = Uri.tryParse(_clean(value));
    if (uri == null || !uri.hasAuthority) return null;
    return uri.scheme == 'http' || uri.scheme == 'https' ? uri : null;
  }

  static bool _supportedImage(String url) {
    if (url.isEmpty) return false;
    final Uri? uri = Uri.tryParse(url);
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https')) {
      return false;
    }
    return !uri.path.toLowerCase().endsWith('.avif');
  }
}

/// GET /news/weather
class NewsListModel {
  final DateTime? fetchedAt;
  final List<String> sources;
  final List<NewsArticleModel> items;

  const NewsListModel({
    required this.fetchedAt,
    required this.sources,
    required this.items,
  });

  factory NewsListModel.fromJson(Map<String, dynamic> json) {
    final Set<String> seen = {};
    final List<NewsArticleModel> items = [];
    final dynamic raw = json['items'];
    if (raw is List) {
      for (final dynamic e in raw) {
        if (e is! Map<String, dynamic>) continue;
        final NewsArticleModel? a = NewsArticleModel.tryParse(e);
        if (a != null && seen.add(a.id)) items.add(a);
      }
    }
    items.sort((a, b) {
      final DateTime? x = a.publishedAt, y = b.publishedAt;
      if (x == null || y == null) return x == null ? (y == null ? 0 : 1) : -1;
      return y.compareTo(x);
    });
    final dynamic sources = json['sources'];
    return NewsListModel(
      fetchedAt: json['fetchedAt'] is String
          ? DateTime.tryParse(json['fetchedAt'] as String)?.toLocal()
          : null,
      sources: sources is List
          ? sources.whereType<String>().where((s) => s.isNotEmpty).toList()
          : const [],
      items: items,
    );
  }
}

sealed class NewsEntry {
  const NewsEntry();
}

class NewsDayEntry extends NewsEntry {
  final DateTime? day;
  final int count;

  const NewsDayEntry(this.day, this.count);
}

class NewsArticleEntry extends NewsEntry {
  final NewsArticleModel article;

  const NewsArticleEntry(this.article);
}
