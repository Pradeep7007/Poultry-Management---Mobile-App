import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/local_storage.dart';

class ApiClient {
  final Dio dio;
  final LocalStorage localStorage;

  static const String liveBaseUrl = 'https://pmspoultry-backend.vercel.app/api';

  ApiClient(this.dio, this.localStorage) {
    dio.options.baseUrl = liveBaseUrl;
    dio.options.connectTimeout = const Duration(seconds: 8);
    dio.options.receiveTimeout = const Duration(seconds: 8);

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = localStorage.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401) {
            await localStorage.removeToken();
          }
          return handler.next(e);
        },
      ),
    );
  }

  static String formatErrorMessage(dynamic e, String defaultAction) {
    if (e is DioException) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          (e.message != null && e.message!.contains('XMLHttpRequest'))) {
        return 'Network Connection Error: Cannot reach server ($liveBaseUrl). Please check your internet connection.';
      }
      if (e.response?.data != null && e.response?.data is Map && e.response?.data['message'] != null) {
        return e.response?.data['message'].toString() ?? defaultAction;
      }
      return e.message ?? defaultAction;
    }
    return e.toString().replaceAll('Exception: ', '');
  }
}

final dioProvider = Provider<Dio>((ref) {
  return Dio();
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final dio = ref.watch(dioProvider);
  final localStorage = ref.watch(localStorageProvider);
  return ApiClient(dio, localStorage);
});
