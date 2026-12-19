## 3.0.0

### Breaking change

* All controllers now follow locale grouping by default. In `en_IN`, `123456789` displays as `12,34,56,789`. The stored amount is unchanged. If your app depends on the previous text or caret offsets, pass `useLocaleGrouping: false` to retain the grouping used in 2.2.0.

### Fixes and examples

* Deleting a group now preserves the surrounding digits. For example, deleting `234` from `1,234,567` leaves `1,567`. Backspace moves across a grouping separator without changing the amount.
* The example app lets you compare lakh and crore grouping with groups of three in the Integer tab. The Currency tab shows how currency precision affects assigned and typed amounts.

## 2.2.0

* `NumberEditingTextController.currency` now accepts `showCurrencySymbol`. The default is `true`. Set it to `false` to hide the symbol and its spacing.
* Both currency constructors now accept `useCurrencyFractionDigits`. The default is `false`, preserving the locale pattern's precision. Set it to `true` to use the currency's limit from `intl` (0 digits for JPY, 2 for USD and 3 for KWD). Assigned amounts round for display while `number` retains the original amount. Typing and pasting discard excess fractional digits.

## 2.1.2

### Changes to check before upgrading

* Decimal input and display now cap both fraction limits at 20. Typing or pasting discards digits beyond the twentieth, even if `maximumFractionDigits` is higher. The getters retain the requested limits.
* Negative limits or an effective minimum above the maximum now throw `RangeError` at construction or on update. A rejected update leaves the controller unchanged. Raise the maximum first when increasing both limits and lower the minimum first when decreasing them.
* Assigning NaN or either infinity now clears the field and sets `number` to `null`.

### Fixes

* Respect separate positive and negative currency patterns, including Swiss spacing and Pashto accounting parentheses. Preserve a minus pasted before a currency prefix when negatives are allowed.
* Clear a leftover currency symbol when the amount is empty and the symbol, position or visibility changes.
* Give the decimal separator priority over an identical grouping separator when fractions are enabled. Preserve digits and caret position when editing multi-character grouping separators.
* Display large finite amounts without exponent notation or integer overflow. Handle the smallest native integer when negative input is disabled.
* Include `allowNegative` in the equality and hash code of the internal integer formatter.
* Update API and example documentation and exclude generated platform projects and hosted demo images from the package archive.

## 2.1.1

* Keep the caret before currency suffixes when typing or focusing a field.
* Keep minimum fraction padding separate from typed digits during insertion and deletion.
* Carry rounding into the whole number before grouping decimal and currency amounts.
* Preserve the underlying amount when focus, selection or the composing range changes.
* Verify Flutter 3.19.0 and Dart 3.3.0 compatibility and document the 2.1.0 subclass migration.

## 2.1.0

### Subclass migration

* 2.0.0 was the last verified version supporting subclasses of `NumberEditingTextController`. Extend the corresponding concrete controller instead, e.g. `class QuantityController extends IntegerEditingController { QuantityController() : super(locale: 'en'); }`. Factory calls remain compatible. See the README for custom implementations.

### New features

* **Mutable formatting options.** All formatting parameters (`locale`, `groupSeparator`, `allowNegative`, and type-specific options) are now mutable with getters and setters. Changing any option automatically reformats the current value.
* **`NumberEditingTextController` is now an interface** backed by three concrete subclasses: `CurrencyEditingController`, `DecimalEditingController`, and `IntegerEditingController`. Existing factory constructors (`.currency()`, `.decimal()`, `.integer()`) continue to work and return the appropriate subclass.
* **`CurrencyEditingController` mutable options:** `currencyName`, `currencySymbol`, `decimalSeparator`.
* **`DecimalEditingController` mutable options:** `minimalFractionDigits`, `maximumFractionDigits`, `decimalSeparator`.
* **`showCurrencySymbol`** option on `CurrencyEditingController`. Set to `false` to hide the currency symbol and its separator from formatted text, useful when the symbol is displayed as a prefix/suffix widget outside the text field.
* **`resolvedCurrencySymbol`** read-only property on `CurrencyEditingController`. Returns the actual symbol used for formatting, resolved from the currency code and locale.
* **`currencySymbolPosition`** read-only property on `CurrencyEditingController`. Returns `CurrencySymbolPosition.prefix` or `.suffix` based on the current locale.
* **`CurrencySymbolPosition`** enum exported from the public API.

### Bug fixes

* Fixed dead/unreachable code in `RealPart.format()`.
* Fixed `StaticPart.format()` returning `0` instead of `null` for its numeric value.
* Added bounds clamping for `toStringAsFixed()` to prevent crash when `maximumFractionDigits` exceeds 20.

### Improvements

* Expanded test suite from 114 to 192 tests covering mutable options, subclass behavior, currency symbol visibility, and symbol position.
* Updated README with runtime option examples, class hierarchy table, known limitations, and animated demos.
* Updated example app with currency picker, locale switcher, negative toggle, and external currency symbol placement tabs.

## 2.0.0

### Breaking changes

* Moved implementation files from `lib/parsed_number_format/` to `lib/src/`. Only `NumberEditingTextController` is exported from the public API.
* Renamed internal `FormatResult` in `parts.dart` to `PartFormatResult` to avoid naming collision.
* Removed unused `CurrencySignPart` class (replaced by `StaticPart`).
* Removed unused `PartLength` class hierarchy and `length` getters on format parts.
* Updated minimum SDK constraints to Dart >=3.3.0 and Flutter >=3.19.0.

### Bug fixes

* Fixed negative decimal numbers producing incorrect values when typed (e.g. `-5.14` was parsed as `-4.86`).
* Fixed crash (`RangeError`) when a group separator appeared at the start of input.
* Fixed crash (`UnsupportedError`) when setting `number` to `NaN` or `Infinity`.
* Fixed incorrect grouping for negative numbers with 6+ digits when typed (e.g. `-100000` was formatted as `-,100,000`).
* Fixed currency symbol duplication when typing a character before a leading currency symbol.

### Improvements

* Added `repository` and `topics` fields to `pubspec.yaml` for better pub.dev discoverability.
* Improved package description.
* Added `library` directive with documentation to the barrel export file.
* Added dartdoc comments to all public classes and members.
* Improved and corrected existing doc comments (grammar, terminology).
* Made internal locale utility functions private.
* Replaced custom `String.repeat` extension with Dart's built-in `*` operator.
* Replaced list-based `isDigit` check with a code unit comparison.
* Added `dispose()` calls in all example app controllers.
* Removed default Flutter counter test from the example app.
* Removed FVM dependency from CI workflows.
* Simplified GitHub Actions workflows.
* Rewrote README with usage examples, configuration tables, and parameter documentation.
* Expanded test suite from 11 to 114 tests covering formatting, locales, edge cases, caret positions, and bug regressions.

## 1.4.0

* Updated dependencies and flutter version

## 1.3.1

* Updated library layout

## 1.3.0

* Fixed documentation
* Updated flutter
* Updated dependencies

## 1.2.1

* Updated docs

## 1.2.0

* Added an optional `currencySymbol` parameter

## 1.1.0

* Added a flag to allow only unsigned input

## 1.0.2

* Fixed a bug with zero-input deletion

## 1.0.1

* Updated docs

## 1.0.0

* Initial release
