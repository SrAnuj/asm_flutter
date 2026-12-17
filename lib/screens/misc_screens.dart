import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/mock_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

const supportEmail = 'support@authenticspicemart.com';
const supportPhone = '+919876543210';
const websiteUrl = 'https://www.authenticspicemart.com';

// ───────── Search ─────────
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _c = TextEditingController();
  String q = '';

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final res = q.trim().isEmpty
        ? <Product>[]
        : MockData.products
              .where(
                (p) => '${p.name} ${p.brand}'.toLowerCase().contains(
                  q.trim().toLowerCase(),
                ),
              )
              .toList();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _c,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: (v) => setState(() => q = v),
            decoration: InputDecoration(
              hintText: 'Search products',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: q.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _c.clear();
                        setState(() => q = '');
                      },
                    ),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ),
      body: q.trim().isEmpty
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Popular searches',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in [
                        'Turmeric',
                        'Atta',
                        'Butter',
                        'Salt',
                        'Masala',
                        'Oil',
                        'Chilli',
                      ])
                        ActionChip(
                          label: Text(t),
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: AppColors.border),
                          onPressed: () {
                            _c.text = t;
                            setState(() => q = t);
                          },
                        ),
                    ],
                  ),
                ],
              ),
            )
          : res.isEmpty
          ? const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No results',
              subtitle: 'Try a different keyword',
            )
          : ProductGrid(items: res),
    );
  }
}

// ───────── Notifications ─────────
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    const n = [
      (
        Icons.celebration_rounded,
        'Welcome to SpiceMart!',
        'Use code SPICE10 for 10% off your order.',
      ),
      (
        Icons.local_shipping_outlined,
        'Free delivery',
        'Free delivery on orders above ₹499.',
      ),
      (
        Icons.new_releases_outlined,
        'New arrivals',
        'Fresh batch of premium spices is now in stock.',
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: n.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.light,
                child: Icon(n[i].$1, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n[i].$2,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      n[i].$3,
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────── Addresses ─────────
class AddressesScreen extends StatelessWidget {
  final bool selectMode;
  const AddressesScreen({super.key, this.selectMode = false});

  void _add(BuildContext context) {
    final label = TextEditingController(text: 'Home');
    final line = TextEditingController();
    final s = context.read<AppState>();
    final form = GlobalKey<FormState>();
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
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Add New Address',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                children: [
                  for (final t in ['Home', 'Work', 'Other'])
                    ActionChip(label: Text(t), onPressed: () => label.text = t),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: label,
                decoration: const InputDecoration(
                  hintText: 'Label (Home / Work)',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a label' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: line,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'House no., street, city, PIN',
                ),
                validator: (v) => (v == null || v.trim().length < 10)
                    ? 'Enter the full address'
                    : null,
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () {
                  if (!form.currentState!.validate()) return;
                  s.addAddress(
                    Address(
                      label.text.trim(),
                      s.user?.name ?? '',
                      line.text.trim(),
                    ),
                  );
                  Navigator.pop(sheet);
                  if (selectMode) Navigator.pop(context);
                },
                child: const Text('Save Address'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: Text(selectMode ? 'Select Address' : 'My Addresses'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _add(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Address'),
      ),
      body: s.addresses.isEmpty
          ? const EmptyState(
              icon: Icons.location_off_outlined,
              title: 'No saved addresses',
              subtitle: 'Add an address to get your order delivered',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: s.addresses.length,
              itemBuilder: (_, i) {
                final a = s.addresses[i];
                final sel = s.selectedAddress == i;
                return GestureDetector(
                  onTap: () {
                    s.selectAddress(i);
                    if (selectMode) Navigator.pop(context);
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: sel ? AppColors.primary : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          a.label == 'Work'
                              ? Icons.work_outline
                              : Icons.home_outlined,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a.label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                a.name,
                                style: const TextStyle(fontSize: 13),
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
                        if (sel)
                          const Icon(
                            Icons.check_circle,
                            color: AppColors.primary,
                          ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AppColors.red,
                          ),
                          onPressed: () => s.deleteAddress(i),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ───────── Help ─────────
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  @override
  Widget build(BuildContext context) {
    const faqs = [
      (
        'How do I track my order?',
        'Go to Orders → Active and tap "Track Order".',
      ),
      (
        'What is the delivery fee?',
        'Delivery is ₹40, and free on orders of ₹499 and above.',
      ),
      (
        'Which payment methods are accepted?',
        'UPI, debit/credit cards and Cash on Delivery.',
      ),
      (
        'How do I return a product?',
        'Contact support within 48 hours of delivery with your order ID.',
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final f in faqs)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                title: Text(
                  f.$1,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                expandedAlignment: Alignment.centerLeft,
                children: [
                  Text(f.$2, style: const TextStyle(color: AppColors.grey)),
                ],
              ),
            ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: 'Email Support',
            icon: Icons.mail_outline,
            height: 50,
            onPressed: () => openLink(
              context,
              'mailto:$supportEmail?subject=SpiceMart%20Support',
            ),
          ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: 'Call Us',
            icon: Icons.call_outlined,
            outlined: true,
            height: 50,
            onPressed: () => openLink(context, 'tel:$supportPhone'),
          ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: 'WhatsApp Chat',
            icon: Icons.chat_outlined,
            outlined: true,
            height: 50,
            onPressed: () => openLink(
              context,
              'https://wa.me/${supportPhone.replaceAll('+', '')}',
            ),
          ),
        ],
      ),
    );
  }
}

// ───────── Settings ─────────
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  activeThumbColor: AppColors.primary,
                  title: const Text('Push Notifications'),
                  value: s.pushNotif,
                  onChanged: s.setPush,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  activeThumbColor: AppColors.primary,
                  title: const Text('Offers & Promotions'),
                  value: s.offers,
                  onChanged: s.setOffers,
                ),
                const Divider(height: 1),
                const ListTile(
                  title: Text('Language'),
                  trailing: Text(
                    'English',
                    style: TextStyle(color: AppColors.grey),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Visit our website'),
                  trailing: const Icon(
                    Icons.open_in_new,
                    size: 18,
                    color: AppColors.grey,
                  ),
                  onTap: () => openLink(context, websiteUrl),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────── Privacy Policy ─────────
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    const sections = [
      (
        '1. Introduction',
        'At Authentic SpiceMart, we value your privacy. This Privacy Policy explains how we collect, use and protect your personal information.',
      ),
      (
        '2. Information We Collect',
        'We may collect personal information such as name, phone number, email address and delivery address.',
      ),
      (
        '3. How We Use Your Information',
        'We use this information to process orders, improve our services and send you relevant offers.',
      ),
      (
        '4. Data Security',
        'We use industry-standard safeguards to protect your data from unauthorized access.',
      ),
      (
        '5. Your Rights',
        'You can access, update or delete your personal information at any time from your account.',
      ),
      (
        '6. Contact Us',
        'For any privacy-related questions, write to $supportEmail.',
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Last Updated: 24 Nov 2024',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
          const SizedBox(height: 16),
          for (final s in sections) ...[
            Text(
              s.$1,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              s.$2,
              style: const TextStyle(
                color: AppColors.grey,
                height: 1.55,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 18),
          ],
          TextButton.icon(
            onPressed: () => openLink(context, '$websiteUrl/privacy'),
            icon: const Icon(Icons.open_in_new, size: 16),
            label: const Text('Read full policy online'),
          ),
        ],
      ),
    );
  }
}

// ───────── Order Success ─────────
class OrderSuccessScreen extends StatelessWidget {
  final Order order;
  const OrderSuccessScreen({super.key, required this.order});
  @override
  Widget build(BuildContext context) {
    void done(int tab) {
      context.read<AppState>().setTab(tab);
      Navigator.popUntil(context, (r) => r.isFirst);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) done(0);
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.elasticOut,
                  builder: (_, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: const BoxDecoration(
                      color: AppColors.light,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle_rounded,
                      size: 80,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Order Placed!',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Order ${order.id} • ₹${order.total}',
                  style: const TextStyle(color: AppColors.grey),
                ),
                const SizedBox(height: 6),
                Text(
                  order.slot,
                  style: const TextStyle(color: AppColors.grey, fontSize: 13),
                ),
                const Spacer(),
                PrimaryButton(
                  label: 'Track Order',
                  height: 52,
                  onPressed: () => done(3),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => done(0),
                  child: const Text('Continue Shopping'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ───────── Order Details / Tracking ─────────
class OrderDetailsScreen extends StatelessWidget {
  final Order order;
  final bool track;
  const OrderDetailsScreen({
    super.key,
    required this.order,
    this.track = false,
  });
  @override
  Widget build(BuildContext context) {
    const steps = ['Order Placed', 'Packed', 'Out for Delivery', 'Delivered'];
    final done = order.status == 'Delivered' ? 4 : 2;
    final s = context.read<AppState>();
    return Scaffold(
      appBar: AppBar(title: Text(track ? 'Track Order' : 'Order Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < steps.length; i++)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Icon(
                            i < done
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: i < done
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                          if (i != steps.length - 1)
                            Container(
                              width: 2,
                              height: 28,
                              color: i < done - 1
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          steps[i],
                          style: TextStyle(
                            fontWeight: i < done
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: i < done ? AppColors.text : AppColors.grey,
                          ),
                        ),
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
                Text(
                  'Order ${order.id} • ${order.date}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                for (final l in order.lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        ProductImage(product: l.product, size: 50),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${l.product.name}\n${l.weight} × ${l.qty}',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        Text(
                          '₹${l.total}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                const Divider(),
                _r('Subtotal', '₹${order.subtotal}'),
                _r(
                  'Delivery',
                  order.delivery == 0 ? 'FREE' : '₹${order.delivery}',
                ),
                if (order.discount > 0) _r('Discount', '-₹${order.discount}'),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Text(
                      'Total Paid',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Text(
                      '₹${order.total}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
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
                  'Delivery Details',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  order.address,
                  style: const TextStyle(color: AppColors.grey, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  'Slot: ${order.slot}',
                  style: const TextStyle(color: AppColors.grey, fontSize: 13),
                ),
                Text(
                  'Payment: ${order.payment}',
                  style: const TextStyle(color: AppColors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
          PrimaryButton(
            label: 'Reorder',
            outlined: true,
            height: 50,
            onPressed: () {
              s.reorder(order);
              showSnack(context, 'Items added to cart');
            },
          ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: 'Need help with this order?',
            icon: Icons.headset_mic_outlined,
            height: 50,
            onPressed: () => openLink(
              context,
              'mailto:$supportEmail?subject=Help%20with%20order%20${Uri.encodeComponent(order.id)}',
            ),
          ),
        ],
      ),
    );
  }

  Widget _r(String a, String b) => Padding(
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
