import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/entre_dos_logo.dart';
import '../../categories/domain/category_model.dart';
import '../../categories/presentation/catalog_providers.dart';
import '../../favorites/presentation/favorites_provider.dart';
import '../../settings/presentation/settings_provider.dart';
import '../domain/question_model.dart';
import 'widgets/question_swipe_card.dart';

/// 4.3 Mazo de preguntas y 4.4 Fin de mazo de Entre Dos.
class DeckScreen extends ConsumerStatefulWidget {
  const DeckScreen({super.key, required this.categoryId});

  static const String favoritesCategoryId = 'favorites';

  final String categoryId;

  @override
  ConsumerState<DeckScreen> createState() => _DeckScreenState();
}

class _DeckScreenState extends ConsumerState<DeckScreen> {
  final CardSwiperController _swiperController = CardSwiperController();
  late List<QuestionModel> _deck;
  int _currentIndex = 0;
  int _deckVersion = 0;
  bool _initialized = false;
  bool _isFinished = false;
  bool _showHeartBurst = false;
  Timer? _heartBurstTimer;

  bool get _isFavoritesMode =>
      widget.categoryId == DeckScreen.favoritesCategoryId;

  void _initDeck(List<QuestionModel> questions) {
    if (_initialized) return;
    _deck = List<QuestionModel>.from(questions);
    _initialized = true;
    _isFinished = _deck.isEmpty;

    if (!_isFavoritesMode && _deck.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(freeQuotaProvider.notifier).markQuestionSeen(_deck.first.id);
      });
    }
  }

  @override
  void dispose() {
    _heartBurstTimer?.cancel();
    _swiperController.dispose();
    super.dispose();
  }

  bool _canAdvanceTo(int nextIndex) {
    if (_isFavoritesMode) return true;
    final quota = ref.read(freeQuotaProvider);
    final nextQuestion = _deck[nextIndex];
    final alreadySeen = quota.seenQuestionIds.contains(nextQuestion.id);
    if (quota.isExhausted && !alreadySeen) {
      context.push('${AppRoutes.paywall}?reason=limit');
      return false;
    }
    return true;
  }

  bool _handleSwipe(
    int previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
  ) {
    ref.read(settingsProvider.notifier).dismissSwipeHint();

    if (currentIndex != null && !_canAdvanceTo(currentIndex)) {
      return false;
    }

    if (currentIndex == null) {
      ref.read(feedbackServiceProvider).playCelebration();
      setState(() => _isFinished = true);
      return true;
    }

    ref.read(feedbackServiceProvider).playSwipe();
    setState(() => _currentIndex = currentIndex);

    if (!_isFavoritesMode) {
      ref
          .read(freeQuotaProvider.notifier)
          .markQuestionSeen(_deck[currentIndex].id);
    }

    return true;
  }

  bool _handleUndo(
    int? previousIndex,
    int currentIndex,
    CardSwiperDirection direction,
  ) {
    ref.read(feedbackServiceProvider).playUndo();
    setState(() {
      _currentIndex = currentIndex;
      _isFinished = false;
    });
    return true;
  }

  void _triggerNext({required bool reducedMotion}) {
    if (_isFinished || _deck.isEmpty) return;

    if (reducedMotion) {
      ref.read(settingsProvider.notifier).dismissSwipeHint();
      final nextIndex = _currentIndex + 1;
      if (nextIndex >= _deck.length) {
        ref.read(feedbackServiceProvider).playCelebration();
        setState(() => _isFinished = true);
        return;
      }
      if (!_canAdvanceTo(nextIndex)) return;
      ref.read(feedbackServiceProvider).playSwipe();
      setState(() => _currentIndex = nextIndex);
      if (!_isFavoritesMode) {
        ref
            .read(freeQuotaProvider.notifier)
            .markQuestionSeen(_deck[nextIndex].id);
      }
      return;
    }

    _swiperController.swipe(CardSwiperDirection.right);
  }

  void _triggerUndo({required bool reducedMotion}) {
    if (_currentIndex <= 0 && !_isFinished) return;
    if (reducedMotion) {
      ref.read(feedbackServiceProvider).playUndo();
      setState(() {
        _currentIndex = math.max(0, _currentIndex - 1);
        _isFinished = false;
      });
      return;
    }
    _swiperController.undo();
  }

  /// Regla UX: Mezclar reorganiza las preguntas pendientes sin perder la actual.
  void _shufflePending() {
    if (_deck.length < 2 || _currentIndex >= _deck.length - 1) return;
    ref.read(feedbackServiceProvider).playSwipe();

    final seenPart = _deck.sublist(0, _currentIndex + 1);
    final pendingPart = _deck.sublist(_currentIndex + 1)..shuffle(math.Random());

    setState(() {
      _deck = [...seenPart, ...pendingPart];
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          duration: Duration(milliseconds: 1400),
          content: Text('Preguntas pendientes mezcladas'),
        ),
      );
  }

  void _restartDeck({bool shuffle = false}) {
    ref.read(feedbackServiceProvider).playSwipe();
    setState(() {
      if (shuffle) {
        _deck.shuffle(math.Random());
      }
      _currentIndex = 0;
      _isFinished = false;
      _deckVersion++;
    });
  }

  void _toggleFavorite(String questionId, {required bool reducedMotion}) {
    final added = ref.read(favoritesProvider.notifier).toggle(questionId);
    ref.read(feedbackServiceProvider).playFavorite(added: added);

    if (added && !reducedMotion) {
      _heartBurstTimer?.cancel();
      setState(() => _showHeartBurst = true);
      _heartBurstTimer = Timer(const Duration(milliseconds: 760), () {
        if (!mounted) return;
        setState(() => _showHeartBurst = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final reducedMotion =
        settings.calmReadingMode || MediaQuery.disableAnimationsOf(context);
    final tableMode = settings.tableMode;

    final category = _isFavoritesMode
        ? const CategoryModel(
            id: DeckScreen.favoritesCategoryId,
            title: 'Sus favoritas',
            subtitle: 'Preguntas guardadas',
            icon: Icons.favorite_outline_rounded,
            color: AppColors.deepWine,
            isPremium: false,
            questionCount: 0,
            order: 0,
          )
        : ref.watch(categoryByIdProvider(widget.categoryId));

    final questions = _isFavoritesMode
        ? ref.watch(favoriteQuestionsProvider)
        : ref.watch(questionsByCategoryProvider(widget.categoryId));
    final favorites = ref.watch(favoritesProvider);

    _initDeck(questions);

    final activeCategory = category ??
        const CategoryModel(
          id: 'default',
          title: 'Mazo',
          subtitle: '',
          icon: Icons.favorite_outline_rounded,
          color: AppColors.deepWine,
          isPremium: false,
          questionCount: 0,
          order: 0,
        );

    final currentQuestion =
        (!_isFinished && _deck.isNotEmpty && _currentIndex < _deck.length)
            ? _deck[_currentIndex]
            : null;
    final isFavorite =
        currentQuestion != null && favorites.contains(currentQuestion.id);

    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.plumNight,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
          child: Column(
            children: [
              // 1. Cabecera: volver, categoría + progreso y corazón favorita
              Row(
                children: [
                  AppIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Volver',
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          activeCategory.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(fontSize: 17),
                        ),
                        if (!tableMode) ...[
                          const SizedBox(height: 2),
                          Text(
                            _isFinished
                                ? 'Mazo completado'
                                : 'Pregunta ${_currentIndex + 1} de ${_deck.length}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.secondaryText,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Semantics(
                    button: true,
                    toggled: isFavorite,
                    label: isFavorite
                        ? 'Quitar de favoritas'
                        : 'Guardar favorita',
                    child: AppIconButton(
                      icon: isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      iconColor: isFavorite
                          ? AppColors.bondPink
                          : AppColors.ivory,
                      borderColor: isFavorite
                          ? AppColors.pinkOutline
                          : AppColors.subtleOutline,
                      tooltip: isFavorite
                          ? 'Quitar de favoritas'
                          : 'Guardar favorita',
                      onPressed: currentQuestion == null
                          ? null
                          : () => _toggleFavorite(
                                currentQuestion.id,
                                reducedMotion: reducedMotion,
                              ),
                    ),
                  ),
                ],
              ),

              // 2. Barra de progreso del mazo
              if (_deck.isNotEmpty && !tableMode) ...[
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: SizedBox(
                    height: 6,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(color: AppColors.secondarySurface),
                        FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: _isFinished
                              ? 1.0
                              : ((_currentIndex + 1) / _deck.length)
                                  .clamp(0.05, 1.0),
                          child: AnimatedContainer(
                            duration: Duration(
                              milliseconds: reducedMotion ? 0 : 240,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.bondPink,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),

              // 3. Tarjeta central apilada sobre 2 tarjetas secundarias
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_isFinished || _deck.isEmpty)
                      _FinishedDeckView(
                        category: activeCategory,
                        totalPlayed: _deck.length,
                        isEmptyFavorites: _isFavoritesMode && _deck.isEmpty,
                        onShuffleRestart: () => _restartDeck(shuffle: true),
                        onRestart: () => _restartDeck(),
                        onBackHome: () => context.pop(),
                      )
                    else if (reducedMotion)
                      QuestionSwipeCard(
                        category: _isFavoritesMode
                            ? (ref.watch(
                                  categoryByIdProvider(
                                    _deck[_currentIndex].categoryId,
                                  ),
                                ) ??
                                activeCategory)
                            : activeCategory,
                        question: _deck[_currentIndex],
                        cardNumber: _currentIndex + 1,
                        totalCards: _deck.length,
                        isFavorite: favorites.contains(_deck[_currentIndex].id),
                        horizontalOffsetPercentage: 0,
                        showSwipeHint: false,
                        tableMode: tableMode,
                      )
                    else
                      CardSwiper(
                        key: ValueKey('deck_${widget.categoryId}_$_deckVersion'),
                        controller: _swiperController,
                        cardsCount: _deck.length,
                        numberOfCardsDisplayed: math.min(3, _deck.length),
                        isLoop: false,
                        maxAngle: 8,
                        threshold: 35,
                        duration: const Duration(milliseconds: 260),
                        scale: 0.94,
                        backCardOffset: const Offset(0, 12),
                        padding: const EdgeInsets.fromLTRB(2, 4, 2, 16),
                        allowedSwipeDirection: const AllowedSwipeDirection.only(
                          left: true,
                          right: true,
                        ),
                        onSwipe: _handleSwipe,
                        onUndo: _handleUndo,
                        cardBuilder: (
                          context,
                          index,
                          horizontalOffsetPercentage,
                          verticalOffsetPercentage,
                        ) {
                          final question = _deck[index];
                          final cardCategory = _isFavoritesMode
                              ? (ref.watch(
                                    categoryByIdProvider(question.categoryId),
                                  ) ??
                                  activeCategory)
                              : activeCategory;

                          return QuestionSwipeCard(
                            category: cardCategory,
                            question: question,
                            cardNumber: index + 1,
                            totalCards: _deck.length,
                            isFavorite: favorites.contains(question.id),
                            horizontalOffsetPercentage:
                                horizontalOffsetPercentage,
                            showSwipeHint:
                                index == 0 && !settings.swipeHintDismissed,
                            tableMode: tableMode,
                          );
                        },
                      ),

                    if (_showHeartBurst && !reducedMotion)
                      IgnorePointer(
                        child: Lottie.asset(
                          'assets/lottie/heart_burst.json',
                          width: 190,
                          height: 190,
                          repeat: false,
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // 6. Controles inferiores: Anterior, Siguiente (destacado) y Mezclar
              if (!_isFinished && _deck.isNotEmpty) ...[
                Row(
                  children: [
                    AppIconButton(
                      icon: Icons.undo_rounded,
                      tooltip: 'Anterior',
                      size: 56,
                      onPressed: _currentIndex > 0
                          ? () => _triggerUndo(reducedMotion: reducedMotion)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppPrimaryButton(
                        label: _currentIndex == _deck.length - 1
                            ? 'Finalizar mazo'
                            : 'Siguiente',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: () =>
                            _triggerNext(reducedMotion: reducedMotion),
                      ),
                    ),
                    const SizedBox(width: 12),
                    AppIconButton(
                      icon: Icons.shuffle_rounded,
                      tooltip: 'Mezclar',
                      size: 56,
                      onPressed: _currentIndex < _deck.length - 1
                          ? _shufflePending
                          : null,
                    ),
                  ],
                ),
                if (!tableMode) ...[
                  const SizedBox(height: 12),
                  // 7. Texto discreto
                  Text(
                    'Hablen a su ritmo. No hay respuestas incorrectas',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.secondaryText.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 4.4 Fin de mazo
class _FinishedDeckView extends StatelessWidget {
  const _FinishedDeckView({
    required this.category,
    required this.totalPlayed,
    required this.isEmptyFavorites,
    required this.onShuffleRestart,
    required this.onRestart,
    required this.onBackHome,
  });

  final CategoryModel category;
  final int totalPlayed;
  final bool isEmptyFavorites;
  final VoidCallback onShuffleRestart;
  final VoidCallback onRestart;
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppColors.secondarySurface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.subtleOutline, width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const EntreDosLogo(size: 74),
              const SizedBox(height: 20),
              Text(
                isEmptyFavorites
                    ? 'Aquí guardarán sus mejores conversaciones'
                    : '¡Qué lindo momento compartido!',
                style: textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                isEmptyFavorites
                    ? 'Toquen el corazón en cualquier pregunta del mazo para volver a ella cuando quieran.'
                    : 'Llegaron al final de este mazo. Las mejores conversaciones no siempre terminan con la última pregunta.',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              if (!isEmptyFavorites) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.plumNight.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.subtleOutline),
                  ),
                  child: Text(
                    totalPlayed == 1
                        ? '1 pregunta descubierta'
                        : '$totalPlayed preguntas descubiertas',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.bondPink,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                AppPrimaryButton(
                  label: 'Mezclar y volver a jugar',
                  icon: Icons.shuffle_rounded,
                  onPressed: onShuffleRestart,
                ),
                const SizedBox(height: 12),
                AppSecondaryButton(
                  label: 'Repetir en el mismo orden',
                  outlined: true,
                  onPressed: onRestart,
                ),
                const SizedBox(height: 6),
                AppTertiaryButton(
                  label: 'Elegir otra categoría',
                  onPressed: onBackHome,
                ),
              ] else ...[
                const SizedBox(height: 24),
                AppPrimaryButton(
                  label: 'Explorar categorías',
                  onPressed: onBackHome,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
