enum AnalysisType {
  preMatch,
  postMatch,
  player,
}

extension AnalysisTypeExtension on AnalysisType {
  String get displayName {
    switch (this) {
      case AnalysisType.preMatch:
        return 'Maç Öncesi';
      case AnalysisType.postMatch:
        return 'Maç Sonu';
      case AnalysisType.player:
        return 'Oyuncu';
    }
  }

  // Chip rengi için
  String get typeKey {
    switch (this) {
      case AnalysisType.preMatch:
        return 'pre-match';
      case AnalysisType.postMatch:
        return 'post-match';
      case AnalysisType.player:
        return 'player';
    }
  }
}

class FeedItem {
  final String id;
  final String authorId;
  final String authorName;
  final String title;
  final String content;
  final double authorTrustScore;
  final double postTrustScore;
  final List<String> badges;
  final AnalysisType type;
  final double? aiScore;
  final String? aiFeedback;
  final double? communityScore;
  final DateTime createdAt;

  FeedItem({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.title,
    required this.content,
    required this.authorTrustScore,
    required this.postTrustScore,
    required this.badges,
    required this.type,
    this.aiScore,
    this.aiFeedback,
    this.communityScore,
    required this.createdAt,
  });

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'Şimdi';
    if (diff.inMinutes < 60) return '${diff.inMinutes} dk önce';
    if (diff.inHours < 24) return '${diff.inHours} saat önce';
    return '${diff.inDays} gün önce';
  }

  String get excerpt {
    final cleaned = content
        .replaceAll(RegExp(r'!\[.*?\]\(.*?\)'), '')
        .replaceAll('\n', ' ')
        .trim();
    return cleaned.length > 120 ? '${cleaned.substring(0, 120)}...' : cleaned;
  }
}
