import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  final bool showBack;
  const CartScreen({super.key, this.showBack = false});

  void _coupon(BuildContext context) {
    final c = TextEditingController();
    final s = context.read<AppState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheet) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(sheet).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Apply Coupon',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: c,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(hintText: 'Enter coupon code'),
            ),
            const SizedBox(height: 10),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.local_offer_outlined,
                color: AppColors.primary,
              ),
              title: const Text(
                'SPICE10',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Get 10% off on your order'),
              trailing: TextButton(
                onPressed: () => c.text = 'SPICE10',
                child: const Text('Use'),
              ),
            ),
            const SizedBox(height: 6),
            ElevatedButton(
              onPressed: () {
                final ok = s.applyCoupon(c.text);
                Navigator.pop(sheet);
                showSnack(
                  context,
                  ok ? 'Coupon applied!' : 'Invalid coupon code',
                );
              },
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final lines = s.cart.values.toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        automaticallyImplyLeading: showBack,
        actions: [
          if (lines.isNotEmpty)
            TextButton(
              onPressed: () => showDialog(
                context: context,
                builder: (d) => AlertDialog(
                  title: const Text('Clear cart?'),
                  content: const Text('Remove all items from your cart.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(d),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        for (final k in s.cart.keys.toList()) {
                          s.remove(k);
                        }
                        Navigator.pop(d);
                      },
                      child: const Text(
                        'Clear',
                        style: TextStyle(color: AppColors.red),
                      ),
                    ),
                  ],
                ),
              ),
              child: const Text('Clear'),
            ),
        ],
      ),
      body: lines.isEmpty
          ? EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Your cart is empty',
              subtitle: 'Add fresh spices & groceries to get started',
              button: 'Start Shopping',
              onTap: () {
                Navigator.popUntil(context, (r) => r.isFirst);
                s.setTab(1);
              },
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (s.remainingForFree > 0)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.light,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Add ₹${s.remainingForFree} more for FREE delivery',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value:
                                      s.subtotal / AppState.freeDeliveryAbove,
                                  minHeight: 6,
                                  backgroundColor: Colors.white,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      for (final l in lines)
                        Dismissible(
                          key: ValueKey(l.key),
                          direction: DismissDirection.endToStart,
                          onDismissed: (_) => s.remove(l.key),
                          background: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: AppColors.red,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                ProductImage(product: l.product, size: 84),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l.product.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        l.weight,
                                        style: const TextStyle(
                                          color: AppColors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '₹${l.total}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      QtyStepper(
                                        compact: true,
                                        qty: l.qty,
                                        onInc: () => s.increase(l.key),
                                        onDec: () => s.decrease(l.key),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: AppColors.red,
                                  ),
                                  onPressed: () => s.remove(l.key),
                                ),
                              ],
                            ),
                          ),
                        ),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => s.couponApplied
                            ? s.removeCoupon()
                            : _coupon(context),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.light,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                radius: 12,
                                backgroundColor: AppColors.primary,
                                child: Icon(
                                  Icons.percent,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  s.couponApplied
                                      ? 'SPICE10 applied • Tap to remove'
                                      : 'Apply Coupon',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Icon(
                                s.couponApplied
                                    ? Icons.close
                                    : Icons.chevron_right,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SectionCard(
                        child: Column(
                          children: [
                            _row('Subtotal', '₹${s.subtotal}'),
                            _row(
                              'Delivery Fee',
                              s.deliveryFee == 0 ? 'FREE' : '₹${s.deliveryFee}',
                              color: s.deliveryFee == 0
                                  ? AppColors.primary
                                  : null,
                            ),
                            if (s.couponApplied)
                              _row(
                                'Coupon Discount',
                                '-₹${s.couponDiscount}',
                                color: AppColors.primary,
                              ),
                            const Divider(height: 24),
                            _row('Total', '₹${s.total}', bold: true),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: const BoxDecoration(color: Colors.white),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                      child: PrimaryButton(
                        label: 'Proceed to Checkout  •  ₹${s.total}',
                        height: 52,
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CheckoutScreen(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _row(String a, String b, {bool bold = false, Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Text(
          a,
          style: TextStyle(
            fontSize: bold ? 17 : 14,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
          ),
        ),
        const Spacer(),
        Text(
          b,
          style: TextStyle(
            fontSize: bold ? 18 : 14,
            color: color,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}
