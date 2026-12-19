import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/src/grouping.dart';
import 'package:number_editing_controller/src/mask_parser_iterator.dart';
import 'package:number_editing_controller/src/parsed_number_format.dart';
import 'package:number_editing_controller/src/parts.dart';

Grouping _grouping(List<NumberFormatPart> parts) =>
    parts.whereType<RealPart>().single.grouping;

Grouping _parse(String mask) => _grouping(
      mask.getNumberFormatParts(
        minDecimalPart: 0,
        maxDecimalPart: 3,
        currencySign: '₹',
        decimalSeparatorSign: '.',
        groupSeparatorSign: ',',
        allowNegative: true,
        useLocaleGrouping: true,
      ),
    );

void main() {
  final uniform = WithGrouping(3, ',');
  final mixed = WithGrouping(3, ',', secondaryGroupSize: 2);

  test('grouping keys compare the effective secondary interval', () {
    final explicit = WithGrouping(3, ',', secondaryGroupSize: 3);
    expect(uniform.secondaryGroupSize, 3);
    expect(uniform, explicit);
    expect(uniform.hashCode, explicit.hashCode);
    expect(uniform, isNot(mixed));
    expect({uniform, explicit, mixed}, hasLength(2));
  });

  test('only the last two integer intervals determine grouping', () {
    expect(_parse('0.###'), NoGrouping());
    expect(_parse('#,##0'), uniform);
    expect(_parse('#,##,##0'), mixed);
    expect(
      _parse('¤#,##,#,###0.00'),
      WithGrouping(4, ',', secondaryGroupSize: 1),
    );
  });

  test('en_IN follows the locale unless uniform grouping is requested', () {
    for (final format in [
      ParsedNumberFormat.integer(locale: 'en_IN'),
      ParsedNumberFormat.decimal(locale: 'en_IN'),
      ParsedNumberFormat.currency(locale: 'en_IN'),
    ]) {
      expect(_grouping(format.parts), mixed);
    }
    for (final format in [
      ParsedNumberFormat.integer(locale: 'en_IN', useLocaleGrouping: false),
      ParsedNumberFormat.decimal(locale: 'en_IN', useLocaleGrouping: false),
      ParsedNumberFormat.currency(locale: 'en_IN', useLocaleGrouping: false),
    ]) {
      expect(_grouping(format.parts), uniform);
    }
  });

  test('single-interval locales keep their own separator and group size', () {
    final english =
        ParsedNumberFormat.decimal(locale: 'en_US', useLocaleGrouping: true);
    final german =
        ParsedNumberFormat.decimal(locale: 'de', useLocaleGrouping: true);
    expect(_grouping(english.parts), uniform);
    expect(_grouping(german.parts), WithGrouping(3, '.'));
  });

  test('mr has different decimal and currency grouping patterns', () {
    final decimal =
        ParsedNumberFormat.decimal(locale: 'mr', useLocaleGrouping: true);
    final currency =
        ParsedNumberFormat.currency(locale: 'mr', useLocaleGrouping: true);
    expect(_grouping(decimal.parts), mixed);
    expect(_grouping(currency.parts), uniform);
  });

  test('locale grouping respects custom, empty and colliding separators', () {
    Grouping withSeparator(String separator) => _grouping(
          ParsedNumberFormat.decimal(
            locale: 'en_IN',
            useLocaleGrouping: true,
            groupSeparator: separator,
          ).parts,
        );

    expect(withSeparator('__'), WithGrouping(3, '__', secondaryGroupSize: 2));
    expect(withSeparator(''), NoGrouping());
    expect(withSeparator('.'), NoGrouping());
  });
}
