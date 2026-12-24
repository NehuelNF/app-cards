import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/illustrations.dart';
import '../../domain/category_model.dart';

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.category,
    required this.titleSize,
    required this.isLocked,
    required this.onTap,
  });
  final CategoryModel category;
  final double titleSize;
  final bool isLocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final count = category.questionCount;
    final radius = BorderRadius.circular(22);
    return Semantics(
      button: true,
      label:
          '${category.title}, $count preguntas${isLocked ? ", requiere Premium" : ""}',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        clipBehavior: Clip.antiAlias,
        color: category.color,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: AppColors.line),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DeckArt(category.id),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    category.color.withValues(alpha: .48),
                    Color.alphaBlend(const Color(0x770B091F), category.color),
                  ],
                  stops: const [.44, .67, 1],
                ),
              ),
            ),
            if (isLocked)
              const Positioned(
                right: 10,
                top: 10,
                child: CircleAvatar(
                  radius: 15,
                  backgroundColor: Color(0xC7121026),
                  child: Icon(
                    Icons.lock_rounded,
                    size: 16,
                    color: AppColors.gold,
                  ),
                ),
              ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(7, 0, 7, 15),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          category.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium!
                              .copyWith(
                                fontSize: titleSize,
                                height: 1.12,
                                shadows: const [
                                  Shadow(
                                    color: Color(0xAA101022),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          count == 1 ? '1 pregunta' : '$count preguntas',
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Color(0xE6FFF8F1),
                            fontSize: 13,
                          ),
                        ),
                      ],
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
