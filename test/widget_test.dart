import 'package:app_cards/app.dart';
import 'package:app_cards/core/config/app_config.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  /// Avanza la animación en pasos cortos (seguro incluso con animaciones activas).
  Future<void> pumpFrames(WidgetTester tester, {int totalMs = 500}) async {
    const stepMs = 50;
    final steps = (totalMs / stepMs).ceil();
    for (var i = 0; i < steps; i++) {
      await tester.pump(const Duration(milliseconds: stepMs));
    }
  }

  testWidgets(
      'Entre Dos flow: Splash -> Home -> Deck swipe/undo -> Favorites deck & End screen',
      (tester) async {
    setMobileViewport(tester);

    await tester.pumpWidget(
      const ProviderScope(
        child: AppCardsApp(),
      ),
    );

    // 4.1 Splash Screen
    expect(find.text(AppConfig.brandWordmark), findsOneWidget);
    expect(find.text(AppConfig.tagline), findsOneWidget);

    // Transición automática al Home
    await tester.pump(const Duration(milliseconds: 1050));
    await pumpFrames(tester, totalMs: 500);

    // 4.2 Home
    expect(find.text('Un momento para ustedes'), findsOneWidget);
    expect(find.text('¿De qué hablamos hoy?'), findsOneWidget);
    expect(find.text('Elijan una categoría'), findsOneWidget);
    expect(find.text('Rompehielos / Divertidas'), findsOneWidget);

    // Abrir categoría gratuita
    await tester.tap(find.text('Rompehielos / Divertidas'));
    await pumpFrames(tester, totalMs: 500);

    // 4.3 Mazo de preguntas
    expect(find.byType(CardSwiper), findsOneWidget);
    expect(find.text('Pregunta 1 de 6'), findsOneWidget);
    expect(find.text('Desliza cuando estén listos'), findsOneWidget);

    // Marcar favorita
    await tester.tap(find.byTooltip('Guardar favorita'));
    await pumpFrames(tester, totalMs: 900);

    // Siguiente pregunta
    await tester.tap(find.text('Siguiente'));
    await pumpFrames(tester, totalMs: 600);
    expect(find.text('Pregunta 2 de 6'), findsOneWidget);

    // Anterior (deshacer swipe)
    await tester.tap(find.byTooltip('Anterior'));
    await pumpFrames(tester, totalMs: 600);
    expect(find.text('Pregunta 1 de 6'), findsOneWidget);

    // Volver al Home y entrar a Favoritas
    await tester.tap(find.byTooltip('Volver'));
    await pumpFrames(tester, totalMs: 500);

    await tester.tap(find.byTooltip('Favoritas'));
    await pumpFrames(tester, totalMs: 500);

    // 4.5 Favoritas
    expect(find.text('Jugar mis favoritas'), findsOneWidget);

    // Jugar mazo de favoritas y completar hasta 4.4 Fin de mazo
    await tester.tap(find.text('Jugar mis favoritas'));
    await pumpFrames(tester, totalMs: 500);
    expect(find.text('Finalizar mazo'), findsOneWidget);

    await tester.tap(find.text('Finalizar mazo'));
    await pumpFrames(tester, totalMs: 600);
    expect(find.text('¡Qué lindo momento compartido!'), findsOneWidget);
    expect(find.text('Mezclar y volver a jugar'), findsOneWidget);
  });

  testWidgets('Locked category opens contextual Paywall and Settings toggles work',
      (tester) async {
    setMobileViewport(tester);

    await tester.pumpWidget(
      const ProviderScope(
        child: AppCardsApp(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 1050));
    await pumpFrames(tester, totalMs: 500);

    // 4.7 Ajustes
    await tester.tap(find.byTooltip('Ajustes'));
    await pumpFrames(tester, totalMs: 500);
    expect(find.text('Efectos de sonido'), findsOneWidget);
    expect(find.text('Modo lectura tranquila'), findsOneWidget);
    expect(find.text('Modo mesa'), findsOneWidget);

    await tester.tap(find.byType(Switch).first);
    await pumpFrames(tester, totalMs: 250);
    await tester.tap(find.byTooltip('Volver'));
    await pumpFrames(tester, totalMs: 500);

    // 4.6 Paywall contextual desde categoría bloqueada
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -350));
    await pumpFrames(tester, totalMs: 400);

    await tester.tap(find.text('Picantes +18'));
    await pumpFrames(tester, totalMs: 500);

    expect(
      find.text('Desbloqueen Picantes +18 y sigan descubriéndose'),
      findsOneWidget,
    );
    expect(find.text('Desbloquear Premium'), findsOneWidget);
  });
}
