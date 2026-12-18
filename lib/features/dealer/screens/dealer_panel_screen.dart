import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/controllers/dealer_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/models/dealer_models.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_new_order_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_orders_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_shops_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_stock_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_team_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealership_status_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/widgets/dealer_widgets.dart';

/// Home of the partner panel: what needs attention, and the menus this role has (as the website's /dealer pages).
class DealerPanelScreen extends StatefulWidget {
  const DealerPanelScreen({super.key});

  @override
  State<DealerPanelScreen> createState() => _DealerPanelScreenState();
}

class _DealerPanelScreenState extends State<DealerPanelScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<DealerController>().refreshSummary());
  }

  @override
  Widget build(BuildContext context) {
    final role = context.read<AuthController>().userData?.role;

    return Consumer<DealerController>(builder: (context, controller, _) {
      final summary = controller.summary;
      return Scaffold(
        appBar: AppBar(title: Text(DealerText.panelTitle(summary?.role ?? role))),
        body: DealerAsync(
          loading: controller.loading && summary == null,
          error: summary == null ? controller.error : null,
          onRetry: controller.refreshSummary,
          builder: () {
            if (summary == null) return const SizedBox();
            if (!summary.approved) {
              return summary.role == DealerRoles.shop
                  ? const DealerMessage(icon: Icons.lock_outline, text: 'আপনার শপ অ্যাকাউন্ট এখন বন্ধ আছে। আপনার ডিলারের সাথে যোগাযোগ করুন।')
                  : const DealershipStatusBody();
            }
            return RefreshIndicator(onRefresh: controller.refreshSummary, child: _menu(context, summary));
          },
        ),
      );
    });
  }

  Widget _menu(BuildContext context, DealerSummary s) {
    final tiles = <_Tile>[
      _Tile(Icons.shopping_bag_outlined, 'আমার অর্ডার', 'যা কিনেছি', badge: s.openPurchases,
          open: () => const DealerOrdersScreen(kind: 'orders')),
      _Tile(Icons.add_shopping_cart, 'নতুন অর্ডার', s.buysFrom ?? '', open: () => const DealerNewOrderScreen(forBuyer: false)),
      if (s.canSell) ...[
        _Tile(Icons.local_shipping_outlined, 'বিক্রয় অর্ডার', s.role == DealerRoles.merchantDealer ? 'ডিলারদের অর্ডার' : 'শপের অর্ডার',
            badge: s.openSales, open: () => const DealerOrdersScreen(kind: 'sales')),
        _Tile(Icons.post_add, s.role == DealerRoles.merchantDealer ? 'ডিলারের জন্য অর্ডার' : 'শপের জন্য অর্ডার', 'তাদের হয়ে অর্ডার',
            open: () => const DealerNewOrderScreen(forBuyer: true)),
      ],
      _Tile(Icons.inventory_2_outlined, 'আমার স্টক', '${s.stockProducts}টি পণ্য, ${s.stockUnits} ইউনিট', open: () => const DealerStockScreen()),
      _Tile(Icons.groups_outlined, 'আমার টিম', 'উপরে ও নিচে কারা', open: () => const DealerTeamScreen()),
      if (s.canSeeNetwork)
        _Tile(Icons.account_tree_outlined, 'নেটওয়ার্ক অর্ডার', 'ডিলারদের শপের অর্ডার', open: () => const DealerOrdersScreen(kind: 'network')),
      if (s.canManageShops) _Tile(Icons.storefront_outlined, 'আমার শপ', 'শপ যোগ ও এডিট', open: () => const DealerShopsScreen()),
    ];

    return ListView(padding: const EdgeInsets.all(12), children: [
      _header(context, s),
      const SizedBox(height: 12),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.35,
        children: tiles.map((t) => _tile(context, t)).toList(),
      ),
    ]);
  }

  Widget _header(BuildContext context, DealerSummary s) {
    final primary = Theme.of(context).primaryColor;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: primary.withOpacity(.08), borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(s.businessName?.isNotEmpty == true ? s.businessName! : context.read<AuthController>().userData?.name ?? '',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(DealerText.role(s.role), style: TextStyle(color: primary, fontWeight: FontWeight.w600)),
        if (s.buysFrom != null) ...[
          const SizedBox(height: 4),
          Text('যার থেকে কিনি: ${s.buysFrom}', style: const TextStyle(fontSize: 13)),
        ] else if (s.role != DealerRoles.merchantDealer) ...[
          const SizedBox(height: 4),
          const Text('আপনি এখনো কারো সাথে যুক্ত নন, তাই অর্ডার করা যাবে না।', style: TextStyle(fontSize: 13, color: Colors.red)),
        ],
      ]),
    );
  }

  Widget _tile(BuildContext context, _Tile t) {
    final primary = Theme.of(context).primaryColor;
    return DealerCard(
      margin: EdgeInsets.zero,
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => t.open()));
        if (mounted) this.context.read<DealerController>().refreshSummary();
      },
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(t.icon, color: primary, size: 28),
          const Spacer(),
          if (t.badge > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: primary, borderRadius: BorderRadius.circular(12)),
              child: Text('${t.badge}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
        ]),
        const Spacer(),
        Text(t.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        Text(t.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
      ]),
    );
  }
}

class _Tile {
  final IconData icon;
  final String title;
  final String subtitle;
  final int badge;
  final Widget Function() open;

  _Tile(this.icon, this.title, this.subtitle, {this.badge = 0, required this.open});
}
