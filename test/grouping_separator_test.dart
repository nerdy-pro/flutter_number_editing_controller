import 'material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  for (final separator in ['__', '💠', ',', '']) {
    test('grouping "$separator" preserves a pasted negative decimal', () {
      final field = NumberEditingTextController.decimal(
        locale: 'en',
        groupSeparator: separator,
      );
      addTearDown(field.dispose);
      final grouped = '-1${separator}234${separator}567.25';
      field.value = TextEditingValue(
        text: grouped,
        selection: TextSelection.collapsed(offset: grouped.length),
      );
      expect(field.number, -1234567.25);
      expect(field.text, grouped);
      expect(field.selection, TextSelection.collapsed(offset: grouped.length));
      expect(field.value.composing, TextRange.empty);
    });
  }

  test('assignment and a subsequent edit preserve both groups', () {
    final field = NumberEditingTextController.integer(
      locale: 'en',
      groupSeparator: '__',
    );
    addTearDown(field.dispose);
    field.number = 1234567;
    expect(field.text, '1__234__567');
    expect(field.number, 1234567);
    field.selection = const TextSelection.collapsed(offset: 4);
    field.value = field.value.replaced(field.selection, '9');
    expect(field.text, '12__934__567');
    expect(field.number, 12934567);
    expect(field.selection, const TextSelection.collapsed(offset: 5));
    expect(field.value.composing, TextRange.empty);
  });

  test('deleting a group keeps the following digits or fraction', () {
    final field = NumberEditingTextController.decimal(
      locale: 'en',
      groupSeparator: '__',
    );
    addTearDown(field.dispose);
    for (final (amount, text, number, caret) in [
      (1234567, '1__567', 1567, 3),
      (1234.5, '1.5', 1.5, 1),
    ]) {
      field.number = amount;
      field.selection = const TextSelection(baseOffset: 3, extentOffset: 6);
      field.value = field.value.replaced(field.selection, '');
      expect(field.text, text);
      expect(field.number, number);
      expect(field.selection.extentOffset, caret);
    }
  });

  test('editing inside a grouping symbol preserves surrounding digits', () {
    final field = NumberEditingTextController.integer(
      locale: 'en',
      groupSeparator: '__',
      value: 1234,
    );
    addTearDown(field.dispose);
    field.selection = const TextSelection.collapsed(offset: 3);
    field.value = field.value.replaced(const TextRange(start: 2, end: 3), '');
    expect(field.text, '1__234');
    expect(field.number, 1234);
    field.selection = const TextSelection.collapsed(offset: 2);
    field.value = field.value.replaced(field.selection, '9');
    expect(field.text, '19__234');
    expect(field.number, 19234);
    expect(field.selection, const TextSelection.collapsed(offset: 4));
  });

  testWidgets('typing and backspacing across a grouping boundary',
      (tester) async {
    final field = NumberEditingTextController.integer(
      locale: 'en',
      groupSeparator: '__',
    );
    addTearDown(field.dispose);
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: TextField(controller: field))),
    );
    await tester.showKeyboard(find.byType(TextField));

    Future<void> edit(String key, String text, int number, int offset) async {
      final caret = field.selection.extentOffset;
      final start = key.isEmpty ? caret - 1 : caret;
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: field.text.replaceRange(start, caret, key),
          selection: TextSelection.collapsed(offset: start + key.length),
        ),
      );
      await tester.pump();
      expect(field.text, text);
      expect(field.number, number);
      expect(field.selection, TextSelection.collapsed(offset: offset));
      expect(field.value.composing, TextRange.empty);
    }

    await edit('1', '1', 1, 1);
    await edit('2', '12', 12, 2);
    await edit('3', '123', 123, 3);
    await edit('4', '1__234', 1234, 6);
    await edit('5', '12__345', 12345, 7);
    await edit('', '1__234', 1234, 6);
    await edit('', '123', 123, 3);
    field.selection = const TextSelection.collapsed(offset: 1);
    await tester.pump();
    await edit('987', '198__723', 198723, 6);
    await edit('', '19__823', 19823, 5);
    field.selection = const TextSelection.collapsed(offset: 4);
    await tester.pump();
    await edit('', '19__823', 19823, 2);
    await edit('', '1__823', 1823, 3);
    await edit('', '1__823', 1823, 1);
    await edit('', '823', 823, 0);
  });
}
