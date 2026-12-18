import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../entities/feed_item.dart';
import '../entities/comment.dart';
import '../repositories/comment_repository.dart';
import '../../create_analysis/repositories/analysis_repository.dart';

class AnalysisDetailPage extends StatefulWidget {
  final FeedItem item;

  const AnalysisDetailPage({super.key, required this.item});

  @override
  State<AnalysisDetailPage> createState() => _AnalysisDetailPageState();
}

class _AnalysisDetailPageState extends State<AnalysisDetailPage> {
  final _commentController = TextEditingController();
  final _commentRepository = CommentRepository();
  List<Comment> _comments = [];
  bool _isLoadingComments = true;
  bool _isSubmitting = false;
  int? _userRating; // Kullanıcının verdiği puan
  bool _isLoadingRating = true;
  bool _canRate = true; // Kendi analizine puan veremez
  double? _currentCommunityScore; // Güncel topluluk skoru
  final _analysisRepository = AnalysisRepository();
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _currentCommunityScore = widget.item.communityScore;
    _loadComments();
    _loadUserRating();
    _checkIfCanRate();
    _refreshCommunityScore(); // İlk açılışta community score'u yükle
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _checkIfCanRate() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) {
      setState(() => _canRate = false);
      return;
    }

    try {
      // Analizin sahibini kontrol et
      final response = await Supabase.instance.client
          .from('analyses')
          .select('author_id')
          .eq('id', widget.item.id)
          .single();

      setState(() {
        _canRate = response['author_id'] != userId;
      });
    } catch (e) {
      setState(() => _canRate = false);
    }
  }

  Future<void> _loadUserRating() async {
    setState(() => _isLoadingRating = true);
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) {
      setState(() => _isLoadingRating = false);
      return;
    }

    try {
      final response = await Supabase.instance.client
          .from('evaluations')
          .select('score_1_to_10')
          .eq('user_id', userId)
          .eq('analysis_id', widget.item.id)
          .maybeSingle();

      setState(() {
        _userRating = response?['score_1_to_10'];
        _isLoadingRating = false;
      });
    } catch (e) {
      setState(() => _isLoadingRating = false);
    }
  }

  Future<void> _submitRating(int score) async {
    if (!_canRate) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kendi analizinize puan veremezsiniz')),
      );
      return;
    }

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Puan vermek için giriş yapmalısınız')),
      );
      return;
    }

    try {
      // Puanı kaydet (Artık backend API üzerinden)
      await _analysisRepository.evaluateAnalysis(widget.item.id, userId, score);


      // State'i güncelle
      setState(() => _userRating = score);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Puanınız kaydedildi: $score/10')),
        );
      }

      // Community score'u yenile
      await _refreshCommunityScore();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Puan verilemedi: $e')),
        );
      }
    }
  }

  Future<void> _refreshCommunityScore() async {
    try {
      final result = await Supabase.instance.client
          .from('analyses')
          .select('community_score')
          .eq('id', widget.item.id)
          .single();

      if (mounted) {
        setState(() {
          _currentCommunityScore = result['community_score'] != null
              ? double.parse(result['community_score'].toString())
              : null;
        });
      }
    } catch (e) {
      // Sessizce devam et
    }
  }

  Future<void> _loadComments() async {
    setState(() => _isLoadingComments = true);
    try {
      final comments = await _commentRepository.getComments(widget.item.id);
      setState(() {
        _comments = comments;
        _isLoadingComments = false;
      });
    } catch (e) {
      setState(() => _isLoadingComments = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Yorumlar yüklenemedi: $e')),
        );
      }
    }
  }

  Future<void> _submitComment() async {
    if (_commentController.text.trim().isEmpty) return;

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yorum yapmak için giriş yapmalısınız')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _commentRepository.addComment(
        analysisId: widget.item.id,
        authorId: userId,
        content: _commentController.text.trim(),
      );
      _commentController.clear();
      await _loadComments();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Yorum eklendi')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Yorum eklenemedi: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _deleteAnalysis() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null || userId != widget.item.authorId) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Analizi Sil'),
        content: const Text('Bu analizi silmek istediğinizden emin misiniz? Bu işlem geri alınamaz.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isDeleting = true);
    try {
      await _analysisRepository.deleteAnalysis(widget.item.id, userId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Analiz başarıyla silindi')),
        );
        Navigator.pop(context, true); // true to indicate it was deleted
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
        setState(() => _isDeleting = false);
      }
    }
  }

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
    final avatarColor = _getAvatarColor(widget.item.authorName);
    final typeColor = _getTypeColor(widget.item.type, context);
    final initials = widget.item.authorName.length >= 2
        ? widget.item.authorName.substring(0, 2).toUpperCase()
        : widget.item.authorName.toUpperCase();

    // Markdown-like text parse (split by double newlines)
    final paragraphs = widget.item.content.split('\n\n').where((p) => p.trim().isNotEmpty).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analiz Detayı'),
        actions: [
          if (Supabase.instance.client.auth.currentUser?.id == widget.item.authorId)
            _isDeleting
                ? const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: _deleteAnalysis,
                    tooltip: 'Analizi Sil',
                  ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Başlık
            Text(
              widget.item.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.3,
                fontSize: 26,
              ),
            ),
            const SizedBox(height: 16),
            
            // Yazar Bilgisi ve Tip (Daha kompakt)
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: avatarColor,
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            widget.item.authorName,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: typeColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              widget.item.type.displayName,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: typeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${widget.item.createdAt.day.toString().padLeft(2, '0')}.${widget.item.createdAt.month.toString().padLeft(2, '0')}.${widget.item.createdAt.year} ${widget.item.createdAt.hour.toString().padLeft(2, '0')}:${widget.item.createdAt.minute.toString().padLeft(2, '0')}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Analiz İçeriği (ASIL YAZI - Şimdi Başlığın Hemen Altında)
            ...paragraphs.map((p) {
              if (p.startsWith('![')) {
                return Container(
                  width: double.infinity,
                  height: 220,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_outlined, size: 48, color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
                        const SizedBox(height: 8),
                        Text('Analiz Görseli', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Text(
                  p,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    height: 1.7,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.9),
                    fontSize: 17,
                  ),
                ),
              );
            }),

            const SizedBox(height: 32),
            Divider(color: theme.colorScheme.outline.withValues(alpha: 0.1)),
            const SizedBox(height: 32),

            // AI Yorumu (İçerikten sonra bir "İçgörü" olarak)
            if (widget.item.aiFeedback != null && widget.item.aiFeedback!.isNotEmpty) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 32),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? const Color(0xFF1E293B) : const Color(0xFFBBF7D0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome_rounded, color: Colors.green, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Yapay Zeka Analiz Özeti',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.green,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.item.aiFeedback!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark ? Colors.white70 : Colors.black87,
                        height: 1.5,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // İstatistikler ve Skorlar
            Text(
              'Analiz Skorları',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _ScoreCol(
                    icon: Icons.shield_outlined,
                    label: 'AI Skoru',
                    value: widget.item.aiScore != null ? '%${widget.item.aiScore!.toStringAsFixed(0)}' : '—',
                    color: theme.colorScheme.primary,
                  ),
                  _ScoreCol(
                    icon: Icons.trending_up_rounded,
                    label: 'Topluluk',
                    value: _currentCommunityScore != null ? _currentCommunityScore!.toStringAsFixed(1) : '—',
                    color: const Color(0xFF3B82F6),
                  ),
                  _ScoreCol(
                    icon: Icons.verified_rounded,
                    label: 'Güven',
                    value: widget.item.postTrustScore.toStringAsFixed(0),
                    color: widget.item.postTrustScore >= 75 ? theme.colorScheme.primary : Colors.orange,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Puanlama Bölümü
            if (_canRate)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.colorScheme.primary.withValues(alpha: 0.12),
                      theme.colorScheme.primary.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.star_outline_rounded, color: theme.colorScheme.primary),
                        const SizedBox(width: 8),
                        Text(
                          _userRating == null ? 'Senin Puanın Ne?' : 'Senin Puanın: $_userRating/10',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (_isLoadingRating)
                      const Center(child: CircularProgressIndicator())
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(10, (index) {
                            final score = index + 1;
                            final isSelected = _userRating == score;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: () => _submitRating(score),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: isSelected ? theme.colorScheme.primary : (isDark ? const Color(0xFF0F172A) : Colors.white),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isSelected ? theme.colorScheme.primary : theme.colorScheme.outline.withValues(alpha: 0.2),
                                    ),
                                    boxShadow: isSelected ? [
                                      BoxShadow(
                                        color: theme.colorScheme.primary.withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      )
                                    ] : null,
                                  ),
                                  child: Center(
                                    child: Text(
                                      score.toString(),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.2)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: Colors.orange, size: 20),
                    SizedBox(width: 12),
                    Text(
                      'Bu analizi sen yazdığın için puanlayamazsın',
                      style: TextStyle(color: Colors.orange, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            
            const SizedBox(height: 40),

            // Yorumlar Başlığı
            Row(
              children: [
                Text(
                  'Yorumlar',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _comments.length.toString(),
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Yorum Ekleme
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      decoration: const InputDecoration(
                        hintText: 'Düşüncelerini paylaş...',
                        border: InputBorder.none,
                      ),
                      maxLines: null,
                    ),
                  ),
                  IconButton(
                    onPressed: _isSubmitting ? null : _submitComment,
                    icon: _isSubmitting 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Icon(Icons.send_rounded, color: theme.colorScheme.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Yorumlar Listesi
            if (_isLoadingComments)
              const Center(child: CircularProgressIndicator())
            else if (_comments.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.comment_outlined,
                        size: 48,
                        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Henüz yorum yapılmamış',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._comments.map((comment) => _CommentCard(
                    comment: comment,
                    onDelete: () async {
                      final userId = Supabase.instance.client.auth.currentUser?.id;
                      if (userId != null && userId == comment.authorId) {
                        if (!mounted) return;
                        final scaffoldMessenger = ScaffoldMessenger.of(context);
                        try {
                          await _commentRepository.deleteComment(comment.id, userId);
                          await _loadComments();
                          if (mounted) {
                            scaffoldMessenger.showSnackBar(
                              const SnackBar(content: Text('Yorum silindi')),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            scaffoldMessenger.showSnackBar(
                              SnackBar(content: Text('Yorum silinemedi: $e')),
                            );
                          }
                        }
                      }
                    },
                  )),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _CommentCard extends StatelessWidget {
  final Comment comment;
  final VoidCallback onDelete;

  const _CommentCard({
    required this.comment,
    required this.onDelete,
  });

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final avatarColor = _getAvatarColor(comment.authorName);
    final initials = comment.authorName.length >= 2
        ? comment.authorName.substring(0, 2).toUpperCase()
        : comment.authorName.toUpperCase();
    final currentUserId = Supabase.instance.client.auth.currentUser?.id;
    final isOwner = currentUserId == comment.authorId;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: avatarColor,
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment.authorName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      comment.timeAgo,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                    if (isOwner) ...[
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 16),
                        onPressed: onDelete,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        color: Colors.redAccent,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment.content,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.4,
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

class _ScoreCol extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _ScoreCol({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
