# number_editing_controller

[![Pub Version](https://img.shields.io/pub/v/number_editing_controller)](https://pub.dev/packages/number_editing_controller)
[![License](https://img.shields.io/github/license/nerdy-pro/flutter_number_editing_controller)](https://github.com/nerdy-pro/flutter_number_editing_controller/blob/main/LICENSE)

Use a Flutter `TextField` for currency input, locale-aware decimals, or whole
numbers. As the user types, `NumberEditingTextController` adds grouping
separators and places the currency symbol according to the locale. For example,
the field can show `$1,234.56` while `controller.number` returns `1234.56`.

[Try the browser playground](https://nerdy-pro.github.io/flutter_number_editing_controller/) · [Nerdy Pro project page](https://nerdy.pro/open-source/flutter-number-editing-controller) · [API reference](https://pub.dev/documentation/number_editing_controller/latest/) · [Integration guide for agents](llms.txt)

## Installation

```shell
flutter pub add "number_editing_controller:^3.0.0"
```

Requires Flutter 3.19.0 or later and Dart 3.3.0 or later in the Dart 3 series.
If you target Flutter 3.19.0, make sure your dependency constraints allow `intl` 0.20.2.

**Upgrading from 2.2.0?** Version 3.0.0 changes the default grouping in
locales such as `en_IN`. See [Grouping](#grouping) if your app depends on
the previous display text or caret offsets.

## Quick start

Paste this into `lib/main.dart` in a Flutter app. Enter an amount and submit
the field to print its numeric value. Clearing the field sets `controller.number`
to `null`. Pasted text such as `abc` can stay visible with a `null` value, so
check the number before submitting the form.

```dart
import 'package:flutter/material.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() => runApp(const MaterialApp(home: AmountPage()));

class AmountPage extends StatefulWidget {
  const AmountPage({super.key});

  @override
  State<AmountPage> createState() => _AmountPageState();
}

class _AmountPageState extends State<AmountPage> {
  final controller = NumberEditingTextController.currency(
    currencyName: 'USD',
    locale: 'en',
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          onSubmitted: (_) => debugPrint('Amount: ${controller.number}'),
        ),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
```

## Controller types

### Integer

Use an integer controller for counts and quantities. It displays whole numbers with grouping separators.

![Integer formatting demo](https://raw.githubusercontent.com/nerdy-pro/flutter_number_editing_controller/main/img/integer.gif)

```dart
final controller = NumberEditingTextController.integer(locale: 'en');
// User types "1000000" -> displays "1,000,000"
```

### Decimal

Set the minimum fraction digits to pad short entries with zeros. The maximum limits how many fraction digits users can enter.

![Decimal formatting demo](https://raw.githubusercontent.com/nerdy-pro/flutter_number_editing_controller/main/img/decimal.gif)

```dart
final controller = NumberEditingTextController.decimal(
  locale: 'en',
  minimalFractionDigits: 2,
  maximumFractionDigits: 4,
);
// User types "3.5" -> displays "3.50"
```

### Currency

Choose a currency by its ISO 4217 code. By default, the locale's currency pattern determines symbol placement and the fraction limit. Set `useCurrencyFractionDigits: true` to use the currency's limit from `intl` instead. For example, JPY allows no fraction digits, USD allows two and KWD allows three. If you omit `currencyName`, the locale selects the currency.

Typing or pasting discards excess fraction digits. Assigning `number` rounds the display and keeps the original amount. Whole amounts stay unpadded. For JPY, a typed decimal separator stays visible so the next digit cannot change the whole amount. Press backspace to remove it. Changing the currency reformats that same amount without converting it.

```dart
final amount = CurrencyEditingController(
  locale: 'en_US',
  currencyName: 'JPY',
  useCurrencyFractionDigits: true,
  showCurrencySymbol: false,
  value: 12.6789,
);
assert(amount.text == '13');
amount.currencyName = 'USD';
assert(amount.text == '12.68');
amount.currencyName = 'KWD';
assert(amount.text == '12.679');
assert(amount.number == 12.6789);
amount.dispose();
```

With `allowNegative: true`, you can paste either `-$123.45` or `$-123.45` into an English USD field. Both display as `$-123.45` and return `-123.45`. Set `allowNegative: false` to keep the amount positive.

![Currency formatting demo](https://raw.githubusercontent.com/nerdy-pro/flutter_number_editing_controller/main/img/currency.gif)

```dart
final controller = NumberEditingTextController.currency(
  currencyName: 'EUR',
  locale: 'de',
);
// controller.number = 1234.56 -> displays "1.234,56 €"
```

## Configuration

### Shared parameters

All three constructors accept these options. Use `value` to set the initial amount and `controller.number` to read or change it later. Assign `null` to clear the field.

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `locale` | `String?` | Current `intl` locale | Locale for formatting (e.g. `'en'`, `'de'`, `'ja'`). |
| `useLocaleGrouping` | `bool` | `true` | Follow the locale's grouping pattern. Set to `false` to repeat the rightmost group size. |
| `groupSeparator` | `String?` | From locale | Use `'__'` to display `1__000` or `''` to disable grouping. |
| `allowNegative` | `bool` | `true` | Whether to allow negative numbers. |
| `value` | `num?` | `null` | Initial numeric value (constructor only). |

### Currency parameters

Both `NumberEditingTextController.currency()` and `CurrencyEditingController` show the symbol by default. Pass `showCurrencySymbol: false` to either constructor to hide the symbol and its spacing.

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `currencyName` | `String?` | From locale | ISO 4217 currency code (e.g. `'USD'`, `'EUR'`, `'JPY'`). |
| `useCurrencyFractionDigits` | `bool` | `false` | Use the currency's maximum fraction digits for input and display (constructor only). |
| `currencySymbol` | `String?` | From currency code | Custom currency symbol (e.g. `'$'`, `'€'`, `'₺'`). |
| `decimalSeparator` | `String?` | From locale | Symbol used to separate the decimal part. |
| `showCurrencySymbol` | `bool` | `true` | Whether to include the currency symbol in the formatted text. Set to `false` when displaying the symbol outside the text field. |

`CurrencyEditingController` also exposes two read-only properties.

| Property | Type | Description |
|----------|------|-------------|
| `resolvedCurrencySymbol` | `String` | The actual symbol used for formatting, resolved from `currencySymbol` or `currencyName` + `locale`. |
| `currencySymbolPosition` | `CurrencySymbolPosition` | Whether the symbol is a `.prefix` or `.suffix` in the current locale. |

### Decimal parameters

Use these options with `DecimalEditingController` or `NumberEditingTextController.decimal()`.

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `minimalFractionDigits` | `int?` | From locale pattern | Minimum number of decimal digits to display. |
| `maximumFractionDigits` | `int?` | From locale pattern | Maximum number of decimal digits allowed. |
| `decimalSeparator` | `String?` | From locale | Symbol used to separate the decimal part. |

## Changing options at runtime

When a user picks a different currency or locale, update the existing controller. It reformats the stored amount without converting between currencies.
If you delete all the digits and then change the currency symbol or its placement, the controller clears the old symbol. The next digit uses the new format.

```dart
final controller = CurrencyEditingController(
  currencyName: 'USD',
  locale: 'en',
  value: 1234.56,
);

// User switches currency
controller.currencyName = 'EUR';   // "$1,234.56" -> "€1,234.56"

// User switches locale
controller.locale = 'de';          // "€1,234.56" -> "1.234,56 €"

// Disable negative input
controller.allowNegative = false;  // Negative values become positive.

// Change group separator
controller.groupSeparator = ' ';   // 1 234,56 €
```

### Using subclasses directly

The factories return the shared `NumberEditingTextController` interface. Use the concrete classes when you need to change currency or precision settings later.

```dart
final controller = CurrencyEditingController(
  currencyName: 'USD',
  locale: 'en',
);
controller.currencyName = 'GBP';  // Only available on CurrencyEditingController

final decimal = DecimalEditingController(
  locale: 'en',
  maximumFractionDigits: 4,
);
decimal.maximumFractionDigits = 2; // Only available on DecimalEditingController
```

### Displaying the currency symbol outside the text field

Use `showCurrencySymbol: false` to hide the symbol from the formatted text, then display it as a prefix or suffix decoration on the `TextField`. The `resolvedCurrencySymbol` and `currencySymbolPosition` properties tell you what to display and where.

![Currency prefix/suffix demo](https://raw.githubusercontent.com/nerdy-pro/flutter_number_editing_controller/main/img/currency-prefix.gif)

```dart
final controller = CurrencyEditingController(
  currencyName: 'USD',
  locale: 'en',
  showCurrencySymbol: false,
);

final field = TextField(
  controller: controller,
  decoration: InputDecoration(
    prefixText: controller.currencySymbolPosition == CurrencySymbolPosition.prefix
        ? controller.resolvedCurrencySymbol
        : null,
    suffixText: controller.currencySymbolPosition == CurrencySymbolPosition.suffix
        ? controller.resolvedCurrencySymbol
        : null,
  ),
);
// User types "1234" -> field shows "$" as prefix + "1,234" as text
```

The symbol stays in place while the user types. You can style it separately from the amount.

## Class hierarchy

| Class | Description |
|-------|-------------|
| `NumberEditingTextController` | Interface. Use the factory constructors or program against this type. |
| `CurrencyEditingController` | Formats currency amounts. Mutable: `currencyName`, `currencySymbol`, `decimalSeparator`, `showCurrencySymbol`. Read-only: `resolvedCurrencySymbol`, `currencySymbolPosition`. |
| `DecimalEditingController` | Formats decimal numbers. Mutable: `minimalFractionDigits`, `maximumFractionDigits`, `decimalSeparator`. |
| `IntegerEditingController` | Formats integers. No type-specific options beyond the shared ones. |

## Locale examples

| Locale | Type | Value | Formatted |
|--------|------|-------|-----------|
| `en` | Currency (USD) | `1234.56` | `$1,234.56` |
| `de` | Currency (EUR) | `1234.56` | `1.234,56 €` |
| `nl` | Currency (EUR) | `-1234.56` | `€ -1.234,56` |
| `fr` | Currency (EUR) | `1234.56` | `1 234,56 €` |
| `ja` | Currency (JPY) | `1500` | `¥1,500` |
| `ru` | Currency (RUB) | `500` | `500 ₽` |
| `en_IN` | Integer | `123456789` | `12,34,56,789` |
| `en` | Integer | `1234567` | `1,234,567` |
| `de` | Integer | `1234567` | `1.234.567` |
| `en` | Decimal (max 2) | `1234567.89` | `1,234,567.89` |

## Known limitations

### Number precision

The controller stores a Dart `num` (`int` or `double`). The field can display a rounded amount while `controller.number` retains the value you assigned. Assigning `NaN`, positive infinity, or negative infinity clears the field and sets `controller.number` to `null`.

- On the web, JavaScript numbers can lose integer precision above `2^53 - 1` (9,007,199,254,740,991). This applies to typed and assigned values.
- A `double` has about 15 to 17 significant digits. Binary rounding affects decimal amounts. For example, `1.005.toStringAsFixed(2)` returns `"1.00"`.
- On native platforms, the largest signed 64-bit integer is `2^63 - 1` (about 9.2 quintillion).

You can assign any finite Dart `num`. At magnitudes of `1e21` and above, the controller writes the whole digits of the stored value without exponential notation. For example, `1e21` displays as `1,000,000,000,000,000,000,000` in English. A large `double` may already have lost precision before it reaches the controller.

### Grouping

Integer and decimal controllers follow the locale's decimal pattern. Currency
controllers use its currency pattern even when the symbol is hidden. These
patterns can differ within one locale. For example, Marathi (`mr`) uses lakh
and crore grouping for decimals and groups of three for currency.

Locale grouping is on by default in 3.0.0. In `en_IN`, `123456789` displays
as `12,34,56,789`. Pass `useLocaleGrouping: false` to keep the 2.2.0
format (`123,456,789`). Both modes store the same number.
The flag is set at construction. To switch modes, create a controller with
the old controller's `number` as its `value`, as the Integer demo does.

A custom separator changes the symbol and keeps the group sizes. An empty
separator disables grouping. Try this in a Flutter app with version 3.0.0.

```dart
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  final count = NumberEditingTextController.integer(
    locale: 'en_IN',
    value: 123456789,
  );
  assert(count.text == '12,34,56,789');
  count.groupSeparator = '__';
  assert(count.text == '12__34__56__789');
  count.groupSeparator = '';
  assert(count.text == '123456789');
  assert(count.number == 123456789);
  count.dispose();
}
```

### Decimal fraction digits

The controller caps both fraction limits at 20 for typing and display. Digits beyond the twentieth are discarded on input, so a value such as `0.000000000000000000001` becomes zero. The getters retain the values you set. Passing `null` restores the locale default.

Negative limits or an effective minimum above the maximum throw `RangeError`. A failed setter leaves the previous settings and amount intact. When raising both limits, raise `maximumFractionDigits` first. When lowering both, lower `minimalFractionDigits` first.

### Locale and formatting

- Editing runs left to right. Right-to-left input in languages such as Arabic and Hebrew isn't supported.
- Use a single character for the decimal separator. Grouping separators can span multiple characters. If the grouping and decimal separators match and fractions are enabled, the decimal separator takes priority. For example, with `locale: 'en'` and `decimalSeparator: ','`, typing `42,99` gives `42.99` and `1234,56` stays ungrouped. Grouping resumes when the separators differ.
- The controller has no input length limit. Very long entries can slow down formatting.

### Runtime option changes

Changing the locale, currency, or separators reformats the stored number. A trailing decimal separator or other unfinished input can disappear.

## Migrating subclasses from 2.0.0

Version 2.0.0 was the last verified release where you could extend
`NumberEditingTextController` and call `super.integer(...)`. Since 2.1.0,
the public interface uses factories that return concrete controllers.
Existing factory calls need no changes.

For an integer subclass, change the superclass and call its unnamed constructor.

```dart
import 'package:number_editing_controller/number_editing_controller.dart';

class QuantityController extends IntegerEditingController {
  QuantityController() : super(locale: 'en');
}
```

Use `DecimalEditingController` or `CurrencyEditingController` for the other
formats. Custom implementations must provide the mutable `locale`,
`groupSeparator`, and `allowNegative` properties as well as `number`.
If you need the original superclass while migrating, pin exactly `2.0.0`.

## Example app

Try the [example app](https://github.com/nerdy-pro/flutter_number_editing_controller/tree/main/example) to switch locales and currencies, toggle negative input, or move the symbol outside the editable text.

From the repository root, run `cd example && flutter run -d chrome`.
Open **Integer**, leave **en_IN** selected and tap **Try 123456789**.
Switch **Locale grouping** off and on to compare `123,456,789` and
`12,34,56,789`. **Stored number** stays at `123456789`.
