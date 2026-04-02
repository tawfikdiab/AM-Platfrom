import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../providers/portfolio_provider.dart';
import '../../providers/services_provider.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  final int portfolioId;
  const AddTransactionScreen({super.key, required this.portfolioId});

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _symbolCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String _assetType = 'stock';
  String _txType = 'buy';
  bool _isLoading = false;
  String? _error;
  List<Map<String, dynamic>> _searchResults = [];
  bool _searching = false;

  @override
  void dispose() {
    _symbolCtrl.dispose();
    _nameCtrl.dispose();
    _quantityCtrl.dispose();
    _priceCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _searchSymbols(String query) async {
    if (query.length < 2) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() => _searching = true);
    try {
      final results = await ref.read(marketServiceProvider).searchSymbols(query);
      setState(() => _searchResults = results);
    } catch (_) {
    } finally {
      setState(() => _searching = false);
    }
  }

  Future<void> _fetchCurrentPrice() async {
    final symbol = _symbolCtrl.text.trim();
    if (symbol.isEmpty) return;
    try {
      final data = await ref.read(marketServiceProvider).getPrice(symbol, _assetType);
      final price = data['price'] as num?;
      if (price != null && price > 0) {
        _priceCtrl.text = price.toStringAsFixed(2);
      }
    } catch (_) {}
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {_isLoading = true; _error = null;});
    try {
      await ref.read(portfolioServiceProvider).createTransaction(
            widget.portfolioId,
            symbol: _symbolCtrl.text.trim().toUpperCase(),
            name: _nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim(),
            assetType: _assetType,
            transactionType: _txType,
            quantity: double.parse(_quantityCtrl.text),
            price: double.parse(_priceCtrl.text),
            notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          );
      ref.invalidate(holdingsProvider(widget.portfolioId));
      ref.invalidate(performanceProvider(widget.portfolioId));
      ref.invalidate(transactionsProvider(widget.portfolioId));
      if (mounted) context.go('/portfolios/${widget.portfolioId}');
    } catch (e) {
      setState(() => _error = e.toString().replaceAll('DioException', '').trim());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Transaction')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Buy / Sell Toggle
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: ['buy', 'sell'].map((type) {
                  final isSelected = _txType == type;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _txType = type),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (type == 'buy' ? AppTheme.gainColor : AppTheme.lossColor)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          type.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Asset Type
            DropdownButtonFormField<String>(
              value: _assetType,
              decoration: const InputDecoration(labelText: 'Asset Type'),
              dropdownColor: AppTheme.cardColor,
              items: AppConstants.assetTypes.map((t) {
                return DropdownMenuItem(
                  value: t,
                  child: Text('${AppConstants.assetTypeIcons[t]} ${AppConstants.assetTypeLabels[t]}'),
                );
              }).toList(),
              onChanged: (v) => setState(() => _assetType = v!),
            ),
            const SizedBox(height: 16),

            // Symbol search
            TextFormField(
              controller: _symbolCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText: 'Symbol (e.g. AAPL, BTC)',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.price_check),
                  onPressed: _fetchCurrentPrice,
                  tooltip: 'Fetch current price',
                ),
              ),
              onChanged: _searchSymbols,
              validator: (v) => v == null || v.isEmpty ? 'Enter a symbol' : null,
            ),
            if (_searching)
              const LinearProgressIndicator(minHeight: 2),
            if (_searchResults.isNotEmpty)
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: _searchResults.take(5).map((r) {
                    return ListTile(
                      dense: true,
                      title: Text('${r['symbol']} — ${r['name'] ?? ''}'),
                      subtitle: Text(r['type'] ?? ''),
                      onTap: () {
                        _symbolCtrl.text = r['symbol'];
                        _nameCtrl.text = r['name'] ?? '';
                        if (r['type'] != null) {
                          final t = r['type'].toString().toLowerCase();
                          if (AppConstants.assetTypes.contains(t)) {
                            setState(() => _assetType = t);
                          }
                        }
                        setState(() => _searchResults = []);
                        _fetchCurrentPrice();
                      },
                    );
                  }).toList(),
                ),
              ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Asset Name (optional)'),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantityCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Quantity'),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Required';
                      if (double.tryParse(v) == null || double.parse(v) <= 0) return 'Invalid';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Price (USD)',
                      prefixText: '\$',
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Required';
                      if (double.tryParse(v) == null || double.parse(v) <= 0) return 'Invalid';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _notesCtrl,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 8),

            // Total preview
            if (_quantityCtrl.text.isNotEmpty && _priceCtrl.text.isNotEmpty)
              Builder(builder: (ctx) {
                final qty = double.tryParse(_quantityCtrl.text) ?? 0;
                final price = double.tryParse(_priceCtrl.text) ?? 0;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Total: \$${(qty * price).toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                    textAlign: TextAlign.right,
                  ),
                );
              }),

            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: AppTheme.lossColor)),
            ],
            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _txType == 'buy' ? AppTheme.gainColor : AppTheme.lossColor,
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text('${_txType.toUpperCase()} ${_symbolCtrl.text.toUpperCase()}'),
            ),
          ],
        ),
      ),
    );
  }
}
