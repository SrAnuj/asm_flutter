import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'misc_screens.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final active = s.orders.where((o) => o.status != 'Delivered').toList();
    final done = s.orders.where((o) => o.status == 'Delivered').toList();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Orders'),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.grey,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: 'Active'),
              Tab(text: 'Delivered'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _list(
              context,
              active,
              'No active orders',
              'Place an order and track it here',
            ),
            _list(
              context,
              done,
              'No delivered orders yet',
              'Your past orders will appear here',
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(BuildContext context, List<Order> l, String title, String sub) =>
      l.isEmpty
      ? EmptyState(
          icon: Icons.inventory_2_outlined,
          title: title,
          subtitle: sub,
          button: 'Start Shopping',
          onTap: () => context.read<AppState>().setTab(1),
        )
      : ListView(
          padding: const EdgeInsets.all(16),
          children: [for (final o in l) OrderCard(order: o)],
        );
}

class OrderCard extends StatelessWidget {
  final Order order;
  const OrderCard({super.key, required this.order});
  @override
  Widget build(BuildContext context) {
    final delivered = order.status == 'Delivered';
    final s = context.read<AppState>();
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order ${order.id}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${order.date} • ₹${order.total}',
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: delivered ? AppColors.light : const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.status,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: delivered
                        ? AppColors.primary
                        : Colors.orange.shade800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final l in order.lines.take(4))
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ProductImage(product: l.product, size: 54),
                ),
              if (order.lines.length > 4) Text('+${order.lines.length - 4}'),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: delivered ? 'Reorder' : 'Track Order',
                  outlined: true,
                  onPressed: () {
                    if (delivered) {
                      s.reorder(order);
                      showSnack(context, 'Items added to cart');
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              OrderDetailsScreen(order: order, track: true),
                        ),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PrimaryButton(
                  label: 'View Details',
                  outlined: true,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OrderDetailsScreen(order: order),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
