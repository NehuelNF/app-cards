import 'package:app_cards/app.dart';
import 'package:app_cards/core/config/app_config.dart';
import 'package:app_cards/features/categories/presentation/widgets/category_card.dart';
import 'package:app_cards/features/deck/presentation/widgets/question_swipe_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    // Usar las fuentes reales para comprobar el espacio que ocupan los títulos.
    await (FontLoader(
      'DM Sans',
    )..addFont(rootBundle.load('assets/fonts/DMSans.ttf'))).load();
    await (FontLoader('Fraunces')
          ..addFont(rootBundle.load('assets/fonts/Fraunces.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Fraunces-Italic.ttf')))
        .load();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  void setViewport(WidgetTester tester, [Size size = const Size(412, 915)]) {
    tester.view.physicalSize = size;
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
      setViewport(tester);

      await tester.pumpWidget(const ProviderScope(child: AppCardsApp()));

      // 4.1 Splash Screen
      expect(find.text(AppConfig.brandWordmark), findsOneWidget);
      expect(find.text(AppConfig.tagline), findsOneWidget);

      // Transición automática al Home
      await tester.pump(const Duration(milliseconds: 1050));
      await pumpFrames(tester, totalMs: 500);

      // 4.2 Home
      expect(find.text('15 preguntas gratis'), findsOneWidget);
      expect(find.text('Mazo al azar'), findsOneWidget);
      expect(find.text('Elijan un mazo'), findsOneWidget);
      expect(find.text('Rompehielos'), findsOneWidget);

      // Abrir categoría gratuita
      await tester.tap(find.text('Rompehielos'));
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
    },
  );

  testWidgets(
    'Locked category opens contextual Paywall and Settings toggles work',
    (tester) async {
      setViewport(tester);

      await tester.pumpWidget(const ProviderScope(child: AppCardsApp()));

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
    },
  );

  Future<void> start(WidgetTester tester, Size size) async {
    setViewport(tester, size);
    await tester.pumpWidget(const ProviderScope(child: AppCardsApp()));
    await tester.pump(const Duration(milliseconds: 1050));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'La vista amplia muestra los seis mazos y el azar abre uno disponible',
    (tester) async {
      await start(tester, const Size(1280, 720));
      final cards = find.byType(CategoryCard);
      expect(cards.hitTestable(), findsNWidgets(6));
      expect(
        tester.getTopLeft(cards.first).dy,
        tester.getTopLeft(cards.last).dy,
      );
      await tester.tap(find.text('Mazo al azar'));
      await tester.pumpAndSettle();
      expect(find.text('Pregunta 1 de 6'), findsOneWidget);
      expect(find.byType(CardSwiper), findsOneWidget);
      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      expect(find.text('14 preguntas gratis'), findsOneWidget);
      await tester.tap(find.byTooltip('Favoritas'));
      await tester.pumpAndSettle();
      expect(find.text('Explorar mazos'), findsOneWidget);
      await tester.tap(find.byTooltip('Ajustes'));
      await tester.pumpAndSettle();
      expect(find.text('Plan gratuito'), findsOneWidget);
      await tester.tap(find.byTooltip('Inicio'));
      await tester.pumpAndSettle();
      expect(find.text('Mazo al azar'), findsOneWidget);
    },
  );

  testWidgets('En una pantalla pequeña se puede deslizar a ambos lados', (
    tester,
  ) async {
    await start(tester, const Size(320, 568));
    await tester.tap(find.byType(CategoryCard).first);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CardSwiper), const Offset(-180, 0));
    await tester.pumpAndSettle();
    expect(find.text('Pregunta 2 de 6'), findsOneWidget);
    await tester.drag(find.byType(CardSwiper), const Offset(180, 0));
    await tester.pumpAndSettle();
    expect(find.text('Pregunta 3 de 6'), findsOneWidget);
    await tester.tap(find.byTooltip('Anterior'));
    await tester.pumpAndSettle();
    expect(find.text('Pregunta 2 de 6'), findsOneWidget);
  });

  testWidgets(
    'Con texto grande y modos mesa y lectura tranquila se puede avanzar sin animaciones',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'settings_calm_reading_mode': true,
        'settings_table_mode': true,
      });
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await start(tester, const Size(360, 740));
      await tester.tap(find.byType(CategoryCard).first);
      await tester.pumpAndSettle();
      expect(find.byType(CardSwiper), findsNothing);
      final card = find.byType(QuestionSwipeCard);
      expect(tester.widget<QuestionSwipeCard>(card).tableMode, isTrue);
      expect(tester.widget<QuestionSwipeCard>(card).question.id, 'q_romp_1');
      await tester.tap(find.text('Siguiente'));
      await tester.pumpAndSettle();
      expect(tester.widget<QuestionSwipeCard>(card).question.id, 'q_romp_2');
    },
  );

  testWidgets(
    'Fase 4: Desbloquear Premium desde categoría +18 recupera flujo y abre el mazo',
    (tester) async {
      await start(tester, const Size(412, 915));

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -350));
      await tester.pumpAndSettle();

      // Tocar categoría bloqueada Picantes +18 -> abre Paywall contextual
      await tester.tap(find.text('Picantes +18'));
      await tester.pumpAndSettle();
      expect(
        find.text('Desbloqueen Picantes +18 y sigan descubriéndose'),
        findsOneWidget,
      );

      // Comprar en modo pruebas (Sandbox)
      await tester.ensureVisible(find.text('Desbloquear Premium'));
      await tester.tap(find.text('Desbloquear Premium'));
      await pumpFrames(tester, totalMs: 600);

      // Al volver desbloqueado, pide confirmación +18 automáticamente
      expect(find.text('Solo para mayores de 18'), findsOneWidget);
      await tester.tap(find.text('Sí, continuar'));
      await pumpFrames(tester, totalMs: 500);

      // Entra directo al mazo Picantes +18
      expect(find.text('Pregunta 1 de 4'), findsOneWidget);
      expect(find.byType(CardSwiper), findsOneWidget);

      // Volver, ir a Ajustes y comprobar estado Plan Premium + volver a gratuito
      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Ajustes'));
      await tester.pumpAndSettle();
      expect(find.text('Plan Premium'), findsOneWidget);

      await tester.ensureVisible(find.text('Volver a plan gratuito (pruebas)'));
      await tester.tap(find.text('Volver a plan gratuito (pruebas)'));
      await tester.pumpAndSettle();
      expect(find.text('Plan gratuito'), findsOneWidget);
    },
  );
}
