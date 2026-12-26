/// Configuración base y valores por defecto de Entre Dos.
class AppConfig {
  const AppConfig._();

  /// Nombre provisional definido en la especificación UI/UX.
  static const String appName = 'Entre Dos';
  static const String brandWordmark = 'entre dos.';
  static const String tagline = 'Una pregunta. Mil conversaciones.';
  static const String appVersion = '1.0.0';

  /// Límite configurable de preguntas gratuitas (se lee desde Firestore `config/app`).
  static const int defaultFreeQuestionsLimit = 17;

  /// Identificador del entitlement en RevenueCat para desbloquear todo el catálogo.
  static const String premiumEntitlementId = 'premium';

  /// API Key pública de RevenueCat para Android (inyectada vía --dart-define).
  /// Ejemplo: flutter run --dart-define=REVENUECAT_ANDROID_API_KEY=goog_xxxx
  static const String revenueCatAndroidApiKey = String.fromEnvironment(
    'REVENUECAT_ANDROID_API_KEY',
  );

  static bool get hasRevenueCatAndroidKey =>
      revenueCatAndroidApiKey.trim().isNotEmpty;
}
