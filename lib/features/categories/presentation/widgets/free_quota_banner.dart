import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../catalog_providers.dart';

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
    final width = MediaQuery.sizeOf(context).width;
    final remaining = quota.remainingCount;
    final label = quota.isPremium
        ? 'Sin límites'
        : quota.isExhausted
        ? 'Cupo agotado'
        : remaining == 1
        ? '1 pregunta gratis'
        : '$remaining preguntas gratis';
    return TextButton.icon(
      onPressed: quota.isPremium ? null : onUpgradeTap,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.muted,
        disabledForegroundColor: AppColors.gold,
        minimumSize: const Size(48, 48),
        padding: EdgeInsets.zero,
        textStyle: Theme.of(context).textTheme.labelMedium!.copyWith(
          fontSize: width < 350
              ? 12
              : width < 600
              ? 13
              : 15,
        ),
      ),
      icon: Icon(
        quota.isPremium ? Icons.all_inclusive : Icons.style_outlined,
        size: 19,
        color: quota.isPremium || quota.isExhausted
            ? AppColors.gold
            : AppColors.rose,
      ),
      label: Text(label),
    );
  }
}
