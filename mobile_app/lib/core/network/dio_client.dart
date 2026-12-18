import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dioProvider = Provider<Dio>((ref) {
  String baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000/api';
  
  // Handle Android emulator localhost issue
  if (!kIsWeb && Platform.isAndroid && (baseUrl.contains('localhost') || baseUrl.contains('127.0.0.1'))) {
    baseUrl = baseUrl.replaceAll('localhost', '10.0.2.2').replaceAll('127.0.0.1', '10.0.2.2');
  }

  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
      },
    ),
  );

  dio.interceptors.add(LogInterceptor(responseBody: true, requestBody: true));
  
  // Error handling interceptor
  dio.interceptors.add(InterceptorsWrapper(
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
  
  return dio;
});
