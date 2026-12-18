import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/models/dealer_models.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

/// Bangla labels and formatting for the partner panel.
class DealerText {
  static String role(String? role) => switch (role) {
        DealerRoles.merchantDealer => 'মার্চেন্ট ডিলার',
        DealerRoles.dealer => 'ডিলার',
        DealerRoles.shop => 'শপ',
        _ => '',
      };

  static String panelTitle(String? role) => switch (role) {
        DealerRoles.merchantDealer => 'মার্চেন্ট ডিলার প্যানেল',
        DealerRoles.dealer => 'ডিলার প্যানেল',
        DealerRoles.shop => 'শপ প্যানেল',
        _ => 'পার্টনার প্যানেল',
      };

  /// "dealer" / "shop" from the API's buyer_label.
  static String buyerLabel(String? label) => label == 'dealer' ? 'ডিলার' : 'শপ';

  static String status(DealerOrder order) => switch (order.status) {
        'pending' => 'অপেক্ষমাণ',
        'partial' => 'আংশিক ডেলিভারি',
        'delivered' => order.shortClosed ? 'ডেলিভারি (বাকি বাতিল)' : 'ডেলিভারি সম্পন্ন',
        'cancelled' => 'বাতিল',
        _ => order.statusLabel,
      };

  static Color statusColor(String status) => switch (status) {
        'delivered' => Colors.green.shade700,
        'cancelled' => Colors.red.shade700,
        'partial' => Colors.blue.shade700,
        _ => Colors.orange.shade800,
      };

  static final _money = NumberFormat('#,##0.00');
  static final _num = NumberFormat('#,##0.##');
  static final _date = DateFormat('dd MMM yyyy, hh:mm a');

  static String money(double v) => '৳${_money.format(v)}';
  static String number(double v) => _num.format(v);
  static String date(DateTime? d) => d == null ? '' : _date.format(d);
}

class DealerStatusChip extends StatelessWidget {
  final DealerOrder order;
  const DealerStatusChip({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final color = DealerText.statusColor(order.status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withOpacity(.1), borderRadius: BorderRadius.circular(20)),
      child: Text(DealerText.status(order), style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

/// Spinner, error with retry, or the content.
class DealerAsync extends StatelessWidget {
  final bool loading;
  final String? error;
  final VoidCallback onRetry;
  final Widget Function() builder;

  const DealerAsync({super.key, required this.loading, required this.error, required this.onRetry, required this.builder});

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null) return DealerMessage(icon: Icons.error_outline, text: error!, actionLabel: 'আবার চেষ্টা করুন', onAction: onRetry);
    return builder();
  }
}

class DealerMessage extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  const DealerMessage({super.key, required this.icon, required this.text, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 48, color: Theme.of(context).hintColor),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ]),
      ),
    );
  }
}

class DealerCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  const DealerCard({super.key, required this.child, this.margin, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade300)),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(12), child: child),
      ),
    );
  }
}

/// A label on the left, a value on the right.
class DealerRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const DealerRow(this.label, this.value, {super.key, this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: 13, fontWeight: bold ? FontWeight.bold : FontWeight.normal);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [
        Expanded(child: Text(label, style: style.copyWith(color: Theme.of(context).hintColor))),
        Text(value, style: style),
      ]),
    );
  }
}

/// A row in an order list.
class DealerOrderTile extends StatelessWidget {
  final DealerOrder order;
  final bool showBuyer;
  final VoidCallback onTap;

  const DealerOrderTile({super.key, required this.order, required this.showBuyer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return DealerCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('অর্ডার #${order.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const Spacer(),
          DealerStatusChip(order: order),
        ]),
        const SizedBox(height: 6),
        if (showBuyer && order.buyer != null)
          Text('ক্রেতা: ${order.buyer!.displayName} (${DealerText.role(order.buyer!.role)})', style: const TextStyle(fontSize: 13)),
        Text('বিক্রেতা: ${order.sellerName}', style: const TextStyle(fontSize: 13)),
        const SizedBox(height: 4),
        Row(children: [
          Text('${order.itemsCount}টি পণ্য', style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
          const Spacer(),
          Text(DealerText.money(order.orderTotal), style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),
        ]),
        if (order.billedTotal > 0 && order.billedTotal != order.orderTotal)
          Align(
            alignment: Alignment.centerRight,
            child: Text('বিল: ${DealerText.money(order.billedTotal)}', style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
          ),
        Text(DealerText.date(order.createdAt), style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
      ]),
    );
  }
}

/// A quantity field with − and + buttons.
class DealerQtyField extends StatelessWidget {
  final int value;
  final int? max;
  final ValueChanged<int> onChanged;

  const DealerQtyField({super.key, required this.value, required this.onChanged, this.max});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).primaryColor;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      _button(Icons.remove, value > 0 ? () => onChanged(value - 1) : null, color),
      InkWell(
        onTap: () => _edit(context),
        child: Container(
          width: 46,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text('$value', style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ),
      _button(Icons.add, max == null || value < max! ? () => onChanged(value + 1) : null, color),
    ]);
  }

  Widget _button(IconData icon, VoidCallback? onTap, Color color) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: onTap == null ? Colors.grey.shade300 : color)),
          child: Icon(icon, size: 16, color: onTap == null ? Colors.grey.shade400 : color),
        ),
      );

  Future<void> _edit(BuildContext context) async {
    final controller = TextEditingController(text: value == 0 ? '' : '$value');
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('পরিমাণ লিখুন'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(helperText: max != null ? 'সর্বোচ্চ $max' : null),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
          TextButton(onPressed: () => Navigator.pop(ctx, int.tryParse(controller.text.trim()) ?? 0), child: const Text('ঠিক আছে')),
        ],
      ),
    );
    if (result != null) {
      onChanged(max != null && result > max! ? max! : (result < 0 ? 0 : result));
    }
  }
}

void showDealerSnack(BuildContext context, String? message, {bool error = false}) {
  if (message == null || message.isEmpty) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? Colors.red.shade700 : Colors.green.shade700,
      behavior: SnackBarBehavior.floating,
      duration: Duration(seconds: error ? 4 : 3),
    ));
}

Future<bool> confirmDealerAction(BuildContext context, String title, String body, {String confirm = 'হ্যাঁ'}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('না')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(confirm)),
      ],
    ),
  );
  return ok == true;
}
