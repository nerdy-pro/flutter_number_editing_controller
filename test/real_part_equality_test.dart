import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';
import 'package:number_editing_controller/src/grouping.dart';
import 'package:number_editing_controller/src/parts.dart';

void main() {
  test('equivalent grouping and sign settings produce equal keys', () {
    final first = RealPart(WithGrouping(3, ','), true);
    final second = RealPart(WithGrouping(3, ','), true);
    expect(first, second);
    expect(first.hashCode, second.hashCode);
    expect(first, isNot(RealPart(WithGrouping(3, '.'), true)));
    expect(first, isNot(RealPart(NoGrouping(), true)));
  });

  test('a set distinguishes sign policies for the same grouping', () {
    final signed = RealPart(NoGrouping(), true);
    final unsigned = RealPart(NoGrouping(), false);
    expect(signed, isNot(unsigned));

    final keys = {signed, unsigned, RealPart(NoGrouping(), true)};
    expect(keys, hasLength(2));
    expect(keys.contains(RealPart(NoGrouping(), false)), isTrue);
    expect(keys.remove(RealPart(NoGrouping(), true)), isTrue);
    expect(keys.single, unsigned);
  });

  test('changing the sign policy changes how grouped input is parsed', () {
    final field = NumberEditingTextController.integer(locale: 'en');
    addTearDown(field.dispose);
    field.text = '-1,234';
    expect(field.text, '-1,234');
    expect(field.number, -1234);

    field.allowNegative = false;
    field.text = '-5,678';
    expect(field.text, '5,678');
    expect(field.number, 5678);

    field.allowNegative = true;
    field.text = '-5,678';
    expect(field.text, '-5,678');
    expect(field.number, -5678);
  });
}
