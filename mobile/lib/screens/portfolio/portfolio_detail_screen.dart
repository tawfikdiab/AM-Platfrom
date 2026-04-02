import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../providers/portfolio_provider.dart';
import '../../widgets/holding_tile.dart';
import '../../widgets/allocation_chart.dart';

final _currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

class PortfolioDetailScreen extends ConsumerWidget {
  final int portfolioId;
  const PortfolioDetailScreen({super.key, required this.portfolioId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final holdingsAsync = ref.watch(holdingsProvider(portfolioId));
    final perfAsync = ref.watch(performanceProvider(portfolioId));

    return Scaffold(
      appBar: AppBar(
        title: perfAsync.whenData((p) => null).valueOrNull != null
            ? const Text('Portfolio')
            : const Text('Portfolio'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.go('/portfolios/$portfolioId/transactions'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(holdingsProvider(portfolioId));
          ref.invalidate(performanceProvider(portfolioId));
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Performance Summary
            perfAsync.when(
              loading: () => const Card(child: Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))),
              error: (e, _) => const SizedBox.shrink(),
              data: (perf) {
                final isGain = perf.totalGainLoss >= 0;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          _currency.format(perf.totalValue),
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isGain ? Icons.trending_up : Icons.trending_down,
                              color: isGain ? AppTheme.gainColor : AppTheme.lossColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${isGain ? '+' : ''}${_currency.format(perf.totalGainLoss)} '
                              '(${perf.totalGainLossPct.toStringAsFixed(2)}%)',
                              style: TextStyle(
                                color: isGain ? AppTheme.gainColor : AppTheme.lossColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Cost basis: ${_currency.format(perf.totalCost)}',
                          style: const TextStyle(color: AppTheme.textSecondary),
                        ),
                        if (perf.allocationByType.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          AllocationChart(
                            data: perf.allocationByType,
                            title: 'Asset Allocation',
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Holdings', style: Theme.of(context).textTheme.titleLarge),
                TextButton.icon(
                  onPressed: () => context.go('/portfolios/$portfolioId/add-transaction'),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                ),
              ],
            ),
            holdingsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Column(
                  children: [
                    const Text('Failed to load holdings'),
                    TextButton(
                      onPressed: () => ref.invalidate(holdingsProvider(portfolioId)),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (holdings) {
                if (holdings.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(Icons.inbox_outlined, size: 48, color: AppTheme.textSecondary),
                        SizedBox(height: 8),
                        Text(
                          'No holdings yet.\nAdd a buy transaction to get started.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  );
                }
                final sorted = [...holdings]
                  ..sort((a, b) => b.currentValue.compareTo(a.currentValue));
                return Column(
                  children: sorted.map((h) => HoldingTile(holding: h)).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
