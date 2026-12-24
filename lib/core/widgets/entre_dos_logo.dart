import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 27});
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      EntreDosLogo(size: size * 1.36),
      SizedBox(width: size * .3),
      Text(
        AppConfig.brandWordmark,
        style: AppTheme.display(size).copyWith(fontWeight: FontWeight.w600),
      ),
    ],
  );
}

/// Dos corazones dibujados en un solo plano, con el cruce alternado.
class EntreDosLogo extends StatelessWidget {
  const EntreDosLogo({super.key, this.size = 76});
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(size, size * .78), painter: const _HeartPainter());
}

class _HeartPainter extends CustomPainter {
  const _HeartPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.1
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final left = Path()
      ..moveTo(29, 42)
      ..cubicTo(21, 38, 3, 31, 3, 18)
      ..cubicTo(3, 8, 13, 4, 20, 11)
      ..cubicTo(24, -1, 40, 3, 40, 15)
      ..cubicTo(40, 24, 33, 34, 29, 42)
      ..close();
    final right = Path()
      ..moveTo(36, 46)
      ..cubicTo(29, 39, 20, 30, 21, 21)
      ..cubicTo(22, 10, 36, 8, 41, 19)
      ..cubicTo(53, 9, 65, 20, 59, 30)
      ..cubicTo(55, 37, 43, 43, 36, 46)
      ..close();
    canvas.drawPath(left, pen..color = AppColors.rose);
    canvas.drawPath(right, pen..color = AppColors.peach);
    canvas.drawPath(
      Path()
        ..moveTo(40, 15)
        ..cubicTo(40, 24, 33, 34, 29, 42),
      pen..color = AppColors.rose,
    );
  }

  @override
  bool shouldRepaint(_HeartPainter oldDelegate) => false;
}
