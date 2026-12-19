import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';
import 'package:number_editing_controller_example/material.dart';
import 'package:number_editing_controller_example/variants/integer_input.dart';

void main() {
  final field = find.byType(TextField);

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: IntegerInput())),
    );
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label).last;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> select(WidgetTester tester, String locale) async {
    final dropdown = find.byType(DropdownButton<String>);
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tap(tester, locale);
  }

  void check(WidgetTester tester, String text, int? number) {
    final controller = tester.widget<TextField>(field).controller!
        as NumberEditingTextController;
    expect(controller.text, text);
    expect(controller.number, number);
    final labels = tester
        .widgetList<Text>(
          find.descendant(of: find.byType(Card), matching: find.byType(Text)),
        )
        .map((widget) => widget.data);
    expect(
      labels,
      ['Formatted', text.isEmpty ? '—' : text, 'Stored number', '$number'],
    );
  }

  testWidgets('locale and grouping switches preserve the assigned integer',
      (tester) async {
    await open(tester);
    await tap(tester, 'Try 123456789');
    check(tester, '12,34,56,789', 123456789);
    await tap(tester, 'Locale grouping');
    check(tester, '123,456,789', 123456789);
    await tap(tester, 'Locale grouping');
    check(tester, '12,34,56,789', 123456789);
    await select(tester, 'en_US');
    check(tester, '123,456,789', 123456789);
    await select(tester, 'de');
    check(tester, '123.456.789', 123456789);
    await select(tester, 'en_IN');
    check(tester, '12,34,56,789', 123456789);
    await tap(tester, 'Clear');
    check(tester, '', null);
  });

  testWidgets('typing across a lakh, pasting letters and clearing',
      (tester) async {
    await open(tester);
    await tester.showKeyboard(field);
    for (final (amount, text) in [
      (1, '1'),
      (12, '12'),
      (123, '123'),
      (1234, '1,234'),
      (12345, '12,345'),
      (123456, '1,23,456'),
    ]) {
      final controller = tester.widget<TextField>(field).controller!;
      final selection = controller.selection;
      final digit = (amount % 10).toString();
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: controller.text
              .replaceRange(selection.start, selection.end, digit),
          selection: TextSelection.collapsed(offset: selection.start + 1),
        ),
      );
      await tester.pump();
      check(tester, text, amount);
      expect(
        controller.selection,
        TextSelection.collapsed(offset: text.length),
      );
      expect(controller.value.composing, TextRange.empty);
    }

    await tester.enterText(field, 'abc');
    await tester.pump();
    check(tester, 'abc', null);
    await tap(tester, 'Locale grouping');
    check(tester, 'abc', null);
    await tap(tester, 'Clear');
    check(tester, '', null);
  });
}
