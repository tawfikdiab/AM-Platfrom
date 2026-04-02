import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../providers/portfolio_provider.dart';

final _currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
final _date = DateFormat('MMM dd, yyyy HH:mm');

class TransactionHistoryScreen extends ConsumerWidget {
  final int portfolioId;
  const TransactionHistoryScreen({super.key, required this.portfolioId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txAsync = ref.watch(transactionsProvider(portfolioId));

    return Scaffold(
      appBar: AppBar(title: const Text('Transaction History')),
      body: txAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Failed to load transactions'),
              TextButton(
                onPressed: () => ref.invalidate(transactionsProvider(portfolioId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (transactions) {
          if (transactions.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.receipt_long_outlined, size: 64, color: AppTheme.textSecondary),
                  SizedBox(height: 16),
                  Text('No transactions yet', style: TextStyle(color: AppTheme.textSecondary)),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(transactionsProvider(portfolioId)),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: transactions.length,
              itemBuilder: (context, i) {
                final tx = transactions[i];
                final isBuy = tx.transactionType == 'buy';
                final color = isBuy ? AppTheme.gainColor : AppTheme.lossColor;
                final parsedDate = DateTime.tryParse(tx.timestamp);

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: color.withOpacity(0.15),
                      child: Icon(
                        isBuy ? Icons.arrow_downward : Icons.arrow_upward,
                        color: color,
                        size: 20,
                      ),
                    ),
                    title: Row(
                      children: [
                        Text(
                          tx.symbol,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            tx.transactionType.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              color: color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 2),
                        Text(
                          '${tx.quantity} @ ${_currency.format(tx.price)}',
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                        ),
                        if (parsedDate != null)
                          Text(
                            _date.format(parsedDate),
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                          ),
                        if (tx.notes != null && tx.notes!.isNotEmpty)
                          Text(
                            tx.notes!,
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11, fontStyle: FontStyle.italic),
                          ),
                      ],
                    ),
                    trailing: Text(
                      _currency.format(tx.totalValue),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: color,
                        fontSize: 15,
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
