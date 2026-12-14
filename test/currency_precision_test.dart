import 'material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  test('both constructors keep locale precision by default', () {
    final yen = NumberEditingTextController.currency(
      locale: 'en',
      currencyName: 'JPY',
      currencySymbol: '¥',
    );
    final dinar = CurrencyEditingController(
      locale: 'en',
      currencyName: 'KWD',
      currencySymbol: 'KD',
    );
    addTearDown(yen.dispose);
    addTearDown(dinar.dispose);
    yen.text = '1.23';
    expect(yen.text, '¥1.23');
    expect(yen.number, 1.23);
    dinar.text = '1.234';
    expect(dinar.text, 'KD1.23');
    expect(dinar.number, 1.23);
  });

  for (final (code, limit, rounded, pasted) in [
    ('JPY', 0, '2', '1'),
    ('USD', 2, '1.68', '1.23'),
    ('KWD', 3, '1.679', '1.234'),
  ]) {
    NumberEditingTextController create() =>
        NumberEditingTextController.currency(
          locale: 'en',
          currencyName: code,
          currencySymbol: 'X',
          useCurrencyFractionDigits: true,
        );

    test('$code rounds assigned values without changing stored precision', () {
      final field = create();
      addTearDown(field.dispose);
      field.number = 1.6789;
      expect(field.text, 'X$rounded');
      expect(field.number, 1.6789);
      field.number = -1.6789;
      expect(field.text, 'X-$rounded');
      expect(field.number, -1.6789);
    });

    test('$code truncates excess digits in a whole-string paste', () {
      final field = create();
      addTearDown(field.dispose);
      field.text = '1.2345';
      expect(field.text, 'X$pasted');
      expect(field.number, num.parse(pasted));
    });

    testWidgets('$code accepts $limit fractional digits while typing',
        (tester) async {
      final field = create();
      addTearDown(field.dispose);
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: TextField(controller: field))),
      );
      await tester.showKeyboard(find.byType(TextField));

      Future<void> edit(String key, String digits) async {
        final caret = field.selection.extentOffset;
        final start = key.isEmpty ? caret - 1 : caret;
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: field.text.replaceRange(start, caret, key),
            selection: TextSelection.collapsed(offset: start + key.length),
          ),
        );
        await tester.pump();
        expect(field.text, 'X$digits');
        expect(field.number, num.parse(digits));
        expect(
          field.selection,
          TextSelection.collapsed(offset: field.text.length),
        );
        expect(field.value.composing, TextRange.empty);
      }

      await edit('1', '1');
      await edit('.', '1.');
      await edit('2', limit == 0 ? '1.' : '1.2');
      await edit('3', limit == 0 ? '1.' : '1.23');
      final digits = limit == 0 ? '1.' : pasted;
      await edit('4', digits);
      await edit('5', digits);
      await edit('', digits.substring(0, digits.length - 1));
      if (limit == 0) {
        await edit('2', '12');

        // Inserting a decimal in the middle must keep later keystrokes
        // out of the whole part, even when existing digits are discarded.
        field.selection = const TextSelection.collapsed(offset: 2);
        await tester.pump();
        await edit('.', '1.');
        await edit('3', '1.');

        field.text = '2.34';
        expect(field.text, 'X2');
        expect(field.number, 2);
      }
    });
  }

  test('an omitted currency code tracks locale changes', () {
    final field = CurrencyEditingController(
      locale: 'ja',
      useCurrencyFractionDigits: true,
      showCurrencySymbol: false,
      value: -1.5,
    );
    addTearDown(field.dispose);
    expect(field.text, '-2');
    expect(field.number, -1.5);
    field.locale = 'en_US';
    expect(field.text, '-1.5');
    expect(field.number, -1.5);
    field.locale = 'ja_JP';
    expect(field.text, '-2');
    expect(field.number, -1.5);
  });

  test('JPY treats a shared separator as a decimal boundary', () {
    final field = NumberEditingTextController.currency(
      locale: 'en',
      currencyName: 'JPY',
      currencySymbol: '¥',
      groupSeparator: ',',
      decimalSeparator: ',',
      useCurrencyFractionDigits: true,
    );
    addTearDown(field.dispose);
    field.text = '42,99';
    expect(field.text, '¥42');
    expect(field.number, 42);
    field.number = 1234.5;
    expect(field.text, '¥1235');
    expect(field.number, 1234.5);
  });

  test('switching currency reformats the original amount, including carry', () {
    final field = CurrencyEditingController(
      locale: 'de',
      currencyName: 'KWD',
      currencySymbol: 'X',
      useCurrencyFractionDigits: true,
      value: 999.876,
    );
    addTearDown(field.dispose);
    expect(field.text, '999,876\u00a0X');
    expect(field.number, 999.876);
    field.currencyName = 'JPY';
    expect(field.text, '1.000\u00a0X');
    expect(field.number, 999.876);
    field.currencyName = 'USD';
    expect(field.text, '999,88\u00a0X');
    expect(field.number, 999.876);
    field.showCurrencySymbol = false;
    field.currencyName = 'KWD';
    expect(field.text, '999,876');
    expect(field.number, 999.876);
  });
}
