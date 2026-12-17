import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'misc_screens.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final a = s.address;
    const payIcons = [
      Icons.account_balance_wallet_outlined,
      Icons.credit_card,
      Icons.payments_outlined,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Delivery Address',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    if (a != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.light,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          a.label,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (a == null)
                  PrimaryButton(
                    label: 'Add Delivery Address',
                    icon: Icons.add_location_alt_outlined,
                    outlined: true,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddressesScreen(selectMode: true),
                      ),
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              a.line,
                              style: const TextStyle(
                                color: AppColors.grey,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const AddressesScreen(selectMode: true),
                          ),
                        ),
                        child: const Text('Change'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Delivery Slot',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 4),
                RadioGroup<String>(
                  groupValue: s.slot,
                  onChanged: (v) => s.setSlot(v!),
                  child: Column(
                    children: [
                      for (final sl in AppState.slots)
                        RadioListTile<String>(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          activeColor: AppColors.primary,
                          title: Text(sl, style: const TextStyle(fontSize: 14)),
                          value: sl,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Order Summary',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '₹${s.subtotal}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final l in s.cart.values.take(4))
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ProductImage(product: l.product, size: 50),
                      ),
                    if (s.cart.length > 4) Text('+${s.cart.length - 4}'),
                  ],
                ),
                const Divider(height: 24),
                _line(
                  'Delivery Fee',
                  s.deliveryFee == 0 ? 'FREE' : '₹${s.deliveryFee}',
                ),
                if (s.couponApplied)
                  _line('Coupon (SPICE10)', '-₹${s.couponDiscount}'),
              ],
            ),
          ),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Payment Method',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 4),
                RadioGroup<int>(
                  groupValue: s.payment,
                  onChanged: (v) => s.setPayment(v!),
                  child: Column(
                    children: [
                      for (var i = 0; i < AppState.payments.length; i++)
                        RadioListTile<int>(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          activeColor: AppColors.primary,
                          secondary: Icon(payIcons[i], color: AppColors.grey),
                          title: Text(
                            AppState.payments[i],
                            style: const TextStyle(fontSize: 14),
                          ),
                          value: i,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Text(
                  '₹${s.total}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Place Order',
            height: 52,
            onPressed: s.cart.isEmpty
                ? null
                : () {
                    if (s.address == null) {
                      showSnack(context, 'Please add a delivery address');
                      return;
                    }
                    final o = s.placeOrder();
                    if (o == null) return;
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderSuccessScreen(order: o),
                      ),
                      (r) => r.isFirst,
                    );
                  },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _line(String a, String b) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Text(a, style: const TextStyle(color: AppColors.grey)),
        const Spacer(),
        Text(b),
      ],
    ),
  );
}
