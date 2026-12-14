# Maintaining number_editing_controller

Follow the [Nerdy Pro Dart and Flutter package policy](https://linear.app/nerdy-pro/document/dart-and-flutter-packages-maintenance-and-release-policy-f60c36b4a15c).

## Architecture

- Export the supported API from `lib/number_editing_controller.dart`. Import it in consumer tests and the example. Keep implementation details in `lib/src/`.
- `text_controller.dart` owns the public factories, concrete controllers and shared editing state. Preserve the distinction between assigning `number` and editing `value`.
- `parsed_number_format.dart` resolves locale patterns with `intl`. Its `formatString` renders assignments and `formatValue` parses interactive edits. `mask_parser_iterator.dart` builds the static, whole and fractional parts implemented in `parts.dart`. Grouping options live in `grouping.dart`.

## Editing invariants

- Keep assigned precision through focus, selection and composing changes with identical text. Round a displayed amount once before grouping so a carry can change the integer part. Preserve exact integers. Check typed fractional limits separately from assigned values.
- Keep selection and composing offsets valid after inserting or removing separators. Preserve range selections and keep a collapsed caret before a currency suffix. Distinguish generated fraction padding from typed zeros. Check insertion, selection replacement and backspace in the middle and at both ends.
- Check locale-specific decimal and grouping symbols, nonbreaking spaces, currency prefixes and suffixes, custom symbols and hidden symbols. Exercise positive and negative ICU patterns and locale changes. Compare default symbols with the resolved `intl` version. Pin a custom symbol in tests that require its exact spelling.
- Test negative fractions, a lone minus, pasting signed amounts, disabling negative input and clearing the field. Document any change that could alter a user's amount or the meaning of an empty field.

## Verification

Add a regression test through the public API for each fix. Assert both `text` and `number`. For typing regressions, use a real field in a widget test and feed each edit back at the previous selection. Assert the caret and composing range after each relevant step. Include whole-string paste and programmatic assignment as separate cases.

Keep the example runnable with `cd example && flutter run -d chrome`. Exercise valid input such as `1234.5` in an English decimal field, invalid input such as pasted letters, and clearing. Verify the displayed amount and parsed value. Dispose owned controllers.

For a quick check, save this as `test/input_test.dart` and run `flutter test test/input_test.dart`.

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:number_editing_controller/number_editing_controller.dart';

void main() {
  test('decimal input and a paste with no digits', () {
    final field = NumberEditingTextController.decimal(locale: 'en');
    addTearDown(field.dispose);
    field.text = '1234.5';
    expect(field.text, '1,234.5');
    expect(field.number, 1234.5);
    field.text = 'abc';
    expect(field.text, 'abc');
    expect(field.number, isNull);
  });
}
```

Run these commands from the repository root on Flutter 3.19.0 (Dart 3.3.0) and current stable, matching `.github/workflows/checks.yml`. Use `flutter test --coverage` for the VM step on stable.

```sh
flutter pub get
flutter pub get --directory example
dart analyze --fatal-infos
flutter test
flutter test --platform chrome
```

Check a fresh dependency resolution as well as the minimum SDK. Keep the root lockfile ignored and track `example/pubspec.lock`. Verify consumer compilation before changing SDK bounds and synchronize the manifests, README and CI matrix.

### Weekly dependency review

- Review Dependabot updates for the package, example and GitHub Actions. Check release notes for changes to SDK requirements, workflow inputs and behavior in consuming apps.
- Confirm dependency resolution and tests pass on the minimum and stable Flutter versions before merging. For `intl` updates, compare locale patterns, currency symbols, separators and parsed amounts across supported versions.

## Release procedure

1. Choose a patch for compatible fixes, a minor for optional additions, or a major for changes requiring callers to change code, setup or working configurations. Check runtime behavior and SDK support too. Explain breaking changes, migration steps and the previous compatible version in the README and changelog.
2. Align `pubspec.yaml`, the first changelog heading, the README install command and the example lockfile's local package version. Run `bash tool/check_release.sh vMAJOR.MINOR.PATCH` with the actual tag. Review links, topics and license.
3. Run `flutter pub publish --dry-run` on stable from a clean checkout, as in `publish-dry-run.yaml`. Inspect the file list for library sources, documentation, license and runnable example. Exclude generated platform projects, build output, lockfiles, internal instructions and separately hosted media via `.pubignore`. Verify README assets still load.
4. Before tagging, confirm green pull request and main checks, the intended merged commit, pub.dev's automated publishing settings and a required reviewer on GitHub's `pub.dev` environment. Pushing a matching stable `vMAJOR.MINOR.PATCH` tag starts `publish.yaml`. Leave published tags intact.
5. The tag workflow verifies the version and reviewer rule, repeats the SDK matrix and validates the archive. Review the target and results before approving the environment. Only the reusable Dart publishing job receives OIDC token permissions.
6. Confirm the publish job succeeded. Check the [pub.dev package](https://pub.dev/packages/number_editing_controller) for the new version, SDK constraints, dependencies, README and changelog.
