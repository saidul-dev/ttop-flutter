import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/controllers/dealer_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/models/dealer_models.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/repositories/dealer_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_order_details_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/widgets/dealer_widgets.dart';

/// A wholesale order at the dealer price (quantity rates apply).
/// [forBuyer] false: I order from the one above me. true: I (merchant dealer / dealer) order on behalf of
/// one of my dealers / shops from my own stock, and can hand it over at once.
class DealerNewOrderScreen extends StatefulWidget {
  final bool forBuyer;
  const DealerNewOrderScreen({super.key, required this.forBuyer});

  @override
  State<DealerNewOrderScreen> createState() => _DealerNewOrderScreenState();
}

class _DealerNewOrderScreenState extends State<DealerNewOrderScreen> {
  List<DealerProduct> _products = [];
  List<DealerPerson> _buyers = [];
  String _sellerName = '';
  String _buyerLabel = '';
  int? _buyerId;
  bool _deliverNow = true;
  final Map<int, int> _qty = {};
  final _note = TextEditingController();
  final _search = TextEditingController();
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
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (widget.forBuyer) {
        final (label, buyers, products) = await _repo.buyers();
        _buyerLabel = label;
        _buyers = buyers;
        _products = products;
        if (_buyers.length == 1) _buyerId = _buyers.first.id;
      } else {
        final (seller, products) = await _repo.catalog();
        _sellerName = seller;
        _products = products;
      }
    } on DealerApiException catch (e) {
      _error = e.message;
    }
    if (mounted) setState(() => _loading = false);
  }

  double get _total => _qty.entries.fold(0, (sum, e) {
        final p = _products.firstWhere((p) => p.id == e.key);
        return sum + p.priceFor(e.value) * e.value;
      });

  Future<void> _submit() async {
    if (_qty.isEmpty) {
      showDealerSnack(context, 'অন্তত একটি পণ্যের পরিমাণ দিন।', error: true);
      return;
    }
    if (widget.forBuyer && _buyerId == null) {
      showDealerSnack(context, 'কার জন্য অর্ডার, তা বেছে নিন।', error: true);
      return;
    }
    setState(() => _sending = true);
    try {
      final result = widget.forBuyer
          ? await _repo.placeSale(_buyerId!, Map.of(_qty), _note.text, _deliverNow)
          : await _repo.placeOrder(Map.of(_qty), _note.text);
      if (!mounted) return;
      showDealerSnack(context, result.message);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DealerOrderDetailsScreen(orderId: result.data.id)));
      return;
    } on DealerApiException catch (e) {
      if (mounted) showDealerSnack(context, e.message, error: true);
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.forBuyer ? '${DealerText.buyerLabel(_buyerLabel)}ের জন্য অর্ডার' : 'নতুন অর্ডার')),
      body: DealerAsync(
        loading: _loading,
        error: _error,
        onRetry: _load,
        builder: () {
          if (widget.forBuyer && _buyers.isEmpty) {
            return DealerMessage(
              icon: Icons.person_off_outlined,
              text: _buyerLabel == 'shop' ? 'আগে একটি শপ যোগ করুন, তারপর তার জন্য অর্ডার করতে পারবেন।' : 'আপনার কোনো সক্রিয় ডিলার নেই।',
            );
          }
          return Column(children: [
            _top(context),
            Expanded(child: _list(context)),
          ]);
        },
      ),
      bottomNavigationBar: _loading || _error != null ? null : _bottom(context),
    );
  }

  Widget _top(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (widget.forBuyer) ...[
          DropdownButtonFormField<int>(
            value: _buyerId,
            isExpanded: true,
            decoration: InputDecoration(labelText: '${DealerText.buyerLabel(_buyerLabel)} বেছে নিন', border: const OutlineInputBorder(), isDense: true),
            items: _buyers
                .map((b) => DropdownMenuItem(value: b.id, child: Text('${b.displayName} (${b.phone ?? ''})', overflow: TextOverflow.ellipsis)))
                .toList(),
            onChanged: (v) => setState(() => _buyerId = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: _deliverNow,
            onChanged: (v) => setState(() => _deliverNow = v),
            title: const Text('এখনই আমার স্টক থেকে ডেলিভারি দিন'),
          ),
        ] else
          Text('যার থেকে কিনছেন: $_sellerName', style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search), hintText: 'পণ্য খুঁজুন', border: OutlineInputBorder(), isDense: true),
        ),
      ]),
    );
  }

  Widget _list(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final products = q.isEmpty
        ? _products
        : _products.where((p) => p.name.toLowerCase().contains(q) || (p.code ?? '').toLowerCase().contains(q)).toList();
    final stockLabel = widget.forBuyer ? 'আমার স্টক' : 'বিক্রেতার স্টক';
    final hint = Theme.of(context).hintColor;

    if (products.isEmpty) return const DealerMessage(icon: Icons.search_off, text: 'কোনো পণ্য পাওয়া যায়নি');

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 12),
      itemCount: products.length,
      itemBuilder: (context, i) {
        final p = products[i];
        final qty = _qty[p.id] ?? 0;
        return DealerCard(
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('${p.code ?? ''}${p.unit.isNotEmpty ? ' · ${p.unit}' : ''}', style: TextStyle(fontSize: 11, color: hint)),
                const SizedBox(height: 4),
                Text('${DealerText.money(qty > 0 ? p.priceFor(qty) : p.dealerPrice)} / ইউনিট',
                    style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
                if (p.tiers.isNotEmpty)
                  Text(p.tiers.map((t) => '${t.min}${t.max == null ? '+' : '-${t.max}'}: ${DealerText.money(t.price)}').join(', '),
                      style: TextStyle(fontSize: 11, color: hint)),
                Text('$stockLabel: ${p.available}',
                    style: TextStyle(fontSize: 12, color: p.available > 0 ? Colors.green.shade700 : Colors.orange.shade800)),
              ]),
            ),
            DealerQtyField(
              value: qty,
              onChanged: (v) => setState(() => v > 0 ? _qty[p.id] = v : _qty.remove(p.id)),
            ),
          ]),
        );
      },
    );
  }

  Widget _bottom(BuildContext context) {
    final units = _qty.values.fold(0, (a, b) => a + b);
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        decoration: BoxDecoration(color: Theme.of(context).cardColor, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)]),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: _note,
            decoration: const InputDecoration(hintText: 'নোট (ঐচ্ছিক)', isDense: true, border: OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text('${_qty.length}টি পণ্য, $units ইউনিট', style: const TextStyle(fontSize: 12)),
                Text(DealerText.money(_total), style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),
              ]),
            ),
            ElevatedButton(
              onPressed: _sending ? null : _submit,
              child: _sending
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('অর্ডার করুন'),
            ),
          ]),
          if (!widget.forBuyer)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('স্টকে না থাকলেও অর্ডার করা যায়; বিক্রেতা যা আছে তা আগে দেবেন, বাকিটা পরে। যা ডেলিভারি হবে শুধু তার বিল হবে।',
                  style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
            ),
        ]),
      ),
    );
  }
}
