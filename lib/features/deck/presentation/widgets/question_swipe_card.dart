import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../categories/domain/category_model.dart';
import '../../domain/question_model.dart';

/// Tarjeta física protagonista del mazo de preguntas de Entre Dos.
/// - Texto de alto contraste en Fraunces Semibold (29-33 sp) legible a 60-100 cm.
/// - Scroll interno para evitar cortar preguntas largas o con escalado de fuente.
/// - Sombra creciente y feedback discreto de avance al arrastrar en ambos sentidos.
class QuestionSwipeCard extends StatelessWidget {
  const QuestionSwipeCard({
    super.key,
    required this.category,
    required this.question,
    required this.cardNumber,
    required this.totalCards,
    required this.isFavorite,
    required this.horizontalOffsetPercentage,
    required this.showSwipeHint,
    required this.tableMode,
  });

  final CategoryModel category;
  final QuestionModel question;
  final int cardNumber;
  final int totalCards;
  final bool isFavorite;
  final int horizontalOffsetPercentage;
  final bool showSwipeHint;
  final bool tableMode;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dragStrength = (horizontalOffsetPercentage.abs() / 100).clamp(0.0, 1.0);
    final isDraggingRight = horizontalOffsetPercentage > 14;
    final isDraggingLeft = horizontalOffsetPercentage < -14;

    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: EdgeInsets.all(tableMode ? 28 : 24),
      decoration: BoxDecoration(
        color: AppColors.deepWine,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: dragStrength > 0.15
              ? AppColors.bondPink.withValues(alpha: 0.75)
              : AppColors.subtleOutline,
          width: dragStrength > 0.15 ? 1.6 : 1,
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(AppColors.deepWine, category.color, 0.35) ??
                AppColors.deepWine,
            AppColors.deepWine,
            const Color(0xFF4B2637),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.34 + (dragStrength * 0.22)),
            blurRadius: 22 + (dragStrength * 14),
            offset: Offset(0, 10 + (dragStrength * 6)),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            children: [
              // Etiqueta discreta de categoría (oculta en Modo mesa para despejar)
              if (!tableMode)
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.plumNight.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.subtleOutline,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              category.icon,
                              size: 16,
                              color: AppColors.bondPink,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                category.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelMedium?.copyWith(
                                  color: AppColors.ivory,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (isFavorite)
                      const Icon(
                        Icons.favorite_rounded,
                        size: 18,
                        color: AppColors.bondPink,
                      ),
                  ],
                ),

              // Pregunta protagonista (adaptable con scroll si el texto crece)
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 4,
                      ),
                      child: Text(
                        question.text,
                        textAlign: TextAlign.center,
                        style: AppTheme.questionStyle(tableMode: tableMode),
                      ),
                    ),
                  ),
                ),
              ),

              // Ayuda discreta de gesto en la primera tarjeta (desaparece tras usarla)
              if (showSwipeHint && !tableMode)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.swipe_outlined,
                      size: 16,
                      color: AppColors.secondaryText,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Desliza cuando estén listos',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.secondaryText,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                )
              else if (!tableMode)
                Text(
                  '$cardNumber / $totalCards',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.secondaryText.withValues(alpha: 0.75),
                    fontSize: 13,
                  ),
                ),
            ],
          ),

          // Feedback discreto de avance al arrastrar hacia izquierda o derecha
          if (isDraggingRight || isDraggingLeft)
            Positioned(
              top: tableMode ? 8 : 48,
              left: isDraggingRight ? 4 : null,
              right: isDraggingLeft ? 4 : null,
              child: Opacity(
                opacity: (dragStrength * 1.4).clamp(0.0, 1.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bondPink,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isDraggingRight ? 'Siguiente →' : '← Siguiente',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.plumNight,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
