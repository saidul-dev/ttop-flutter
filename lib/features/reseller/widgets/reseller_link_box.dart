import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/reseller/domain/models/reseller_link_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/reseller/domain/repositories/reseller_repository.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// "রিসেলার হিসেবে বিক্রি করুন": the app's version of the website product page box. A reseller (a user
/// whose package lets them resell) sets their own price for a vendor product, from the dealer price up to the
/// MRP, and gets a link to give customers; they earn price - dealer price per piece sold through it.
/// Shows nothing to guests and to users who may not sell this product.
class ResellerLinkBox extends StatefulWidget {
  final int productId;
  final String productName;

  const ResellerLinkBox({super.key, required this.productId, required this.productName});

  @override
  State<ResellerLinkBox> createState() => _ResellerLinkBoxState();
}

class _ResellerLinkBoxState extends State<ResellerLinkBox> {
  final ResellerRepository _repository = sl<ResellerRepository>();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _labelController = TextEditingController();

  ResellerProductLinks? _info;
  bool _creating = false;
  int? _newLinkId;
  final Set<int> _deleting = {};

  @override
  void initState() {
    super.initState();
    _priceController.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _priceController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!Provider.of<AuthController>(context, listen: false).isLoggedIn()) return;
    final result = await _repository.getProductLinks(widget.productId);
    if (!mounted || !result.isOk) return;
    final info = result.data!;
    setState(() {
      if (_info == null && info.canSell) {
        // Start at the product's own price, as the website does.
        _priceController.text = info.sellingPrice.round().toString();
      }
      _info = info;
    });
  }

  double? get _enteredPrice => double.tryParse(_priceController.text.trim());

  /// Why the entered price can't be used, in the website's words; null when it can.
  String? get _priceError {
    final info = _info!;
    final price = _enteredPrice;
    if (_priceController.text.trim().isEmpty) return null;
    if (price == null) return 'শুধু সংখ্যা লিখুন।';
    if (price < info.dealerPrice) return 'পাইকারি দাম ৳${_format(info.dealerPrice)}-এর কম দেওয়া যাবে না।';
    if (price > info.mrp) return 'MRP ৳${_format(info.mrp)}-এর বেশি দেওয়া যাবে না।';
    return null;
  }

  Future<void> _create() async {
    final price = _enteredPrice;
    if (price == null || _priceError != null || _creating) return;
    FocusScope.of(context).unfocus();
    setState(() => _creating = true);
    final result = await _repository.createLink(widget.productId, price, _labelController.text);
    if (!mounted) return;
    setState(() => _creating = false);
    if (!result.isOk) {
      showCustomSnackBar(result.error, context);
      return;
    }
    final link = result.data!;
    final info = _info!;
    setState(() {
      _newLinkId = link.id;
      _labelController.clear();
      _info = ResellerProductLinks(
        canSell: true,
        dealerPrice: info.dealerPrice,
        mrp: info.mrp,
        sellingPrice: info.sellingPrice,
        links: [link, ...info.links],
      );
    });
    showCustomSnackBar('লিংক তৈরি হয়েছে। কপি করে কাস্টমারকে দিন।', context, isError: false);
  }

  Future<void> _copy(ResellerLink link) async {
    await Clipboard.setData(ClipboardData(text: link.url));
    if (mounted) showCustomSnackBar('লিংক কপি হয়েছে', context, isError: false);
  }

  Future<void> _share(ResellerLink link) async {
    final text = '${widget.productName} - ৳${_format(link.price)} - ${link.url}';
    final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}');
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) => false);
    if (!opened) {
      // No WhatsApp or browser: copy the message instead, so it can be pasted anywhere.
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) showCustomSnackBar('শেয়ার করা যায়নি, মেসেজটি কপি করা হয়েছে', context, isError: false);
    }
  }

  Future<void> _delete(ResellerLink link) async {
    // Otherwise the keyboard comes back on the last field when the dialog closes.
    FocusManager.instance.primaryFocus?.unfocus();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('লিংক বন্ধ করবেন?'),
        content: const Text('এই লিংকটি বন্ধ করবেন? এরপর এটি দিয়ে আর কেনা যাবে না।'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('না')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('বন্ধ করুন', style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _deleting.add(link.id));
    final result = await _repository.deleteLink(link.id);
    if (!mounted) return;
    setState(() {
      _deleting.remove(link.id);
      if (result.isOk) {
        final info = _info!;
        _info = ResellerProductLinks(
          canSell: true,
          dealerPrice: info.dealerPrice,
          mrp: info.mrp,
          sellingPrice: info.sellingPrice,
          links: info.links.where((l) => l.id != link.id).toList(),
        );
      }
    });
    showCustomSnackBar(result.isOk ? 'লিংকটি বন্ধ করা হয়েছে' : result.error, context, isError: !result.isOk);
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;
    if (info == null || !info.canSell) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final primary = theme.primaryColor;
    final price = _enteredPrice;
    final String? error = _priceError;
    final double profit = price != null && error == null ? (price - info.dealerPrice).clamp(0, double.infinity) : 0;

    return Container(
      margin: const EdgeInsets.fromLTRB(
        Dimensions.homePagePadding, Dimensions.paddingSizeSmall, Dimensions.homePagePadding, 0),
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primary.withOpacity(0.35)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.storefront_outlined, size: 20, color: primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text('রিসেলার হিসেবে বিক্রি করুন',
                style: textBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: primary)),
          ),
          Text('শুধু আপনি দেখছেন', style: textRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: theme.hintColor)),
        ]),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        // Wholesale price, MRP and the profit at the entered price.
        Row(children: [
          _stat(context, 'পাইকারি দাম', '৳${_format(info.dealerPrice)}'),
          _stat(context, 'MRP', '৳${_format(info.mrp)}'),
          _stat(context, 'আপনার লাভ / পিস', '৳${_format(profit)}', highlight: true),
        ]),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        Text('কাস্টমারের জন্য দাম ঠিক করুন (৳${_format(info.dealerPrice)} থেকে ৳${_format(info.mrp)})',
            style: textMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            flex: 2,
            child: TextField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
              decoration: _inputDecoration(context, prefix: '৳ ', error: error != null),
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          Expanded(
            flex: 3,
            child: TextField(
              controller: _labelController,
              maxLength: 100,
              decoration: _inputDecoration(context, hint: 'কার জন্য (ঐচ্ছিক)').copyWith(counterText: ''),
            ),
          ),
        ]),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(error, style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: theme.colorScheme.error)),
          ),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton.icon(
            onPressed: price != null && error == null && !_creating ? _create : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            icon: _creating
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.link_rounded, size: 20),
            label: const Text('লিংক তৈরি করুন'),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'এই লিংক দিয়ে কেউ কিনলে সে আপনার ঠিক করা দাম দেবে। অর্ডার সম্পন্ন হলে (দাম − পাইকারি দাম) টাকা আপনার আয়ের হিসাবে জমা হবে। নতুন কাস্টমার রেজিস্ট্রেশন করলে আপনার টিমে যুক্ত হবে।',
          style: textRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: theme.hintColor, height: 1.4),
        ),

        if (info.links.isNotEmpty) ...[
          const Divider(height: Dimensions.paddingSizeExtraLarge),
          Text('এই পণ্যের আপনার লিংক', style: textBold.copyWith(fontSize: Dimensions.fontSizeSmall)),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          ...info.links.map((link) => _linkRow(context, link)),
        ],
      ]),
    );
  }

  Widget _stat(BuildContext context, String label, String value, {bool highlight = false}) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: textRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: theme.hintColor)),
        const SizedBox(height: 2),
        Text(value,
            style: robotoBold.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: highlight ? Colors.green.shade700 : theme.textTheme.bodyLarge?.color,
            )),
      ]),
    );
  }

  Widget _linkRow(BuildContext context, ResellerLink link) {
    final theme = Theme.of(context);
    final bool isNew = link.id == _newLinkId;
    final details = [
      'লাভ ৳${_format(link.profit)}/পিস',
      if (link.label != null) link.label!,
      '${link.visits} বার খোলা',
      '${link.ordersCount} অর্ডার',
    ].join(' · ');

    return Container(
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: isNew ? Colors.green.withOpacity(0.08) : theme.primaryColor.withOpacity(0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isNew ? Colors.green.withOpacity(0.5) : theme.dividerColor.withOpacity(0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('৳${_format(link.price)}', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          Expanded(
            child: Text(details,
                style: textRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: theme.hintColor),
                maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
        ]),
        const SizedBox(height: 4),
        SelectableText(link.url,
            style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: theme.primaryColor)),
        const SizedBox(height: 6),
        Row(children: [
          _action(context, Icons.copy_rounded, 'কপি', () => _copy(link)),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          _action(context, Icons.share_rounded, 'শেয়ার', () => _share(link)),
          const Spacer(),
          _deleting.contains(link.id)
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : IconButton(
                  tooltip: 'লিংক বন্ধ করুন',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.close_rounded, color: theme.colorScheme.error, size: 20),
                  onPressed: () => _delete(link),
                ),
        ]),
      ]),
    );
  }

  Widget _action(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      icon: Icon(icon, size: 16),
      label: Text(label, style: textMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
    );
  }

  InputDecoration _inputDecoration(BuildContext context, {String? hint, String? prefix, bool error = false}) {
    final theme = Theme.of(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: error ? theme.colorScheme.error : theme.dividerColor.withOpacity(0.4)),
    );
    return InputDecoration(
      hintText: hint,
      prefixText: prefix,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: error ? theme.colorScheme.error : theme.primaryColor, width: 1.5),
      ),
    );
  }

  /// 1250 → "1,250"; 99.5 → "99.5" (as the website's number_format, keeping a fraction when there is one).
  static String _format(double value) {
    final bool whole = value == value.roundToDouble();
    final String raw = whole ? value.round().toString() : value.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');
    final parts = raw.split('.');
    final digits = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return parts.length > 1 ? '$digits.${parts[1]}' : digits;
  }
}
