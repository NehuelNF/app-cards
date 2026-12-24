import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../favorites/presentation/favorites_provider.dart';
import '../../settings/presentation/settings_provider.dart';
import '../domain/category_model.dart';
import 'catalog_providers.dart';
import 'widgets/category_card.dart';
import 'widgets/free_quota_banner.dart';

/// 4.2 Home / Selector de categorías de Entre Dos.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _openCategory(
    BuildContext context,
    WidgetRef ref,
    CategoryModel category,
    bool isLocked,
    bool quotaExhausted,
  ) async {
    if (isLocked) {
      context.push(
        '${AppRoutes.paywall}?reason=category&title=${Uri.encodeComponent(category.title)}',
      );
      return;
    }

    if (quotaExhausted) {
      context.push('${AppRoutes.paywall}?reason=limit');
      return;
    }

    if (category.isAdult && !ref.read(settingsProvider).adultConfirmed) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.secondarySurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: AppColors.subtleOutline),
          ),
          title: Text(
            'Confirmación de edad (+18)',
            style: Theme.of(ctx).textTheme.titleLarge,
          ),
          content: Text(
            'Esta categoría incluye preguntas pensadas para adultos en confianza. ¿Confirmas que ambos son mayores de 18 años?',
            style: Theme.of(ctx).textTheme.bodyLarge?.copyWith(
                  color: AppColors.secondaryText,
                ),
          ),
          actions: [
            AppTertiaryButton(
              label: 'Cancelar',
              onPressed: () => Navigator.of(ctx).pop(false),
            ),
            AppPrimaryButton(
              label: 'Sí, continuar',
              expand: false,
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      );

      if (confirmed != true || !context.mounted) return;
      await ref.read(settingsProvider.notifier).setAdultConfirmed(true);
    }

    if (context.mounted) {
      context.push(AppRoutes.deckPath(category.id));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final quota = ref.watch(freeQuotaProvider);
    final favoriteCount = ref.watch(favoritesProvider).length;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.plumNight,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // 1 y 2. Encabezado + accesos rápidos
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Un momento para ustedes',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.bondPink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '¿De qué hablamos hoy?',
                                style: textTheme.headlineMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        AppIconButton(
                          icon: Icons.favorite_outline_rounded,
                          iconColor: AppColors.bondPink,
                          tooltip: 'Favoritas',
                          badgeCount: favoriteCount,
                          onPressed: () => context.push(AppRoutes.favorites),
                        ),
                        const SizedBox(width: 8),
                        AppIconButton(
                          icon: Icons.settings_outlined,
                          tooltip: 'Ajustes',
                          onPressed: () => context.push(AppRoutes.settings),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 3. Tarjeta de cupo gratuito
                    FreeQuotaBanner(
                      quota: quota,
                      onUpgradeTap: () => context.push(AppRoutes.paywall),
                    ),
                    const SizedBox(height: 24),

                    // 4. Título de sección
                    Text(
                      'Elijan una categoría',
                      style: textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
            ),

            // 5. Grilla 2x3 de categorías
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.84,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final category = categories[index];
                    final isLocked = category.isPremium && !quota.isPremium;

                    return CategoryCard(
                      category: category,
                      isLocked: isLocked,
                      onTap: () => _openCategory(
                        context,
                        ref,
                        category,
                        isLocked,
                        quota.isExhausted,
                      ),
                    );
                  },
                  childCount: categories.length,
                ),
              ),
            ),

            // 6. Acceso destacado a «Sus favoritas»
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              sliver: SliverToBoxAdapter(
                child: Material(
                  color: AppColors.deepWine,
                  borderRadius: BorderRadius.circular(24),
                  child: InkWell(
                    onTap: () => context.push(AppRoutes.favorites),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.pinkOutline,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.plumNight.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.favorite_rounded,
                              color: AppColors.bondPink,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sus favoritas',
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  favoriteCount == 0
                                      ? 'Guarden las preguntas que más les gusten'
                                      : favoriteCount == 1
                                          ? '1 pregunta guardada lista para jugar'
                                          : '$favoriteCount preguntas guardadas listas para jugar',
                                  style: textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.bondPink,
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
