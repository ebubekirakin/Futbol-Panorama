import '../entities/comment.dart';
import '../../../core/network/api_client.dart';

class CommentRepository {
  final ApiClient _apiClient;

  CommentRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  /// Belirli bir analize ait yorumları getirir
  Future<List<Comment>> getComments(String analysisId) async {
    try {
      final response = await _apiClient.getComments(analysisId);

      final List<Comment> comments = [];
      for (var row in response) {
        final userData = row['users'] as Map<String, dynamic>?;
        comments.add(Comment(
          id: row['id'].toString(),
          analysisId: row['analysis_id'].toString(),
          authorId: row['author_id'].toString(),
          authorName: userData?['name'] ?? 'Anonim',
          content: row['content'] ?? '',
          createdAt: DateTime.tryParse(row['created_at']?.toString() ?? '') ?? DateTime.now(),
        ));
      }
      return comments;
    } catch (e) {
      throw Exception('Yorumlar yüklenirken hata oluştu: $e');
    }
  }

  /// Yeni yorum ekler
  Future<void> addComment({
    required String analysisId,
    required String authorId,
    required String content,
  }) async {
    try {
      await _apiClient.createComment({
        'analysis_id': analysisId,
        'author_id': authorId,
        'content': content,
      });
    } catch (e) {
      throw Exception('Yorum eklenirken hata oluştu: $e');
    }
  }

  /// Yorum siler (sadece yorum sahibi silebilir)
  Future<void> deleteComment(String commentId, String userId) async {
    try {
      await _apiClient.deleteComment(commentId);
    } catch (e) {
      throw Exception('Yorum silinirken hata oluştu: $e');
    }
  }
}
