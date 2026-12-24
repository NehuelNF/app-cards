/// Configuración base y valores por defecto de la aplicación.
///
/// En Fase 3/4, valores como [defaultFreeQuestionsLimit] se leerán
/// dinámicamente desde Cloud Firestore (`config/app`).
class AppConfig {
  const AppConfig._();

  /// Nombre provisional de la app (se definirá el definitivo en Fase 5).
  static const String appName = 'App Cards';

  /// Límite tentativo por defecto de preguntas gratuitas.
  static const int defaultFreeQuestionsLimit = 17;
}
