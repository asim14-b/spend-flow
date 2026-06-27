import 'package:dio/dio.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../models/token_pair.dart';
import '../models/user.dart';

class AuthRepository {
  AuthRepository(this._api);
  final ApiClient _api;

  Dio get _dio => _api.dio;

  Future<String> signup({
    required String fullName,
    required String email,
    String? mobile,
  }) async {
    try {
      final res = await _dio.post('/auth/signup', data: {
        'full_name': fullName,
        'email': email,
        if (mobile != null && mobile.isNotEmpty) 'mobile': mobile,
      });
      return res.data['message'] as String? ?? 'Account created.';
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<TokenPair> login({required String email, required String pin}) async {
    try {
      final res = await _dio.post('/auth/login', data: {'email': email, 'pin': pin});
      return TokenPair.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<String> forgotPin(String email) async {
    try {
      final res = await _dio.post('/auth/forgot-pin', data: {'email': email});
      return res.data['message'] as String? ?? 'If that email is registered, a PIN is on its way.';
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<String> changePin({required String currentPin, required String newPin}) async {
    try {
      final res = await _dio.post('/auth/change-pin',
          data: {'current_pin': currentPin, 'new_pin': newPin});
      return res.data['message'] as String? ?? 'PIN updated.';
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<AppUser> me() async {
    try {
      final res = await _dio.get('/me');
      return AppUser.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
