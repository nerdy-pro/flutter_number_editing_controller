import 'material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  test('a decimal mark matching the locale group separator can be deleted', () {
    final field = NumberEditingTextController.decimal(
      locale: 'en_IN',
      decimalSeparator: ',',
      value: 1234.5,
    );
    addTearDown(field.dispose);
    expect(field.text, '1234,5');
    field.selection = const TextSelection.collapsed(offset: 5);
    field.value = field.value.replaced(const TextRange(start: 4, end: 5), '');
    expect(field.text, '12345');
    expect(field.number, 12345);
    expect(field.selection, const TextSelection.collapsed(offset: 4));
    expect(field.value.composing, TextRange.empty);
  });

  for (final separator in [null, '_']) {
    final symbol = separator ?? ',';
    testWidgets('backspace crosses "$symbol" without losing adjacent digits',
        (tester) async {
      final field = NumberEditingTextController.integer(
        locale: 'en_IN',
        groupSeparator: separator,
        useLocaleGrouping: false,
        value: 1234567,
      );
      addTearDown(field.dispose);
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: TextField(controller: field))),
      );
      await tester.showKeyboard(find.byType(TextField));

      Future<void> backspace(String text, int number, int offset) async {
        final selection = field.selection;
        final start = selection.start - (selection.isCollapsed ? 1 : 0);
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: field.text.replaceRange(start, selection.end, ''),
            selection: TextSelection.collapsed(offset: start),
          ),
        );
        await tester.pump();
        expect(field.text, text);
        expect(field.number, number);
        expect(field.selection, TextSelection.collapsed(offset: offset));
        expect(field.value.composing, TextRange.empty);
      }

      expect(field.text, '1${symbol}234${symbol}567');
      field.selection = const TextSelection(baseOffset: 2, extentOffset: 5);
      await tester.pump();
      await backspace('1${symbol}567', 1567, 2);
      await backspace('1${symbol}567', 1567, 1);
      await backspace('567', 567, 0);
    });
  }
}
