import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_navigation.dart';
import '../../../core/widgets/illustrations.dart';
import '../../categories/presentation/catalog_providers.dart';
import '../../deck/presentation/deck_screen.dart';
import 'favorites_provider.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  void _remove(BuildContext context, WidgetRef ref, String id) {
    final saved = ref.read(favoritesProvider.notifier);
    saved.toggle(id);
    ref.read(feedbackServiceProvider).playFavorite(added: false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Quitada de favoritas'),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () {
              if (!saved.isFavorite(id)) saved.toggle(id);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoriteQuestionsProvider);
    return SectionPage(
      section: AppSection.favorites,
      trailing: Text(
        '${favorites.length}',
        style: AppTheme.display(24, color: AppColors.rose),
      ),
      child: favorites.isEmpty
          ? const _EmptyFavorites()
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    itemCount: favorites.length,
                    padding: const EdgeInsets.only(bottom: 8),
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, i) {
                      final question = favorites[i];
                      final category = ref.watch(
                        categoryByIdProvider(question.categoryId),
                      );
                      return DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.line),
                          gradient: LinearGradient(
                            colors: [
                              Color.alphaBlend(
                                (category?.color ?? AppColors.catDeep)
                                    .withValues(alpha: .48),
                                AppColors.surface,
                              ),
                              AppColors.surface,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 12, 12, 22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  SizedBox.square(
                                    dimension: 38,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: DeckArt(question.categoryId),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      category?.title ?? 'Mazo',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Quitar de favoritas',
                                    icon: const Icon(
                                      Icons.favorite_rounded,
                                      color: AppColors.rose,
                                    ),
                                    onPressed: () =>
                                        _remove(context, ref, question.id),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Text(
                                  question.text,
                                  style: AppTheme.display(
                                    21,
                                  ).copyWith(height: 1.35, letterSpacing: -.3),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: AppPrimaryButton(
                    label: 'Jugar mis favoritas',
                    icon: Icons.style_outlined,
                    onPressed: () => context.push(
                      AppRoutes.deckPath(DeckScreen.favoritesCategoryId),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox.square(
            dimension: 158,
            child: ClipOval(child: DeckArt('romanticas')),
          ),
          const SizedBox(height: 24),
          Text(
            'Para volver a conversar',
            style: AppTheme.display(30),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              'Toquen el corazón de una pregunta para guardarla y crear su propio mazo.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge!
                  .copyWith(color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 28),
          AppPrimaryButton(
            label: 'Explorar mazos',
            expand: false,
            onPressed: () => backOrHome(context),
          ),
        ],
      ),
    ),
  );
}
