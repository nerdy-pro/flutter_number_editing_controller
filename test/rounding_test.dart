import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  test('rounding carries into grouped digits without changing the amount', () {
    final decimal = NumberEditingTextController.decimal(
      locale: 'en',
      maximumFractionDigits: 2,
    );
    final usd = NumberEditingTextController.currency(
      locale: 'en',
      currencyName: 'USD',
    );
    addTearDown(decimal.dispose);
    addTearDown(usd.dispose);

    for (final (amount, expected) in [
      (9.999, '10'),
      (-9.999, '-10'),
      (999.999, '1,000'),
      (-999.999, '-1,000'),
    ]) {
      decimal.number = amount;
      usd.number = amount;
      expect(decimal.text, expected);
      expect(usd.text, '\$$expected');
      expect(decimal.number, amount);
      expect(usd.number, amount);
    }
  });
}
