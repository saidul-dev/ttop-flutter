import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/controllers/dealer_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/models/dealer_models.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/repositories/dealer_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_new_order_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/widgets/dealer_widgets.dart';

/// A dealer's shops: list, add and edit (website: dealer/shops). Shops log in with their mobile number and password.
class DealerShopsScreen extends StatefulWidget {
  const DealerShopsScreen({super.key});

  @override
  State<DealerShopsScreen> createState() => _DealerShopsScreenState();
}

class _DealerShopsScreenState extends State<DealerShopsScreen> {
  List<DealerPerson>? _shops;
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
      _loading = _shops == null;
      _error = null;
    });
    try {
      _shops = await _repo.shops();
    } on DealerApiException catch (e) {
      _error = e.message;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _form([DealerPerson? shop]) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: _ShopForm(repo: _repo, shop: shop),
      ),
    );
    if (saved == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final hint = Theme.of(context).hintColor;
    return Scaffold(
      appBar: AppBar(title: const Text('আমার শপ')),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _form(), icon: const Icon(Icons.add), label: const Text('শপ যোগ করুন')),
      body: DealerAsync(
        loading: _loading,
        error: _shops == null ? _error : null,
        onRetry: _load,
        builder: () => RefreshIndicator(
          onRefresh: _load,
          child: _shops!.isEmpty
              ? ListView(children: const [
                  SizedBox(height: 120),
                  DealerMessage(icon: Icons.storefront_outlined, text: 'এখনো কোনো শপ নেই।\nশপ যোগ করলে তারা মোবাইল নম্বর ও পাসওয়ার্ড দিয়ে লগইন করে আপনার কাছ থেকে অর্ডার করতে পারবে।'),
                ])
              : ListView(
                  padding: const EdgeInsets.only(top: 6, bottom: 90),
                  children: _shops!
                      .map((s) => DealerCard(
                            onTap: () => _form(s),
                            child: Row(children: [
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Row(children: [
                                    Flexible(child: Text(s.displayName, style: const TextStyle(fontWeight: FontWeight.w600))),
                                    if (!s.isActive)
                                      Padding(
                                        padding: const EdgeInsets.only(left: 6),
                                        child: Text('নিষ্ক্রিয়', style: TextStyle(fontSize: 11, color: Colors.red.shade700)),
                                      ),
                                  ]),
                                  Text('${s.name} · ${s.phone ?? ''}', style: TextStyle(fontSize: 12, color: hint)),
                                  if (s.businessAddress != null) Text(s.businessAddress!, style: TextStyle(fontSize: 12, color: hint)),
                                  Text('${s.ordersCount}টি অর্ডার', style: TextStyle(fontSize: 12, color: hint)),
                                ]),
                              ),
                              if (s.isActive)
                                IconButton(
                                  tooltip: 'এই শপের জন্য অর্ডার',
                                  icon: Icon(Icons.add_shopping_cart, color: Theme.of(context).primaryColor),
                                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DealerNewOrderScreen(forBuyer: true))),
                                ),
                              const Icon(Icons.edit_outlined, size: 18),
                            ]),
                          ))
                      .toList(),
                ),
        ),
      ),
    );
  }
}

class _ShopForm extends StatefulWidget {
  final DealerRepository repo;
  final DealerPerson? shop;
  const _ShopForm({required this.repo, this.shop});

  @override
  State<_ShopForm> createState() => _ShopFormState();
}

class _ShopFormState extends State<_ShopForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.shop?.name);
  late final _phone = TextEditingController(text: widget.shop?.phone);
  final _password = TextEditingController();
  late final _shopName = TextEditingController(text: widget.shop?.businessName);
  late final _address = TextEditingController(text: widget.shop?.businessAddress);
  late bool _active = widget.shop?.isActive ?? true;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _password, _shopName, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final message = await widget.repo.saveShop(
        id: widget.shop?.id,
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        password: _password.text,
        shopName: _shopName.text.trim(),
        shopAddress: _address.text.trim(),
        active: _active,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
      showDealerSnack(context, message);
      return;
    } on DealerApiException catch (e) {
      if (mounted) showDealerSnack(context, e.message, error: true);
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.shop != null;
    String? required(String? v) => (v == null || v.trim().isEmpty) ? 'এটি দিতে হবে' : null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(editing ? 'শপ এডিট করুন' : 'নতুন শপ', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextFormField(controller: _shopName, validator: required, decoration: const InputDecoration(labelText: 'শপের নাম', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextFormField(controller: _address, validator: required, decoration: const InputDecoration(labelText: 'শপের ঠিকানা', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextFormField(controller: _name, validator: required, decoration: const InputDecoration(labelText: 'মালিকের নাম', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              validator: (v) => RegExp(r'^01[0-9]{9}$').hasMatch(v?.trim() ?? '') ? null : '১১ সংখ্যার মোবাইল নম্বর দিন, যেমন 017XXXXXXXX',
              decoration: const InputDecoration(labelText: 'মোবাইল নম্বর (লগইনের জন্য)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _password,
              obscureText: true,
              validator: (v) {
                if (!editing && (v == null || v.length < 6)) return 'কমপক্ষে ৬ অক্ষরের পাসওয়ার্ড দিন';
                if (editing && v != null && v.isNotEmpty && v.length < 6) return 'কমপক্ষে ৬ অক্ষর';
                return null;
              },
              decoration: InputDecoration(
                labelText: editing ? 'নতুন পাসওয়ার্ড (না বদলালে খালি রাখুন)' : 'পাসওয়ার্ড',
                border: const OutlineInputBorder(),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _active,
              onChanged: (v) => setState(() => _active = v),
              title: const Text('সক্রিয় (লগইন ও অর্ডার করতে পারবে)'),
            ),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(editing ? 'সেভ করুন' : 'শপ যোগ করুন'),
            ),
          ]),
        ),
      ),
    );
  }
}
