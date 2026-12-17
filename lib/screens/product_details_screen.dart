import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/mock_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'cart_screen.dart';
import 'category_flow.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;
  const ProductDetailsScreen({super.key, required this.product});
  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  late String weight = widget.product.defaultWeight;
  int qty = 1;

  String _reviews(int n) =>
      n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}k' : '$n';

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final p = widget.product;
    final price = p.priceFor(weight);
    final mrp = p.mrpFor(weight);
    final inCart = s.qtyOf(p, weight) > 0;
    final related = MockData.products
        .where((e) => e.id != p.id)
        .take(6)
        .toList();
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        actions: [
          IconButton(
            icon: Icon(
              s.isFav(p) ? Icons.favorite : Icons.favorite_border,
              color: AppColors.red,
            ),
            onPressed: () => s.toggleFav(p),
          ),
          const CartAction(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 260,
              child: ProductImage(product: p, radius: 24),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.brand.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  p.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(weight, style: const TextStyle(color: AppColors.grey)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: AppColors.star,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${p.rating}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '  (${_reviews(p.reviews)} reviews)',
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '₹$price',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (mrp > price)
                      Text(
                        '₹$mrp',
                        style: const TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: AppColors.grey,
                        ),
                      ),
                    const SizedBox(width: 10),
                    if (p.discount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.light,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${p.discount}% OFF',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
                const Text(
                  'Inclusive of all taxes',
                  style: TextStyle(color: AppColors.grey, fontSize: 11),
                ),
                if (p.options.length > 1) ...[
                  const SizedBox(height: 18),
                  const Text(
                    'Select Size',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (final w in p.options)
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => weight = w),
                            child: Container(
                              margin: EdgeInsets.only(
                                right: w == p.options.last ? 0 : 10,
                              ),
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: weight == w
                                    ? AppColors.light
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: weight == w
                                      ? AppColors.primary
                                      : AppColors.border,
                                  width: weight == w ? 1.8 : 1,
                                ),
                              ),
                              child: Text(
                                w,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: weight == w
                                      ? AppColors.primary
                                      : AppColors.text,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Text(
                      'Quantity',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    QtyStepper(
                      qty: qty,
                      onInc: () =>
                          setState(() => qty = qty < 20 ? qty + 1 : qty),
                      onDec: () => setState(() => qty = qty > 1 ? qty - 1 : 1),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: AppColors.primary,
                      size: 16,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'In Stock',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '  •  Delivery in 1–2 days',
                      style: TextStyle(color: AppColors.grey, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text(
                  'About this product',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(
                  p.description,
                  style: const TextStyle(
                    color: AppColors.grey,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'You may also like',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          SizedBox(
            height: 270,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: related.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) =>
                  SizedBox(width: 160, child: ProductCard(product: related[i])),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: inCart
              ? Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: 'Add More',
                        outlined: true,
                        height: 52,
                        onPressed: () {
                          s.add(p, weight: weight, qty: qty);
                          showSnack(context, 'Updated cart');
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: PrimaryButton(
                        label: 'Go to Cart',
                        height: 52,
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CartScreen(showBack: true),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : PrimaryButton(
                  label: 'Add to Cart  •  ₹${price * qty}',
                  height: 52,
                  onPressed: () {
                    s.add(p, weight: weight, qty: qty);
                    showSnack(context, '${p.name} added to cart');
                  },
                ),
        ),
      ),
    );
  }
}
