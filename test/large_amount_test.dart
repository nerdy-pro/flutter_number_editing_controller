import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  // Adjacent doubles at 1e21 differ by 2^17. Their shortest decimal
  // representations are not necessarily the exact whole amounts.
  for (final (magnitude, digits) in [
    (1e21 - 131072, '999999999999999868928'),
    (1e21, '1000000000000000000000'),
    (1e21 + 131072, '1000000000000000131072'),
    (double.maxFinite, ((BigInt.one << 1024) - (BigInt.one << 971)).toString()),
  ]) {
    for (final sign in [1, -1]) {
      final amount = sign * magnitude;
      final expected = sign < 0 ? '-$digits' : digits;

      test('decimal assignment and reformat preserve $amount', () {
        final field = DecimalEditingController(
          locale: 'en',
          maximumFractionDigits: 6,
          groupSeparator: '',
        );
        addTearDown(field.dispose);
        field.number = amount;
        expect(field.text, expected);
        expect(field.number, amount);
        field.minimalFractionDigits = 2;
        expect(field.text, '$expected.00');
        expect(field.number, amount);
        field.locale = 'de';
        expect(field.text, '$expected,00');
        expect(field.number, amount);
      });

      test('integer assignment preserves $amount', () {
        final field = NumberEditingTextController.integer(
          locale: 'en',
          groupSeparator: '',
          value: amount,
        );
        addTearDown(field.dispose);
        expect(field.text, expected);
        expect(field.number, amount);
      });
    }
  }

  if (!kIsWeb) {
    test('the smallest native int retains its full magnitude', () {
      final minimum = int.parse('-9223372036854775808');
      final field = NumberEditingTextController.integer(
        locale: 'en',
        groupSeparator: '',
        value: minimum,
      );
      addTearDown(field.dispose);
      expect(field.text, '-9223372036854775808');
      expect(field.number, minimum);
      field.allowNegative = false;
      expect(field.text, '9223372036854775808');
      expect(field.number, -minimum.toDouble());
    });
  }

  test('large currency amounts keep grouping and affix placement', () {
    final field = NumberEditingTextController.currency(
      locale: 'en',
      currencyName: 'EUR',
      value: -1e21,
    );
    addTearDown(field.dispose);
    expect(field.text, '€-1,000,000,000,000,000,000,000');
    expect(field.number, -1e21);
    field.locale = 'de';
    expect(field.text, '-1.000.000.000.000.000.000.000\u00a0€');
    expect(field.number, -1e21);
    field.number = 1e21;
    expect(field.text, '1.000.000.000.000.000.000.000\u00a0€');
    expect(field.number, 1e21);
  });
}
