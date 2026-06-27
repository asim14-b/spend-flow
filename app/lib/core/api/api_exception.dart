import 'package:dio/dio.dart';

/// A user-friendly error wrapper. Pulls FastAPI's `detail` out of the response
/// body (string detail, or the first message of a 422 validation list).
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDio(DioException e) {
    final res = e.response;
    final status = res?.statusCode;

    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return const ApiException(
          "Can't reach SpendFlow. Check your connection and try again.");
    }

    final data = res?.data;
    if (data is Map && data['detail'] != null) {
      final detail = data['detail'];
      if (detail is String) return ApiException(detail, statusCode: status);
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map && first['msg'] != null) {
          return ApiException(first['msg'].toString(), statusCode: status);
        }
      }
    }
    return ApiException('Something went wrong. Please try again.', statusCode: status);
  }

  @override
  String toString() => message;
}
