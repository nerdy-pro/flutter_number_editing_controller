import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  void checkEdits(
    String description,
    NumberEditingTextController Function() create,
    num amount,
    String expected,
  ) {
    test('$description assignment', () {
      final field = create();
      addTearDown(field.dispose);
      field.number = amount;
      expect(field.text, expected);
      expect(field.number, amount);
    });

    test('$description paste', () {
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

  for (final (kind, create, amount, expected) in [
    (
      'integer',
      () => NumberEditingTextController.integer(locale: 'en_IN'),
      123456789,
      '12,34,56,789',
    ),
    (
      'decimal',
      () => NumberEditingTextController.decimal(locale: 'en_IN'),
      -123456789.25,
      '-12,34,56,789.25',
    ),
    (
      'currency',
      () => NumberEditingTextController.currency(
            locale: 'en_IN',
            currencySymbol: '₹',
          ),
      -123456789.25,
      '₹-12,34,56,789.25',
    ),
  ]) {
    checkEdits('$kind default grouping', create, amount, expected);
  }

  for (final enabled in [false, true]) {
    final digits = enabled ? '12,34,567' : '1,234,567';
    for (final (kind, create, amount, expected) in [
      (
        'integer',
        () => NumberEditingTextController.integer(
              locale: 'en_IN',
              useLocaleGrouping: enabled,
            ),
        1234567,
        digits,
      ),
      (
        'decimal',
        () => NumberEditingTextController.decimal(
              locale: 'en_IN',
              useLocaleGrouping: enabled,
            ),
        -1234567.5,
        '-$digits.5',
      ),
      (
        'currency',
        () => NumberEditingTextController.currency(
              locale: 'en_IN',
              currencySymbol: '₹',
              useLocaleGrouping: enabled,
            ),
        -1234567.5,
        '₹-$digits.5',
      ),
    ]) {
      checkEdits('$kind useLocaleGrouping=$enabled', create, amount, expected);
    }
  }

  test('integer grouping survives disabling and restoring separators', () {
    final field = IntegerEditingController(
      locale: 'en_IN',
      useLocaleGrouping: true,
      value: 123456789,
    );
    addTearDown(field.dispose);
    for (final (separator, text) in [
      ('__', '12__34__56__789'),
      ('', '123456789'),
      (null, '12,34,56,789'),
    ]) {
      field.groupSeparator = separator;
      expect(field.text, text);
      expect(field.number, 123456789);
    }
  });

  test('decimal grouping follows locale and fraction limit changes', () {
    final field = DecimalEditingController(
      locale: 'en_IN',
      useLocaleGrouping: true,
      value: 99999.999,
    );
    addTearDown(field.dispose);
    field.maximumFractionDigits = 2;
    expect(field.text, '1,00,000');
    expect(field.number, 99999.999);
    for (final (locale, text) in [
      ('en_US', '100,000'),
      ('de', '100.000'),
      ('en_IN', '1,00,000'),
    ]) {
      field.locale = locale;
      expect(field.text, text);
      expect(field.number, 99999.999);
    }
    field.groupSeparator = '.';
    expect(field.text, '100000');
    expect(field.number, 99999.999);
    field.decimalSeparator = ',';
    expect(field.text, '1.00.000');
    expect(field.number, 99999.999);
  });

  test('currency grouping survives symbol and currency precision changes', () {
    final field = CurrencyEditingController(
      locale: 'en_IN',
      currencyName: 'KWD',
      currencySymbol: 'X',
      showCurrencySymbol: false,
      useCurrencyFractionDigits: true,
      useLocaleGrouping: true,
      value: 1234567.125,
    );
    addTearDown(field.dispose);
    expect(field.text, '12,34,567.125');
    expect(field.number, 1234567.125);
    field.showCurrencySymbol = true;
    expect(field.text, 'X12,34,567.125');
    expect(field.number, 1234567.125);
    field.currencyName = 'JPY';
    expect(field.text, 'X12,34,567');
    expect(field.number, 1234567.125);
  });

  test('uniform grouping preserves a rounding carry across locale changes', () {
    final field = NumberEditingTextController.decimal(
      locale: 'en_IN',
      maximumFractionDigits: 2,
      useLocaleGrouping: false,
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

  test('locale changes preserve the amount and locale grouping', () {
    final field = NumberEditingTextController.decimal(
      locale: 'en_IN',
      value: -123456789.25,
    );
    addTearDown(field.dispose);
    for (final (locale, expected) in [
      ('en_US', '-123,456,789.25'),
      ('de', '-123.456.789,25'),
      ('en_IN', '-12,34,56,789.25'),
    ]) {
      field.locale = locale;
      expect(field.text, expected);
      expect(field.number, -123456789.25);
    }

    field.groupSeparator = '__';
    expect(field.text, '-12__34__56__789.25');
    expect(field.number, -123456789.25);
  });
}
