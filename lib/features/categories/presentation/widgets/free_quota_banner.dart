import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/premium_badge.dart';
import '../catalog_providers.dart';

/// Tarjeta de cupo gratuito con barra de progreso, saldo visible y enlace «Ver Premium».
class FreeQuotaBanner extends StatelessWidget {
  const FreeQuotaBanner({
    super.key,
    required this.quota,
    required this.onUpgradeTap,
  });

  final FreeQuotaState quota;
  final VoidCallback onUpgradeTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (quota.isPremium) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.secondarySurface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.goldOutline, width: 1),
        ),
        child: Row(
          children: [
            const PremiumBadge(label: 'Entre Dos Premium'),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Acceso completo activo',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.ivory,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final remainingFraction = quota.limit == 0
        ? 0.0
        : (quota.remainingCount / quota.limit).clamp(0.0, 1.0);

    return Material(
      color: AppColors.secondarySurface,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onUpgradeTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: quota.isExhausted
                  ? AppColors.goldOutline
                  : AppColors.subtleOutline,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          quota.isExhausted
                              ? 'Cupo gratuito completado'
                              : '${quota.remainingCount} de ${quota.limit} restantes',
                          style: textTheme.titleMedium?.copyWith(
                            fontSize: 16,
                            color: AppColors.ivory,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Preguntas gratuitas disponibles',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppTheme.minTouchTarget - 10,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.premiumGold.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.goldOutline,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.workspace_premium_rounded,
                            size: 16,
                            color: AppColors.premiumGold,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Ver Premium',
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.premiumGold,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  height: 8,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(color: AppColors.plumNight),
                      FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: remainingFraction,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          decoration: BoxDecoration(
                            color: quota.isExhausted
                                ? AppColors.premiumGold
                                : AppColors.bondPink,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
