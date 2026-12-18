import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiClient {
  late final Dio _dio;
  
  ApiClient() {
    String baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000/api';
    
    // Handle Android emulator localhost issue
    // We check for both 'localhost' and '127.0.0.1'
    if (!kIsWeb && Platform.isAndroid && (baseUrl.contains('localhost') || baseUrl.contains('127.0.0.1'))) {
      baseUrl = baseUrl.replaceAll('localhost', '10.0.2.2').replaceAll('127.0.0.1', '10.0.2.2');
    }

    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ));

    // Error handling interceptor
    _dio.interceptors.add(InterceptorsWrapper(
      onError: (DioException e, handler) {
        if (e.type == DioExceptionType.connectionError || 
            e.type == DioExceptionType.connectionTimeout) {
          String hint = "Lütfen backend sunucusunun (Node.js) çalıştığından emin olun.";
          if (baseUrl.contains('10.0.2.2')) {
            hint += "\n(Android Emulator: 10.0.2.2 üzerinden bağlanmaya çalışılıyor)";
          } else if (baseUrl.contains('localhost') || baseUrl.contains('127.0.0.1')) {
            hint += "\n(Yerel makineden bağlanmaya çalışılıyor)";
          }
          
          return handler.next(DioException(
            requestOptions: e.requestOptions,
            error: "Backend sunucusuna bağlanılamadı.\n\n$hint\n\nAdres: $baseUrl",
            type: e.type,
          ));
        }
        return handler.next(e);
      },
    ));
  }

  Future<List<dynamic>> getAnalyses({String sort = 'newest'}) async {
    final response = await _dio.get('/analyses', queryParameters: {
      'sort': sort,
      '_t': DateTime.now().millisecondsSinceEpoch,
    });
    return response.data as List<dynamic>;
  }

  Future<dynamic> getAnalysis(String id) async {
    final response = await _dio.get('/analyses/$id', queryParameters: {
      '_t': DateTime.now().millisecondsSinceEpoch,
    });
    return response.data;
  }

  Future<dynamic> createAnalysis(Map<String, dynamic> data) async {
    final response = await _dio.post('/analyses', data: data);
    return response.data;
  }

  Future<List<dynamic>> getComments(String analysisId) async {
    final response = await _dio.get('/comments', queryParameters: {
      'analysis_id': analysisId,
      '_t': DateTime.now().millisecondsSinceEpoch,
    });
    return response.data as List<dynamic>;
  }

  Future<dynamic> createComment(Map<String, dynamic> data) async {
    final response = await _dio.post('/comments', data: data);
    return response.data;
  }

  Future<dynamic> deleteComment(String id) async {
    final response = await _dio.delete('/comments/$id');
    return response.data;
  }

  Future<dynamic> deleteAnalysis(String id, String userId) async {
    final response = await _dio.delete(
      '/analyses/$id',
      options: Options(
        headers: {'x-user-id': userId},
      ),
    );
    return response.data;
  }

  Future<dynamic> evaluateAnalysis(String id, String userId, int score) async {
    final response = await _dio.post(
      '/analyses/$id/evaluate',
      data: {'score': score},
      options: Options(
        headers: {'x-user-id': userId},
      ),
    );
    return response.data;
  }

  Future<List<dynamic>> searchAnalyses(String query, {String? type}) async {
    final params = <String, dynamic>{
      'q': query,
      '_t': DateTime.now().millisecondsSinceEpoch,
    };
    if (type != null) params['type'] = type;
    final response = await _dio.get('/analyses/search', queryParameters: params);
    return response.data as List<dynamic>;
  }

  Future<List<dynamic>> getUserAnalyses(String userId) async {
    final response = await _dio.get(
      '/analyses/user/$userId',
      queryParameters: {'_t': DateTime.now().millisecondsSinceEpoch},
    );
    return response.data as List<dynamic>;
  }
}
