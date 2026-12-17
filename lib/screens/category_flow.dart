import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/mock_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'cart_screen.dart';
import 'misc_screens.dart';

void openCategory(BuildContext c, Category cat) => Navigator.push(
  c,
  MaterialPageRoute(builder: (_) => SubcategoryScreen(title: cat.name)),
);

class SearchAction extends StatelessWidget {
  const SearchAction({super.key});
  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(Icons.search),
    onPressed: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    ),
  );
}

class CartAction extends StatelessWidget {
  const CartAction({super.key});
  @override
  Widget build(BuildContext context) {
    final n = context.watch<AppState>().cartCount;
    return IconButton(
      icon: Badge(
        isLabelVisible: n > 0,
        label: Text('$n'),
        backgroundColor: AppColors.red,
        child: const Icon(Icons.shopping_cart_outlined),
      ),
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CartScreen(showBack: true)),
      ),
    );
  }
}

// 2. Subcategory
class SubcategoryScreen extends StatelessWidget {
  final String title;
  const SubcategoryScreen({super.key, required this.title});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: const [SearchAction()]),
      body: ListView(
        children: [
          HeroBanner(
            title: 'Fresh Groceries\nat Best Prices',
            subtitle: 'Handpicked quality, delivered fast',
            images: const [
              'assets/images/atta.png',
              'assets/images/oil.png',
              'assets/images/salt.png',
            ],
            button: 'Shop Now',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProductsScreen(title: title)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: .88,
              ),
              itemCount: MockData.subcategories.length,
              itemBuilder: (c, i) {
                final sc = MockData.subcategories[i];
                return CategoryTile(
                  cat: sc,
                  onTap: () => Navigator.push(
                    c,
                    MaterialPageRoute(
                      builder: (_) => ChildcategoryScreen(title: sc.name),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// 3. Childcategory
class ChildcategoryScreen extends StatelessWidget {
  final String title;
  const ChildcategoryScreen({super.key, required this.title});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: const [SearchAction()]),
      body: ListView(
        children: [
          HeroBanner(
            title: 'Pure Spices\nPure Taste',
            subtitle: 'Straight from the farms of India',
            images: const [
              'assets/images/chilli.png',
              'assets/images/turmeric.png',
              'assets/images/coriander.png',
            ],
            button: 'Explore',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProductsScreen(title: title)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.5,
              ),
              itemCount: MockData.childcategories.length,
              itemBuilder: (c, i) {
                final cc = MockData.childcategories[i];
                return CategoryTile(
                  cat: cc,
                  onTap: () => Navigator.push(
                    c,
                    MaterialPageRoute(
                      builder: (_) => ProductsScreen(title: cc.name),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// 4. Products with working filter + sort
class ProductsScreen extends StatefulWidget {
  final String title;
  const ProductsScreen({super.key, required this.title});
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  static const sorts = [
    'Popularity',
    'Price: Low to High',
    'Price: High to Low',
    'Rating',
  ];
  String sort = sorts.first;
  double maxPrice = 400;
  double minRating = 0;
  bool offersOnly = false;

  bool get filtered => maxPrice < 400 || minRating > 0 || offersOnly;

  List<Product> get items {
    var l = MockData.products
        .where(
          (p) =>
              p.price <= maxPrice &&
              p.rating >= minRating &&
              (!offersOnly || p.discount >= 20),
        )
        .toList();
    switch (sort) {
      case 'Price: Low to High':
        l.sort((a, b) => a.price.compareTo(b.price));
      case 'Price: High to Low':
        l.sort((a, b) => b.price.compareTo(a.price));
      case 'Rating':
        l.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return l;
  }

  void _sortSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Sort by',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            for (final o in sorts)
              ListTile(
                title: Text(o),
                trailing: sort == o
                    ? const Icon(Icons.check_circle, color: AppColors.primary)
                    : null,
                onTap: () {
                  setState(() => sort = o);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _filterSheet() {
    double mp = maxPrice, mr = minRating;
    bool off = offersOnly;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setM) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Filter',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => setM(() {
                        mp = 400;
                        mr = 0;
                        off = false;
                      }),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Max price: ₹${mp.round()}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Slider(
                  value: mp,
                  min: 20,
                  max: 400,
                  divisions: 38,
                  activeColor: AppColors.primary,
                  onChanged: (v) => setM(() => mp = v),
                ),
                const Text(
                  'Minimum rating',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final r in [0.0, 4.0, 4.5])
                      ChoiceChip(
                        label: Text(r == 0 ? 'Any' : '$r+ ★'),
                        selected: mr == r,
                        selectedColor: AppColors.light,
                        onSelected: (_) => setM(() => mr = r),
                      ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.primary,
                  title: const Text('Offers only (20%+ off)'),
                  value: off,
                  onChanged: (v) => setM(() => off = v),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      maxPrice = mp;
                      minRating = mr;
                      offersOnly = off;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Apply Filters'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = items;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: const [SearchAction(), CartAction()],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: _chip(
                    filtered ? 'Filter •' : 'Filter',
                    Icons.filter_list_rounded,
                    _filterSheet,
                    filtered,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _chip(
                    sort == sorts.first ? 'Sort' : sort,
                    Icons.swap_vert_rounded,
                    _sortSheet,
                    sort != sorts.first,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No products found',
                    subtitle: 'Try changing your filters',
                    button: 'Reset Filters',
                    onTap: () => setState(() {
                      maxPrice = 400;
                      minRating = 0;
                      offersOnly = false;
                    }),
                  )
                : ProductGrid(items: list),
          ),
        ],
      ),
    );
  }

  Widget _chip(
    String t,
    IconData i,
    VoidCallback f,
    bool active,
  ) => GestureDetector(
    onTap: f,
    child: Container(
      height: 40,
      decoration: BoxDecoration(
        color: active ? AppColors.light : AppColors.bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: active ? AppColors.primary : AppColors.border,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(i, size: 18, color: active ? AppColors.primary : AppColors.grey),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              t,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
          const Icon(
            Icons.keyboard_arrow_down,
            size: 18,
            color: AppColors.grey,
          ),
        ],
      ),
    ),
  );
}
