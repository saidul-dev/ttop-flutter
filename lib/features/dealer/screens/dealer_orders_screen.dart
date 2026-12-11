import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/controllers/dealer_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/models/dealer_models.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/repositories/dealer_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_new_order_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_order_details_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/widgets/dealer_widgets.dart';

/// An order list with status tabs.
/// [kind]: orders (what I bought from the one above), sales (what the ones below ordered from me),
/// network (a merchant dealer following their dealers' shops; read-only).
class DealerOrdersScreen extends StatefulWidget {
  final String kind;
  const DealerOrdersScreen({super.key, required this.kind});

  @override
  State<DealerOrdersScreen> createState() => _DealerOrdersScreenState();
}

class _DealerOrdersScreenState extends State<DealerOrdersScreen> {
  static const _tabs = [
    ('open', 'চলমান'),
    ('delivered', 'ডেলিভারি হয়েছে'),
    ('cancelled', 'বাতিল'),
  ];

  @override
  Widget build(BuildContext context) {
    final title = switch (widget.kind) {
      'sales' => 'বিক্রয় অর্ডার',
      'network' => 'নেটওয়ার্ক অর্ডার',
      _ => 'আমার অর্ডার',
    };

    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          bottom: TabBar(tabs: _tabs.map((t) => Tab(text: t.$2)).toList()),
        ),
        floatingActionButton: widget.kind == 'network'
            ? null
            : FloatingActionButton.extended(
                icon: const Icon(Icons.add),
                label: Text(widget.kind == 'sales' ? 'তাদের জন্য অর্ডার' : 'নতুন অর্ডার'),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => DealerNewOrderScreen(forBuyer: widget.kind == 'sales'))),
              ),
        body: TabBarView(children: _tabs.map((t) => _OrderList(kind: widget.kind, status: t.$1)).toList()),
      ),
    );
  }
}

class _OrderList extends StatefulWidget {
  final String kind;
  final String status;
  const _OrderList({required this.kind, required this.status});

  @override
  State<_OrderList> createState() => _OrderListState();
}

class _OrderListState extends State<_OrderList> with AutomaticKeepAliveClientMixin {
  final List<DealerOrder> _orders = [];
  int _page = 0;
  int _lastPage = 1;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  final _scroll = ScrollController();

  DealerRepository get _repo => context.read<DealerController>().repository;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 200) _more();
    });
    _reload();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await _repo.orders(widget.kind, status: widget.status, page: 1);
      _orders
        ..clear()
        ..addAll(page.orders);
      _page = 1;
      _lastPage = page.lastPage;
    } on DealerApiException catch (e) {
      _error = e.message;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _more() async {
    if (_loadingMore || _loading || _page >= _lastPage) return;
    setState(() => _loadingMore = true);
    try {
      final page = await _repo.orders(widget.kind, status: widget.status, page: _page + 1);
      _orders.addAll(page.orders);
      _page = page.currentPage;
      _lastPage = page.lastPage;
    } on DealerApiException catch (e) {
      if (mounted) showDealerSnack(context, e.message, error: true);
    }
    if (mounted) setState(() => _loadingMore = false);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return DealerAsync(
      loading: _loading,
      error: _error,
      onRetry: _reload,
      builder: () => RefreshIndicator(
        onRefresh: _reload,
        child: _orders.isEmpty
            ? ListView(children: const [SizedBox(height: 120), DealerMessage(icon: Icons.inbox_outlined, text: 'কোনো অর্ডার নেই')])
            : ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.only(top: 6, bottom: 90),
                itemCount: _orders.length + (_loadingMore ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i == _orders.length) {
                    return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
                  }
                  final order = _orders[i];
                  return DealerOrderTile(
                    order: order,
                    showBuyer: widget.kind != 'orders',
                    onTap: () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => DealerOrderDetailsScreen(orderId: order.id)));
                      if (mounted) _reload();
                    },
                  );
                },
              ),
      ),
    );
  }
}
