/// Model for news item response from the API
class News {
  final String id;
  final String headline;
  final String category;
  final DateTime timestamp;
  final String source;
  final String link;
  final bool isTop;

  News({
    required this.id,
    required this.headline,
    required this.category,
    required this.timestamp,
    required this.source,
    required this.link,
    required this.isTop,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      id: json['id'] as String,
      headline: json['headline'] as String,
      category: json['category'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      source: json['source'] as String,
      link: json['link'] as String,
      isTop: json['isTop'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'headline': headline,
      'category': category,
      'timestamp': timestamp.toIso8601String(),
      'source': source,
      'link': link,
      'isTop': isTop,
    };
  }

  /// Get a human-readable time difference string (e.g., "2 hours ago")
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'Just now';
    }
  }
}
