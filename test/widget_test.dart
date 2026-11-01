
import 'package:flutter_application_3/main.dart';
import 'package:flutter_application_3/providers/giveaway_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('app displays its main navigation', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [giveawayProvider.overrideWith((ref) async => [])],
        child: const GameApp(),
      ),
    );

    expect(find.text('Games'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
