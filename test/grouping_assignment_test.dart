import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/src/parsed_number_format.dart';

void main() {
  final integer =
      ParsedNumberFormat.integer(locale: 'en_IN', useLocaleGrouping: true);

  test('integer assignments cross thousand, lakh and crore boundaries', () {
    for (final (amount, expected) in [
      (999, '999'),
      (1000, '1,000'),
      (1001, '1,001'),
      (99999, '99,999'),
      (100000, '1,00,000'),
      (100001, '1,00,001'),
      (9999999, '99,99,999'),
      (10000000, '1,00,00,000'),
      (10000001, '1,00,00,001'),
    ]) {
      expect(integer.formatString(amount), expected);
      expect(integer.formatString(-amount), '-$expected');
    }
  });

  test('grouping keeps every digit of an exact integer', () {
    expect(integer.formatString(9007199254740991), '9,00,71,99,25,47,40,991');
    if (!kIsWeb) {
      // The next odd integer cannot round-trip through a double.
      final amount = int.parse('9007199254740993');
      expect(integer.formatString(amount), '9,00,71,99,25,47,40,993');
    }
  });

  test('rounding carries into the next group before inserting separators', () {
    final decimal = ParsedNumberFormat.decimal(
      locale: 'en_IN',
      maximumFractionDigits: 2,
      useLocaleGrouping: true,
    );
    expect(decimal.formatString(99999.999), '1,00,000');
    expect(decimal.formatString(-9999999.999), '-1,00,00,000');
  });

  test('custom separators leave the fractional part outside grouping', () {
    final decimal = ParsedNumberFormat.decimal(
      locale: 'en_IN',
      groupSeparator: '__',
      decimalSeparator: '·',
      useLocaleGrouping: true,
    );
    expect(decimal.formatString(-123456789.25), '-12__34__56__789·25');
  });

  for (final (locale, symbol, expected) in [
    ('en_IN', '₹', '₹-12,34,567.5'),
    ('bn', '৳', '-12,34,567.5৳'),
  ]) {
    test('$locale currency grouping is independent of symbol visibility', () {
      ParsedNumberFormat currency({required bool visible}) =>
          ParsedNumberFormat.currency(
            locale: locale,
            currencySymbol: symbol,
            showCurrencySymbol: visible,
            useLocaleGrouping: true,
          );

      expect(currency(visible: true).formatString(-1234567.5), expected);
      expect(currency(visible: false).formatString(-1234567.5), '-12,34,567.5');
    });
  }

  test('en_IN can still repeat groups of three', () {
    final standard =
        ParsedNumberFormat.integer(locale: 'en_IN', useLocaleGrouping: false);
    expect(standard.formatString(123456789), '123,456,789');
    expect(integer.formatString(123456789), '12,34,56,789');
  });

  test('assignment and paste place mixed-width groups at the same digits', () {
    final format = ParsedNumberFormat.integer(
      locale: 'en_IN',
      groupSeparator: '__',
      useLocaleGrouping: true,
    );
    final assigned = format.formatString(-12345678);
    expect(assigned, '-1__23__45__678');

    const paste = TextEditingValue(
      text: '-12345678',
      selection: TextSelection.collapsed(offset: 9),
    );
    final result = format.formatValue(paste, previous: TextEditingValue.empty);
    expect(result.value.text, assigned);
    expect(result.number, -12345678);
    expect(
      result.value.selection,
      TextSelection.collapsed(offset: assigned.length),
    );
    expect(result.value.composing, TextRange.empty);
  });
}
