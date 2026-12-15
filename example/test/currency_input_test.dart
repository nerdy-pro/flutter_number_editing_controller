import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';
import 'package:number_editing_controller_example/material.dart';
import 'package:number_editing_controller_example/variants/currency_input.dart';

void main() {
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CurrencyInput())),
    );
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label).last;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> select(WidgetTester tester, String code) async {
    final dropdown = find.byType(DropdownButton<String>);
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tap(tester, code);
  }

  void check(WidgetTester tester, String text, num? number) {
    final field = tester.widget<TextField>(find.byType(TextField));
    final controller = field.controller! as NumberEditingTextController;
    expect(controller.text, text);
    expect(controller.number, number);
    final labels = tester
        .widgetList<Text>(
            find.descendant(of: find.byType(Card), matching: find.byType(Text)))
        .map((widget) => widget.data);
    expect(labels,
        ['Formatted', text.isEmpty ? '—' : text, 'Stored number', '$number']);
  }

  testWidgets('changing settings preserves the full assigned amount',
      (tester) async {
    await open(tester);
    check(tester, '', null);
    await tap(tester, 'Try 12.6789');
    check(tester, r'$12.68', 12.6789);
    await tap(tester, 'Show symbol');
    check(tester, '12.68', 12.6789);
    await select(tester, 'JPY');
    check(tester, '12.68', 12.6789);
    await tap(tester, 'Currency precision');
    check(tester, '13', 12.6789);
    await select(tester, 'KWD');
    check(tester, '12.679', 12.6789);
    await select(tester, 'USD');
    check(tester, '12.68', 12.6789);
    await tap(tester, 'Show symbol');
    check(tester, r'$12.68', 12.6789);
  });

  testWidgets('KWD edits discard extra digits and clearing resets the amount',
      (tester) async {
    await open(tester);
    await tap(tester, 'Show symbol');
    await tap(tester, 'Currency precision');
    await select(tester, 'KWD');
    final field = find.byType(TextField);
    await tester.showKeyboard(field);
    for (final key in '12.6789'.split('')) {
      final controller = tester.widget<TextField>(field).controller!;
      final caret = controller.selection.extentOffset;
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: controller.text.replaceRange(caret, caret, key),
          selection: TextSelection.collapsed(offset: caret + 1),
        ),
      );
      await tester.pump();
      expect(controller.selection,
          TextSelection.collapsed(offset: controller.text.length));
      expect(controller.value.composing, TextRange.empty);
    }
    check(tester, '12.678', 12.678);
    await tap(tester, 'Currency precision');
    check(tester, '12.68', 12.678);
    await tester.enterText(field, 'abc');
    await tester.pump();
    check(tester, 'abc', null);
    await tester.enterText(field, '');
    await tester.pump();
    check(tester, '', null);
  });
}
