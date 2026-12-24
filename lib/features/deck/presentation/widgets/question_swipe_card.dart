import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/illustrations.dart';
import '../../../categories/domain/category_model.dart';
import '../../domain/question_model.dart';

class QuestionSwipeCard extends StatelessWidget {
  const QuestionSwipeCard({
    super.key,
    required this.category,
    required this.question,
    required this.horizontalOffsetPercentage,
    required this.tableMode,
  });

  final CategoryModel category;
  final QuestionModel question;
  final int horizontalOffsetPercentage;
  final bool tableMode;

  @override
  Widget build(BuildContext context) {
    final drag = (horizontalOffsetPercentage.abs() / 100).clamp(0.0, 1.0);
    final base = Color.alphaBlend(const Color(0x480F0D2B), category.color);
    final border = BorderRadius.circular(30);
    return LayoutBuilder(
      builder: (context, bounds) {
        final compact = bounds.maxHeight < 435;
        final illustrationHeight = tableMode || bounds.maxHeight < 330
            ? 0.0
            : (bounds.maxHeight * (compact ? .27 : .32)).clamp(
                0.0,
                bounds.maxWidth * .65,
              );
        final size = tableMode
            ? 34.0
            : compact
            ? 24.0
            : bounds.maxWidth < 325
            ? 26.0
            : 30.0;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: border,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .3 + drag * .2),
                blurRadius: 18 + 12 * drag,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: border,
            child: Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        base,
                        base,
                        Color.alphaBlend(const Color(0x800F0D2B), base),
                      ],
                      stops: const [0, .42, 1],
                    ),
                  ),
                ),
                if (illustrationHeight > 0)
                  Positioned(
                    left: 0,
                    top: 0,
                    right: 0,
                    height: illustrationHeight * 1.26,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        DeckArt(
                          category.id,
                          alignment: const Alignment(0, -.68),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, base],
                              stops: const [.35, 1],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Positioned.fill(
                  top: illustrationHeight + 12,
                  bottom: compact || tableMode ? 18 : 54,
                  left: 22,
                  right: 22,
                  child: Center(
                    child: SingleChildScrollView(
                      primary: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          question.text,
                          textAlign: TextAlign.center,
                          style: AppTheme.display(size)
                              .copyWith(height: 1.25, letterSpacing: -.55),
                        ),
                      ),
                    ),
                  ),
                ),
                if (!compact && !tableMode)
                  const Positioned(
                    bottom: 23,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 34,
                          child: Divider(color: Color(0x66FFF8F1)),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            size: 18,
                            color: AppColors.peach,
                          ),
                        ),
                        SizedBox(
                          width: 34,
                          child: Divider(color: Color(0x66FFF8F1)),
                        ),
                      ],
                    ),
                  ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      margin: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: AppColors.peach.withValues(
                            alpha: .42 + .5 * drag,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (drag > .15)
                  Positioned(
                    top: 20,
                    left: horizontalOffsetPercentage > 0 ? 20 : null,
                    right: horizontalOffsetPercentage < 0 ? 20 : null,
                    child: Opacity(
                      opacity: drag,
                      child: CircleAvatar(
                        backgroundColor: AppColors.rose,
                        child: Icon(
                          horizontalOffsetPercentage > 0
                              ? Icons.arrow_forward
                              : Icons.arrow_back,
                          color: AppColors.night,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
