import 'package:app_cards/app.dart';
import 'package:app_cards/core/config/app_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('App renders initial HomeScreen smoke test', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: AppCardsApp(),
      ),
    );
    await tester.pump();

    expect(find.text(AppConfig.appName), findsOneWidget);
  });
}
