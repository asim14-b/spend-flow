import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/dashboard.dart';
import '../data/models/expense.dart';
import 'providers.dart';

class HistoryState {
  final AsyncValue<List<Expense>> results;
  final MonthlyTrend? trend;
  final int? categoryFilterId; // null == "All"
  final String query;

  const HistoryState({
    this.results = const AsyncValue<List<Expense>>.loading(),
    this.trend,
    this.categoryFilterId,
    this.query = '',
  });

  HistoryState copyWith({
    AsyncValue<List<Expense>>? results,
    MonthlyTrend? trend,
    Object? categoryFilterId = _sentinel,
    String? query,
  }) {
    return HistoryState(
      results: results ?? this.results,
      trend: trend ?? this.trend,
      categoryFilterId: categoryFilterId == _sentinel
          ? this.categoryFilterId
          : categoryFilterId as int?,
      query: query ?? this.query,
    );
  }

  static const _sentinel = Object();
}

final historyControllerProvider =
    NotifierProvider<HistoryController, HistoryState>(HistoryController.new);

class HistoryController extends Notifier<HistoryState> {
  @override
  HistoryState build() {
    _init();
    return const HistoryState();
  }

  Future<void> _init() async {
    await Future.wait([_loadTrend(), _loadResults()]);
  }

  Future<void> _loadTrend() async {
    try {
      final trend = await ref.read(dashboardRepositoryProvider).monthlyTrend(months: 6);
      state = state.copyWith(trend: trend);
    } catch (_) {/* trend is non-critical; leave null */}
  }

  Future<void> _loadResults() async {
    state = state.copyWith(results: const AsyncValue.loading());
    final value = await AsyncValue.guard(() => ref.read(expenseRepositoryProvider).list(
          query: state.query,
          categoryId: state.categoryFilterId,
          limit: 100,
        ));
    state = state.copyWith(results: value);
  }

  void setCategoryFilter(int? categoryId) {
    state = state.copyWith(categoryFilterId: categoryId);
    _loadResults();
  }

  void setQuery(String q) {
    state = state.copyWith(query: q);
    _loadResults();
  }

  Future<void> refresh() => _init();
}
