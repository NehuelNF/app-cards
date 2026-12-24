import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../categories/presentation/catalog_providers.dart';
import '../../deck/domain/question_model.dart';

class FavoritesNotifier extends Notifier<Set<String>> {
  static const _storageKey = 'favorite_question_ids';

  @override
  Set<String> build() {
    _loadFromPrefs();
    return const {};
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(_storageKey);
      if (stored != null && stored.isNotEmpty) {
        state = {...state, ...stored};
      }
    } catch (_) {
      // Mantiene estado en memoria si el almacenamiento local no está disponible.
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
