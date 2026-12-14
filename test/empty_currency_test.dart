import 'material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  for (final suffix in [false, true]) {
    testWidgets(
        'changing an empty currency with a ${suffix ? 'suffix' : 'prefix'}',
        (tester) async {
      final field = CurrencyEditingController(
        locale: suffix ? 'de' : 'en',
        currencyName: 'USD',
      );
      addTearDown(field.dispose);
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: TextField(controller: field))),
      );
      await tester.showKeyboard(find.byType(TextField));

      void check(String text, int? number, int offset) {
        expect(field.text, text);
        expect(field.number, number);
        expect(field.selection, TextSelection.collapsed(offset: offset));
        expect(field.value.composing, TextRange.empty);
      }

      Future<void> edit(String key) async {
        final caret = field.selection.extentOffset;
        final start = key.isEmpty ? caret - 1 : caret;
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: field.text.replaceRange(start, caret, key),
            selection: TextSelection.collapsed(offset: start + key.length),
          ),
        );
        await tester.pump();
      }

      await edit('1');
      check(suffix ? '1\u00a0\$' : r'$1', 1, suffix ? 1 : 2);
      await edit('');
      check(suffix ? '\u00a0\$' : r'$', null, suffix ? 0 : 1);
      field.currencyName = 'EUR';
      await tester.pump();
      check('', null, 0);
      await edit('4');
      check(suffix ? '4\u00a0€' : '€4', 4, suffix ? 1 : 2);

      await edit('');
      check(suffix ? '\u00a0€' : '€', null, suffix ? 0 : 1);
      field.showCurrencySymbol = false;
      await tester.pump();
      check('', null, 0);
      await edit('5');
      check('5', 5, 1);
      field.clear();
      field.showCurrencySymbol = true;
      await tester.pump();
      check('', null, 0);
      await edit('6');
      check(suffix ? '6\u00a0€' : '€6', 6, suffix ? 1 : 2);
    });
  }

  test('deleting the suffix space still leaves a removable symbol', () {
    final field = CurrencyEditingController(
      locale: 'de',
      currencySymbol: 'EUR',
      value: 1,
    );
    addTearDown(field.dispose);
    field.selection = const TextSelection(baseOffset: 0, extentOffset: 2);
    field.value = field.value.replaced(field.selection, '');
    expect(field.text, 'EUR');
    expect(field.number, isNull);
    field.currencySymbol = 'USD';
    expect(field.text, isEmpty);
    expect(field.number, isNull);
    expect(field.selection, const TextSelection.collapsed(offset: 0));
  });

  test('only a change in currency decoration clears a bare prefix', () {
    final field = CurrencyEditingController(locale: 'en', currencySymbol: 'X');
    addTearDown(field.dispose);
    field.text = 'X';
    field.allowNegative = false;
    expect(field.text, 'X');
    expect(field.number, isNull);
    field.locale = 'de';
    expect(field.text, isEmpty);
    expect(field.number, isNull);
    field.text = '4';
    expect(field.text, '4\u00a0X');
    expect(field.number, 4);
  });

  test('changing a custom symbol preserves invalid user input', () {
    final field =
        CurrencyEditingController(locale: 'en', currencySymbol: 'USD');
    addTearDown(field.dispose);
    field.text = 'abc';
    expect(field.text, 'USDabc');
    expect(field.number, isNull);
    field.currencySymbol = 'EUR';
    expect(field.text, endsWith('abc'));
    expect(field.number, isNull);
  });
}
