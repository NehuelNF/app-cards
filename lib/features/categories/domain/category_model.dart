import 'package:material_ui/material_ui.dart';

/// Modelo de categoría de preguntas para Entre Dos.
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isPremium,
    required this.questionCount,
    required this.order,
    this.isAdult = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isPremium;
  final int questionCount;
  final int order;
  final bool isAdult;
}
