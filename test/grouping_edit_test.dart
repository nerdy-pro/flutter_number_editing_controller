import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/src/parsed_number_format.dart';

void main() {
  test('inserting a leading digit moves the caret past the new group', () {
    final format =
        ParsedNumberFormat.integer(locale: 'en_IN', useLocaleGrouping: true);
    const before = TextEditingValue(
      text: '23,456',
      selection: TextSelection.collapsed(offset: 0),
    );
    final result = format.formatValue(
      before.replaced(before.selection, '1'),
      previous: before,
    );
    expect(result.value.text, '1,23,456');
    expect(result.number, 123456);
    expect(result.value.selection, const TextSelection.collapsed(offset: 2));
    expect(result.value.composing, TextRange.empty);
  });

  test('currency grouping shifts ranges and keeps the caret before the suffix',
      () {
    final format = ParsedNumberFormat.currency(
      locale: 'bn',
      currencySymbol: '৳',
      useLocaleGrouping: true,
    );
    const paste = TextEditingValue(
      text: '123456৳',
      selection: TextSelection(baseOffset: 7, extentOffset: 2),
      composing: TextRange(start: 2, end: 5),
    );
    final result = format.formatValue(paste, previous: TextEditingValue.empty);
    expect(result.value.text, '1,23,456৳');
    expect(result.number, 123456);
    expect(
      result.value.selection,
      const TextSelection(baseOffset: 9, extentOffset: 3),
    );
    expect(result.value.composing, const TextRange(start: 3, end: 7));

    final collapsed = format.formatValue(
      paste.copyWith(selection: const TextSelection.collapsed(offset: 7)),
      previous: TextEditingValue.empty,
    );
    expect(collapsed.value.text, result.value.text);
    expect(collapsed.number, 123456);
    expect(collapsed.value.selection, const TextSelection.collapsed(offset: 8));
    expect(collapsed.value.composing, result.value.composing);
  });

  for (final separator in [',', '__', '']) {
    test('typing and backspacing with group separator "$separator"', () {
      final format = ParsedNumberFormat.integer(
        locale: 'en_IN',
        groupSeparator: separator,
        useLocaleGrouping: true,
      );
      var value = const TextEditingValue(
        selection: TextSelection.collapsed(offset: 0),
      );

      void edit(String key, String grouped, int amount) {
        final end = value.selection.extentOffset;
        final start = key.isEmpty ? end - 1 : end;
        final next = TextEditingValue(
          text: value.text.replaceRange(start, end, key),
          selection: TextSelection.collapsed(offset: start + key.length),
        );
        final result = format.formatValue(next, previous: value);
        value = result.value;
        final expected = grouped.replaceAll(',', separator);
        expect(value.text, expected);
        expect(result.number, amount);
        expect(
          value.selection,
          TextSelection.collapsed(offset: expected.length),
        );
        expect(value.composing, TextRange.empty);
      }

      edit('1', '1', 1);
      edit('2', '12', 12);
      edit('3', '123', 123);
      edit('4', '1,234', 1234);
      edit('5', '12,345', 12345);
      edit('6', '1,23,456', 123456);
      edit('7', '12,34,567', 1234567);
      edit('', '1,23,456', 123456);
      edit('', '12,345', 12345);
      edit('', '1,234', 1234);
      edit('', '123', 123);
    });
  }

  test('middle insertion and replacement across a secondary separator', () {
    final format =
        ParsedNumberFormat.integer(locale: 'en_IN', useLocaleGrouping: true);
    const before = TextEditingValue(
      text: '1,23,456',
      selection: TextSelection.collapsed(offset: 3),
    );
    final inserted = format.formatValue(
      before.replaced(before.selection, '9'),
      previous: before,
    );
    expect(inserted.number, 1293456);
    expect(inserted.value.text, '12,93,456');
    expect(inserted.value.selection, const TextSelection.collapsed(offset: 4));
    expect(inserted.value.composing, TextRange.empty);

    final selected = inserted.value.copyWith(
      selection: const TextSelection(baseOffset: 1, extentOffset: 4),
    );
    final replaced = format.formatValue(
      const TextEditingValue(
        text: '173,456',
        selection: TextSelection.collapsed(offset: 2),
      ),
      previous: selected,
    );
    expect(replaced.number, 173456);
    expect(replaced.value.text, '1,73,456');
    expect(replaced.value.selection, const TextSelection.collapsed(offset: 3));
    expect(replaced.value.composing, TextRange.empty);
  });

  test('signed paste leaves the caret before generated padding and clears', () {
    final format = ParsedNumberFormat.decimal(
      locale: 'en_IN',
      minimalFractionDigits: 2,
      useLocaleGrouping: true,
    );
    final pasted = format.formatValue(
      const TextEditingValue(
        text: '-123456.5',
        selection: TextSelection.collapsed(offset: 9),
      ),
      previous: TextEditingValue.empty,
    );
    expect(pasted.number, -123456.5);
    expect(pasted.value.text, '-1,23,456.50');
    expect(pasted.value.selection, const TextSelection.collapsed(offset: 11));
    expect(pasted.value.composing, TextRange.empty);
    expect(pasted.padding, '0');

    const empty =
        TextEditingValue(selection: TextSelection.collapsed(offset: 0));
    final cleared = format.formatValue(empty, previous: pasted.value);
    expect(cleared.number, isNull);
    expect(cleared.value, empty);
    expect(cleared.padding, isEmpty);
  });
}
