import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller_example/main.dart' as app;
import 'package:number_editing_controller_example/material.dart';
import 'package:number_editing_controller_example/variants/currency_input.dart';
import 'package:number_editing_controller_example/variants/integer_input.dart';

void main() {
  testWidgets('the regular example opens on Currency', (tester) async {
    await tester.pumpWidget(const app.MyApp());
    expect(find.byType(CurrencyInput), findsOneWidget);
    expect(find.byType(IntegerInput), findsNothing);
  });

  testWidgets('the entry point uses the configured build mode', (tester) async {
    app.main();
    await tester.pumpAndSettle();
    const playground = bool.fromEnvironment('PLAYGROUND');
    expect(
      playground ? find.byType(IntegerInput) : find.byType(CurrencyInput),
      findsOneWidget,
    );
  });

  testWidgets('the playground shows the same amount in both grouping modes',
      (tester) async {
    await tester.pumpWidget(const app.MyApp(playground: true));

    final field = find.byType(TextField);
    String? displayedAmount() =>
        tester.widget<TextField>(field).controller?.text;
    Finder inCard(String text) =>
        find.descendant(of: find.byType(Card), matching: find.text(text));

    expect(find.byType(IntegerInput), findsOneWidget);
    expect(find.text('en_IN'), findsOneWidget);
    expect(displayedAmount(), '12,34,56,789');
    expect(inCard('12,34,56,789'), findsOneWidget);
    expect(inCard('123456789'), findsOneWidget);

    await tester.ensureVisible(find.text('Locale grouping'));
    await tester.tap(find.text('Locale grouping'));
    await tester.pumpAndSettle();
    expect(displayedAmount(), '123,456,789');
    expect(inCard('123,456,789'), findsOneWidget);
    expect(inCard('123456789'), findsOneWidget);
  });
}
