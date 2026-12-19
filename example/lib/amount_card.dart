import 'package:number_editing_controller/number_editing_controller.dart';
import 'package:number_editing_controller_example/material.dart';

class AmountCard extends StatelessWidget {
  const AmountCard({super.key, required this.controller});

  final NumberEditingTextController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, child) {
            final amount = controller.number;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Formatted', style: theme.textTheme.labelLarge),
                Text(value.text.isEmpty ? '—' : value.text,
                    style: theme.textTheme.headlineSmall),
                const SizedBox(height: 12),
                Text('Stored number', style: theme.textTheme.labelLarge),
                Text(amount?.toString() ?? 'null',
                    style: theme.textTheme.headlineSmall),
              ],
            );
          },
        ),
      ),
    );
  }
}
