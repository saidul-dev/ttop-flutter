import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/controllers/dealer_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/models/dealer_models.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/repositories/dealer_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/widgets/dealer_widgets.dart';

/// A merchant dealer's or dealer's application while an admin checks the payment (website: /dealership/status).
/// After a rejection they can send the payment again with a new transaction ID.
class DealershipStatusBody extends StatefulWidget {
  const DealershipStatusBody({super.key});

  @override
  State<DealershipStatusBody> createState() => _DealershipStatusBodyState();
}

class _DealershipStatusBodyState extends State<DealershipStatusBody> {
  DealershipStatus? _status;
  bool _loading = true;
  String? _error;
  bool _sending = false;
  String? _method;
  final _transaction = TextEditingController();

  DealerRepository get _repo => context.read<DealerController>().repository;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _transaction.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _status = await _repo.dealershipStatus();
      if (_status!.approved && mounted) {
        context.read<DealerController>().refreshSummary();
      }
    } on DealerApiException catch (e) {
      _error = e.message;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _resubmit() async {
    if (_method == null || _transaction.text.trim().isEmpty) {
      showDealerSnack(context, 'পেমেন্ট মেথড ও ট্রানজেকশন আইডি দিন।', error: true);
      return;
    }
    setState(() => _sending = true);
    try {
      final message = await _repo.resubmitDealership(_method!, _transaction.text.trim());
      if (!mounted) return;
      showDealerSnack(context, message ?? 'পেমেন্টের তথ্য পাঠানো হয়েছে।');
      _transaction.clear();
      await _load();
    } on DealerApiException catch (e) {
      if (mounted) showDealerSnack(context, e.message, error: true);
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    return DealerAsync(
      loading: _loading,
      error: _error,
      onRetry: _load,
      builder: () {
        final s = _status!;
        final app = s.application;
        final rejected = app?.status == 'rejected';
        return RefreshIndicator(
          onRefresh: _load,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Icon(rejected ? Icons.cancel_outlined : Icons.hourglass_top, size: 56, color: rejected ? Colors.red : Colors.orange),
            const SizedBox(height: 12),
            Text(
              rejected ? 'আপনার পেমেন্ট গ্রহণ করা হয়নি' : 'আপনার ${DealerText.role(s.role)}শিপ আবেদন যাচাই করা হচ্ছে',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              rejected
                  ? 'নিচে সঠিক পেমেন্টের তথ্য দিয়ে আবার পাঠান।'
                  : 'অ্যাডমিন পেমেন্ট যাচাই করে অনুমোদন দিলে প্যানেল চালু হবে।',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            if (app != null)
              DealerCard(
                margin: EdgeInsets.zero,
                child: Column(children: [
                  if (s.businessName != null) DealerRow('ব্যবসার নাম', s.businessName!),
                  if (s.merchantDealer != null) DealerRow('মার্চেন্ট ডিলার', s.merchantDealer!),
                  if (app.package != null) DealerRow('প্যাকেজ', app.package!),
                  DealerRow('টাকা', DealerText.money(app.amount)),
                  if (app.paymentMethod != null) DealerRow('পেমেন্ট মেথড', app.paymentMethod!),
                  if (app.transactionId != null) DealerRow('ট্রানজেকশন আইডি', app.transactionId!),
                  DealerRow('আবেদনের সময়', DealerText.date(app.createdAt)),
                ]),
              ),
            if (rejected) ...[
              const SizedBox(height: 16),
              if (s.paymentInfo != null && s.paymentInfo!.trim().isNotEmpty)
                DealerCard(margin: EdgeInsets.zero, child: Text(_stripHtml(s.paymentInfo!))),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _method,
                decoration: const InputDecoration(labelText: 'পেমেন্ট মেথড', border: OutlineInputBorder()),
                items: s.paymentMethods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                onChanged: (v) => setState(() => _method = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _transaction,
                decoration: const InputDecoration(labelText: 'ট্রানজেকশন আইডি', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _sending ? null : _resubmit,
                child: _sending
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('আবার পাঠান'),
              ),
            ],
          ]),
        );
      },
    );
  }

  /// The payment info is HTML from the admin's editor.
  static String _stripHtml(String html) => html
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&nbsp;', ' ')
      .trim();
}
