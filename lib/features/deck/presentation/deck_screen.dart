import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_navigation.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/illustrations.dart';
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
      ref.read(analyticsServiceProvider).logDeckCompleted(
            widget.categoryId,
            totalQuestions: _deck.length,
          );
      setState(() => _isFinished = true);
      return true;
    }

    ref.read(feedbackServiceProvider).playSwipe();
    ref.read(analyticsServiceProvider).logQuestionViewed(
          widget.categoryId,
          _deck[currentIndex].id,
        );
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
    final pendingPart = _deck.sublist(_currentIndex + 1)
      ..shuffle(math.Random());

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
    ref
        .read(analyticsServiceProvider)
        .logFavoriteToggled(questionId, added: added);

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

    final category = ref.watch(categoryByIdProvider(widget.categoryId));
    final favorites = ref.watch(favoritesProvider);
    _initDeck(
      _isFavoritesMode
          ? ref.watch(favoriteQuestionsProvider)
          : ref.watch(questionsByCategoryProvider(widget.categoryId)),
    );
    final current = _isFinished ? null : _deck[_currentIndex];
    final saved = current != null && favorites.contains(current.id);
    final currentCategory = _isFavoritesMode && current != null
        ? ref.watch(categoryByIdProvider(current.categoryId))
        : category;
    final title = _isFavoritesMode ? 'Favoritas' : category?.title ?? 'Mazo';
    final screen = MediaQuery.sizeOf(context);
    final compact = screen.height < 600;
    final tight = screen.width <= 365;
    final hint =
        !reducedMotion && !settings.swipeHintDismissed && _currentIndex == 0;

    Widget card(int index, int offset) {
      final question = _deck[index];
      final source = _isFavoritesMode
          ? ref.read(categoryByIdProvider(question.categoryId))
          : category;
      if (source == null) return const SizedBox.shrink();
      return ExcludeSemantics(
        excluding: index != _currentIndex,
        child: QuestionSwipeCard(
          category: source,
          question: question,
          horizontalOffsetPercentage: offset,
          tableMode: tableMode,
        ),
      );
    }

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            radius: .9,
            colors: [
              (currentCategory?.color ?? AppColors.catDeep).withValues(
                alpha: .5,
              ),
              AppColors.night,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480, maxHeight: 920),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  tight ? 12 : 20,
                  compact ? 6 : 16,
                  tight ? 12 : 20,
                  compact ? 8 : 22,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        AppIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: 'Volver',
                          onPressed: () => backOrHome(context),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                title,
                                style: Theme.of(context).textTheme.titleMedium,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (!tableMode && !_isFinished)
                                Text(
                                  'Pregunta ${_currentIndex + 1} de ${_deck.length}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (current == null)
                          const SizedBox(width: 48)
                        else
                          Semantics(
                            toggled: saved,
                            child: AppIconButton(
                              icon: saved
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              iconColor: saved
                                  ? AppColors.rose
                                  : AppColors.ivory,
                              tooltip: saved
                                  ? 'Quitar de favoritas'
                                  : 'Guardar favorita',
                              onPressed: () => _toggleFavorite(
                                current.id,
                                reducedMotion: reducedMotion,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (!tableMode && !_isFinished && !compact)
                      Padding(
                        padding: const EdgeInsets.only(top: 18, bottom: 8),
                        child: _deck.length <= 20
                            ? Row(
                                children: List.generate(
                                  _deck.length,
                                  (i) => Expanded(
                                    child: Container(
                                      height: 4,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: i <= _currentIndex
                                            ? AppColors.rose
                                            : AppColors.raised,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: SizedBox(
                                  height: 5,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Container(color: AppColors.raised),
                                      FractionallySizedBox(
                                        alignment: Alignment.centerLeft,
                                        widthFactor:
                                            ((_currentIndex + 1) / _deck.length)
                                                .clamp(0.02, 1.0),
                                        child: Container(color: AppColors.rose),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                    SizedBox(height: compact ? 6 : 14),
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_isFinished)
                            _FinishedDeckView(
                              total: _deck.length,
                              onShuffle: () => _restartDeck(shuffle: true),
                              onRestart: _restartDeck,
                            )
                          else if (reducedMotion)
                            card(_currentIndex, 0)
                          else
                            LayoutBuilder(
                              builder: (context, bounds) => CardSwiper(
                                key: ValueKey(
                                  'deck_${widget.categoryId}_$_deckVersion',
                                ),
                                controller: _swiperController,
                                cardsCount: _deck.length,
                                numberOfCardsDisplayed: math.min(
                                  3,
                                  _deck.length,
                                ),
                                isLoop: false,
                                maxAngle: 8,
                                threshold: 35,
                                duration: const Duration(milliseconds: 260),
                                scale: .94,
                                backCardOffset: Offset(
                                  0,
                                  bounds.maxHeight * .03 + 7,
                                ),
                                padding: const EdgeInsets.fromLTRB(2, 2, 2, 18),
                                allowedSwipeDirection:
                                    const AllowedSwipeDirection.only(
                                      left: true,
                                      right: true,
                                    ),
                                onSwipe: _handleSwipe,
                                onUndo: _handleUndo,
                                cardBuilder: (
                                  context,
                                  index,
                                  horizontal,
                                  vertical,
                                ) => card(index, horizontal),
                              ),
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
                    if (!_isFinished) ...[
                      if (!tableMode && !compact)
                        Padding(
                          padding: const EdgeInsets.only(top: 14, bottom: 18),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (hint) ...[
                                const Icon(
                                  Icons.swipe_outlined,
                                  size: 18,
                                  color: AppColors.muted,
                                ),
                                const SizedBox(width: 8),
                              ],
                              Flexible(
                                child: Text(
                                  hint
                                      ? 'Desliza cuando estén listos'
                                      : 'Hablen a su ritmo',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        SizedBox(height: compact ? 6 : 18),
                      Row(
                        children: [
                          AppIconButton(
                            icon: Icons.undo_rounded,
                            tooltip: 'Anterior',
                            size: tight ? 48 : 56,
                            onPressed: _currentIndex > 0
                                ? () =>
                                      _triggerUndo(reducedMotion: reducedMotion)
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AppPrimaryButton(
                              label: _currentIndex == _deck.length - 1
                                  ? 'Finalizar mazo'
                                  : 'Siguiente',
                              icon: tight ? null : Icons.arrow_forward_rounded,
                              compact: tight,
                              onPressed: () =>
                                  _triggerNext(reducedMotion: reducedMotion),
                            ),
                          ),
                          const SizedBox(width: 10),
                          AppIconButton(
                            icon: Icons.shuffle_rounded,
                            tooltip: 'Mezclar',
                            size: tight ? 48 : 56,
                            onPressed: _currentIndex < _deck.length - 1
                                ? _shufflePending
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FinishedDeckView extends StatelessWidget {
  const _FinishedDeckView({
    required this.total,
    required this.onShuffle,
    required this.onRestart,
  });
  final int total;
  final VoidCallback onShuffle;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox.square(
          dimension: 150,
          child: ClipOval(child: DeckArt('modo_mixto')),
        ),
        const SizedBox(height: 26),
        Text(
          total == 0
              ? 'Este mazo está vacío'
              : '¡Qué lindo momento compartido!',
          style: AppTheme.display(32),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          total == 0
              ? 'Guarden preguntas con el corazón para volver a ellas cuando quieran.'
              : total == 1
              ? 'Compartieron una pregunta.'
              : 'Compartieron $total preguntas.',
          style: Theme.of(context).textTheme.bodyLarge!
              .copyWith(color: AppColors.muted),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        if (total > 0) ...[
          AppPrimaryButton(
            label: 'Mezclar y volver a jugar',
            icon: Icons.shuffle_rounded,
            onPressed: onShuffle,
          ),
          const SizedBox(height: 12),
          AppSecondaryButton(
            label: 'Repetir en el mismo orden',
            onPressed: onRestart,
          ),
        ],
        AppTertiaryButton(
          label: 'Elegir otro mazo',
          onPressed: () => context.go(AppRoutes.home),
        ),
      ],
    ),
  );
}
