import 'package:flutter/widgets.dart';
import 'package:number_editing_controller/src/parsed_number_format.dart';
import 'package:number_editing_controller/src/parts.dart' show DigitCheck;

/// A [TextEditingController] that formats numbers as the user types.
///
/// Use [NumberEditingTextController.integer] for whole numbers,
/// [NumberEditingTextController.decimal] for fractional values or
/// [NumberEditingTextController.currency] for amounts with a currency symbol.
/// Use the concrete controller types to access format-specific settings.
///
/// Read [number] for the numeric value. The displayed [text] can include
/// separators, padding and a rounded representation of the assigned value.
///
/// ```dart
/// final amount = NumberEditingTextController.decimal(
///   locale: 'en',
///   minimalFractionDigits: 2,
///   maximumFractionDigits: 2,
///   value: 1234.567,
/// );
/// assert(amount.text == '1,234.57');
/// assert(amount.number == 1234.567);
/// amount.locale = 'de';
/// assert(amount.text == '1.234,57');
/// amount.number = null;
/// assert(amount.text.isEmpty);
/// amount.dispose();
/// ```
///
/// All three constructors follow the locale's grouping pattern by default.
/// Set `useLocaleGrouping: false` to repeat the rightmost group size.
/// Changing [groupSeparator] changes the symbol and keeps the group sizes.
/// An empty separator disables grouping. Set it to `null` to restore the
/// locale's separator.
///
/// ```dart
/// final count = NumberEditingTextController.integer(
///   locale: 'en_IN',
///   value: 123456789,
/// );
/// assert(count.text == '12,34,56,789');
/// count.groupSeparator = '__';
/// assert(count.text == '12__34__56__789');
/// count.groupSeparator = '';
/// assert(count.text == '123456789');
/// assert(count.number == 123456789);
/// count.dispose();
/// ```
///
/// When using a controller in a Flutter widget, create it once and dispose of
/// it when the owning state is disposed. Assign [number] outside the build
/// method because changes can notify listeners.
///
/// All factories start empty unless given a finite value. They allow negatives by
/// default and use the current `intl` locale when no locale is supplied.
/// Pass the app's locale explicitly if it differs from the `intl` locale.
abstract interface class NumberEditingTextController
    implements TextEditingController {
  /// Creates a [CurrencyEditingController] with a visible symbol by default.
  ///
  /// [currencyName] defaults to the ISO 4217 currency code for [locale].
  /// [currencySymbol] overrides the symbol resolved by `intl`. Changing the
  /// code does not convert [value] or change the locale's currency pattern.
  /// The pattern determines symbol placement and, by default, the maximum
  /// fraction digits. Set [useCurrencyFractionDigits] to `true` to use the
  /// currency's limit from `intl` (0 for JPY, 2 for USD and 3 for KWD).
  /// The display rounds assigned amounts without changing [number]. Typing
  /// discards excess fraction digits. Whole amounts have no fraction padding.
  /// For a zero-digit currency a typed decimal separator can remain until
  /// backspace so subsequent digits cannot become part of the whole amount.
  ///
  /// When negatives are allowed, a minus before or after a currency prefix
  /// is displayed immediately before the digits.
  ///
  /// [decimalSeparator] and [groupSeparator] default to the locale's symbols.
  /// If the symbols match and fractions are enabled, grouping is disabled.
  /// [showCurrencySymbol] defaults to `true`. Set it to `false` to omit the
  /// symbol and its spacing when rendering the symbol outside the field.
  ///
  /// By default, the locale's currency pattern controls grouping even when
  /// the symbol is hidden. Set [useLocaleGrouping] to `false` to repeat
  /// the rightmost group size throughout the amount.
  factory NumberEditingTextController.currency({
    String? locale,
    String? currencyName,
    String? currencySymbol,
    bool showCurrencySymbol,
    num? value,
    String? decimalSeparator,
    String? groupSeparator,
    bool allowNegative,
    bool useCurrencyFractionDigits,
    bool useLocaleGrouping,
  }) = CurrencyEditingController;

  /// Creates a [DecimalEditingController] using the decimal pattern for [locale].
  ///
  /// [minimalFractionDigits] and [maximumFractionDigits] default to the
  /// pattern's limits (0 and 3 for English). Formatting caps each limit at
  /// 20 while the getters retain the requested values. Throws [RangeError]
  /// for negative limits or an effective minimum above the effective maximum.
  ///
  /// Display padding leaves the caret after the last typed digit. Extra
  /// fractional digits are discarded while typing. Assigning a numeric
  /// [value] rounds its display when the maximum is positive and truncates
  /// the fraction when it is zero.
  ///
  /// [decimalSeparator] and [groupSeparator] default to the locale's symbols.
  /// If the symbols match and fractions are enabled, grouping is disabled.
  ///
  /// Grouping follows the locale's decimal pattern by default. For `en_IN`,
  /// this displays `12,34,567.5`. Set [useLocaleGrouping] to `false` to
  /// repeat the rightmost group size and display `1,234,567.5`.
  factory NumberEditingTextController.decimal({
    String? locale,
    int? minimalFractionDigits,
    int? maximumFractionDigits,
    num? value,
    String? decimalSeparator,
    String? groupSeparator,
    bool allowNegative,
    bool useLocaleGrouping,
  }) = DecimalEditingController;

  /// Creates an [IntegerEditingController] using grouping for [locale].
  ///
  /// Set [groupSeparator] to `''` to disable grouping. Pass an integer for
  /// [value] because a fractional assignment displays only the whole part
  /// while [number] retains the assigned fraction.
  ///
  /// Grouping follows the locale's decimal pattern by default. For `en_IN`,
  /// this displays `12,34,567`. Set [useLocaleGrouping] to `false` to
  /// repeat the rightmost group size and display `1,234,567`.
  factory NumberEditingTextController.integer({
    String? locale,
    num? value,
    String? groupSeparator,
    bool allowNegative,
    bool useLocaleGrouping,
  }) = IntegerEditingController;

  /// The requested locale, or `null` to use the current `intl` locale.
  ///
  /// Setting this rebuilds the format and reformats the current value.
  String? get locale;
  set locale(String? value);

  /// The grouping override, or `null` for the locale's grouping symbol.
  ///
  /// A grouping symbol can span multiple characters, such as `__`.
  /// Use `''` to disable grouping. Backspacing over a separator moves the
  /// caret past it without changing the amount. Deleting a group keeps
  /// the surrounding digits, so deleting `234` from `1,234,567` leaves `1,567`.
  ///
  /// Setting this rebuilds the format and reformats the current value.
  String? get groupSeparator;
  set groupSeparator(String? value);

  /// Whether negative number input is allowed. Defaults to `true`.
  ///
  /// Setting this to `false` converts a negative amount to its absolute
  /// value. Re-enabling negative input does not restore the sign.
  ///
  /// Setting this rebuilds the format and reformats the current value.
  bool get allowNegative;
  set allowNegative(bool value);

  /// The assigned amount or the number parsed from the most recent text edit.
  ///
  /// Clearing the field returns `null`. A lone minus sign can temporarily yield
  /// zero. Validate the amount before submitting a form. Changing only the
  /// selection or composing range preserves the assigned precision.
  num? get number;

  /// Sets the numeric value and updates the displayed text with formatting.
  ///
  /// Assign a finite number to display an amount. Assigning `null`, NaN or
  /// either infinity clears the text and sets [number] to `null`. Assignment
  /// resets the selection and composing range. When [allowNegative] is
  /// `false`, the controller stores the absolute value of a finite amount.
  set number(num? number);
}

/// Shared implementation for all [NumberEditingTextController] subtypes.
mixin _NumberEditingMixin on TextEditingController
    implements NumberEditingTextController {
  ParsedNumberFormat get _format;
  set _format(ParsedNumberFormat value);

  num? _number;
  String _padding = '';

  String? _locale;
  String? _groupSeparator;
  bool _allowNegative = true;

  /// Subclasses must override to construct the appropriate format.
  ParsedNumberFormat _buildFormat();

  @override
  String? get locale => _locale;

  @override
  set locale(String? value) {
    if (_locale == value) {
      return;
    }
    _locale = value;
    _rebuildFormat();
  }

  @override
  String? get groupSeparator => _groupSeparator;

  @override
  set groupSeparator(String? value) {
    if (_groupSeparator == value) {
      return;
    }
    _groupSeparator = value;
    _rebuildFormat();
  }

  @override
  bool get allowNegative => _allowNegative;

  @override
  set allowNegative(bool value) {
    if (_allowNegative == value) {
      return;
    }
    _allowNegative = value;
    _rebuildFormat();
  }

  @override
  num? get number => _number;

  @override
  set number(num? number) {
    var effectiveNumber = number;
    if (number == null || !number.isFinite) {
      effectiveNumber = null;
    } else if (!_allowNegative && number < 0) {
      // Negating the smallest native int overflows. Its magnitude (2^63)
      // is exactly representable as a double.
      effectiveNumber = -number;
      if (effectiveNumber < 0) {
        effectiveNumber = -number.toDouble();
      }
    }
    final text =
        effectiveNumber == null ? '' : _format.formatString(effectiveNumber);
    _padding = '';
    _number = effectiveNumber;
    super.value = value.copyWith(
      text: text,
      selection: const TextSelection.collapsed(offset: -1),
      composing: TextRange.empty,
    );
  }

  @override
  set value(TextEditingValue newValue) {
    final separator = _format.groupSeparator;
    if (newValue.text != text && separator != null && _number != null) {
      newValue = _removeGroupFragments(newValue, separator);
    }

    // The displayed value may be rounded. Selection and composing changes
    // must not replace the original amount with its displayed approximation.
    if (newValue.text == text) {
      super.value = _format.constrainCaret(newValue);
      return;
    }

    // Strip only generated padding that survived an edit before it. Moving
    // into the padding makes those digits part of the user's input.
    final remaining = (text.length - selection.end).clamp(0, _padding.length);
    if (remaining > 0 &&
        newValue.selection.isValid &&
        newValue.selection.end <= newValue.text.length - remaining &&
        newValue.text.endsWith(text.substring(text.length - remaining))) {
      newValue = newValue.replaced(
        TextRange(
          start: newValue.text.length - remaining,
          end: newValue.text.length,
        ),
        '',
      );
    }
    final result = _format.formatValue(newValue, previous: value);
    _number = result.number;
    _padding = result.padding;
    super.value = result.value;
  }

  // Backspacing inside a separator or deleting a whole group can leave
  // fragments on either side of the edit. Remove only separators from the
  // previous display, never guessed fragments from a paste.
  TextEditingValue _removeGroupFragments(TextEditingValue next, String symbol) {
    final caret = next.selection;
    if (!selection.isValid || !caret.isValid || !caret.isCollapsed) {
      return next;
    }
    final left = selection.start.clamp(0, caret.start);
    final right =
        (text.length - selection.end).clamp(0, next.text.length - caret.end);
    if (!next.text.startsWith(text.substring(0, left)) ||
        !next.text.endsWith(text.substring(text.length - right))) {
      return next;
    }

    final end = text.length - right;
    // Remove the right fragment first so the left offsets stay valid.
    final from = (left - symbol.length).clamp(0, left);
    var leftStart = left;
    for (final match in symbol.allMatches(text, from)) {
      if (match.start > end) {
        break;
      }
      // The same space can separate a currency symbol from the amount.
      if (match.start == 0 ||
          match.end == text.length ||
          !text[match.start - 1].isDigit ||
          !text[match.end].isDigit) {
        continue;
      }
      // Deleting just the separator must move past it. Otherwise each
      // backspace restores the same grouping and traps the caret.
      if (match.start <= left &&
          end <= match.end &&
          left < end &&
          next.text.length == left + right) {
        final offset = caret.start < selection.start ? match.start : match.end;
        return value.copyWith(
          selection: TextSelection.collapsed(offset: offset),
          composing: TextRange.empty,
        );
      }
      if (match.start <= end && end < match.end) {
        next = next.replaced(
          TextRange(start: caret.end, end: caret.end + match.end - end),
          '',
        );
      }
      if (match.start < left && left <= match.end) {
        leftStart = match.start;
      }
    }
    return leftStart == left
        ? next
        : next.replaced(TextRange(start: leftStart, end: left), '');
  }

  void _rebuildFormat() => _applyFormat(_buildFormat());

  void _applyFormat(ParsedNumberFormat format) {
    final previous = _format;
    _format = format;
    if (_number != null) {
      number = _number;
    } else if (previous.hasStaleAffixes(text, _format)) {
      clear();
    }
  }
}

/// A [NumberEditingTextController] that formats input as a currency amount.
///
/// Currency-specific options like [currencyName], [currencySymbol], and
/// [decimalSeparator] can be changed at any time.
class CurrencyEditingController extends TextEditingController
    with _NumberEditingMixin {
  String? _currencyName;
  String? _currencySymbol;
  String? _decimalSeparator;
  bool _showCurrencySymbol;
  final bool _useCurrencyFractionDigits;
  final bool _useLocaleGrouping;

  @override
  late ParsedNumberFormat _format;

  /// Uses the defaults of [NumberEditingTextController.currency].
  ///
  /// Set [showCurrencySymbol] to `false` when rendering the symbol separately.
  /// [resolvedCurrencySymbol] and [currencySymbolPosition] remain available.
  /// [useCurrencyFractionDigits] defaults to `false`. When enabled, changing
  /// [currencyName] or [locale] recalculates the currency's fraction limit.
  CurrencyEditingController({
    String? locale,
    String? currencyName,
    String? currencySymbol,
    num? value,
    String? decimalSeparator,
    String? groupSeparator,
    bool allowNegative = true,
    bool showCurrencySymbol = true,
    bool useCurrencyFractionDigits = false,
    bool useLocaleGrouping = true,
  })  : _currencyName = currencyName,
        _useCurrencyFractionDigits = useCurrencyFractionDigits,
        _useLocaleGrouping = useLocaleGrouping,
        _currencySymbol = currencySymbol,
        _decimalSeparator = decimalSeparator,
        _showCurrencySymbol = showCurrencySymbol {
    _locale = locale;
    _groupSeparator = groupSeparator;
    _allowNegative = allowNegative;
    _format = _buildFormat();
    number = value;
  }

  /// The 3-letter ISO 4217 currency code (e.g. USD, EUR, TRY).
  ///
  /// Setting this rebuilds the format and reformats the current value.
  String? get currencyName => _currencyName;
  set currencyName(String? value) {
    if (_currencyName == value) {
      return;
    }
    _currencyName = value;
    _rebuildFormat();
  }

  /// The currency symbol (e.g. $, €, ₺).
  ///
  /// Setting this rebuilds the format and reformats the current value.
  String? get currencySymbol => _currencySymbol;
  set currencySymbol(String? value) {
    if (_currencySymbol == value) {
      return;
    }
    _currencySymbol = value;
    _rebuildFormat();
  }

  /// The symbol used to separate the decimal part.
  ///
  /// Setting this rebuilds the format and reformats the current value.
  String? get decimalSeparator => _decimalSeparator;
  set decimalSeparator(String? value) {
    if (_decimalSeparator == value) {
      return;
    }
    _decimalSeparator = value;
    _rebuildFormat();
  }

  /// Whether the currency symbol is shown in the formatted text.
  ///
  /// When `false`, the currency symbol and its separator are hidden.
  /// This is useful when the symbol is displayed as a prefix or suffix
  /// widget outside the text field.
  ///
  /// Defaults to `true`.
  bool get showCurrencySymbol => _showCurrencySymbol;
  set showCurrencySymbol(bool value) {
    if (_showCurrencySymbol == value) {
      return;
    }
    _showCurrencySymbol = value;
    _rebuildFormat();
  }

  /// The resolved currency symbol used for formatting.
  ///
  /// Returns the custom [currencySymbol] if set, otherwise the symbol
  /// derived from [currencyName] and [locale].
  String get resolvedCurrencySymbol => ParsedNumberFormat.resolvedSymbol(
        locale: _locale,
        currencyName: _currencyName,
        currencySymbol: _currencySymbol,
      );

  /// Whether the currency symbol is placed before or after the number
  /// in the current locale.
  CurrencySymbolPosition get currencySymbolPosition =>
      ParsedNumberFormat.symbolPosition(locale: _locale);

  @override
  ParsedNumberFormat _buildFormat() => ParsedNumberFormat.currency(
        locale: _locale,
        currencyName: _currencyName,
        currencySymbol: _currencySymbol,
        decimalSeparator: _decimalSeparator,
        groupSeparator: _groupSeparator,
        allowNegative: _allowNegative,
        showCurrencySymbol: _showCurrencySymbol,
        useCurrencyFractionDigits: _useCurrencyFractionDigits,
        useLocaleGrouping: _useLocaleGrouping,
      );
}

/// A [NumberEditingTextController] that formats input as a decimal number.
///
/// Decimal-specific options like [minimalFractionDigits],
/// [maximumFractionDigits], and [decimalSeparator] can be changed at any time.
class DecimalEditingController extends TextEditingController
    with _NumberEditingMixin {
  int? _minimalFractionDigits;
  int? _maximumFractionDigits;
  String? _decimalSeparator;
  final bool _useLocaleGrouping;

  @override
  late ParsedNumberFormat _format;

  /// Uses the defaults of [NumberEditingTextController.decimal].
  ///
  /// Formatting caps each limit at 20. Throws [RangeError] for negative
  /// limits or an effective minimum above the effective maximum.
  DecimalEditingController({
    String? locale,
    int? minimalFractionDigits,
    int? maximumFractionDigits,
    num? value,
    String? decimalSeparator,
    String? groupSeparator,
    bool allowNegative = true,
    bool useLocaleGrouping = true,
  })  : _minimalFractionDigits = minimalFractionDigits,
        _maximumFractionDigits = maximumFractionDigits,
        _useLocaleGrouping = useLocaleGrouping,
        _decimalSeparator = decimalSeparator {
    _locale = locale;
    _groupSeparator = groupSeparator;
    _allowNegative = allowNegative;
    _format = _buildFormat();
    number = value;
  }

  /// The requested minimum fraction digits. Formatting uses at most 20.
  ///
  /// Set to `null` to restore the locale default. Throws [RangeError] without
  /// changing the controller if the effective minimum is negative or exceeds
  /// the effective maximum. Raise the maximum first when increasing both limits.
  int? get minimalFractionDigits => _minimalFractionDigits;
  set minimalFractionDigits(int? value) {
    if (_minimalFractionDigits == value) {
      return;
    }
    final format = _decimalFormat(value, _maximumFractionDigits);
    _minimalFractionDigits = value;
    _applyFormat(format);
  }

  /// The requested maximum fraction digits. Formatting uses at most 20.
  ///
  /// Set to `null` to restore the locale default. Throws [RangeError] without
  /// changing the controller if the effective maximum is below the effective
  /// minimum. Lower the minimum first when decreasing both limits.
  int? get maximumFractionDigits => _maximumFractionDigits;
  set maximumFractionDigits(int? value) {
    if (_maximumFractionDigits == value) {
      return;
    }
    final format = _decimalFormat(_minimalFractionDigits, value);
    _maximumFractionDigits = value;
    _applyFormat(format);
  }

  /// The symbol used to separate the decimal part.
  ///
  /// Setting this rebuilds the format and reformats the current value.
  String? get decimalSeparator => _decimalSeparator;
  set decimalSeparator(String? value) {
    if (_decimalSeparator == value) {
      return;
    }
    _decimalSeparator = value;
    _rebuildFormat();
  }

  @override
  ParsedNumberFormat _buildFormat() =>
      _decimalFormat(_minimalFractionDigits, _maximumFractionDigits);

  ParsedNumberFormat _decimalFormat(int? min, int? max) =>
      ParsedNumberFormat.decimal(
        locale: _locale,
        minimalFractionDigits: min,
        maximumFractionDigits: max,
        useLocaleGrouping: _useLocaleGrouping,
        decimalSeparator: _decimalSeparator,
        groupSeparator: _groupSeparator,
        allowNegative: _allowNegative,
      );
}

/// A [NumberEditingTextController] that formats input as an integer.
class IntegerEditingController extends TextEditingController
    with _NumberEditingMixin {
  final bool _useLocaleGrouping;

  @override
  late ParsedNumberFormat _format;

  /// Uses the defaults of [NumberEditingTextController.integer].
  IntegerEditingController({
    String? locale,
    num? value,
    String? groupSeparator,
    bool allowNegative = true,
    bool useLocaleGrouping = true,
  }) : _useLocaleGrouping = useLocaleGrouping {
    _locale = locale;
    _groupSeparator = groupSeparator;
    _allowNegative = allowNegative;
    _format = _buildFormat();
    number = value;
  }

  @override
  ParsedNumberFormat _buildFormat() => ParsedNumberFormat.integer(
        locale: _locale,
        useLocaleGrouping: _useLocaleGrouping,
        groupSeparator: _groupSeparator,
        allowNegative: _allowNegative,
      );
}
