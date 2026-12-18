import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../entities/feed_item.dart';
import '../../../core/network/api_client.dart';

enum FeedSortMode { newest, best }

class FeedRepository {
  final ApiClient _apiClient;

  FeedRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<List<FeedItem>> getFeedItems({FeedSortMode sort = FeedSortMode.newest, bool forceRefresh = false}) async {
    try {
      final sortParam = sort == FeedSortMode.newest ? 'newest' : 'best';
      final response = await _apiClient.getAnalyses(sort: sortParam);
      return _parseFeedItems(response, sort);
    } on DioException catch (e) {
      final message = e.error?.toString() ?? e.message ?? 'Beklenmeyen bir hata oluştu';
      throw Exception(message);
    } catch (e) {
      throw Exception('Veriler çekilirken bir hata oluştu: $e');
    }
  }

  List<FeedItem> _parseFeedItems(List<dynamic> data, FeedSortMode sort) {
    final List<FeedItem> items = [];
    for (var row in data) {
      final userData = row['users'] as Map<String, dynamic>?;

      // Enum eşleştirmesi
      AnalysisType type = AnalysisType.preMatch;
      if (row['type'] == 'post-match') {
        type = AnalysisType.postMatch;
      } else if (row['type'] == 'player') {
        type = AnalysisType.player;
      }

      // Badges
      List<String> badges = [];
      if (userData != null && userData['badges'] != null) {
        badges = List<String>.from(userData['badges']);
      }

      items.add(FeedItem(
        id: row['id'].toString(),
        authorId: row['author_id']?.toString() ?? '',
        authorName: userData?['name'] ?? 'İsimsiz Analist',
        title: row['title'] ?? 'Başlıksız Analiz',
        content: row['content'] ?? '',
        authorTrustScore: double.tryParse(userData?['trust_score']?.toString() ?? '50') ?? 50,
        postTrustScore: double.tryParse(row['trust_score']?.toString() ?? '50') ?? 50,
        badges: badges,
        type: type,
        aiScore: row['ai_score'] != null ? double.tryParse(row['ai_score'].toString()) : null,
        aiFeedback: row['ai_feedback']?.toString(),
        communityScore: row['community_score'] != null ? double.tryParse(row['community_score'].toString()) : null,
        createdAt: DateTime.tryParse(row['created_at']?.toString() ?? '') ?? DateTime.now(),
      ));
    }
    return items;
  }
}
