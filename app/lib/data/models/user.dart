import '../../core/utils/money.dart';

class AppUser {
  final int id;
  final String fullName;
  final String email;
  final String? mobile;
  final double? monthlyThreshold;
  final String currency;
  final DateTime createdAt;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    this.mobile,
    this.monthlyThreshold,
    required this.currency,
    required this.createdAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as int,
        fullName: json['full_name'] as String,
        email: json['email'] as String,
        mobile: json['mobile'] as String?,
        monthlyThreshold: json['monthly_threshold'] == null
            ? null
            : Money.parse(json['monthly_threshold']),
        currency: json['currency'] as String? ?? 'PKR',
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
