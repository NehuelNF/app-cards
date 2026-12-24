import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// En pantallas anchas (preview en Chrome) centra la app en proporción móvil
/// (referencia 360x800 dp, hasta 412x860 dp); en móviles ocupa el 100%.
class MobileViewportShell extends StatelessWidget {
  const MobileViewportShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 520;
        if (!isWide) return child;

        return DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.3),
              radius: 1.15,
              colors: [
                Color(0xFF34243A),
                AppColors.plumDeepest,
              ],
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
              child: Container(
                constraints: const BoxConstraints(
                  maxWidth: 400,
                  maxHeight: 844,
                ),
                decoration: BoxDecoration(
                  color: AppColors.plumNight,
                  borderRadius: BorderRadius.circular(36),
                  border: Border.all(
                    color: AppColors.subtleOutline,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.48),
                      blurRadius: 36,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
