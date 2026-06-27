import 'package:dio/dio.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../models/category.dart';

class CategoryRepository {
  CategoryRepository(this._api);
  final ApiClient _api;
  Dio get _dio => _api.dio;

  Future<List<Category>> list() async {
    try {
      final res = await _dio.get('/categories');
      return (res.data as List)
          .map((e) => Category.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Category> create({
    required String name,
    required String icon,
    required String color,
  }) async {
    try {
      final res = await _dio.post('/categories',
          data: {'name': name, 'icon': icon, 'color': color});
      return Category.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
