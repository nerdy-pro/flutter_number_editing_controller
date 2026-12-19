import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:intl/number_symbols.dart';
import 'package:intl/number_symbols_data.dart';
import 'package:number_editing_controller/src/grouping.dart';
import 'package:number_editing_controller/src/mask_parser_iterator.dart';
import 'package:number_editing_controller/src/parts.dart';

/// Whether the currency symbol is placed before or after the number.
enum CurrencySymbolPosition {
  /// The symbol appears before the number (e.g. `$100`).
  prefix,

  /// The symbol appears after the number (e.g. `100 €`).
  suffix,
}

/// The result of formatting a [TextEditingValue] through [ParsedNumberFormat].
class FormatResult {
  /// The formatted text editing value.
  final TextEditingValue value;

  /// The numeric value extracted from the input, or `null` if empty or invalid.
  final num? number;

  /// Display-only characters appended after the user's last digit.
  final String padding;

  /// Creates a [FormatResult] with the given [value] and [number].
  FormatResult(this.value, this.number, {this.padding = ''});

  @override
  String toString() {
    return 'FormatResult{value: $value, number: $number}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FormatResult &&
          runtimeType == other.runtimeType &&
          value == other.value &&
          number == other.number &&
          padding == other.padding;

  @override
  int get hashCode => Object.hash(value, number, padding);
}

/// Parses and formats numbers according to locale-aware ICU number format patterns.
class ParsedNumberFormat {
  /// The ordered list of format parts that make up this number format.
  final List<NumberFormatPart> parts;
  final bool _allowNegative;

  factory ParsedNumberFormat.currency({
    String? locale,
    String? currencyName,
    String? currencySymbol,
    String? decimalSeparator,
    String? groupSeparator,
    bool allowNegative = true,
    bool useLocaleGrouping = false,
    bool showCurrencySymbol = true,
    bool useCurrencyFractionDigits = false,
  }) {
    final currentLocale = _verifiedLocale(locale, NumberFormat.localeExists);
    final symbols = numberFormatSymbols[currentLocale] as NumberSymbols;
    final pattern = symbols.CURRENCY_PATTERN;

    return ParsedNumberFormat._withMask(
      mask: pattern,
      locale: currentLocale,
      symbols: symbols,
      currencyName: currencyName,
      currencySymbol: currencySymbol,
      minimalFractionDigits: 0,
      useCurrencyFractionDigits: useCurrencyFractionDigits,
      decimalSeparator: decimalSeparator,
      groupSeparator: groupSeparator,
      allowNegative: allowNegative,
      useLocaleGrouping: useLocaleGrouping,
      showCurrencySymbol: showCurrencySymbol,
    );
  }

  factory ParsedNumberFormat.decimal({
    String? locale,
    int? minimalFractionDigits,
    int? maximumFractionDigits,
    String? decimalSeparator,
    String? groupSeparator,
    bool allowNegative = true,
    bool useLocaleGrouping = false,
  }) {
    final currentLocale = _verifiedLocale(locale, NumberFormat.localeExists);
    final symbols = numberFormatSymbols[currentLocale] as NumberSymbols;
    final pattern = symbols.DECIMAL_PATTERN;

    return ParsedNumberFormat._withMask(
      mask: pattern,
      locale: currentLocale,
      symbols: symbols,
      minimalFractionDigits: minimalFractionDigits,
      maximumFractionDigits: maximumFractionDigits,
      decimalSeparator: decimalSeparator,
      groupSeparator: groupSeparator,
      allowNegative: allowNegative,
      useLocaleGrouping: useLocaleGrouping,
    );
  }

  factory ParsedNumberFormat.integer({
    String? locale,
    String? groupSeparator,
    bool allowNegative = true,
    bool useLocaleGrouping = false,
  }) {
    final currentLocale = _verifiedLocale(locale, NumberFormat.localeExists);
    final symbols = numberFormatSymbols[currentLocale] as NumberSymbols;
    final pattern = symbols.DECIMAL_PATTERN;

    return ParsedNumberFormat._withMask(
      mask: pattern,
      locale: currentLocale,
      symbols: symbols,
      minimalFractionDigits: 0,
      maximumFractionDigits: 0,
      decimalSeparator: symbols.DECIMAL_SEP,
      groupSeparator: groupSeparator,
      allowNegative: allowNegative,
      useLocaleGrouping: useLocaleGrouping,
    );
  }

  factory ParsedNumberFormat._withMask({
    required String mask,
    required String locale,
    required NumberSymbols symbols,
    int? minimalFractionDigits,
    int? maximumFractionDigits,
    String? currencyName,
    String? currencySymbol,
    String? decimalSeparator,
    String? groupSeparator,
    required bool allowNegative,
    required bool useLocaleGrouping,
    bool showCurrencySymbol = true,
    bool useCurrencyFractionDigits = false,
  }) {
    final currencyCode = currencyName ?? symbols.DEF_CURRENCY_CODE;
    final format = useCurrencyFractionDigits
        ? NumberFormat.currency(locale: locale, name: currencyCode)
        : NumberFormat(mask);
    final resolvedCurrencySymbol =
        currencySymbol ?? format.simpleCurrencySymbol(currencyCode);
    // Apply the toStringAsFixed ceiling to editing and display alike.
    final min =
        math.min(minimalFractionDigits ?? format.minimumFractionDigits, 20);
    final max =
        math.min(maximumFractionDigits ?? format.maximumFractionDigits, 20);
    RangeError.checkValueInInterval(max, 0, 20, 'maximumFractionDigits');
    RangeError.checkValueInInterval(min, 0, max, 'minimalFractionDigits');

    List<NumberFormatPart> parse(String pattern) =>
        pattern.getNumberFormatParts(
          minDecimalPart: min,
          maxDecimalPart: max,
          keepDecimalBoundary: useCurrencyFractionDigits,
          currencySign: resolvedCurrencySymbol,
          decimalSeparatorSign: decimalSeparator ?? symbols.DECIMAL_SEP,
          groupSeparatorSign: groupSeparator ?? symbols.GROUP_SEP,
          allowNegative: allowNegative,
          useLocaleGrouping: useLocaleGrouping,
        );

    final patterns = mask.split(';');
    final parts = parse(patterns.first);
    if (!showCurrencySymbol) {
      parts.removeWhere((part) => part is StaticPart);
    }

    // ICU subpatterns share the numeric portion but can have different
    // affixes, including sign-specific spacing and accounting parentheses.
    final negative = showCurrencySymbol && patterns.length > 1
        ? ParsedNumberFormat._(parse(patterns.last), allowNegative)
        : null;
    return ParsedNumberFormat._(parts, allowNegative, negative);
  }

  final ParsedNumberFormat? _negative;

  ParsedNumberFormat._(this.parts, this._allowNegative, [this._negative]);

  /// The active separator after resolving locale defaults and collisions.
  late final String? groupSeparator =
      switch (parts.whereType<RealPart>().single.grouping) {
    WithGrouping(:final groupingSymbol) => groupingSymbol,
    _ => null,
  };

  /// Resolves the currency symbol for the given parameters.
  static String resolvedSymbol({
    String? locale,
    String? currencyName,
    String? currencySymbol,
  }) {
    if (currencySymbol != null) {
      return currencySymbol;
    }
    final currentLocale = _verifiedLocale(locale, NumberFormat.localeExists);
    final symbols = numberFormatSymbols[currentLocale] as NumberSymbols;
    final currencyCode = currencyName ?? symbols.DEF_CURRENCY_CODE;
    final format = NumberFormat(symbols.CURRENCY_PATTERN);
    return format.simpleCurrencySymbol(currencyCode);
  }

  /// Determines whether the currency symbol is a prefix or suffix
  /// for the given locale.
  static CurrencySymbolPosition symbolPosition({String? locale}) {
    final currentLocale = _verifiedLocale(locale, NumberFormat.localeExists);
    final symbols = numberFormatSymbols[currentLocale] as NumberSymbols;
    final pattern = symbols.CURRENCY_PATTERN;
    // In ICU patterns, \u00A4 is the currency placeholder.
    // If it appears before the first digit placeholder, it's a prefix.
    final currencyIndex = pattern.indexOf('\u00A4');
    final digitIndex = pattern.indexOf(RegExp('[0#]'));
    if (currencyIndex < 0) {
      return CurrencySymbolPosition.prefix;
    }
    return currencyIndex < digitIndex
        ? CurrencySymbolPosition.prefix
        : CurrencySymbolPosition.suffix;
  }

  late final String _prefix = parts
      .takeWhile((part) => part is StaticPart)
      .cast<StaticPart>()
      .map((part) => part.content)
      .join();

  late final String _suffix = parts.reversed
      .takeWhile((part) => part is StaticPart)
      .cast<StaticPart>()
      .fold<String>('', (suffix, part) => part.content + suffix);

  /// Whether [text] contains only the affixes replaced by [next].
  bool hasStaleAffixes(String text, ParsedNumberFormat next) {
    if (text.isEmpty || (_prefix == next._prefix && _suffix == next._suffix)) {
      return false;
    }
    // A selection may have removed the space along with the last digit.
    final decoration = _prefix + _suffix;
    return text == decoration || text == decoration.trim();
  }

  /// Keep a collapsed caret inside the amount, including on initial focus.
  TextEditingValue constrainCaret(TextEditingValue value) {
    final selection = value.selection;
    final negative = _negative;
    final suffix = negative != null && value.text.startsWith(negative._prefix)
        ? negative._suffix
        : _suffix;
    final end = value.text.length - suffix.length;
    if (suffix.isEmpty ||
        !selection.isCollapsed ||
        selection.extentOffset <= end ||
        !value.text.endsWith(suffix)) {
      return value;
    }
    return value.copyWith(
      selection: selection.copyWith(baseOffset: end, extentOffset: end),
    );
  }

  // Move a leading minus into the numeric part before StaticPart can remove
  // it as an unexpected character. RealPart enforces the negative input policy.
  TextEditingValue _normalizeSign(TextEditingValue value) {
    final text = value.text;
    if (!text.startsWith('-') || _prefix.isEmpty) {
      return value;
    }

    // A pasted symbol may omit the locale's non-breaking space or use a
    // regular space instead. Restore the canonical spacing along with the sign.
    final symbol = _prefix.trimRight();
    if (symbol.isEmpty || !text.startsWith(symbol, 1)) {
      return value;
    }
    var end = symbol.length + 1;
    if (symbol.length < _prefix.length) {
      while (end < text.length && text[end].trim().isEmpty) {
        end++;
      }
    }
    if (text.startsWith('-', end)) {
      end++;
    }
    final start = _prefix.length + 1;
    final normalized = value.replaced(
      TextRange(start: 0, end: end),
      '$_prefix-',
    );
    final selection = value.selection;
    if (selection.isCollapsed && selection.extentOffset == 1) {
      return normalized.copyWith(
        selection: selection.copyWith(baseOffset: start, extentOffset: start),
      );
    }
    return normalized;
  }

  // Parse each edit with one numeric sign, then restore the locale's affixes.
  // TextEditingValue.replaced keeps offsets aligned when spacing changes.
  TextEditingValue _replaceAffixes(
    TextEditingValue value, {
    required String oldPrefix,
    required String newPrefix,
    required String oldSuffix,
    required String newSuffix,
  }) {
    if (oldSuffix != newSuffix && value.text.endsWith(oldSuffix)) {
      final end = value.text.length;
      value = value.replaced(
        TextRange(start: end - oldSuffix.length, end: end),
        newSuffix,
      );
    }
    if (oldPrefix != newPrefix) {
      value =
          value.replaced(TextRange(start: 0, end: oldPrefix.length), newPrefix);
    }
    return value;
  }

  bool _keepDecimalBoundary(
    TextEditingValue previous,
    TextEditingValue incoming,
    String separator,
  ) {
    final selection = previous.selection;
    if (!selection.isValid || !incoming.selection.isValid) {
      return false;
    }
    final insertedSeparator = previous.text.replaceRange(
      selection.start,
      selection.end,
      separator,
    );
    if (incoming.text == insertedSeparator) {
      return true;
    }
    final beforeCaret = previous.text.substring(0, selection.start);
    return beforeCaret.endsWith(separator) &&
        incoming.text.startsWith(beforeCaret);
  }

  FormatResult formatValue(
    TextEditingValue textEditingValue, {
    required TextEditingValue previous,
  }) {
    var result = _normalizeSign(textEditingValue);
    final negative = _negative;
    if (negative != null && result.text.startsWith(negative._prefix)) {
      result = _replaceAffixes(
        result,
        oldPrefix: negative._prefix,
        newPrefix: '$_prefix-',
        oldSuffix: negative._suffix,
        newSuffix: _suffix,
      );
    }
    var charPosition = 0;

    if (result.text.isEmpty) {
      return FormatResult(result, null);
    }

    num number = 0;
    var isNegative = false;
    var padding = '';

    for (final part in parts) {
      final partResult = part.format(result, charPosition);
      if (part is DecimalPart && part.maxLength == 0 && partResult.offset > 0) {
        // A pasted fraction can be discarded in one edit. During sequential
        // typing keep the separator to prevent 1.23 from becoming 123.
        final removedDigits = result.text.length > partResult.value.text.length;
        if (removedDigits &&
            !_keepDecimalBoundary(
              previous,
              textEditingValue,
              part.decimalSeparator,
            )) {
          result = partResult.value.replaced(
            TextRange(
              start: charPosition,
              end: charPosition + partResult.offset,
            ),
            '',
          );
          continue;
        }
      }
      charPosition += partResult.offset;
      result = partResult.value;
      final resultNumber = partResult.number;
      if (resultNumber != null) {
        if (part is RealPart && resultNumber <= 0) {
          // Check if the formatted text contains a minus sign
          final partText = result.text.substring(
            charPosition - partResult.offset,
            charPosition,
          );
          if (partText.startsWith('-')) {
            isNegative = true;
          }
        }
        if (isNegative && part is DecimalPart) {
          number -= resultNumber;
        } else {
          number += resultNumber;
        }
      } else if (part is RealPart) {
        return FormatResult(result, null);
      }
      if (part is DecimalPart && part.minLength > 0) {
        final length = partResult.offset;
        if (length == 0) {
          padding = part.decimalSeparator + '0' * part.minLength;
        } else if (length <= part.minLength) {
          padding = '0' * (part.minLength + 1 - length);
        }
      }
    }
    if (charPosition != result.text.length) {
      result = result.replaced(
        TextRange(start: charPosition, end: result.text.length),
        '',
      );
    }

    // Keep a lone minus editable until there are digits to enclose.
    // Otherwise backspace inside accounting parentheses deletes the symbol.
    if (negative != null &&
        result.text.startsWith('$_prefix-') &&
        (negative._suffix == _suffix || result.text != '$_prefix-')) {
      result = _replaceAffixes(
        result,
        oldPrefix: '$_prefix-',
        newPrefix: negative._prefix,
        oldSuffix: _suffix,
        newSuffix: negative._suffix,
      );
    }
    result = constrainCaret(result);

    // Pad only after parsing so the caret stays at the end of the input.
    if (padding.isNotEmpty) {
      result = result.copyWith(text: result.text + padding);
    }
    return FormatResult(result, number, padding: padding);
  }

  String formatString(num value) {
    if (value is double && (value.isNaN || value.isInfinite)) {
      return '';
    }
    // Round once before grouping so a carry changes the whole part too.
    // At 1e21 toStringAsFixed switches to exponent notation. BigInt keeps
    // whole digits intact without saturating at the native int bounds.
    final decimal = parts.whereType<DecimalPart>().firstOrNull;
    final precision = decimal?.maxLength ?? 0;
    final fixed = decimal != null && value is double && value.abs() < 1e21
        ? value.abs().toStringAsFixed(precision).split('.')
        : [BigInt.from(value).abs().toString()];
    final result = StringBuffer();

    final negative = value < 0 && _allowNegative;
    final pattern = negative ? _negative ?? this : this;
    for (final part in pattern.parts) {
      if (part is StaticPart) {
        result.write(part.content);
        continue;
      }
      if (part is RealPart) {
        if (negative && _negative == null) {
          result.write('-');
        }
        final stringValue = fixed.first;
        final grouping = part.grouping;
        if (grouping is NoGrouping) {
          result.write(stringValue);
          continue;
        }
        if (grouping is WithGrouping) {
          for (var i = 0; i < stringValue.length; i++) {
            if (i != 0 && grouping.isGroupBoundary(stringValue.length - i)) {
              result.write(grouping.groupingSymbol);
            }
            result.write(stringValue[i]);
          }
          continue;
        }
      }
      if (part is DecimalPart) {
        final min = part.minLength;
        final max = part.maxLength;

        final stringValue = fixed.length == 2 ? fixed.last : '0' * max;
        final hasSignificantDigits =
            stringValue.characters.any((e) => e != '0');
        if (min == 0 && !hasSignificantDigits) {
          continue;
        }
        result.write(part.decimalSeparator);
        final minPart = stringValue.substring(0, min);
        result.write(minPart);
        var maxPart = stringValue.substring(min, max);
        while (maxPart.endsWith('0')) {
          maxPart = maxPart.substring(0, maxPart.length - 1);
        }
        result.write(maxPart);
      }
    }

    return result.toString();
  }
}

String _verifiedLocale(String? locale, bool Function(String) localeExists) {
  final newLocale = locale ?? Intl.getCurrentLocale();
  if (localeExists(newLocale)) {
    return newLocale;
  }
  for (final each in [
    _canonicalizedLocale(newLocale),
    _shortLocale(newLocale),
    'fallback',
  ]) {
    if (localeExists(each)) {
      return each;
    }
  }

  return newLocale;
}

String _canonicalizedLocale(String aLocale) {
  if (aLocale == 'C') {
    return 'en_ISO';
  }
  if (aLocale.length < 5) {
    return aLocale;
  }
  if (aLocale[2] != '-' && (aLocale[2] != '_')) {
    return aLocale;
  }
  var region = aLocale.substring(3);
  // If it's longer than three, it's something odd, so don't touch it.
  if (region.length <= 3) {
    region = region.toUpperCase();
  }

  return '${aLocale[0]}${aLocale[1]}_$region';
}

/// Returns the short version of a locale name, e.g. 'en_US' => 'en'.
String _shortLocale(String aLocale) {
  if (aLocale.length < 2) {
    return aLocale;
  }

  return aLocale.substring(0, 2).toLowerCase();
}
