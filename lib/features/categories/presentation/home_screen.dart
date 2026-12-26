import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/subscription_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_navigation.dart';
import '../../../core/widgets/illustrations.dart';
import '../../settings/presentation/settings_provider.dart';
import '../domain/category_model.dart';
import 'catalog_providers.dart';
import 'widgets/category_card.dart';
import 'widgets/free_quota_banner.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _openCategory(
    BuildContext context,
    WidgetRef ref,
    CategoryModel category,
  ) async {
    final quota = ref.read(freeQuotaProvider);
    if (category.isPremium && !quota.isPremium) {
      final unlocked = await context.push<bool>(
        '${AppRoutes.paywall}?reason=category&title=${Uri.encodeComponent(category.title)}',
      );
      if (unlocked != true || !context.mounted) return;
    } else if (quota.isExhausted) {
      final unlocked = await context.push<bool>(
        '${AppRoutes.paywall}?reason=limit',
      );
      if (unlocked != true || !context.mounted) return;
    }

    if (category.isAdult && !ref.read(settingsProvider).adultConfirmed) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Solo para mayores de 18'),
          content: const Text(
            'Este mazo incluye preguntas íntimas. ¿Ambos tienen 18 años o más?',
          ),
          actions: [
            AppTertiaryButton(
              label: 'Cancelar',
              onPressed: () => Navigator.pop(ctx, false),
            ),
            AppPrimaryButton(
              label: 'Sí, continuar',
              expand: false,
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
      await ref.read(settingsProvider.notifier).setAdultConfirmed(true);
    }
    if (context.mounted) {
      ref.read(analyticsServiceProvider).logCategoryOpened(
            category.id,
            isPremium: category.isPremium,
          );
      context.push(AppRoutes.deckPath(category.id));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    ref.watch(subscriptionProvider);
    final quota = ref.watch(freeQuotaProvider);
    final available = categories
        .where((c) => !c.isPremium || quota.isPremium)
        .toList();
    final width = MediaQuery.sizeOf(context).width;
    final margin = pageMargin(width);
    final large = width >= 600;
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final columns = width >= 1100 && scale <= 1.2
        ? 6
        : large && scale <= 1.6
        ? 3
        : scale > 1.45 && width < 480
        ? 1
        : 2;
    final gap = large ? 18.0 : 12.0;
    final tileWidth = (width - 2 * margin - (columns - 1) * gap) / columns;
    final height =
        (tileWidth * 1.13).clamp(178.0, 320.0) + math.max(0, scale - 1) * 65;
    return Scaffold(
      bottomNavigationBar: const AppBottomBar(section: AppSection.home),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _Cover(
              onRandom: available.isEmpty
                  ? null
                  : () {
                      final category =
                          available[math.Random().nextInt(available.length)];
                      _openCategory(context, ref, category);
                    },
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(margin, 0, margin, large ? 18 : 10),
            sliver: SliverToBoxAdapter(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text(
                    'Elijan un mazo',
                    style: AppTheme.display(
                      large
                          ? 32
                          : width < 350
                          ? 21
                          : 24,
                    ),
                  ),
                  FreeQuotaBanner(
                    quota: quota,
                    onUpgradeTap: () => context.push(AppRoutes.paywall),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(margin, 0, margin, large ? 46 : 22),
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisExtent: height,
                mainAxisSpacing: gap,
                crossAxisSpacing: gap,
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return CategoryCard(
                  category: category,
                  titleSize: ((tileWidth - 18) / 9.2).clamp(14.0, 19.0),
                  isLocked: category.isPremium && !quota.isPremium,
                  onTap: () => _openCategory(context, ref, category),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.onRandom});
  final VoidCallback? onRandom;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final w = screen.width;
    final desktop = w >= 800;
    final height = desktop
        ? (screen.height * .55).clamp(398.0, 520.0)
        : (w * .79).clamp(274.0, 418.0);
    final size = desktop
        ? (w * .055).clamp(50.0, 76.0)
        : (w * .089).clamp(30.0, 48.0);
    final pad = pageMargin(w);
    return Stack(
      children: [
        const Positioned.fill(child: NightScene()),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: pad),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppHeader(section: AppSection.home),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: height - (useTopNavigation(context) ? 88 : 68),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: 10,
                      bottom: desktop ? 40 : 26,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text.rich(
                            TextSpan(
                              children: [
                                const TextSpan(text: '¿De qué\nhablamos '),
                                TextSpan(
                                  text: 'hoy?',
                                  style: AppTheme.display(
                                    size,
                                    color: desktop
                                        ? AppColors.rose
                                        : const Color(0xFFFFB7AB),
                                    italic: true,
                                  ),
                                ),
                              ],
                            ),
                            style: AppTheme.display(size).copyWith(
                              shadows: const [
                                Shadow(
                                  color: Color(0xAA101022),
                                  blurRadius: 14,
                                ),
                              ],
                            ),
                            semanticsLabel: '¿De qué hablamos hoy?',
                          ),
                        ),
                        SizedBox(height: desktop ? 30 : 20),
                        AppPrimaryButton(
                          label: 'Mazo al azar',
                          icon: Icons.casino_outlined,
                          expand: false,
                          compact: !desktop,
                          onPressed: onRandom,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
