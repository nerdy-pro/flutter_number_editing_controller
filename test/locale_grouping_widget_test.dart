import 'material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  for (final (kind, create, prefix, separator) in [
    (
      'integer',
      () => NumberEditingTextController.integer(
            locale: 'en_IN',
          ),
      '',
      ',',
    ),
    (
      'decimal',
      () => NumberEditingTextController.decimal(
            locale: 'en_IN',
            groupSeparator: '__',
          ),
      '',
      '__',
    ),
    (
      'currency',
      () => NumberEditingTextController.currency(
            locale: 'en_IN',
            currencySymbol: '₹',
          ),
      '₹',
      ',',
    ),
  ]) {
    testWidgets('$kind edits across a lakh boundary', (tester) async {
      final field = create();
      addTearDown(field.dispose);
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: TextField(controller: field))),
      );
      await tester.showKeyboard(find.byType(TextField));

      Future<void> edit(
        String key,
        String grouped,
        int amount, {
        int? caret,
      }) async {
        final selection = field.selection;
        final backspace = key.isEmpty && selection.isCollapsed;
        final start = selection.start - (backspace ? 1 : 0);
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: field.text.replaceRange(start, selection.end, key),
            selection: TextSelection.collapsed(offset: start + key.length),
          ),
        );
        await tester.pump();
        final text = prefix + grouped.replaceAll(',', separator);
        expect(field.text, text);
        expect(field.number, amount);
        expect(
          field.selection,
          TextSelection.collapsed(offset: caret ?? text.length),
        );
        expect(field.value.composing, TextRange.empty);
      }

      await edit('1', '1', 1);
      await edit('2', '12', 12);
      await edit('3', '123', 123);
      await edit('4', '1,234', 1234);
      await edit('5', '12,345', 12345);
      await edit('6', '1,23,456', 123456);
      await edit('', '12,345', 12345);
      await edit('6', '1,23,456', 123456);

      // Delete the two-digit group, then backspace across the separator.
      final left = prefix.length + 1;
      final right = left + separator.length;
      field.selection =
          TextSelection(baseOffset: right, extentOffset: right + 2);
      await tester.pump();
      await edit('', '1,456', 1456, caret: right);
      await edit('', '1,456', 1456, caret: left);
    });
  }
}
