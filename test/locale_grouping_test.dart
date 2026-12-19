import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  for (final (kind, create, amount, expected) in [
    (
      'integer',
      () => NumberEditingTextController.integer(locale: 'en_IN'),
      123456789,
      '123,456,789',
    ),
    (
      'decimal',
      () => NumberEditingTextController.decimal(locale: 'en_IN'),
      -123456789.25,
      '-123,456,789.25',
    ),
    (
      'currency',
      () => NumberEditingTextController.currency(
            locale: 'en_IN',
            currencySymbol: '₹',
          ),
      -123456789.25,
      '₹-123,456,789.25',
    ),
  ]) {
    test('en_IN $kind assignment defaults to groups of three', () {
      final field = create();
      addTearDown(field.dispose);
      field.number = amount;
      expect(field.text, expected);
      expect(field.number, amount);
    });

    test('en_IN $kind paste defaults to groups of three', () {
      final field = create();
      addTearDown(field.dispose);
      final pasted = amount.toString();
      field.value = TextEditingValue(
        text: pasted,
        selection: TextSelection.collapsed(offset: pasted.length),
      );
      expect(field.text, expected);
      expect(field.number, amount);
      expect(field.selection, TextSelection.collapsed(offset: expected.length));
      expect(field.value.composing, TextRange.empty);
    });
  }

  test('a rounding carry preserves the assigned amount across locales', () {
    final field = NumberEditingTextController.decimal(
      locale: 'en_IN',
      maximumFractionDigits: 2,
    );
    addTearDown(field.dispose);
    field.number = 99999.999;
    expect(field.text, '100,000');
    expect(field.number, 99999.999);

    field.locale = 'de';
    expect(field.text, '100.000');
    expect(field.number, 99999.999);

    field.locale = 'en_IN';
    expect(field.text, '100,000');
    expect(field.number, 99999.999);
  });

  test('locale changes preserve the amount and default group size', () {
    final field = NumberEditingTextController.decimal(
      locale: 'en_IN',
      value: -123456789.25,
    );
    addTearDown(field.dispose);
    for (final (locale, expected) in [
      ('en_US', '-123,456,789.25'),
      ('de', '-123.456.789,25'),
      ('en_IN', '-123,456,789.25'),
    ]) {
      field.locale = locale;
      expect(field.text, expected);
      expect(field.number, -123456789.25);
    }

    field.groupSeparator = '__';
    expect(field.text, '-123__456__789.25');
    expect(field.number, -123456789.25);
  });
}
