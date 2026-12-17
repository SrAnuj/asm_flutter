import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../widgets/common.dart';
import 'category_flow.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final items = context.watch<AppState>().wishProducts;
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Wishlist'),
        actions: const [CartAction()],
      ),
      body: items.isEmpty
          ? EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Your wishlist is empty',
              subtitle: 'Tap the heart on any product to save it here',
              button: 'Browse Products',
              onTap: () {
                Navigator.popUntil(context, (r) => r.isFirst);
                context.read<AppState>().setTab(1);
              },
            )
          : ProductGrid(items: items),
    );
  }
}
