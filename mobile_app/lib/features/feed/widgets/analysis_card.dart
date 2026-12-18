import 'package:flutter/material.dart';
import '../entities/feed_item.dart';
import '../pages/analysis_detail_page.dart';

class AnalysisCard extends StatelessWidget {
  final FeedItem item;
  final VoidCallback? onDeleted;

  const AnalysisCard({super.key, required this.item, this.onDeleted});

  Color _getAvatarColor(String name) {
    final colors = [
      const Color(0xFF10B981),
      const Color(0xFF3B82F6),
      const Color(0xFF8B5CF6),
      const Color(0xFFF59E0B),
      const Color(0xFFEF4444),
      const Color(0xFF06B6D4),
    ];
    int hash = 0;
    for (var c in name.runes) {
      hash = c + ((hash << 5) - hash);
    }
    return colors[hash.abs() % colors.length];
  }

  Color _getTypeColor(AnalysisType type, BuildContext context) {
    switch (type) {
      case AnalysisType.preMatch:
        return Theme.of(context).colorScheme.primary;
      case AnalysisType.postMatch:
        return const Color(0xFF3B82F6);
      case AnalysisType.player:
        return const Color(0xFF8B5CF6);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final avatarColor = _getAvatarColor(item.authorName);
    final typeColor = _getTypeColor(item.type, context);
    final initials = item.authorName.length >= 2
        ? item.authorName.substring(0, 2).toUpperCase()
        : item.authorName.toUpperCase();

    return Container(
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark 
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.06),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AnalysisDetailPage(item: item),
              ),
            );
            if (result == true) {
              onDeleted?.call();
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header: Avatar + Author + Type Badge ──
                Row(
                  children: [
                    // Premium Avatar with gradient border
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [avatarColor, avatarColor.withValues(alpha: 0.6)],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E293B) : Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: avatarColor.withValues(alpha: 0.2),
                          child: Text(
                            initials,
                            style: TextStyle(
                              color: avatarColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Author Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.authorName,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                          ),
                          Row(
                            children: [
                              if (item.badges.isNotEmpty)
                                Container(
                                  margin: const EdgeInsets.only(top: 4, right: 6),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    item.badges.first,
                                    style: TextStyle(
                                      color: const Color(0xFF3B82F6),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 10,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.star_rounded, size: 10, color: Colors.orange),
                                    const SizedBox(width: 2),
                                    Text(
                                      item.authorTrustScore.toStringAsFixed(0),
                                      style: TextStyle(
                                        color: Colors.orange,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Type Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            typeColor.withValues(alpha: 0.15),
                            typeColor.withValues(alpha: 0.08),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: typeColor.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        item.type.displayName,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: typeColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ── Title ──
                Text(
                  item.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    height: 1.2,
                  ),
                ),

                // ── Content Excerpt ──
                if (item.content.trim().isNotEmpty)
                  _PremiumExpandableExcerpt(content: item.content),

                const SizedBox(height: 16),

                // ── Divider ──
                Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        (isDark ? Colors.white : Colors.black).withValues(alpha: 0.1),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ── Footer: Scores + Trust + Time ──
                Row(
                  children: [
                    // AI Score
                    _PremiumScoreBadge(
                      icon: Icons.auto_awesome_rounded,
                      label: 'AI',
                      value: item.aiScore != null ? item.aiScore!.toStringAsFixed(0) : '—',
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    // Community Score
                    _PremiumScoreBadge(
                      icon: Icons.people_rounded,
                      label: 'Topluluk',
                      value: item.communityScore != null ? item.communityScore!.toStringAsFixed(1) : '—',
                      color: const Color(0xFF3B82F6),
                    ),
                    const Spacer(),
                    // Trust Score
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: (item.postTrustScore >= 75 
                            ? theme.colorScheme.primary 
                            : Colors.orange).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: (item.postTrustScore >= 75 
                              ? theme.colorScheme.primary 
                              : Colors.orange).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 14,
                            color: item.postTrustScore >= 75
                                ? theme.colorScheme.primary
                                : Colors.orange,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item.postTrustScore.toStringAsFixed(0),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: item.postTrustScore >= 75
                                  ? theme.colorScheme.primary
                                  : Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Time
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 12,
                      color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      item.timeAgo,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PremiumScoreBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _PremiumScoreBadge({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _PremiumExpandableExcerpt extends StatefulWidget {
  final String content;
  const _PremiumExpandableExcerpt({required this.content});

  @override
  State<_PremiumExpandableExcerpt> createState() => _PremiumExpandableExcerptState();
}

class _PremiumExpandableExcerptState extends State<_PremiumExpandableExcerpt> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cleaned = widget.content
        .replaceAll(RegExp(r'!\[.*?\]\(.*?\)'), '')
        .replaceAll('\n', ' ')
        .trim();
        
    if (cleaned.isEmpty) return const SizedBox.shrink();

    final isLong = cleaned.length > 120;
    final displayText = _isExpanded
        ? cleaned
        : (isLong ? '${cleaned.substring(0, 120)}...' : cleaned);

    return GestureDetector(
      onTap: isLong
          ? () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            }
          : null,
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              displayText,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.6,
                fontWeight: FontWeight.w400,
              ),
            ),
            if (isLong)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _isExpanded ? 'Daralt' : 'Devamını Oku',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
