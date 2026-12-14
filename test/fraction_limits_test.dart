import 'material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  for (final (minimum, maximum) in [
    (-1, null),
    (null, -1),
    (21, 19),
    (2, 1),
    (4, null), // The English decimal pattern allows three fractional digits.
  ]) {
    test('reject invalid limits ($minimum, $maximum) on an empty field', () {
      expect(
        () => NumberEditingTextController.decimal(
          locale: 'en',
          minimalFractionDigits: minimum,
          maximumFractionDigits: maximum,
        ),
        throwsArgumentError,
      );
    });
  }

  for (final limit in [20, 21]) {
    test('limit $limit uses 20 digits and preserves requested settings', () {
      final field = DecimalEditingController(
        locale: 'en',
        minimalFractionDigits: 0,
        maximumFractionDigits: 0,
        value: 3.5,
      );
      addTearDown(field.dispose);
      expect(field.text, '3');
      expect(field.number, 3.5);

      field.maximumFractionDigits = limit;
      field.minimalFractionDigits = limit;
      final other = DecimalEditingController(
        locale: 'en',
        minimalFractionDigits: limit,
        maximumFractionDigits: limit,
        value: 3.5,
      );
      addTearDown(other.dispose);
      for (final controller in [field, other]) {
        expect(controller.minimalFractionDigits, limit);
        expect(controller.maximumFractionDigits, limit);
        expect(controller.text, '3.50000000000000000000');
        expect(controller.number, 3.5);
        controller.text = '2.500000000000000000009';
        expect(controller.text, '2.50000000000000000000');
        expect(controller.number, 2.5);
      }

      field.minimalFractionDigits = 0;
      field.maximumFractionDigits = 0;
      expect(field.text, '2');
      expect(field.number, 2.5);
    });
  }

  testWidgets('typing stops at the effective limit and backspace still works',
      (tester) async {
    final field = DecimalEditingController(
      locale: 'en',
      maximumFractionDigits: 21,
    );
    addTearDown(field.dispose);
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: TextField(controller: field))),
    );
    await tester.showKeyboard(find.byType(TextField));

    Future<void> edit(String key, String expected) async {
      final caret = field.selection.extentOffset;
      final start = key.isEmpty ? caret - 1 : caret;
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: field.text.replaceRange(start, caret, key),
          selection: TextSelection.collapsed(offset: start + key.length),
        ),
      );
      await tester.pump();
      expect(field.text, expected);
      expect(field.number, num.parse(expected));
      expect(field.selection, TextSelection.collapsed(offset: expected.length));
      expect(field.value.composing, TextRange.empty);
    }

    await edit('0', '0');
    await edit('.', '0.');
    for (var i = 1; i <= 20; i++) {
      await edit('0', '0.${'0' * i}');
    }
    await edit('1', '0.${'0' * 20}');
    await edit('', '0.${'0' * 19}');
    await edit('1', '0.${'0' * 19}1');
  });

  test('compare the effective limits after clamping', () {
    final field = DecimalEditingController(
      locale: 'en',
      minimalFractionDigits: 21,
      maximumFractionDigits: 20,
      value: 3.5,
    );
    addTearDown(field.dispose);
    expect(field.text, '3.50000000000000000000');
    expect(field.number, 3.5);
    expect(field.minimalFractionDigits, 21);
    expect(field.maximumFractionDigits, 20);
  });

  for (final (isMinimum, limit) in [
    (true, -1),
    (true, 21),
    (true, 6),
    (false, -1),
    (false, 3),
    (false, null),
  ]) {
    final property =
        isMinimum ? 'minimalFractionDigits' : 'maximumFractionDigits';
    test('rejected $property = $limit preserves editing state', () {
      final field = DecimalEditingController(
        locale: 'en',
        minimalFractionDigits: 4,
        maximumFractionDigits: 5,
        value: 1.234567,
      );
      addTearDown(field.dispose);
      field.selection = const TextSelection(baseOffset: 2, extentOffset: 4);
      final before = field.value;
      var notifications = 0;
      field.addListener(() => notifications++);

      expect(
        () {
          if (isMinimum) {
            field.minimalFractionDigits = limit;
          } else {
            field.maximumFractionDigits = limit;
          }
        },
        throwsArgumentError,
      );
      expect(field.minimalFractionDigits, 4);
      expect(field.maximumFractionDigits, 5);
      expect(field.value, before);
      expect(field.number, 1.234567);
      expect(notifications, 0);

      field.text = '2.5';
      expect(field.text, '2.5000');
      expect(field.number, 2.5);
      expect(notifications, 1);
    });
  }
}
