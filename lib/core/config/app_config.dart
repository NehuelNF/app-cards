/// Configuración base y valores por defecto de Entre Dos.
class AppConfig {
  const AppConfig._();

  /// Nombre provisional definido en la especificación UI/UX.
  static const String appName = 'Entre Dos';
  static const String brandWordmark = 'entre dos.';
  static const String tagline = 'Una pregunta. Mil conversaciones.';
  static const String appVersion = '1.0.0';

  /// Límite configurable de preguntas gratuitas (ajustable más adelante).
  static const int defaultFreeQuestionsLimit = 17;
}
