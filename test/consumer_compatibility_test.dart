import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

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
