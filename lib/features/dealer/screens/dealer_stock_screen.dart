import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/controllers/dealer_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/models/dealer_models.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/repositories/dealer_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/widgets/dealer_widgets.dart';

/// What I hold, its value at the dealer price, and its points (website: dealer/stock).
class DealerStockScreen extends StatefulWidget {
  const DealerStockScreen({super.key});

  @override
  State<DealerStockScreen> createState() => _DealerStockScreenState();
}

class _DealerStockScreenState extends State<DealerStockScreen> {
  DealerStock? _stock;
  bool _loading = true;
  String? _error;

  DealerRepository get _repo => context.read<DealerController>().repository;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _stock == null;
      _error = null;
    });
    try {
      _stock = await _repo.stock();
    } on DealerApiException catch (e) {
      _error = e.message;
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('আমার স্টক')),
      body: DealerAsync(
        loading: _loading,
        error: _stock == null ? _error : null,
        onRetry: _load,
        builder: () {
          final s = _stock!;
          final hint = Theme.of(context).hintColor;
          return RefreshIndicator(
            onRefresh: _load,
            child: ListView(padding: const EdgeInsets.only(bottom: 16), children: [
              DealerCard(
                child: Column(children: [
                  DealerRow('পণ্য', '${s.products}টি'),
                  DealerRow('মোট ইউনিট', '${s.units}'),
                  DealerRow('ডিলার দামে মূল্য', DealerText.money(s.value), bold: true),
                  DealerRow('পয়েন্ট', DealerText.number(s.points)),
                ]),
              ),
              if (s.items.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 60),
                  child: DealerMessage(icon: Icons.inventory_2_outlined, text: 'আপনার স্টকে এখন কিছু নেই।\nঅর্ডার ডেলিভারি পেলে এখানে দেখাবে।'),
                ),
              ...s.items.map((i) => DealerCard(
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(i.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text('${i.code ?? ''} · ${DealerText.money(i.dealerPrice)} · ${DealerText.number(i.points)} পয়েন্ট',
                              style: TextStyle(fontSize: 11, color: hint)),
                        ]),
                      ),
                      Text('${i.quantity} ${i.unit}', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),
                    ]),
                  )),
            ]),
          );
        },
      ),
    );
  }
}
