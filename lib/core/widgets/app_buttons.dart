import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    this.color = AppColors.rose,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final bool compact;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: expand ? double.infinity : null,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: AppColors.night,
          minimumSize: Size(48, compact ? 48 : 56),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 16 : 22,
            vertical: 12,
          ),
          textStyle: Theme.of(context).textTheme.labelLarge!
              .copyWith(fontSize: compact ? 14 : 16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: compact ? 20 : 22),
              const SizedBox(width: 8),
            ],
            Flexible(child: Text(label, textAlign: TextAlign.center)),
          ],
        ),
      ),
    );
  }
}

class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(double.infinity, 54),
      foregroundColor: AppColors.ivory,
      side: const BorderSide(color: Color(0x55FFF8F1)),
      textStyle: Theme.of(context).textTheme.labelMedium,
    ),
    child: Text(label, textAlign: TextAlign.center),
  );
}

class AppTertiaryButton extends StatelessWidget {
  const AppTertiaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.muted,
  });
  final String label;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      foregroundColor: color,
      textStyle: Theme.of(context).textTheme.labelMedium,
    ),
    child: Text(label, textAlign: TextAlign.center),
  );
}

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconColor = AppColors.ivory,
    this.size = 48,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color iconColor;
  final double size;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      fixedSize: Size.square(size),
      foregroundColor: iconColor,
      backgroundColor: const Color(0xBF212137),
      disabledBackgroundColor: const Color(0x66212137),
      side: const BorderSide(color: AppColors.line),
    ),
    icon: Icon(icon),
  );
}
