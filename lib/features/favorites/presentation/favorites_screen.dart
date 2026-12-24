import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../categories/presentation/catalog_providers.dart';
import '../../deck/presentation/deck_screen.dart';
import 'favorites_provider.dart';

/// 4.5 Pantalla de Favoritas de Entre Dos.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoriteQuestionsProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.plumNight,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Encabezado con volver, título y contador
              Row(
                children: [
                  AppIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Volver',
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('Favoritas', style: textTheme.headlineSmall),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.secondarySurface,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.subtleOutline,
                                ),
                              ),
                              child: Text(
                                '${favorites.length}',
                                style: textTheme.labelMedium?.copyWith(
                                  color: AppColors.bondPink,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Las preguntas a las que siempre querrán volver',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Lista o estado vacío
              Expanded(
                child: favorites.isEmpty
                    ? Center(
                        child: Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: AppColors.secondarySurface,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: AppColors.subtleOutline,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 76,
                                height: 92,
                                decoration: BoxDecoration(
                                  color: AppColors.deepWine,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.pinkOutline,
                                    width: 1.2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.favorite_outline_rounded,
                                  size: 34,
                                  color: AppColors.bondPink,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Aquí guardarán sus mejores conversaciones',
                                style: textTheme.titleLarge,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Toquen el corazón en cualquier tarjeta para conservarla en su colección.',
                                style: textTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 24),
                              AppPrimaryButton(
                                label: 'Explorar categorías',
                                onPressed: () => context.pop(),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: favorites.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final question = favorites[index];
                          final category = ref.watch(
                            categoryByIdProvider(question.categoryId),
                          );

                          return Container(
                            padding: const EdgeInsets.fromLTRB(18, 14, 12, 18),
                            decoration: BoxDecoration(
                              color: AppColors.secondarySurface,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppColors.subtleOutline,
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    if (category != null)
                                      Flexible(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: category.color,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            border: Border.all(
                                              color: AppColors.subtleOutline,
                                            ),
                                          ),
                                          child: Text(
                                            category.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: textTheme.labelMedium
                                                ?.copyWith(
                                              color: AppColors.ivory,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ),
                                    const Spacer(),
                                    SizedBox(
                                      width: AppTheme.minTouchTarget,
                                      height: AppTheme.minTouchTarget,
                                      child: IconButton(
                                        tooltip: 'Quitar de favoritas',
                                        onPressed: () {
                                          ref
                                              .read(favoritesProvider.notifier)
                                              .toggle(question.id);
                                          ref
                                              .read(feedbackServiceProvider)
                                              .playFavorite(added: false);

                                          ScaffoldMessenger.of(context)
                                            ..hideCurrentSnackBar()
                                            ..showSnackBar(
                                              SnackBar(
                                                content: const Text(
                                                  'Quitada de favoritas',
                                                ),
                                                action: SnackBarAction(
                                                  label: 'Deshacer',
                                                  onPressed: () {
                                                    ref
                                                        .read(
                                                          favoritesProvider
                                                              .notifier,
                                                        )
                                                        .toggle(question.id);
                                                  },
                                                ),
                                              ),
                                            );
                                        },
                                        icon: const Icon(
                                          Icons.favorite_rounded,
                                          color: AppColors.bondPink,
                                          size: 22,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: Text(
                                    question.text,
                                    style: textTheme.bodyLarge?.copyWith(
                                      fontSize: 17,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),

              // Botón destacado inferior: «Jugar mis favoritas»
              if (favorites.isNotEmpty) ...[
                const SizedBox(height: 16),
                AppPrimaryButton(
                  label: 'Jugar mis favoritas',
                  icon: Icons.style_outlined,
                  onPressed: () => context.push(
                    AppRoutes.deckPath(DeckScreen.favoritesCategoryId),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
