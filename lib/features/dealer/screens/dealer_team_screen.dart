import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/controllers/dealer_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/models/dealer_models.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/repositories/dealer_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/widgets/dealer_widgets.dart';

/// Who is above and below me in the chain (website: dealer/team).
class DealerTeamScreen extends StatefulWidget {
  const DealerTeamScreen({super.key});

  @override
  State<DealerTeamScreen> createState() => _DealerTeamScreenState();
}

class _DealerTeamScreenState extends State<DealerTeamScreen> {
  DealerTeam? _team;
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
      _loading = _team == null;
      _error = null;
    });
    try {
      _team = await _repo.team();
    } on DealerApiException catch (e) {
      _error = e.message;
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('আমার টিম')),
      body: DealerAsync(
        loading: _loading,
        error: _team == null ? _error : null,
        onRetry: _load,
        builder: () {
          final t = _team!;
          return RefreshIndicator(
            onRefresh: _load,
            child: ListView(padding: const EdgeInsets.only(bottom: 16), children: [
              if (t.above != null) ...[
                _title(t.aboveLabel == 'merchant_dealer' ? 'আমার মার্চেন্ট ডিলার' : 'আমার ডিলার'),
                _person(context, t.above!),
              ],
              if (t.belowLabel != null) ...[
                _title('${t.belowLabel == 'dealers' ? 'আমার ডিলার' : 'আমার শপ'} (${t.below.length})'),
                if (t.below.isEmpty)
                  const Padding(padding: EdgeInsets.all(24), child: DealerMessage(icon: Icons.group_off_outlined, text: 'এখনো কেউ নেই')),
                ...t.below.map((p) => _person(context, p, showOrders: true)),
              ],
            ]),
          );
        },
      ),
    );
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      );

  Widget _person(BuildContext context, DealerPerson p, {bool showOrders = false}) {
    final hint = Theme.of(context).hintColor;
    return DealerCard(
      child: Row(children: [
        CircleAvatar(
          backgroundColor: Theme.of(context).primaryColor.withOpacity(.1),
          child: Icon(p.role == DealerRoles.shop ? Icons.storefront : Icons.person, color: Theme.of(context).primaryColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
            if (p.businessName != null && p.businessName != p.name) Text(p.name, style: TextStyle(fontSize: 12, color: hint)),
            Text('${DealerText.role(p.role)}${p.isActive ? '' : ' · নিষ্ক্রিয়'}${showOrders ? ' · ${p.ordersCount}টি অর্ডার' : ''}',
                style: TextStyle(fontSize: 12, color: p.isActive ? hint : Colors.red)),
          ]),
        ),
        if (p.phone != null)
          IconButton(
            icon: Icon(Icons.call, color: Colors.green.shade700),
            onPressed: () => launchUrl(Uri(scheme: 'tel', path: p.phone)),
          ),
      ]),
    );
  }
}
