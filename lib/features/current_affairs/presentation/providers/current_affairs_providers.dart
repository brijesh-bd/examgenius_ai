import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../../../../localization/settings_providers.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/current_affairs_repositories.dart';
import '../../domain/current_affairs_models.dart';

final currentAffairsRepositoryProvider = Provider<CurrentAffairsRepository>((
  ref,
) {
  if (ref.watch(useMockBackendProvider)) return MockCurrentAffairsRepository();
  return ApiCurrentAffairsRepository(ref.watch(apiClientProvider));
});

/// Filters on the Current Affairs screen (target exam + app language by default).
class CaQueryNotifier extends Notifier<CaQuery> {
  @override
  CaQuery build() => CaQuery(
    examId: ref.read(sessionProvider)?.targetExamId,
    language: ref.read(localeProvider).languageCode == 'hi' ? 'hi' : 'en',
  );

  void setMonth(CaMonth? m) => state = state.copyWith(month: () => m);
  void setWeek(int? w) => state = state.copyWith(week: () => w);
  void setCategory(String? c) => state = state.copyWith(category: () => c);
  void setSearch(String q) => state = state.copyWith(q: q);
  void setLanguage(String l) => state = state.copyWith(language: l);
}

final caQueryProvider = NotifierProvider<CaQueryNotifier, CaQuery>(
  CaQueryNotifier.new,
);

final caCategoriesProvider = FutureProvider<List<CaCategory>>(
  (ref) => ref.watch(currentAffairsRepositoryProvider).categories(),
);

final caMonthsProvider = FutureProvider<CaMonths>((ref) {
  final examId = ref.watch(caQueryProvider.select((q) => q.examId));
  return ref.watch(currentAffairsRepositoryProvider).months(examId: examId);
});

final caItemsProvider = FutureProvider<CaPage>(
  (ref) => ref
      .watch(currentAffairsRepositoryProvider)
      .list(ref.watch(caQueryProvider)),
);
