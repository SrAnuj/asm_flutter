import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../widgets/common.dart';
import 'category_flow.dart';
import 'misc_screens.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop by Category'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: .88,
        ),
        itemCount: MockData.categories.length,
        itemBuilder: (c, i) => CategoryTile(
          cat: MockData.categories[i],
          onTap: () => openCategory(c, MockData.categories[i]),
        ),
      ),
    );
  }
}
