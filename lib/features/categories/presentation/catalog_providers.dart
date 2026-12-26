import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/app_config.dart';
import '../../../core/data/firestore_catalog_repository.dart';
import '../../../core/data/mock_catalog_repository.dart';
import '../../../core/data/user_progress_repository.dart';
import '../../../core/services/firebase_bootstrap.dart';
import '../../deck/domain/question_model.dart';
import '../domain/category_model.dart';

final localCatalogRepositoryProvider = Provider<MockCatalogRepository>((ref) {
  return const MockCatalogRepository();
});

/// Estado del catálogo activo (arranca instantáneo con fallback local y se
/// hidrata desde Cloud Firestore automáticamente cuando está disponible).
class CatalogState {
  const CatalogState({
    required this.categories,
    required this.questions,
    required this.freeQuestionsLimit,
    this.fromCloud = false,
    this.isSyncing = false,
  });

  final List<CategoryModel> categories;
  final List<QuestionModel> questions;
  final int freeQuestionsLimit;
  final bool fromCloud;
  final bool isSyncing;

  CatalogState copyWith({
    List<CategoryModel>? categories,
    List<QuestionModel>? questions,
    int? freeQuestionsLimit,
    bool? fromCloud,
    bool? isSyncing,
  }) {
    return CatalogState(
      categories: categories ?? this.categories,
      questions: questions ?? this.questions,
      freeQuestionsLimit: freeQuestionsLimit ?? this.freeQuestionsLimit,
      fromCloud: fromCloud ?? this.fromCloud,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }
}

class CatalogNotifier extends Notifier<CatalogState> {
  @override
  CatalogState build() {
    final local = ref.watch(localCatalogRepositoryProvider);
    final firebaseReady = ref.watch(firebaseReadyProvider);

    final initial = CatalogState(
      categories: local.getCategories(),
      questions: local.getAllQuestions(),
      freeQuestionsLimit: AppConfig.defaultFreeQuestionsLimit,
      fromCloud: false,
      isSyncing: firebaseReady,
    );

    if (firebaseReady) {
      Future.microtask(syncFromCloud);
    }

    return initial;
  }

  Future<void> syncFromCloud() async {
    if (!ref.read(firebaseReadyProvider)) return;

    final isPremium = ref.read(freeQuotaProvider).isPremium;
    final repo = FirestoreCatalogRepository();

    try {
      final remote = await repo.fetchCatalog(isPremium: isPremium);
      if (remote != null && remote.categories.isNotEmpty) {
        final mergedQuestions = _mergeWithFallbackPremiumIfNeeded(
          remote.questions,
          isPremium: isPremium,
        );
        state = state.copyWith(
          categories: remote.categories,
          questions: mergedQuestions.isNotEmpty
              ? mergedQuestions
              : state.questions,
          freeQuestionsLimit: remote.freeQuestionsLimit,
          fromCloud: true,
          isSyncing: false,
        );
        ref
            .read(freeQuotaProvider.notifier)
            .updateRemoteLimit(remote.freeQuestionsLimit);
      } else {
        state = state.copyWith(isSyncing: false);
      }
    } catch (error) {
      // En modo Sandbox local (debug/Chrome), si users/{uid}.isPremium aún es
      // false en Firestore, las reglas bloquean `isFree == false`. En ese caso
      // leemos las gratuitas de la nube y completamos con el respaldo local.
      if (isPremium && kDebugMode) {
        try {
          final freeRemote = await repo.fetchCatalog(isPremium: false);
          if (freeRemote != null && freeRemote.categories.isNotEmpty) {
            final combined = _mergeWithFallbackPremiumIfNeeded(
              freeRemote.questions,
              isPremium: true,
            );
            state = state.copyWith(
              categories: freeRemote.categories,
              questions: combined,
              freeQuestionsLimit: freeRemote.freeQuestionsLimit,
              fromCloud: true,
              isSyncing: false,
            );
            return;
          }
        } catch (_) {
          // Continúa con el respaldo local.
        }
      }
      debugPrint('CatalogNotifier usando respaldo local: $error');
      state = state.copyWith(isSyncing: false);
    }
  }

  List<QuestionModel> _mergeWithFallbackPremiumIfNeeded(
    List<QuestionModel> cloudQuestions, {
    required bool isPremium,
  }) {
    if (!isPremium) return cloudQuestions;
    final hasPremiumQuestions = cloudQuestions.any((q) => !q.isFree);
    if (hasPremiumQuestions) return cloudQuestions;

    final localPremium = ref
        .read(localCatalogRepositoryProvider)
        .getAllQuestions()
        .where((q) => !q.isFree);
    final existingIds = cloudQuestions.map((q) => q.id).toSet();
    return [
      ...cloudQuestions,
      ...localPremium.where((q) => !existingIds.contains(q.id)),
    ];
  }
}

final catalogProvider = NotifierProvider<CatalogNotifier, CatalogState>(
  CatalogNotifier.new,
);

final categoriesProvider = Provider<List<CategoryModel>>((ref) {
  return ref.watch(catalogProvider).categories;
});

final categoryByIdProvider =
    Provider.family<CategoryModel?, String>((ref, id) {
  final categories = ref.watch(categoriesProvider);
  for (final cat in categories) {
    if (cat.id == id) return cat;
  }
  return null;
});

final allQuestionsProvider = Provider<List<QuestionModel>>((ref) {
  return ref.watch(catalogProvider).questions;
});

final questionsByCategoryProvider =
    Provider.family<List<QuestionModel>, String>((ref, categoryId) {
  final all = ref.watch(allQuestionsProvider);
  if (categoryId == 'modo_mixto') {
    return all;
  }
  return all.where((q) => q.categoryId == categoryId).toList()
    ..sort((a, b) => a.order.compareTo(b.order));
});

/// Estado del cupo gratuito sincronizado entre almacenamiento local, Firestore
/// y el estado real de suscripción (`SubscriptionNotifier`).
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
  static const _seenStorageKey = 'seen_question_ids';

  @override
  FreeQuotaState build() {
    Future.microtask(_hydrate);
    return const FreeQuotaState();
  }

  Future<void> _hydrate() async {
    Set<String> localSeen = const {};
    try {
      final prefs = await SharedPreferences.getInstance();
      localSeen = (prefs.getStringList(_seenStorageKey) ?? const []).toSet();
      if (localSeen.isNotEmpty) {
        state = state.copyWith(
          seenQuestionIds: {...state.seenQuestionIds, ...localSeen},
        );
      }
    } catch (_) {
      // Ignorar si SharedPreferences no está disponible.
    }

    if (!ref.read(firebaseReadyProvider)) return;

    try {
      final remote = await UserProgressRepository().fetchProgress();
      if (remote != null) {
        final mergedSeen = {
          ...state.seenQuestionIds,
          ...localSeen,
          ...remote.seenQuestionIds,
        };
        final nowPremium = state.isPremium || remote.isPremium;
        state = state.copyWith(
          isPremium: nowPremium,
          seenQuestionIds: mergedSeen,
        );
        if (nowPremium) {
          ref.read(catalogProvider.notifier).syncFromCloud();
        }
      }
    } catch (error) {
      debugPrint('FreeQuotaNotifier hydrate offline: $error');
    }
  }

  /// Actualiza el estado Premium desde RevenueCat / Google Play (o Sandbox).
  void setPremiumFromStore(bool isPremium) {
    if (state.isPremium == isPremium) return;
    state = state.copyWith(isPremium: isPremium);
    ref.read(catalogProvider.notifier).syncFromCloud();
  }

  void updateRemoteLimit(int limit) {
    if (limit <= 0 || limit == state.limit) return;
    state = state.copyWith(limit: limit);
  }

  /// Registra una pregunta vista. Devuelve `true` si se superó el límite gratuito.
  bool markQuestionSeen(String questionId) {
    if (state.isPremium) return false;
    if (state.seenQuestionIds.contains(questionId)) return state.isExhausted;

    final updated = {...state.seenQuestionIds, questionId};
    state = state.copyWith(seenQuestionIds: updated);
    _persistSeen(updated);
    return state.isExhausted;
  }

  void resetForDemo() {
    state = state.copyWith(seenQuestionIds: const {});
    _persistSeen(const {});
  }

  Future<void> _persistSeen(Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_seenStorageKey, ids.toList());
    } catch (_) {
      // Ignorar si almacenamiento local no está disponible.
    }

    if (!ref.read(firebaseReadyProvider)) return;
    try {
      await UserProgressRepository().saveSeenQuestions(ids);
    } catch (_) {
      // Firestore encolará o reintentará cuando vuelva la conexión.
    }
  }
}

final freeQuotaProvider = NotifierProvider<FreeQuotaNotifier, FreeQuotaState>(
  FreeQuotaNotifier.new,
);
