import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_bootstrap.dart';

/// Servicio de analítica de producto con Firebase Analytics.
/// En tests o cuando Firebase no está listo opera como no-op seguro.
class AnalyticsService {
  AnalyticsService(this._ref);

  final Ref _ref;

  bool get _enabled => _ref.read(firebaseReadyProvider);

  Future<void> _log(String name, Map<String, Object> parameters) async {
    if (!_enabled) return;
    try {
      await FirebaseAnalytics.instance.logEvent(
        name: name,
        parameters: parameters,
      );
    } catch (error) {
      debugPrint('Analytics skip ($name): $error');
    }
  }

  Future<void> logCategoryOpened(
    String categoryId, {
    required bool isPremium,
  }) =>
      _log('category_opened', {
        'category_id': categoryId,
        'is_premium': isPremium ? 1 : 0,
      });

  Future<void> logQuestionViewed(String categoryId, String questionId) =>
      _log('question_viewed', {
        'category_id': categoryId,
        'question_id': questionId,
      });

  Future<void> logFavoriteToggled(
    String questionId, {
    required bool added,
  }) =>
      _log('favorite_toggled', {
        'question_id': questionId,
        'added': added ? 1 : 0,
      });

  Future<void> logDeckCompleted(
    String categoryId, {
    required int totalQuestions,
  }) =>
      _log('deck_completed', {
        'category_id': categoryId,
        'total_questions': totalQuestions,
      });

  Future<void> logPaywallOpened({
    String? reason,
    String? categoryTitle,
  }) =>
      _log('paywall_opened', {
        'reason': reason ?? 'direct',
        if (categoryTitle != null && categoryTitle.isNotEmpty)
          'category_title': categoryTitle,
      });

  Future<void> logPurchaseOutcome({
    required String plan,
    required String outcome,
  }) =>
      _log('subscription_attempt', {
        'plan': plan,
        'outcome': outcome,
      });
}

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService(ref);
});
