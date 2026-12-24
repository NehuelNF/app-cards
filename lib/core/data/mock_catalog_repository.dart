import 'package:material_ui/material_ui.dart';

import '../../features/categories/domain/category_model.dart';
import '../../features/deck/domain/question_model.dart';
import '../theme/app_colors.dart';

/// Repositorio local del catálogo de Entre Dos.
/// Los conteos de cada categoría provienen del catálogo real de preguntas.
class MockCatalogRepository {
  const MockCatalogRepository();

  List<CategoryModel> getCategories() {
    final all = getAllQuestions();
    int countFor(String categoryId) {
      if (categoryId == 'modo_mixto') return all.length;
      return all.where((q) => q.categoryId == categoryId).length;
    }

    return [
      CategoryModel(
        id: 'rompehielos',
        title: 'Rompehielos / Divertidas',
        subtitle: 'Rían juntos',
        icon: Icons.auto_awesome_outlined,
        color: AppColors.catIcebreaker,
        isPremium: false,
        questionCount: countFor('rompehielos'),
        order: 1,
      ),
      CategoryModel(
        id: 'conexion_profunda',
        title: 'Conexión profunda',
        subtitle: 'Más allá de todo',
        icon: Icons.favorite_outline_rounded,
        color: AppColors.catDeep,
        isPremium: false,
        questionCount: countFor('conexion_profunda'),
        order: 2,
      ),
      CategoryModel(
        id: 'romanticas',
        title: 'Románticas y recuerdos',
        subtitle: 'Revivir momentos',
        icon: Icons.mail_outline_rounded,
        color: AppColors.catRomantic,
        isPremium: false,
        questionCount: countFor('romanticas'),
        order: 3,
      ),
      CategoryModel(
        id: 'futuro_metas',
        title: 'Futuro y metas',
        subtitle: 'Soñar en grande',
        icon: Icons.explore_outlined,
        color: AppColors.catFuture,
        isPremium: true,
        questionCount: countFor('futuro_metas'),
        order: 4,
      ),
      CategoryModel(
        id: 'picantes',
        title: 'Picantes +18',
        subtitle: 'En confianza',
        icon: Icons.local_fire_department_outlined,
        color: AppColors.catSpicy,
        isPremium: true,
        isAdult: true,
        questionCount: countFor('picantes'),
        order: 5,
      ),
      CategoryModel(
        id: 'modo_mixto',
        title: 'Modo mixto',
        subtitle: 'Una sorpresa',
        icon: Icons.shuffle_rounded,
        color: AppColors.catMix,
        isPremium: true,
        questionCount: countFor('modo_mixto'),
        order: 6,
      ),
    ];
  }

  List<QuestionModel> getAllQuestions() {
    return const [
      // Rompehielos / Divertidas
      QuestionModel(
        id: 'q_romp_1',
        categoryId: 'rompehielos',
        text:
            'Si nuestra relación fuera una película, ¿qué título tendría y quién haría de nosotros?',
        isFree: true,
        order: 1,
      ),
      QuestionModel(
        id: 'q_romp_2',
        categoryId: 'rompehielos',
        text:
            '¿Cuál es la manía más rara mía que al principio te sorprendió pero ahora te da ternura?',
        isFree: true,
        order: 2,
      ),
      QuestionModel(
        id: 'q_romp_3',
        categoryId: 'rompehielos',
        text:
            'Si pudiéramos teletransportarnos ahora mismo a cualquier lugar a cenar, ¿a dónde me llevarías?',
        isFree: true,
        order: 3,
      ),
      QuestionModel(
        id: 'q_romp_4',
        categoryId: 'rompehielos',
        text:
            '¿Qué superpoder inútil pero divertido te gustaría que tuviéramos como pareja?',
        isFree: true,
        order: 4,
      ),
      QuestionModel(
        id: 'q_romp_5',
        categoryId: 'rompehielos',
        text:
            '¿Cuál fue el momento más gracioso que hemos vivido juntos hasta hoy?',
        isFree: true,
        order: 5,
      ),
      QuestionModel(
        id: 'q_romp_6',
        categoryId: 'rompehielos',
        text:
            'Si ganáramos un viaje sorpresa mañana con solo una mochila, ¿qué tres cosas llevarías sin dudarlo?',
        isFree: true,
        order: 6,
      ),

      // Conexión profunda
      QuestionModel(
        id: 'q_prof_1',
        categoryId: 'conexion_profunda',
        text:
            '¿Qué es algo que siempre has querido decirme, pero nunca encontraste el momento?',
        isFree: true,
        order: 1,
      ),
      QuestionModel(
        id: 'q_prof_2',
        categoryId: 'conexion_profunda',
        text:
            '¿En qué momento reciente te sentiste realmente escuchado y apoyado por mí?',
        isFree: true,
        order: 2,
      ),
      QuestionModel(
        id: 'q_prof_3',
        categoryId: 'conexion_profunda',
        text:
            '¿Qué gesto pequeño en nuestro día a día hace que te sientas más querido?',
        isFree: true,
        order: 3,
      ),
      QuestionModel(
        id: 'q_prof_4',
        categoryId: 'conexion_profunda',
        text:
            '¿Qué aprendizaje importante sobre el amor te dejó nuestra historia hasta ahora?',
        isFree: true,
        order: 4,
      ),
      QuestionModel(
        id: 'q_prof_5',
        categoryId: 'conexion_profunda',
        text:
            'Cuando tienes un día difícil, ¿prefieres silencio y compañía, un abrazo largo o pensar soluciones juntos?',
        isFree: true,
        order: 5,
      ),
      QuestionModel(
        id: 'q_prof_6',
        categoryId: 'conexion_profunda',
        text: '¿Cuál es el valor que sientes que más nos sostiene como equipo?',
        isFree: true,
        order: 6,
      ),

      // Románticas y recuerdos
      QuestionModel(
        id: 'q_rom_1',
        categoryId: 'romanticas',
        text:
            '¿Cuál fue el instante exacto en que pensaste «quiero seguir conociendo a esta persona»?',
        isFree: true,
        order: 1,
      ),
      QuestionModel(
        id: 'q_rom_2',
        categoryId: 'romanticas',
        text:
            '¿Qué recuerdo nuestro guardarías para revivirlo siempre que quieras?',
        isFree: true,
        order: 2,
      ),
      QuestionModel(
        id: 'q_rom_3',
        categoryId: 'romanticas',
        text: '¿Qué canción te lleva inmediatamente a nosotros y por qué?',
        isFree: true,
        order: 3,
      ),
      QuestionModel(
        id: 'q_rom_4',
        categoryId: 'romanticas',
        text:
            '¿Cómo sería nuestra cita nocturna ideal de principio a fin, sin relojes ni pantallas?',
        isFree: true,
        order: 4,
      ),
      QuestionModel(
        id: 'q_rom_5',
        categoryId: 'romanticas',
        text:
            '¿Qué detalle mío te sigue sacando una sonrisa aunque haya pasado mucho tiempo?',
        isFree: true,
        order: 5,
      ),
      QuestionModel(
        id: 'q_rom_6',
        categoryId: 'romanticas',
        text:
            'Si escribieras una nota para que la leamos dentro de cinco años, ¿qué frase no podría faltar?',
        isFree: true,
        order: 6,
      ),

      // Futuro y metas (Premium)
      QuestionModel(
        id: 'q_fut_1',
        categoryId: 'futuro_metas',
        text:
            '¿Cómo imaginas un domingo tranquilo en nuestra casa dentro de tres años?',
        isFree: false,
        order: 1,
      ),
      QuestionModel(
        id: 'q_fut_2',
        categoryId: 'futuro_metas',
        text:
            '¿Qué destino soñado pondrías primero en nuestra lista de próximos viajes?',
        isFree: false,
        order: 2,
      ),
      QuestionModel(
        id: 'q_fut_3',
        categoryId: 'futuro_metas',
        text:
            '¿Qué ritual o tradición propia te gustaría que mantuviéramos cada año?',
        isFree: false,
        order: 3,
      ),
      QuestionModel(
        id: 'q_fut_4',
        categoryId: 'futuro_metas',
        text:
            '¿Qué proyecto personal tuyo te haría ilusión celebrar conmigo cuando se cumpla?',
        isFree: false,
        order: 4,
      ),

      // Picantes +18 (Premium)
      QuestionModel(
        id: 'q_pic_1',
        categoryId: 'picantes',
        text: '¿Cuál es el gesto mío que más te atrae sin que yo me dé cuenta?',
        isFree: false,
        order: 1,
      ),
      QuestionModel(
        id: 'q_pic_2',
        categoryId: 'picantes',
        text:
            '¿Qué plan o escenario atrevido te gustaría que probáramos en nuestra próxima escapada?',
        isFree: false,
        order: 2,
      ),
      QuestionModel(
        id: 'q_pic_3',
        categoryId: 'picantes',
        text:
            '¿Cuál fue un momento íntimo nuestro que todavía recuerdas con lujo de detalles?',
        isFree: false,
        order: 3,
      ),
      QuestionModel(
        id: 'q_pic_4',
        categoryId: 'picantes',
        text:
            '¿Qué te gustaría que me atreviera a hacer más seguido cuando estamos a solas?',
        isFree: false,
        order: 4,
      ),
    ];
  }

  List<QuestionModel> getQuestionsForCategory(String categoryId) {
    final all = getAllQuestions();
    if (categoryId == 'modo_mixto') {
      return all;
    }
    return all.where((q) => q.categoryId == categoryId).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }
}
