import 'package:number_editing_controller/number_editing_controller.dart';
import 'package:number_editing_controller_example/amount_card.dart';
import 'package:number_editing_controller_example/material.dart';

class IntegerInput extends StatefulWidget {
  const IntegerInput({super.key, this.initialValue});

  static const sampleAmount = 123456789;

  final int? initialValue;

  @override
  State<IntegerInput> createState() => _IntegerInputState();
}

class _IntegerInputState extends State<IntegerInput> {
  bool _useLocaleGrouping = true;
  late NumberEditingTextController _controller =
      NumberEditingTextController.integer(
    locale: 'en_IN',
    value: widget.initialValue,
  );

  void _setGrouping(bool enabled) {
    final previous = _controller;
    final next = NumberEditingTextController.integer(
      locale: previous.locale,
      allowNegative: previous.allowNegative,
      useLocaleGrouping: enabled,
      value: previous.number,
    );
    // Keep an unfinished sign or invalid paste visible until the next edit.
    if (previous.number == null || previous.text == '-') {
      next.value = previous.value;
    }
    setState(() {
      _useLocaleGrouping = enabled;
      _controller = next;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ListView(
          padding: const EdgeInsets.all(20),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            Row(
              children: [
                DropdownButton<String>(
                  value: _controller.locale,
                  items: [
                    for (final locale in const ['en_IN', 'en_US', 'de'])
                      DropdownMenuItem(value: locale, child: Text(locale)),
                  ],
                  onChanged: (locale) {
                    if (locale != null) {
                      setState(() => _controller.locale = locale);
                    }
                  },
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      border: OutlineInputBorder(),
                    ),
                    style: theme.textTheme.titleLarge,
                    keyboardType: TextInputType.numberWithOptions(
                      signed: _controller.allowNegative,
                    ),
                    controller: _controller,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AmountCard(controller: _controller),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Locale grouping'),
              subtitle: const Text(
                'Choose en_IN and toggle to compare lakh and crore grouping '
                'with groups of three.',
              ),
              value: _useLocaleGrouping,
              onChanged: _setGrouping,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Allow negative'),
              value: _controller.allowNegative,
              onChanged: (value) =>
                  setState(() => _controller.allowNegative = value),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: [
                FilledButton.tonal(
                  onPressed: () =>
                      _controller.number = IntegerInput.sampleAmount,
                  child: const Text('Try ${IntegerInput.sampleAmount}'),
                ),
                TextButton(
                  onPressed: _controller.clear,
                  child: const Text('Clear'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
