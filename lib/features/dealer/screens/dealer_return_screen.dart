import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/controllers/dealer_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/models/dealer_models.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/repositories/dealer_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/widgets/dealer_widgets.dart';

/// The seller takes back delivered products the buyer could not sell on (website: dealer/sales/{id}/return).
/// Not for shops: their points have already been shared out. Pops true when something came back.
class DealerReturnScreen extends StatefulWidget {
  final int orderId;
  const DealerReturnScreen({super.key, required this.orderId});

  @override
  State<DealerReturnScreen> createState() => _DealerReturnScreenState();
}

class _DealerReturnScreenState extends State<DealerReturnScreen> {
  DealerOrder? _order;
  List<DealerOrderItem> _lines = [];
  final Map<int, int> _qty = {};
  final _note = TextEditingController();
  bool _loading = true;
  bool _sending = false;
  String? _error;

  DealerRepository get _repo => context.read<DealerController>().repository;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final (order, lines) = await _repo.returnForm(widget.orderId);
      _order = order;
      _lines = lines;
    } on DealerApiException catch (e) {
      _error = e.message;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _submit() async {
    final qty = Map.of(_qty)..removeWhere((k, v) => v <= 0);
    if (qty.isEmpty) {
      showDealerSnack(context, 'অন্তত একটি পণ্যের কত ফেরত এসেছে তা দিন।', error: true);
      return;
    }
    setState(() => _sending = true);
    try {
      final result = await _repo.takeBack(widget.orderId, qty, _note.text);
      if (!mounted) return;
      showDealerSnack(context, result.message);
      Navigator.pop(context, true);
      return;
    } on DealerApiException catch (e) {
      if (mounted) showDealerSnack(context, e.message, error: true);
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final hint = Theme.of(context).hintColor;
    return Scaffold(
      appBar: AppBar(title: Text('ফেরত · অর্ডার #${widget.orderId}')),
      body: DealerAsync(
        loading: _loading,
        error: _error,
        onRetry: _load,
        builder: () => ListView(padding: const EdgeInsets.only(bottom: 16), children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text('${_order?.buyer?.displayName ?? 'ক্রেতা'} যা বিক্রি করতে পারেননি তা ফেরত নিন। স্টক আপনার কাছে ফিরবে এবং বিল সেই অনুযায়ী কমবে।',
                style: TextStyle(fontSize: 13, color: hint)),
          ),
          ..._lines.map((l) {
            final max = l.returnable < l.buyerHolds ? l.returnable : l.buyerHolds;
            return DealerCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                DealerRow('ডেলিভারি হয়েছে / আগে ফেরত', '${l.delivered} / ${l.returned}'),
                DealerRow('ক্রেতার কাছে আছে', '${l.buyerHolds}'),
                DealerRow('দাম', DealerText.money(l.unitPrice)),
                Row(children: [
                  const Expanded(child: Text('ফেরত আসছে', style: TextStyle(fontSize: 13))),
                  DealerQtyField(value: _qty[l.id] ?? 0, max: max, onChanged: (v) => setState(() => _qty[l.id] = v)),
                ]),
              ]),
            );
          }),
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _note,
              decoration: const InputDecoration(labelText: 'কারণ / নোট (ঐচ্ছিক)', border: OutlineInputBorder()),
            ),
          ),
        ]),
      ),
      bottomNavigationBar: _order == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: ElevatedButton(
                  onPressed: _sending ? null : _submit,
                  child: _sending
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('ফেরত নিন'),
                ),
              ),
            ),
    );
  }
}
