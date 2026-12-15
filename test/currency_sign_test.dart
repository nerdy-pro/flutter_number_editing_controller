import 'material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  for (final allowNegative in [true, false]) {
    for (final paste in [r'-$123.45', r'$-123.45', r'-$-123.45']) {
      test('paste $paste with allowNegative = $allowNegative', () {
        final field = NumberEditingTextController.currency(
          locale: 'en',
          currencyName: 'USD',
          allowNegative: allowNegative,
        );
        addTearDown(field.dispose);
        field.value = TextEditingValue(
          text: paste,
          selection: TextSelection.collapsed(offset: paste.length),
        );
        final expected = allowNegative ? r'$-123.45' : r'$123.45';
        expect(field.number, allowNegative ? -123.45 : 123.45);
        expect(field.text, expected);
        expect(
          field.selection,
          TextSelection.collapsed(offset: expected.length),
        );
        expect(field.value.composing, TextRange.empty);
      });
    }
  }

  for (final space in ['', ' ', '\u00a0']) {
    test('signed BRL paste with spacing ${space.codeUnits}', () {
      final field = NumberEditingTextController.currency(
        locale: 'pt_BR',
        currencyName: 'BRL',
      );
      addTearDown(field.dispose);
      final paste = '-R\$${space}123,45';
      field.value = TextEditingValue(
        text: paste,
        selection: TextSelection.collapsed(offset: paste.length),
        composing: TextRange(start: paste.length - 2, end: paste.length),
      );
      expect(field.text, 'R\$\u00a0-123,45');
      expect(field.number, -123.45);
      expect(field.selection, const TextSelection.collapsed(offset: 10));
      expect(field.value.composing, const TextRange(start: 8, end: 10));
    });
  }

  test('removing a stray prefix character shifts the composing digits', () {
    final field = NumberEditingTextController.currency(
      locale: 'en',
      currencySymbol: 'USD',
    );
    addTearDown(field.dispose);
    field.value = const TextEditingValue(
      text: 'xUSD12.34',
      selection: TextSelection.collapsed(offset: 6),
      composing: TextRange(start: 4, end: 6),
    );
    expect(field.text, 'USD12.34');
    expect(field.number, 12.34);
    expect(field.selection, const TextSelection.collapsed(offset: 5));
    expect(field.value.composing, const TextRange(start: 3, end: 5));
  });

  testWidgets('a stray character before a prefix keeps the amount and caret',
      (tester) async {
    final field = NumberEditingTextController.currency(
      locale: 'en',
      currencySymbol: 'USD',
      value: 12.34,
    );
    addTearDown(field.dispose);
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: TextField(controller: field))),
    );
    await tester.showKeyboard(find.byType(TextField));
    field.selection = const TextSelection.collapsed(offset: 0);
    await tester.pump();

    final caret = field.selection.extentOffset;
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: field.text.replaceRange(caret, caret, 'x'),
        selection: TextSelection.collapsed(offset: caret + 1),
      ),
    );
    await tester.pump();
    expect(field.text, 'USD12.34');
    expect(field.number, 12.34);
    expect(field.selection, const TextSelection.collapsed(offset: 0));
    expect(field.value.composing, TextRange.empty);
  });

  test('a negative fraction keeps its sign before a custom prefix', () {
    final field = NumberEditingTextController.currency(
      locale: 'en',
      currencySymbol: 'USD',
    );
    addTearDown(field.dispose);
    field.text = '-USD0.25';
    expect(field.number, -0.25);
    expect(field.text, 'USD-0.25');
  });

  test('moving the sign preserves the selected and composing digits', () {
    final field = NumberEditingTextController.currency(
      locale: 'en',
      currencySymbol: 'USD',
    );
    addTearDown(field.dispose);
    const selection = TextSelection(baseOffset: 7, extentOffset: 4);
    const composing = TextRange(start: 4, end: 7);
    field.value = const TextEditingValue(
      text: '-USD123.45',
      selection: selection,
      composing: composing,
    );
    expect(field.text, 'USD-123.45');
    expect(field.number, -123.45);
    expect(field.selection, selection);
    expect(field.value.composing, composing);
  });

  test('assigning a negative amount uses the same prefix order', () {
    final field = NumberEditingTextController.currency(
      locale: 'en',
      currencyName: 'USD',
    );
    addTearDown(field.dispose);
    field.number = -123.45;
    expect(field.text, r'$-123.45');
    expect(field.number, -123.45);
  });

  testWidgets(
      'a minus inserted before the prefix leaves the caret after the sign',
      (tester) async {
    final field = NumberEditingTextController.currency(
      locale: 'en',
      currencyName: 'USD',
    );
    addTearDown(field.dispose);
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: TextField(controller: field))),
    );
    await tester.showKeyboard(find.byType(TextField));

    Future<void> type(String key, String text, num number, int offset) async {
      final caret = field.selection.extentOffset;
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: field.text.replaceRange(caret, caret, key),
          selection: TextSelection.collapsed(offset: caret + key.length),
        ),
      );
      await tester.pump();
      expect(field.text, text);
      expect(field.number, number);
      expect(field.selection, TextSelection.collapsed(offset: offset));
      expect(field.value.composing, TextRange.empty);
    }

    await type('2', r'$2', 2, 2);
    await type('3', r'$23', 23, 3);
    field.selection = const TextSelection.collapsed(offset: 0);
    await tester.pump();
    await type('-', r'$-23', -23, 2);
    await type('1', r'$-123', -123, 3);
  });
}
