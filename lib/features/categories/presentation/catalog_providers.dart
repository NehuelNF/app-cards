import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/data/mock_catalog_repository.dart';
import '../../deck/domain/question_model.dart';
import '../domain/category_model.dart';

final catalogRepositoryProvider = Provider<MockCatalogRepository>((ref) {
  return const MockCatalogRepository();
});

final categoriesProvider = Provider<List<CategoryModel>>((ref) {
  return ref.watch(catalogRepositoryProvider).getCategories();
});

final categoryByIdProvider = Provider.family<CategoryModel?, String>((ref, id) {
  final categories = ref.watch(categoriesProvider);
  for (final cat in categories) {
    if (cat.id == id) return cat;
  }
  return null;
});

final questionsByCategoryProvider =
    Provider.family<List<QuestionModel>, String>((ref, categoryId) {
  return ref
      .watch(catalogRepositoryProvider)
      .getQuestionsForCategory(categoryId);
});

final allQuestionsProvider = Provider<List<QuestionModel>>((ref) {
  return ref.watch(catalogRepositoryProvider).getAllQuestions();
});

/// Estado del cupo gratuito (en Fase 3/4 se sincronizará con Firestore y RevenueCat).
class FreeQuotaState {
  const FreeQuotaState({
    this.limit = AppConfig.defaultFreeQuestionsLimit,
    this.seenQuestionIds = const {},
    this.isPremium = false,
  });

  final int limit;
  final Set<String> seenQuestionIds;
  final bool isPremium;

  int get usedCount => seenQuestionIds.length;
  int get remainingCount => (limit - usedCount).clamp(0, limit);
  bool get isExhausted => !isPremium && usedCount >= limit;
  double get progress => limit == 0 ? 1 : (usedCount / limit).clamp(0.0, 1.0);

  FreeQuotaState copyWith({
    int? limit,
    Set<String>? seenQuestionIds,
    bool? isPremium,
  }) {
    return FreeQuotaState(
      limit: limit ?? this.limit,
      seenQuestionIds: seenQuestionIds ?? this.seenQuestionIds,
      isPremium: isPremium ?? this.isPremium,
    );
  }
}

class FreeQuotaNotifier extends Notifier<FreeQuotaState> {
  @override
  FreeQuotaState build() => const FreeQuotaState();

  /// Registra una pregunta vista. Devuelve `true` si se superó el límite gratuito.
  bool markQuestionSeen(String questionId) {
    if (state.isPremium) return false;
    if (state.seenQuestionIds.contains(questionId)) return state.isExhausted;

    final updated = {...state.seenQuestionIds, questionId};
    state = state.copyWith(seenQuestionIds: updated);
    return state.isExhausted;
  }

  void resetForDemo() {
    state = state.copyWith(seenQuestionIds: const {});
  }
}

final freeQuotaProvider = NotifierProvider<FreeQuotaNotifier, FreeQuotaState>(
  FreeQuotaNotifier.new,
);
