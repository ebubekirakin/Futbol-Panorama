import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../providers/flood_provider.dart'; // FloodItem sınıfımız

class AnalysisRepository {
  final ApiClient _apiClient;

  AnalysisRepository({ApiClient? apiClient}) 
      : _apiClient = apiClient ?? ApiClient();

  /// Yeni analiz ve ona bağlı tüm adımları (flood'u) backend'e gönderir
  /// Backend hem Supabase'e kaydeder hem AI değerlendirme yapar
  Future<void> submitAnalysisAsFlood({
    required String title,
    required String userId,
    required List<FloodItem> steps,
    String type = 'pre-match',
  }) async {
    try {
      // FloodItem'ları tek bir metne dönüştürüyoruz
      String finalContent = '';
      for (var step in steps) {
        if (step.text.trim().isNotEmpty) {
          finalContent += '${step.text}\n\n';
        }
      }

      await _apiClient.createAnalysis({
        'title': title,
        'author_id': userId,
        'type': type,
        'content': finalContent.trim(),
      });

    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data is Map) {
        final message = e.response?.data['message'];
        if (message != null) {
          // Eğer NestJS'ten gelen mesaj liste ise ilkini al (Validation hataları için), string ise direkt göster
          final errMsg = message is List ? message.first.toString() : message.toString();
          throw Exception(errMsg);
        }
      }
      throw Exception('Bağlantı hatası: ${e.message}');
    } catch (e) {
      throw Exception('Analiz gönderilirken hata oluştu: $e');
    }
  }

  Future<void> deleteAnalysis(String analysisId, String userId) async {
    try {
      await _apiClient.deleteAnalysis(analysisId, userId);
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data is Map) {
        final message = e.response?.data['message'];
        if (message != null) {
          final errMsg = message is List ? message.first.toString() : message.toString();
          throw Exception(errMsg);
        }
      }
      throw Exception('Bağlantı hatası: ${e.message}');
    } catch (e) {
      throw Exception('Analiz silinirken hata oluştu: $e');
    }
  }

  Future<void> evaluateAnalysis(String analysisId, String userId, int score) async {
    try {
      await _apiClient.evaluateAnalysis(analysisId, userId, score);
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data is Map) {
        final message = e.response?.data['message'];
        if (message != null) {
          final errMsg = message is List ? message.first.toString() : message.toString();
          throw Exception(errMsg);
        }
      }
      throw Exception('Bağlantı hatası: ${e.message}');
    } catch (e) {
      throw Exception('Değerlendirme kaydedilirken hata oluştu: $e');
    }
  }
}
