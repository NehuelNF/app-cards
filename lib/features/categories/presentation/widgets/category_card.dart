import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/premium_badge.dart';
import '../../domain/category_model.dart';

/// Tarjeta de categoría de Entre Dos:
/// conserva plena legibilidad tanto en Gratis como en Premium,
/// distinguiéndose mediante texto e ícono (no solo color).
class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.category,
    required this.isLocked,
    required this.onTap,
  });

  final CategoryModel category;
  final bool isLocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label:
          '${category.title}, ${category.subtitle}, ${category.questionCount} preguntas, ${isLocked ? "Premium bloqueada" : "Gratis"}',
      child: Material(
        color: category.color,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          splashColor: AppColors.ivory.withValues(alpha: 0.08),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color:
                    isLocked ? AppColors.goldOutline : AppColors.subtleOutline,
                width: 1,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.ivory.withValues(alpha: 0.06),
                  Colors.transparent,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Fila superior: ícono de categoría + etiqueta Gratis / Premium
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.plumNight.withValues(alpha: 0.34),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.subtleOutline,
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        category.icon,
                        size: 22,
                        color: isLocked
                            ? AppColors.premiumGold
                            : AppColors.bondPink,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: isLocked
                          ? const PremiumBadge(
                              label: 'Premium',
                              icon: Icons.lock_outline_rounded,
                              compact: true,
                            )
                          : Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.plumNight.withValues(alpha: 0.36),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.subtleOutline,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 13,
                                    color: AppColors.bondPink,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'Gratis',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelMedium?.copyWith(
                                        fontSize: 12,
                                        color: AppColors.ivory,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  category.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 16,
                    color: AppColors.ivory,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  category.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${category.questionCount} preguntas',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    color: isLocked
                        ? AppColors.premiumGold
                        : AppColors.lavender,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
