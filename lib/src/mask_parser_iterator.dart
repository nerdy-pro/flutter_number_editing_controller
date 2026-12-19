import 'package:flutter/widgets.dart';
import 'package:number_editing_controller/src/grouping.dart';
import 'package:number_editing_controller/src/parts.dart';

extension NumberFormatPartExt on String {
  List<NumberFormatPart> getNumberFormatParts({
    required int minDecimalPart,
    required int maxDecimalPart,
    bool keepDecimalBoundary = false,
    bool useLocaleGrouping = false,
    required String currencySign,
    required String decimalSeparatorSign,
    required String groupSeparatorSign,
    required bool allowNegative,
  }) {
    final chunks = <_PartChunk>[];
    var i = 0;
    while (true) {
      if (i == length) {
        break;
      }
      final chunk = _PartChunk.fromString(substring(i));
      i += chunk.content.length;
      chunks.add(chunk);
    }

    final result = <NumberFormatPart>[];

    final hasDecimalPart = maxDecimalPart != 0 || keepDecimalBoundary;
    // A grouping separator is stripped on input. Give the decimal separator
    // precedence so a collision cannot turn 42.99 into 4299.
    final useGrouping = groupSeparatorSign.isNotEmpty &&
        (!hasDecimalPart || groupSeparatorSign != decimalSeparatorSign);

    var passedDecimalSeparator = false;
    for (final c in chunks) {
      if (c.content == '.') {
        passedDecimalSeparator = true;
      }
      if (c.content.isNumberPart) {
        if (passedDecimalSeparator && hasDecimalPart) {
          result.add(
            DecimalPart(
              minDecimalPart,
              maxDecimalPart,
              decimalSeparatorSign,
            ),
          );
        }
        if (!passedDecimalSeparator) {
          final content = c.content;
          if (content.contains(',') && useGrouping) {
            final groups = content.split(',');
            // Only the last two commas set ICU intervals, e.g. #,##,##0.
            final grouping = WithGrouping(
              groups.last.length,
              groupSeparatorSign,
              secondaryGroupSize: useLocaleGrouping && groups.length >= 3
                  ? groups[groups.length - 2].length
                  : null,
            );
            result.add(RealPart(grouping, allowNegative));
          } else {
            result.add(
              RealPart(NoGrouping(), allowNegative),
            );
          }
        }
      } else {
        if (c.content != '.') {
          var content = '';
          for (final char in c.content.characters) {
            if (char == '\u00A4') {
              if (content.isNotEmpty) {
                result.add(StaticPart(content));
                content = '';
              }
              result.add(StaticPart(currencySign));
            } else {
              content += char;
            }
          }
          if (content.isNotEmpty) {
            result.add(StaticPart(content));
          }
        }
      }
    }

    return result;
  }
}

class _PartChunk {
  final String content;

  _PartChunk(this.content);

  factory _PartChunk.fromString(String input) {
    var s = input[0];
    for (var i = 1; i < input.length; i++) {
      final c = input[i];
      if (s.isNumberPart == c.isNumberPart) {
        s += c;
      } else {
        return _PartChunk(s);
      }
    }

    return _PartChunk(s);
  }
}

extension on String {
  bool get isNumberPart {
    return characters.every((e) => ['0', '#', ','].contains(e));
  }
}
