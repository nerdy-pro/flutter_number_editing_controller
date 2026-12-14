import 'material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  for (final locale in ['de', 'en']) {
    testWidgets('typing and backspacing around a $locale currency symbol',
        (tester) async {
      final controller = NumberEditingTextController.currency(
        locale: locale,
        currencyName: 'EUR',
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: TextField(controller: controller)),
        ),
      );
      await tester.showKeyboard(find.byType(TextField));

      // Use the returned caret for each edit, just as a keyboard would.
      Future<void> edit(String digit, int expected, {int trailing = 0}) async {
        final caret = controller.selection.extentOffset;
        final start = digit.isEmpty ? caret - 1 : caret;
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: controller.text.replaceRange(start, caret, digit),
            selection: TextSelection.collapsed(offset: start + digit.length),
          ),
        );
        await tester.pump();

        final text = locale == 'de' ? '$expected\u00a0€' : '€$expected';
        expect(controller.text, text);
        expect(controller.number, expected);
        final end = locale == 'de' ? text.indexOf('\u00a0') : text.length;
        expect(
          controller.selection,
          TextSelection.collapsed(offset: end - trailing),
        );
      }

      await edit('1', 1);
      await edit('2', 12);
      await edit('3', 123);
      await edit('', 12);
      controller.selection = TextSelection.collapsed(
        offset: controller.selection.extentOffset - 1,
      );
      await tester.pump();
      await edit('4', 142, trailing: 1);
      await edit('', 12, trailing: 1);
    });
  }
}
