import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/controllers/dealer_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/models/dealer_models.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/repositories/dealer_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_deliver_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_return_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/widgets/dealer_widgets.dart';

/// One order: its lines, every hand-over (challan) and return, and what this user may do with it.
/// The buyer or seller can cancel what has not been delivered; only the seller delivers or takes back.
class DealerOrderDetailsScreen extends StatefulWidget {
  final int orderId;
  const DealerOrderDetailsScreen({super.key, required this.orderId});

  @override
  State<DealerOrderDetailsScreen> createState() => _DealerOrderDetailsScreenState();
}

class _DealerOrderDetailsScreenState extends State<DealerOrderDetailsScreen> {
  DealerOrder? _order;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  DealerRepository get _repo => context.read<DealerController>().repository;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _order == null;
      _error = null;
    });
    try {
      _order = await _repo.order(widget.orderId);
    } on DealerApiException catch (e) {
      _error = e.message;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _cancel() async {
    final order = _order!;
    final ok = await confirmDealerAction(
      context,
      'অর্ডার বাতিল করবেন?',
      order.status == 'partial'
          ? 'যা এখনো ডেলিভারি হয়নি তা বাতিল হবে। যা ডেলিভারি হয়েছে তার বিল থাকবে।'
          : 'অর্ডার #${order.id} বাতিল হবে।',
      confirm: 'বাতিল করুন',
    );
    if (!ok) return;
    await _act(() => _repo.cancel(order.id));
  }

  Future<void> _deliverAll() async {
    final ok = await confirmDealerAction(context, 'স্টকে যা আছে সব ডেলিভারি দেবেন?',
        'প্রতিটি পণ্যের যতটুকু বাকি এবং আপনার স্টকে আছে, ততটুকু ডেলিভারি হবে। বাকিটা পরে দিতে পারবেন।',
        confirm: 'ডেলিভারি দিন');
    if (!ok) return;
    await _act(() => _repo.deliver(_order!.id));
  }

  Future<void> _act(Future<DealerResult<DealerOrder>> Function() call) async {
    setState(() => _busy = true);
    try {
      final result = await call();
      _order = result.data;
      if (mounted) showDealerSnack(context, result.message);
    } on DealerApiException catch (e) {
      if (mounted) showDealerSnack(context, e.message, error: true);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _open(Widget screen) async {
    final changed = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => screen));
    if (changed == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('অর্ডার #${widget.orderId}')),
      body: DealerAsync(
        loading: _loading,
        error: _order == null ? _error : null,
        onRetry: _load,
        builder: () => RefreshIndicator(onRefresh: _load, child: _body(context, _order!)),
      ),
      bottomNavigationBar: _order == null ? null : _actions(context, _order!),
    );
  }

  Widget _body(BuildContext context, DealerOrder o) {
    final hint = Theme.of(context).hintColor;
    return ListView(padding: const EdgeInsets.only(bottom: 16), children: [
      if (o.following)
        Container(
          margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
          child: Text('${o.buyer?.displayName ?? 'ক্রেতা'} আপনার টিমে আছে, তাই অর্ডারটি দেখতে পাচ্ছেন। শুধু ${o.sellerName} ডেলিভারি দিতে পারবেন।',
              style: TextStyle(color: Colors.blue.shade900, fontSize: 13)),
        ),
      DealerCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('অর্ডার #${o.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const Spacer(),
            DealerStatusChip(order: o),
          ]),
          const SizedBox(height: 8),
          if (o.buyer != null) DealerRow('ক্রেতা', '${o.buyer!.displayName} (${DealerText.role(o.buyer!.role)})'),
          if (o.buyer?.phone != null) DealerRow('ক্রেতার মোবাইল', o.buyer!.phone!),
          DealerRow('বিক্রেতা', o.sellerName),
          DealerRow('অর্ডারের সময়', DealerText.date(o.createdAt)),
          if (o.deliveredAt != null) DealerRow('শেষ ডেলিভারি', DealerText.date(o.deliveredAt)),
          const Divider(),
          DealerRow('অর্ডার মোট', DealerText.money(o.orderTotal), bold: true),
          DealerRow('বিল (যা ডেলিভারি হয়েছে)', DealerText.money(o.billedTotal)),
          DealerRow('পয়েন্ট', '${DealerText.number(o.billedPoints)} / ${DealerText.number(o.totalPoints)}'),
          if (o.note != null && o.note!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('নোট: ${o.note}', style: TextStyle(fontSize: 13, color: hint)),
          ],
        ]),
      ),
      _section('পণ্য'),
      ...o.items.map((i) => DealerCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(i.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              if (i.code != null) Text(i.code!, style: TextStyle(fontSize: 11, color: hint)),
              const SizedBox(height: 4),
              DealerRow('দাম × পরিমাণ', '${DealerText.money(i.unitPrice)} × ${i.quantity} ${i.unit}'),
              DealerRow('মোট', DealerText.money(i.totalPrice), bold: true),
              DealerRow('ডেলিভারি হয়েছে', '${i.delivered}'),
              if (i.remaining > 0) DealerRow('বাকি', '${i.remaining}'),
              if (i.returned > 0) DealerRow('ফেরত এসেছে', '${i.returned}'),
              if (i.sellerStock != null) DealerRow('আপনার স্টকে আছে', '${i.sellerStock}'),
            ]),
          )),
      if (o.deliveries.isNotEmpty) ...[
        _section('ডেলিভারি (চালান)'),
        ...o.deliveries.asMap().entries.map((e) => _handover(context, 'চালান ${e.key + 1}', e.value)),
      ],
      if (o.returns.isNotEmpty) ...[
        _section('ফেরত'),
        ...o.returns.asMap().entries.map((e) => _handover(context, 'ফেরত ${e.key + 1}', e.value, negative: true)),
      ],
    ]);
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
        child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      );

  Widget _handover(BuildContext context, String title, DealerHandover h, {bool negative = false}) {
    final hint = Theme.of(context).hintColor;
    return DealerCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          Text('${negative ? '−' : ''}${DealerText.money(h.amount)}',
              style: TextStyle(fontWeight: FontWeight.bold, color: negative ? Colors.red.shade700 : Colors.green.shade700)),
        ]),
        Text('${DealerText.date(h.createdAt)}${h.by != null ? ' · ${h.by}' : ''}', style: TextStyle(fontSize: 11, color: hint)),
        const SizedBox(height: 4),
        ...h.items.map((l) => DealerRow('${l.name} × ${l.quantity}', DealerText.money(l.totalPrice))),
        if (h.note != null && h.note!.isNotEmpty) Text('নোট: ${h.note}', style: TextStyle(fontSize: 12, color: hint)),
      ]),
    );
  }

  Widget? _actions(BuildContext context, DealerOrder o) {
    if (!o.canDeliver && !o.canCancel && !o.canTakeBack) return null;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: _busy
            ? const SizedBox(height: 48, child: Center(child: CircularProgressIndicator()))
            : Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                if (o.canDeliver) ...[
                  ElevatedButton.icon(
                    onPressed: _deliverAll,
                    icon: const Icon(Icons.local_shipping_outlined, size: 18),
                    label: const Text('স্টক থেকে সব দিন'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _open(DealerDeliverScreen(orderId: o.id)),
                    icon: const Icon(Icons.edit_note, size: 18),
                    label: const Text('বেছে ডেলিভারি'),
                  ),
                ],
                if (o.canTakeBack)
                  OutlinedButton.icon(
                    onPressed: () => _open(DealerReturnScreen(orderId: o.id)),
                    icon: const Icon(Icons.undo, size: 18),
                    label: const Text('ফেরত নিন'),
                  ),
                if (o.canCancel)
                  TextButton.icon(
                    onPressed: _cancel,
                    style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('বাতিল'),
                  ),
              ]),
      ),
    );
  }
}
