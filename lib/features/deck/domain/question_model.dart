/// Modelo de pregunta individual dentro de una categoría.
class QuestionModel {
  const QuestionModel({
    required this.id,
    required this.categoryId,
    required this.text,
    required this.isFree,
    required this.order,
  });

  final String id;
  final String categoryId;
  final String text;
  final bool isFree;
  final int order;
}
