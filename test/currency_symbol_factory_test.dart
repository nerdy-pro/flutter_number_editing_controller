import 'material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  for (final (name, create) in [
    ('factory', NumberEditingTextController.currency),
    ('concrete', CurrencyEditingController.new),
  ]) {
    for (final locale in ['en', 'de']) {
      test('$name shows the custom symbol by default in $locale', () {
        final field = create(locale: locale, currencySymbol: 'ABC');
        addTearDown(field.dispose);
        field.number = 12;
        expect(field.text, locale == 'en' ? 'ABC12' : '12\u00a0ABC');
        expect(field.number, 12);
        field.text = '34';
        expect(field.text, locale == 'en' ? 'ABC34' : '34\u00a0ABC');
        expect(field.number, 34);
      });

      testWidgets('$name hides the symbol and spacing in $locale',
          (tester) async {
        final field = create(
          locale: locale,
          currencySymbol: 'ABC',
          showCurrencySymbol: false,
          value: 12,
        );
        addTearDown(field.dispose);
        expect(field.text, '12');
        expect(field.number, 12);
        await tester.pumpWidget(
          MaterialApp(home: Scaffold(body: TextField(controller: field))),
        );
        await tester.showKeyboard(find.byType(TextField));
        final caret = field.selection.extentOffset;
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: field.text.replaceRange(caret, caret, '3'),
            selection: TextSelection.collapsed(offset: caret + 1),
          ),
        );
        await tester.pump();
        expect(field.text, '123');
        expect(field.number, 123);
        expect(field.selection, const TextSelection.collapsed(offset: 3));
        expect(field.value.composing, TextRange.empty);
      });
    }
  }
}
