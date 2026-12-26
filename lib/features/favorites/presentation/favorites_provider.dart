import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/data/user_progress_repository.dart';
import '../../../core/services/firebase_bootstrap.dart';
import '../../categories/presentation/catalog_providers.dart';
import '../../deck/domain/question_model.dart';

class FavoritesNotifier extends Notifier<Set<String>> {
  static const _storageKey = 'favorite_question_ids';

  @override
  Set<String> build() {
    Future.microtask(_hydrate);
    return const {};
  }

  Future<void> _hydrate() async {
    Set<String> localIds = const {};
    try {
      final prefs = await SharedPreferences.getInstance();
      localIds = (prefs.getStringList(_storageKey) ?? const []).toSet();
      if (localIds.isNotEmpty) {
        state = {...state, ...localIds};
      }
    } catch (_) {
      // Mantiene estado en memoria si el almacenamiento local no está disponible.
    }

    if (!ref.read(firebaseReadyProvider)) return;

    try {
      final remote = await UserProgressRepository().fetchProgress();
      if (remote != null && remote.favoriteQuestionIds.isNotEmpty) {
        final merged = {...state, ...localIds, ...remote.favoriteQuestionIds};
        state = merged;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(_storageKey, merged.toList());
      }
    } catch (error) {
      debugPrint('FavoritesNotifier hydrate offline: $error');
    }
  }

  /// Alterna el estado de favorita y devuelve `true` si quedó marcada como favorita.
  bool toggle(String questionId) {
    final added = !state.contains(questionId);
    if (added) {
      state = {...state, questionId};
    } else {
      state = {...state}..remove(questionId);
    }
    _persist(state);
    return added;
  }

  Future<void> _persist(Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_storageKey, ids.toList());
    } catch (_) {
      // Ignorar si SharedPreferences no está disponible.
    }

    if (!ref.read(firebaseReadyProvider)) return;
    try {
      await UserProgressRepository().saveFavorites(ids);
    } catch (_) {
      // Firestore sincroniza automáticamente cuando vuelva la conexión.
    }
  }

  bool isFavorite(String questionId) => state.contains(questionId);
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, Set<String>>(
  FavoritesNotifier.new,
);

final favoriteQuestionsProvider = Provider<List<QuestionModel>>((ref) {
  final favIds = ref.watch(favoritesProvider);
  final allQuestions = ref.watch(allQuestionsProvider);
  return allQuestions.where((q) => favIds.contains(q.id)).toList();
});
