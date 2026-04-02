import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/theme.dart';

final _currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
final _pct = NumberFormat('+#,##0.00;-#,##0.00');

class ValueCard extends StatelessWidget {
  final String label;
  final double value;
  final double? change;
  final bool isCurrency;

  const ValueCard({
    super.key,
    required this.label,
    required this.value,
    this.change,
    this.isCurrency = true,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = (change ?? value) >= 0;
    final changeColor = isPositive ? AppTheme.gainColor : AppTheme.lossColor;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text(
              isCurrency ? _currency.format(value) : '${value.toStringAsFixed(2)}%',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
            ),
            if (change != null) ...[
              const SizedBox(height: 4),
              Text(
                '${_pct.format(change)}%',
                style: TextStyle(color: changeColor, fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
