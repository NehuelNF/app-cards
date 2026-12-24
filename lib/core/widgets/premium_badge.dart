import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class PremiumBadge extends StatelessWidget {
  const PremiumBadge({super.key, this.label = 'Premium'});
  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xDD302338),
      border: Border.all(color: const Color(0x80FFD48D)),
      borderRadius: BorderRadius.circular(28),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CustomPaint(size: Size(18, 16), painter: _Crown()),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium!
                  .copyWith(color: AppColors.gold, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Crown extends CustomPainter {
  const _Crown();

  @override
  void paint(Canvas canvas, Size size) {
    final crown = Path()
      ..moveTo(1, 3)
      ..lineTo(5.5, 6.5)
      ..lineTo(9, 1)
      ..lineTo(12.5, 6.5)
      ..lineTo(17, 3)
      ..lineTo(15, 12)
      ..lineTo(3, 12)
      ..close()
      ..moveTo(4, 15)
      ..lineTo(14, 15);
    canvas.drawPath(
      crown,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.gold,
    );
  }

  @override
  bool shouldRepaint(_Crown oldDelegate) => false;
}
