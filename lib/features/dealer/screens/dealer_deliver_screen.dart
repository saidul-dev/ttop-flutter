import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/controllers/dealer_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/models/dealer_models.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/repositories/dealer_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/widgets/dealer_widgets.dart';

/// The seller's delivery form (website: dealer/sales/{id}/deliver): how many of each line to hand over now
/// (more than ordered makes the line bigger), drop a line's undelivered rest, or add products from stock.
/// Pops true when the order changed.
class DealerDeliverScreen extends StatefulWidget {
  final int orderId;
  const DealerDeliverScreen({super.key, required this.orderId});

  @override
  State<DealerDeliverScreen> createState() => _DealerDeliverScreenState();
}

class _DealerDeliverScreenState extends State<DealerDeliverScreen> {
  DealerOrder? _order;
  Map<int, int> _stock = {};
  List<DealerProduct> _addable = [];
  final Map<int, int> _qty = {}; // order_item_id → units now
  final Map<int, int> _add = {}; // product_id → units
  final Set<int> _remove = {};
  bool _loading = true;
  bool _sending = false;
  String? _error;

  DealerRepository get _repo => context.read<DealerController>().repository;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final (order, stock, addable) = await _repo.deliverForm(widget.orderId);
      _order = order;
      _stock = stock;
      _addable = addable;
      // start with what can go: min(still owed, in stock)
      for (final item in order.items) {
        final have = stock[item.productId] ?? 0;
        final units = item.remaining < have ? item.remaining : have;
        if (units > 0) _qty[item.id] = units;
      }
    } on DealerApiException catch (e) {
      _error = e.message;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _submit() async {
    final qty = Map.of(_qty)..removeWhere((k, v) => v <= 0 || _remove.contains(k));
    if (qty.isEmpty && _add.isEmpty && _remove.isEmpty) {
      showDealerSnack(context, 'অন্তত একটি পণ্যের পরিমাণ দিন, অথবা কোনো লাইন বাদ দিন।', error: true);
      return;
    }
    setState(() => _sending = true);
    try {
      final result = await _repo.deliver(widget.orderId, qty: qty, add: _add, remove: _remove.toList());
      if (!mounted) return;
      showDealerSnack(context, result.message);
      Navigator.pop(context, true);
      return;
    } on DealerApiException catch (e) {
      if (mounted) showDealerSnack(context, e.message, error: true);
    }
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _pickProduct() async {
    final available = _addable.where((p) => !_add.containsKey(p.id)).toList();
    if (available.isEmpty) {
      showDealerSnack(context, 'যোগ করার মতো আর কোনো পণ্য স্টকে নেই।', error: true);
      return;
    }
    final picked = await showModalBottomSheet<DealerProduct>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .6,
        builder: (ctx, scroll) => ListView(controller: scroll, children: [
          const Padding(padding: EdgeInsets.all(16), child: Text('পণ্য যোগ করুন', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          ...available.map((p) => ListTile(
                title: Text(p.name),
                subtitle: Text('স্টক: ${p.available} · ${DealerText.money(p.dealerPrice)}'),
                onTap: () => Navigator.pop(ctx, p),
              )),
        ]),
      ),
    );
    if (picked != null) setState(() => _add[picked.id] = 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('ডেলিভারি · অর্ডার #${widget.orderId}')),
      body: DealerAsync(loading: _loading, error: _error, onRetry: _load, builder: () => _body(context)),
      bottomNavigationBar: _order == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: ElevatedButton(
                  onPressed: _sending ? null : _submit,
                  child: _sending
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('ডেলিভারি দিন'),
                ),
              ),
            ),
    );
  }

  Widget _body(BuildContext context) {
    final order = _order!;
    final hint = Theme.of(context).hintColor;
    final openLines = order.items.where((i) => i.remaining > 0 || (_qty[i.id] ?? 0) > 0).toList();

    return ListView(padding: const EdgeInsets.only(bottom: 16), children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text('ক্রেতা: ${order.buyer?.displayName ?? ''}\nযা এখন দেবেন তার আলাদা চালান (বিল) হবে। স্টকের বেশি দেওয়া যাবে না।',
            style: TextStyle(fontSize: 13, color: hint)),
      ),
      ...openLines.map((item) {
        final stock = _stock[item.productId] ?? 0;
        final removed = _remove.contains(item.id);
        return DealerCard(
          child: Opacity(
            opacity: removed ? .45 : 1,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                if (item.remaining > 0)
                  TextButton(
                    onPressed: () => setState(() => removed ? _remove.remove(item.id) : _remove.add(item.id)),
                    child: Text(removed ? 'ফিরিয়ে আনুন' : 'বাকিটা বাদ দিন', style: TextStyle(color: removed ? null : Colors.red.shade700)),
                  ),
              ]),
              DealerRow('অর্ডার / দেওয়া হয়েছে / বাকি', '${item.quantity} / ${item.delivered} / ${item.remaining}'),
              DealerRow('আমার স্টক', '$stock', bold: true),
              if (!removed)
                Row(children: [
                  const Expanded(child: Text('এখন দেবেন', style: TextStyle(fontSize: 13))),
                  DealerQtyField(value: _qty[item.id] ?? 0, max: stock, onChanged: (v) => setState(() => _qty[item.id] = v)),
                ]),
            ]),
          ),
        );
      }),
      if (_add.isNotEmpty) ...[
        const Padding(padding: EdgeInsets.fromLTRB(16, 12, 16, 0), child: Text('নতুন যোগ করা পণ্য', style: TextStyle(fontWeight: FontWeight.bold))),
        ..._add.entries.map((e) {
          final p = _addable.firstWhere((p) => p.id == e.key);
          return DealerCard(
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text('স্টক: ${p.available} · ${DealerText.money(p.priceFor(e.value))}', style: TextStyle(fontSize: 12, color: hint)),
                ]),
              ),
              DealerQtyField(
                value: e.value,
                max: p.available,
                onChanged: (v) => setState(() => v > 0 ? _add[p.id] = v : _add.remove(p.id)),
              ),
            ]),
          );
        }),
      ],
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: OutlinedButton.icon(onPressed: _pickProduct, icon: const Icon(Icons.add), label: const Text('স্টক থেকে পণ্য যোগ করুন')),
      ),
    ]);
  }
}
