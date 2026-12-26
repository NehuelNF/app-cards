import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/categories/domain/category_model.dart';
import '../../features/deck/domain/question_model.dart';
import '../config/app_config.dart';
import '../theme/app_colors.dart';

/// Snapshot remoto leído desde Cloud Firestore (`config/app`, `categories`, `questions`).
class RemoteCatalogSnapshot {
  const RemoteCatalogSnapshot({
    required this.freeQuestionsLimit,
    required this.categories,
    required this.questions,
    required this.fromCloud,
  });

  final int freeQuestionsLimit;
  final List<CategoryModel> categories;
  final List<QuestionModel> questions;
  final bool fromCloud;
}

/// Repositorio conectado a Cloud Firestore con soporte offline integrado.
class FirestoreCatalogRepository {
  FirestoreCatalogRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<RemoteCatalogSnapshot?> fetchCatalog({required bool isPremium}) async {
    final configSnap =
        await _firestore.collection('config').doc('app').get();
    final freeLimit =
        (configSnap.data()?['freeQuestionsLimit'] as num?)?.toInt() ??
            AppConfig.defaultFreeQuestionsLimit;

    final categoriesSnap = await _firestore
        .collection('categories')
        .where('active', isEqualTo: true)
        .get();

    if (categoriesSnap.docs.isEmpty) {
      return null;
    }

    // Importante: las reglas de Firestore bloquean `isFree == false` para usuarios
    // no Premium, así que la consulta filtra `isFree == true` cuando !isPremium.
    Query<Map<String, dynamic>> questionsQuery = _firestore
        .collection('questions')
        .where('active', isEqualTo: true);
    if (!isPremium) {
      questionsQuery = questionsQuery.where('isFree', isEqualTo: true);
    }

    final questionsSnap = await questionsQuery.get();
    final questions = questionsSnap.docs.map((doc) {
      final data = doc.data();
      return QuestionModel(
        id: doc.id,
        categoryId: (data['categoryId'] as String?) ?? '',
        text: (data['text'] as String?) ?? '',
        isFree: (data['isFree'] as bool?) ?? true,
        order: (data['order'] as num?)?.toInt() ?? 0,
      );
    }).toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    final categories = categoriesSnap.docs.map((doc) {
      final data = doc.data();
      final id = doc.id;
      final storedCount = (data['questionCount'] as num?)?.toInt();
      final computedCount = id == 'modo_mixto'
          ? questions.length
          : questions.where((q) => q.categoryId == id).length;

      return CategoryModel(
        id: id,
        title: (data['title'] as String?) ?? id,
        subtitle: (data['subtitle'] as String?) ?? '',
        icon: _iconFromName((data['iconName'] as String?) ?? 'favorite'),
        color: _colorFromHex((data['colorHex'] as String?) ?? '#623447'),
        isPremium: (data['isPremium'] as bool?) ?? false,
        isAdult: (data['isAdult'] as bool?) ?? false,
        questionCount: (storedCount != null && storedCount > 0)
            ? storedCount
            : computedCount,
        order: (data['order'] as num?)?.toInt() ?? 99,
      );
    }).toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    return RemoteCatalogSnapshot(
      freeQuestionsLimit: freeLimit,
      categories: categories,
      questions: questions,
      fromCloud: true,
    );
  }

  static Color _colorFromHex(String hex) {
    final cleaned = hex.replaceFirst('#', '').trim();
    if (cleaned.length == 6) {
      final value = int.tryParse('FF$cleaned', radix: 16);
      if (value != null) return Color(value);
    }
    if (cleaned.length == 8) {
      final value = int.tryParse(cleaned, radix: 16);
      if (value != null) return Color(value);
    }
    return AppColors.surface;
  }

  static IconData _iconFromName(String name) {
    switch (name) {
      case 'auto_awesome':
        return Icons.auto_awesome_outlined;
      case 'favorite':
        return Icons.favorite_outline_rounded;
      case 'mail':
        return Icons.mail_outline_rounded;
      case 'explore':
        return Icons.explore_outlined;
      case 'fire':
        return Icons.local_fire_department_outlined;
      case 'shuffle':
        return Icons.shuffle_rounded;
      default:
        return Icons.style_outlined;
    }
  }
}
