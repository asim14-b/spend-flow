import 'package:dio/dio.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/utils/money.dart';
import '../models/user.dart';

class SettingsRepository {
  SettingsRepository(this._api);
  final ApiClient _api;
  Dio get _dio => _api.dio;

  Future<AppUser> update({
    String? fullName,
    String? mobile,
    double? monthlyThreshold,
    String? currency,
  }) async {
    try {
      final res = await _dio.patch('/me', data: {
        if (fullName != null) 'full_name': fullName,
        if (mobile != null) 'mobile': mobile,
        if (monthlyThreshold != null) 'monthly_threshold': Money.toApi(monthlyThreshold),
        if (currency != null) 'currency': currency,
      });
      return AppUser.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
