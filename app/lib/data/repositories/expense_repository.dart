import 'package:dio/dio.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/utils/money.dart';
import '../models/expense.dart';

class ExpenseRepository {
  ExpenseRepository(this._api);
  final ApiClient _api;
  Dio get _dio => _api.dio;

  Future<Expense> create({
    required String name,
    required double amount,
    required int categoryId,
    DateTime? spentAt,
    String? note,
  }) async {
    try {
      final res = await _dio.post('/expenses', data: {
        'name': name,
        'amount': Money.toApi(amount),
        'category_id': categoryId,
        if (spentAt != null) 'spent_at': spentAt.toUtc().toIso8601String(),
        if (note != null && note.isNotEmpty) 'note': note,
      });
      return Expense.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<Expense>> list({
    String? query,
    int? categoryId,
    DateTime? dateFrom,
    DateTime? dateTo,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final res = await _dio.get('/expenses', queryParameters: {
        if (query != null && query.isNotEmpty) 'q': query,
        if (categoryId != null) 'category_id': categoryId,
        if (dateFrom != null) 'date_from': dateFrom.toUtc().toIso8601String(),
        if (dateTo != null) 'date_to': dateTo.toUtc().toIso8601String(),
        'limit': limit,
        'offset': offset,
      });
      return (res.data as List)
          .map((e) => Expense.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> delete(int id) async {
    try {
      await _dio.delete('/expenses/$id');
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
