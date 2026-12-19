import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

// Consumer callbacks can depend on the named options shared in 2.2.0.
typedef _ControllerBuilder = NumberEditingTextController Function({
  String? locale,
  num? value,
  String? groupSeparator,
  bool allowNegative,
});

class QuantityController extends IntegerEditingController {
  QuantityController() : super(locale: 'en');
}

// An independent implementer catches additions to the public interface.
class CustomController extends TextEditingController
    implements NumberEditingTextController {
  @override
  String? locale;

  @override
  String? groupSeparator;

  @override
  bool allowNegative = true;

  @override
  num? number;
}

void main() {
  test('factory and concrete tear-offs fit existing constructor callbacks', () {
    for (final create in <_ControllerBuilder>[
      NumberEditingTextController.integer,
      IntegerEditingController.new,
      NumberEditingTextController.decimal,
      DecimalEditingController.new,
      NumberEditingTextController.currency,
      CurrencyEditingController.new,
    ]) {
      final controller = create(
        locale: 'en_IN',
        value: -123456789,
        groupSeparator: '_',
        allowNegative: false,
      );
      addTearDown(controller.dispose);
      expect(controller.text, endsWith('12_34_56_789'));
      expect(controller.number, 123456789);
    }
  });

  test('consumer subclasses and implementations share the factory API', () {
    final controllers = <NumberEditingTextController>[
      QuantityController(),
      CustomController(),
      NumberEditingTextController.integer(locale: 'en'),
    ];
    for (final controller in controllers) {
      addTearDown(controller.dispose);
      controller.number = 1234;
      expect(controller.number, 1234);
    }
    expect(controllers.first.text, '1,234');
    expect(controllers.last, isA<IntegerEditingController>());
    expect(controllers.first.text, controllers.last.text);
  });
}
