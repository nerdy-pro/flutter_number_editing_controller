import 'material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:intl/number_symbols_data.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

const _space = '\u00a0';

void main() {
  test('an omitted currency follows the active and explicit locales', () {
    Intl.withLocale('en_US', () {
      final field = CurrencyEditingController(value: 1234.56);
      addTearDown(field.dispose);

      void check(String locale) {
        final format = NumberFormat.simpleCurrency(locale: locale);
        expect(field.resolvedCurrencySymbol, format.currencySymbol);
        expect(field.text, format.format(1234.56));
        expect(field.number, 1234.56);
      }

      check('en_US');
      field.locale = 'de-de';
      check('de_DE');
      field.locale = null;
      check('en_US');
    });
  });

  // Pin the symbol so these expectations isolate locale pattern differences.
  for (final (locale, digits, positive, negative) in [
    ('nl', '123,25', '€${_space}123,25', '€$_space-123,25'),
    ('de_CH', '123.25', '€${_space}123.25', '€-123.25'),
    ('nb', '123,25', '123,25$_space€', '-123,25$_space€'),
    ('ps', '123\u066b25', '€123\u066b25', '(€123\u066b25)'),
  ]) {
    test('$locale disabled negatives use the positive currency pattern', () {
      final field = CurrencyEditingController(
        locale: locale,
        currencySymbol: '€',
        allowNegative: false,
      );
      addTearDown(field.dispose);
      field.text = negative;
      expect(field.text, positive);
      expect(field.number, 123.25);
      field.number = -123.25;
      expect(field.text, positive);
      expect(field.number, 123.25);
    });

    for (final visible in [true, false]) {
      CurrencyEditingController create() => CurrencyEditingController(
            locale: locale,
            currencySymbol: '€',
            showCurrencySymbol: visible,
          );

      for (final (amount, formatted) in [
        (123.25, visible ? positive : digits),
        (-123.25, visible ? negative : '-$digits'),
      ]) {
        test('$locale round trip for $amount with symbol visible = $visible',
            () {
          final assigned = create();
          addTearDown(assigned.dispose);
          assigned.number = amount;
          expect(assigned.text, formatted);
          expect(assigned.number, amount);

          // A fresh field must parse the text instead of retaining the assignment.
          final pasted = create();
          addTearDown(pasted.dispose);
          pasted.value = TextEditingValue(
            text: assigned.text,
            selection: TextSelection.collapsed(offset: assigned.text.length),
          );
          expect(pasted.number, amount);
          expect(pasted.text, formatted);
          final end = formatted.indexOf(digits) + digits.length;
          expect(pasted.selection, TextSelection.collapsed(offset: end));
          expect(pasted.value.composing, TextRange.empty);
        });
      }
    }
  }

  test('every two-part currency mask preserves grouped and fractional amounts',
      () {
    for (final entry in numberFormatSymbols.entries) {
      if (!entry.value.CURRENCY_PATTERN.contains(';')) {
        continue;
      }
      for (final visible in [true, false]) {
        CurrencyEditingController create() => CurrencyEditingController(
              locale: entry.key,
              currencySymbol: 'X',
              showCurrencySymbol: visible,
            );
        for (final amount in [-1234.56, -0.25, 1234.56, 0]) {
          final assigned = create()..number = amount;
          final pasted = create()..text = assigned.text;
          addTearDown(assigned.dispose);
          addTearDown(pasted.dispose);
          final reason = '${entry.key}, $amount, visible = $visible';
          expect(assigned.text, isNot(contains(';')), reason: reason);
          expect(assigned.text.contains('X'), visible, reason: reason);
          expect(pasted.text, assigned.text, reason: reason);
          expect(pasted.number, amount, reason: reason);
        }
      }
    }
  });

  testWidgets('backspacing through an accounting amount clears the sign',
      (tester) async {
    final field = CurrencyEditingController(locale: 'ps', currencySymbol: '€');
    addTearDown(field.dispose);
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: TextField(controller: field))),
    );
    await tester.showKeyboard(find.byType(TextField));

    Future<void> edit(String key, String text, num? number, int offset) async {
      final caret = field.selection.extentOffset;
      final start = key.isEmpty ? caret - 1 : caret;
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: field.text.replaceRange(start, caret, key),
          selection: TextSelection.collapsed(offset: start + key.length),
        ),
      );
      await tester.pump();
      expect(field.text, text);
      expect(field.number, number);
      expect(field.selection, TextSelection.collapsed(offset: offset));
      expect(field.value.composing, TextRange.empty);
    }

    await edit('-', '€-', 0, 2);
    await edit('1', '(€1)', -1, 3);
    await edit('', '€-', 0, 2);
    await edit('', '€', null, 1);
    await edit('', '', null, 0);
  });

  testWidgets('typing a negative amount before the Norwegian currency suffix',
      (tester) async {
    final field = NumberEditingTextController.currency(
      locale: 'nb',
      currencySymbol: 'kr',
    );
    addTearDown(field.dispose);
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: TextField(controller: field))),
    );
    await tester.showKeyboard(find.byType(TextField));

    Future<void> type(String key, String digits, num number) async {
      final caret = field.selection.extentOffset;
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: field.text.replaceRange(caret, caret, key),
          selection: TextSelection.collapsed(offset: caret + key.length),
        ),
      );
      await tester.pump();
      expect(field.text, '$digits${_space}kr');
      expect(field.number, number);
      expect(field.selection, TextSelection.collapsed(offset: digits.length));
      expect(field.value.composing, TextRange.empty);
    }

    await type('-', '-', 0);
    await type('1', '-1', -1);
    await type('2', '-12', -12);
    await type(',', '-12,', -12);
    await type('5', '-12,5', -12.5);
  });
}
