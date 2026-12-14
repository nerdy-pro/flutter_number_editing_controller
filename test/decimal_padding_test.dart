import 'material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  testWidgets('fraction padding stays outside typed and deleted digits',
      (tester) async {
    final controller = NumberEditingTextController.decimal(
      locale: 'en',
      minimalFractionDigits: 2,
      maximumFractionDigits: 4,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TextField(controller: controller)),
      ),
    );
    await tester.showKeyboard(find.byType(TextField));

    // An empty key simulates backspace at the caret left by the last edit.
    Future<void> edit(String key, String text, num? number, int offset) async {
      final caret = controller.selection.extentOffset;
      final start = key.isEmpty ? caret - 1 : caret;
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: controller.text.replaceRange(start, caret, key),
          selection: TextSelection.collapsed(offset: start + key.length),
        ),
      );
      await tester.pump();
      expect(controller.text, text);
      expect(controller.number, number);
      expect(controller.selection, TextSelection.collapsed(offset: offset));
    }

    await edit('1', '1.00', 1, 1);
    controller.selection = const TextSelection.collapsed(offset: 2);
    await tester.pump();
    await edit('', '1.00', 1, 1);
    controller.selection = const TextSelection.collapsed(offset: 2);
    await tester.pump();
    await edit('5', '1.50', 1.5, 3);
    await edit('', '1.00', 1, 2);
    await edit('', '1.00', 1, 1);
    await edit('2', '12.00', 12, 2);
    await edit('3', '123.00', 123, 3);
    await edit('', '12.00', 12, 2);
    await edit('', '1.00', 1, 1);
    await edit('', '', null, 0);

    await edit('3', '3.00', 3, 1);
    await edit('.', '3.00', 3, 2);
    await edit('0', '3.00', 3, 3);
    await edit('5', '3.05', 3.05, 4);
    await edit('', '3.00', 3, 3);
    await edit('', '3.00', 3, 2);
    await edit('5', '3.50', 3.5, 3);
    await edit('6', '3.56', 3.56, 4);
    await edit('7', '3.567', 3.567, 5);
    await edit('', '3.56', 3.56, 4);
    await edit('', '3.50', 3.5, 3);
    await edit('', '3.00', 3, 2);
    await edit('', '3.00', 3, 1);
    await edit('', '', null, 0);
    await edit('3', '3.00', 3, 1);
    await edit('.', '3.00', 3, 2);
    await edit('5', '3.50', 3.5, 3);
    controller.text = '10';
    expect(controller.number, 10);
  });
}
