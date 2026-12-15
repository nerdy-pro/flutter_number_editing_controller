import 'package:number_editing_controller/number_editing_controller.dart';
import 'package:number_editing_controller_example/material.dart';

class CurrencyInput extends StatefulWidget {
  const CurrencyInput({super.key});

  @override
  State<CurrencyInput> createState() => _CurrencyInputState();
}

class _CurrencyInputState extends State<CurrencyInput> {
  static const _currencies = ['USD', 'JPY', 'KWD', 'EUR', 'GBP', 'TRY'];

  String _currency = 'USD';
  bool _currencyPrecision = false;
  bool _showSymbol = true;
  late NumberEditingTextController _controller = _createController(null);

  NumberEditingTextController _createController(num? amount) =>
      NumberEditingTextController.currency(
        locale: 'en',
        currencyName: _currency,
        useCurrencyFractionDigits: _currencyPrecision,
        showCurrencySymbol: _showSymbol,
        value: amount,
      );

  void _configure(VoidCallback update) {
    final previous = _controller;
    setState(() {
      update();
      // Reformat the original amount, including digits hidden by rounding.
      _controller = _createController(previous.number);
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
                  value: _currency,
                  items: [
                    for (final code in _currencies)
                      DropdownMenuItem(value: code, child: Text(code)),
                  ],
                  onChanged: (code) {
                    if (code != null && code != _currency) {
                      _configure(() => _currency = code);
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
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    controller: _controller,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              margin: EdgeInsets.zero,
              color: theme.colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _controller,
                  builder: (context, value, child) {
                    final amount = _controller.number;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Formatted', style: theme.textTheme.labelLarge),
                        Text(value.text.isEmpty ? '—' : value.text,
                            style: theme.textTheme.headlineSmall),
                        const SizedBox(height: 12),
                        Text('Stored number',
                            style: theme.textTheme.labelLarge),
                        Text(amount?.toString() ?? 'null',
                            style: theme.textTheme.headlineSmall),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Currency precision'),
              subtitle: Text(_currencyPrecision
                  ? 'JPY allows 0 fraction digits, USD 2 and KWD 3.'
                  : 'The English pattern allows 2 fraction digits.'),
              value: _currencyPrecision,
              onChanged: (value) =>
                  _configure(() => _currencyPrecision = value),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Show symbol'),
              value: _showSymbol,
              onChanged: (value) => _configure(() => _showSymbol = value),
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              // The number can change even if the rounded text stays the same.
              onPressed: () => setState(() => _controller.number = 12.6789),
              child: const Text('Try 12.6789'),
            ),
            const SizedBox(height: 8),
            Text(
              'Typing drops extra digits. The button assigns the full amount '
              'and rounds only the display.',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
