import 'material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  testWidgets('only a text change replaces the stored number', (tester) async {
    final controller = NumberEditingTextController.decimal(
      locale: 'en',
      maximumFractionDigits: 2,
      value: 3.1415,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TextField(controller: controller)),
      ),
    );
    expect(controller.text, '3.14');
    await tester.showKeyboard(find.byType(TextField));
    expect(controller.number, 3.1415);

    Future<void> update(TextEditingValue value) async {
      tester.testTextInput.updateEditingValue(value);
      await tester.pump();
      expect(controller.value, value);
      expect(controller.number, 3.1415);
    }

    await update(
      controller.value.copyWith(
        selection: const TextSelection.collapsed(offset: 2),
      ),
    );
    await update(
      controller.value.copyWith(
        selection: const TextSelection(baseOffset: 2, extentOffset: 4),
      ),
    );
    await update(
      controller.value.copyWith(composing: const TextRange(start: 2, end: 4)),
    );
    await update(controller.value.copyWith(composing: TextRange.empty));

    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '3.25',
        selection: TextSelection.collapsed(offset: 4),
      ),
    );
    await tester.pump();
    expect(controller.text, '3.25');
    expect(controller.number, 3.25);
  });

  testWidgets('focus keeps precision and the caret before the currency suffix',
      (tester) async {
    final controller = NumberEditingTextController.currency(
      locale: 'de',
      currencyName: 'EUR',
      value: 3.1415,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TextField(controller: controller)),
      ),
    );
    await tester.showKeyboard(find.byType(TextField));
    expect(controller.text, '3,14\u00a0€');
    expect(controller.selection, const TextSelection.collapsed(offset: 4));
    expect(controller.number, 3.1415);
  });
}
