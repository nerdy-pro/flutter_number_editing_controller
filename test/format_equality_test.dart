import 'material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/src/parsed_number_format.dart';
import 'package:number_editing_controller/src/parts.dart';

void main() {
  const value = TextEditingValue(text: '0.00');
  final selected = value.copyWith(
    selection: const TextSelection(baseOffset: 0, extentOffset: 1),
  );

  void checkKeys<T extends Object>(T first, T equivalent, List<T> different) {
    expect(first, equivalent);
    expect(first.hashCode, equivalent.hashCode);
    final keys = {first, equivalent, ...different};
    expect(keys, hasLength(1 + different.length));
    for (final other in different) {
      expect(first, isNot(other));
    }
  }

  test('static parts compare the exact affix including spacing', () {
    checkKeys(StaticPart('USD'), StaticPart('USD'), [StaticPart('USD ')]);
  });

  test('decimal parts compare both limits and the separator', () {
    checkKeys(DecimalPart(0, 3, '.'), DecimalPart(0, 3, '.'), [
      DecimalPart(1, 3, '.'),
      DecimalPart(0, 2, '.'),
      DecimalPart(0, 3, ','),
    ]);
  });

  test('part results distinguish selection, offset and missing amounts', () {
    checkKeys(PartFormatResult(value, 4, 0), PartFormatResult(value, 4, 0), [
      PartFormatResult(selected, 4, 0),
      PartFormatResult(value, 3, 0),
      PartFormatResult(value, 4, null),
    ]);
  });

  test('format results distinguish selection, missing amounts and padding', () {
    checkKeys(FormatResult(value, 0), FormatResult(value, 0), [
      FormatResult(selected, 0),
      FormatResult(value, null),
      FormatResult(value, 0, padding: '00'),
    ]);
  });
}
