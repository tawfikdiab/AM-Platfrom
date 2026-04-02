import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/portfolio.dart';
import '../core/theme.dart';
import '../core/constants.dart';

final _currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

class HoldingTile extends StatelessWidget {
  final Holding holding;

  const HoldingTile({super.key, required this.holding});

  @override
  Widget build(BuildContext context) {
    final isGain = holding.gainLoss >= 0;
    final color = isGain ? AppTheme.gainColor : AppTheme.lossColor;
    final icon = AppConstants.assetTypeIcons[holding.assetType] ?? '📊';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppTheme.surface,
          child: Text(icon, style: const TextStyle(fontSize: 20)),
        ),
        title: Row(
          children: [
            Text(
              holding.symbol,
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                holding.assetType.toUpperCase(),
                style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${holding.quantity} units @ ${_currency.format(holding.avgBuyPrice)}',
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 2),
            Text(
              '24h: ${holding.dayChangePct >= 0 ? '+' : ''}${holding.dayChangePct.toStringAsFixed(2)}%',
              style: TextStyle(
                fontSize: 11,
                color: holding.dayChangePct >= 0 ? AppTheme.gainColor : AppTheme.lossColor,
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _currency.format(holding.currentValue),
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              '${isGain ? '+' : ''}${holding.gainLossPct.toStringAsFixed(2)}%',
              style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
