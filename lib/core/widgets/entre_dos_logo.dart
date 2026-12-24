import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Logotipo minimalista de Entre Dos: dos elementos entrelazados
/// que representan vínculo, conversación y cercanía.
class EntreDosLogo extends StatelessWidget {
  const EntreDosLogo({
    super.key,
    this.size = 76,
    this.primaryColor = AppColors.bondPink,
    this.secondaryColor = AppColors.premiumGold,
  });

  final double size;
  final Color primaryColor;
  final Color secondaryColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.68,
      child: CustomPaint(
        painter: _IntertwinedMarkPainter(
          primaryColor: primaryColor,
          secondaryColor: secondaryColor,
        ),
      ),
    );
  }
}

class _IntertwinedMarkPainter extends CustomPainter {
  const _IntertwinedMarkPainter({
    required this.primaryColor,
    required this.secondaryColor,
  });

  final Color primaryColor;
  final Color secondaryColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = (size.height * 0.085).clamp(2.4, 5.5);
    final radius = (size.height - stroke * 2) / 2;
    final centerY = size.height / 2;
    final leftCenter = Offset(size.width * 0.37, centerY);
    final rightCenter = Offset(size.width * 0.63, centerY);

    final glowPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.14)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    canvas.drawCircle(leftCenter, radius, glowPaint);
    canvas.drawCircle(rightCenter, radius, glowPaint);

    final leftPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final rightPaint = Paint()
      ..color = secondaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    // Círculo izquierdo completo
    canvas.drawCircle(leftCenter, radius, leftPaint);
    // Círculo derecho completo
    canvas.drawCircle(rightCenter, radius, rightPaint);

    // Efecto entrelazado sutil en la intersección superior
    final interlaceArc = Rect.fromCircle(center: leftCenter, radius: radius);
    canvas.drawArc(interlaceArc, -0.95, 0.85, false, leftPaint);

    // Chispa central de encuentro
    final centerDot = Paint()..color = AppColors.ivory;
    canvas.drawCircle(
      Offset(size.width * 0.5, centerY),
      stroke * 0.65,
      centerDot,
    );
  }

  @override
  bool shouldRepaint(covariant _IntertwinedMarkPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor;
  }
}
