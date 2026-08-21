import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../../core/storage/local_storage.dart';

class AuthRepository {
  final ApiClient apiClient;
  final LocalStorage localStorage;

  AuthRepository(this.apiClient, this.localStorage);

  Future<String> login(String username, String password) async {
    try {
      // Mock API call delay
      await Future.delayed(const Duration(milliseconds: 300));

      if (username == 'admin' && password == 'admin123') {
        const token = 'mock_jwt_token_12345';
        await localStorage.saveToken(token);
        return token;
      } else {
        throw Exception('Invalid credentials');
      }

      /* Real API Implementation 
      final response = await apiClient.dio.post(
        '/auth/login',
        data: {
          'username': username,
          'password': password,
        },
      );
      
      final token = response.data['token'] as String;
      await localStorage.saveToken(token);
      return token;
      */
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Connection timeout');
      }
      if (e.response?.statusCode == 401) {
        throw Exception('Invalid credentials');
      }
      throw Exception('Server error: ${e.message}');
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> logout() async {
    await localStorage.removeToken();
  }

  bool checkAuthStatus() {
    final token = localStorage.getToken();
    return token != null;
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final localStorage = ref.watch(localStorageProvider);
  return AuthRepository(apiClient, localStorage);
});
