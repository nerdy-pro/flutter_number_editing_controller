import 'material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  test('a pasted decimal override takes precedence over locale grouping', () {
    final field = NumberEditingTextController.decimal(
      locale: 'en',
      decimalSeparator: ',',
    );
    addTearDown(field.dispose);
    field.text = '42,99';
    expect(field.number, 42.99);
    expect(field.text, '42,99');
  });

  test('matching overrides suspend grouping until separators differ', () {
    final field = DecimalEditingController(
      locale: 'en',
      decimalSeparator: ':',
      groupSeparator: ':',
      value: 1234.5,
    );
    addTearDown(field.dispose);
    expect(field.text, '1234:5');
    expect(field.number, 1234.5);
    field.decimalSeparator = null;
    expect(field.text, '1:234.5');
    expect(field.number, 1234.5);
    field.groupSeparator = '.';
    expect(field.text, '1234.5');
    expect(field.number, 1234.5);
    field.groupSeparator = null;
    expect(field.text, '1,234.5');
    expect(field.number, 1234.5);
  });

  test('switching locales reevaluates currency grouping', () {
    final field = NumberEditingTextController.currency(
      locale: 'en',
      currencyName: 'EUR',
      groupSeparator: ',',
    );
    addTearDown(field.dispose);
    field.number = 1234.5;
    expect(field.text, '€1,234.5');
    expect(field.number, 1234.5);
    field.locale = 'de';
    expect(field.text, '1234,5\u00a0€');
    expect(field.number, 1234.5);
    field.text = '4321,25';
    expect(field.number, 4321.25);
    expect(field.text, '4321,25\u00a0€');
    field.locale = 'en';
    expect(field.text, '€4,321.25');
    expect(field.number, 4321.25);
  });

  test('grouping remains available when fractions are disabled', () {
    final field = DecimalEditingController(
      locale: 'en',
      maximumFractionDigits: 0,
      groupSeparator: '.',
      value: 1234,
    );
    addTearDown(field.dispose);
    expect(field.text, '1.234');
    expect(field.number, 1234);
    field.maximumFractionDigits = 2;
    expect(field.text, '1234');
    expect(field.number, 1234);
  });

  testWidgets('typing a decimal comma preserves fractional digits',
      (tester) async {
    final field = NumberEditingTextController.decimal(
      locale: 'en',
      decimalSeparator: ',',
    );
    addTearDown(field.dispose);
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: TextField(controller: field))),
    );
    await tester.showKeyboard(find.byType(TextField));

    Future<void> type(String digit, String text, num number) async {
      final caret = field.selection.extentOffset;
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: field.text.replaceRange(caret, caret, digit),
          selection: TextSelection.collapsed(offset: caret + 1),
        ),
      );
      await tester.pump();
      expect(field.text, text);
      expect(field.number, number);
      expect(field.selection, TextSelection.collapsed(offset: text.length));
      expect(field.value.composing, TextRange.empty);
    }

    await type('4', '4', 4);
    await type('2', '42', 42);
    await type(',', '42,', 42);
    await type('9', '42,9', 42.9);
    await type('9', '42,99', 42.99);
  });
}
