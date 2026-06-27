import 'package:intl/intl.dart';

class Dates {
  Dates._();

  static final _time = DateFormat('h:mm a');
  static final _dayMonth = DateFormat('d MMM');
  static final _full = DateFormat('d MMM yyyy, h:mm a');

  /// Friendly relative-ish label used on expense rows: "2:30 PM", "Yesterday",
  /// "Mon", or "12 Jun" for older dates.
  static String relative(DateTime dt) {
    final now = DateTime.now();
    final local = dt.toLocal();
    final today = DateTime(now.year, now.month, now.day);
    final that = DateTime(local.year, local.month, local.day);
    final diff = today.difference(that).inDays;

    if (diff <= 0) return _time.format(local);
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return DateFormat('EEE').format(local);
    return _dayMonth.format(local);
  }

  static String full(DateTime dt) => _full.format(dt.toLocal());
  static String dayMonth(DateTime dt) => _dayMonth.format(dt.toLocal());
}
