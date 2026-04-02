import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/portfolio_provider.dart';
import '../../widgets/allocation_chart.dart';

final _currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).valueOrNull;
    final portfoliosAsync = ref.watch(portfoliosProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Hello, ${user?.name.split(' ').first ?? ''}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
      body: portfoliosAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: AppTheme.lossColor, size: 48),
              const SizedBox(height: 8),
              Text('Failed to load data', style: Theme.of(context).textTheme.bodyMedium),
              TextButton(
                onPressed: () => ref.invalidate(portfoliosProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (portfolios) {
          if (portfolios.isEmpty) {
            return _EmptyDashboard(onTap: () => context.go('/portfolios'));
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(portfoliosProvider);
              for (final p in portfolios) {
                ref.invalidate(performanceProvider(p.id));
              }
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _TotalValueSummary(portfolios: portfolios),
                const SizedBox(height: 16),
                Text('Your Portfolios', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                ...portfolios.map((p) => _PortfolioCard(portfolio: p)),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/portfolios/new'),
        icon: const Icon(Icons.add),
        label: const Text('New Portfolio'),
        backgroundColor: AppTheme.primary,
      ),
    );
  }
}

class _TotalValueSummary extends ConsumerWidget {
  final List portfolios;
  const _TotalValueSummary({required this.portfolios});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Fetch performance for all portfolios and sum up
    double totalValue = 0;
    double totalCost = 0;
    Map<String, double> typeAlloc = {};

    for (final p in portfolios) {
      final perf = ref.watch(performanceProvider(p.id));
      perf.whenData((data) {
        totalValue += data.totalValue;
        totalCost += data.totalCost;
        data.allocationByType.forEach((k, v) {
          typeAlloc[k] = (typeAlloc[k] ?? 0) + v;
        });
      });
    }

    final gainLoss = totalValue - totalCost;
    final gainLossPct = totalCost > 0 ? (gainLoss / totalCost * 100) : 0.0;
    final isPositive = gainLoss >= 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Total Portfolio Value', style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 8),
            Text(
              _currency.format(totalValue),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  isPositive ? Icons.trending_up : Icons.trending_down,
                  color: isPositive ? AppTheme.gainColor : AppTheme.lossColor,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  '${isPositive ? '+' : ''}${_currency.format(gainLoss)} '
                  '(${gainLossPct.toStringAsFixed(2)}%)',
                  style: TextStyle(
                    color: isPositive ? AppTheme.gainColor : AppTheme.lossColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (typeAlloc.isNotEmpty) ...[
              const SizedBox(height: 16),
              AllocationChart(data: typeAlloc, title: 'Allocation by Type'),
            ],
          ],
        ),
      ),
    );
  }
}

class _PortfolioCard extends ConsumerWidget {
  final dynamic portfolio;
  const _PortfolioCard({required this.portfolio});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfAsync = ref.watch(performanceProvider(portfolio.id));

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.go('/portfolios/${portfolio.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.folder_open, color: AppTheme.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      portfolio.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                ],
              ),
              if (portfolio.description != null) ...[
                const SizedBox(height: 4),
                Text(portfolio.description!, style: Theme.of(context).textTheme.bodyMedium),
              ],
              const SizedBox(height: 12),
              perfAsync.when(
                loading: () => const LinearProgressIndicator(minHeight: 2),
                error: (_, __) => const Text('—', style: TextStyle(color: AppTheme.textSecondary)),
                data: (perf) {
                  final isGain = perf.totalGainLoss >= 0;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _currency.format(perf.totalValue),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${isGain ? '+' : ''}${perf.totalGainLossPct.toStringAsFixed(2)}%',
                            style: TextStyle(
                              color: isGain ? AppTheme.gainColor : AppTheme.lossColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${perf.holdingCount} holdings',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyDashboard extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptyDashboard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.show_chart_rounded, size: 80, color: AppTheme.primary),
          const SizedBox(height: 16),
          Text('No portfolios yet', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Create your first portfolio to start tracking your investments',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.add),
            label: const Text('Create Portfolio'),
          ),
        ],
      ),
    );
  }
}
