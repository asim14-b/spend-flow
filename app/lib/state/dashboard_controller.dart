import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/category.dart';
import '../data/models/dashboard.dart';
import 'providers.dart';

/// Loads the dashboard payload; `refresh()` re-fetches after an expense changes.
final dashboardControllerProvider =
    AsyncNotifierProvider<DashboardController, Dashboard>(DashboardController.new);

class DashboardController extends AsyncNotifier<Dashboard> {
  @override
  Future<Dashboard> build() async {
    return ref.read(dashboardRepositoryProvider).fetch();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
        () => ref.read(dashboardRepositoryProvider).fetch());
  }
}

/// All categories (global defaults + the user's custom ones).
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  return ref.read(categoryRepositoryProvider).list();
});
