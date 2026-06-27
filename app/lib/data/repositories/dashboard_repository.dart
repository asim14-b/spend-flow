import 'package:dio/dio.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../models/dashboard.dart';

class DashboardRepository {
  DashboardRepository(this._api);
  final ApiClient _api;
  Dio get _dio => _api.dio;

  Future<Dashboard> fetch() async {
    try {
      final res = await _dio.get('/dashboard');
      return Dashboard.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<MonthlyTrend> monthlyTrend({int months = 6}) async {
    try {
      final res = await _dio.get('/history/monthly', queryParameters: {'months': months});
      return MonthlyTrend.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
