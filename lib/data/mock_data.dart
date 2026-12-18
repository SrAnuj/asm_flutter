import 'package:flutter/material.dart';

import '../models/models.dart';

class MockData {
  static const categories = [
    Category(
      'Grocery',
      Icons.shopping_basket_rounded,
      Color(0xFFFFF3E0),
      Color(0xFFEF6C00),
    ),
    Category(
      'Dairy & Bakery',
      Icons.bakery_dining_rounded,
      Color(0xFFE3F2FD),
      Color(0xFF1565C0),
    ),
    Category(
      'Foodgrains, Oils & Masala',
      Icons.soup_kitchen_rounded,
      Color(0xFFFFEBEE),
      Color(0xFFC62828),
    ),
    Category(
      'Beverages',
      Icons.local_drink_rounded,
      Color(0xFFFCE4EC),
      Color(0xFFC2185B),
    ),
    Category(
      'Snacks',
      Icons.cookie_rounded,
      Color(0xFFFFF8E1),
      Color(0xFFF9A825),
    ),
    Category(
      'Personal Care',
      Icons.spa_rounded,
      Color(0xFFF3E5F5),
      Color(0xFF7B1FA2),
    ),
    Category(
      'Household',
      Icons.cleaning_services_rounded,
      Color(0xFFE0F7FA),
      Color(0xFF00838F),
    ),
    Category(
      'Baby Care',
      Icons.child_friendly_rounded,
      Color(0xFFFFF0F5),
      Color(0xFFD81B60),
    ),
    Category(
      'Fruits & Vegetables',
      Icons.eco_rounded,
      Color(0xFFE8F5E9),
      Color(0xFF2E7D32),
    ),
    Category(
      'Home & Kitchen',
      Icons.kitchen_rounded,
      Color(0xFFEFEBE9),
      Color(0xFF5D4037),
    ),
  ];

  static const subcategories = [
    Category(
      'Atta & Flour',
      Icons.grain_rounded,
      Color(0xFFFFF8E1),
      Color(0xFFEF6C00),
    ),
    Category(
      'Rice & Pulses',
      Icons.rice_bowl_rounded,
      Color(0xFFF1F8E9),
      Color(0xFF558B2F),
    ),
    Category(
      'Edible Oils',
      Icons.opacity_rounded,
      Color(0xFFFFFDE7),
      Color(0xFFF9A825),
    ),
    Category(
      'Spices & Masala',
      Icons.local_fire_department_rounded,
      Color(0xFFFFEBEE),
      Color(0xFFC62828),
    ),
    Category(
      'Salt & Sugar',
      Icons.grain_outlined,
      Color(0xFFE3F2FD),
      Color(0xFF1565C0),
    ),
    Category(
      'Dry Fruits',
      Icons.restaurant_menu_rounded,
      Color(0xFFFFF3E0),
      Color(0xFF8D6E63),
    ),
  ];

  static const childcategories = [
    Category(
      'Whole Spices',
      Icons.scatter_plot_rounded,
      Color(0xFFEFEBE9),
      Color(0xFF5D4037),
    ),
    Category(
      'Powdered Spices',
      Icons.blur_on_rounded,
      Color(0xFFFFF3E0),
      Color(0xFFEF6C00),
    ),
    Category(
      'Blended Masala',
      Icons.restaurant_rounded,
      Color(0xFFFFEBEE),
      Color(0xFFC62828),
    ),
    Category(
      'Organic Spices',
      Icons.eco_rounded,
      Color(0xFFE8F5E9),
      Color(0xFF2E7D32),
    ),
    Category(
      'Cooking Pastes',
      Icons.set_meal_rounded,
      Color(0xFFFFF8E1),
      Color(0xFFF9A825),
    ),
  ];

  static const products = [
    Product(
      id: 'p1',
      name: 'Turmeric Powder',
      weight: '500g',
      price: 99,
      mrp: 130,
      rating: 4.5,
      reviews: 1200,
      image: 'assets/images/turmeric.png',
      tint: Color(0xFFFFF3C4),
      description:
          'Bright, aromatic haldi made from sun-dried turmeric fingers with high curcumin content. Perfect for curries, milk and everyday cooking.',
    ),
    Product(
      id: 'p2',
      name: 'Red Chilli Powder',
      weight: '500g',
      price: 129,
      mrp: 176,
      rating: 4.6,
      reviews: 980,
      image: 'assets/images/chilli.png',
      tint: Color(0xFFFFD9D6),
      description:
          'Vibrant, medium-hot red chilli powder ground from hand-picked chillies for deep colour and a clean, fiery flavour.',
    ),
    Product(
      id: 'p3',
      name: 'Coriander Powder',
      weight: '500g',
      price: 89,
      mrp: 110,
      rating: 4.4,
      reviews: 640,
      image: 'assets/images/coriander.png',
      tint: Color(0xFFDCEFD8),
      description:
          'Freshly ground dhaniya with a citrusy aroma. A kitchen staple for gravies, dals and marinades.',
    ),
    Product(
      id: 'p4',
      name: 'Garam Masala',
      weight: '100g',
      price: 75,
      mrp: 95,
      rating: 4.5,
      reviews: 760,
      image: 'assets/images/garam.png',
      tint: Color(0xFFEFDCC8),
      weights: ['100g', '200g', '500g'],
      description:
          'A warm blend of cinnamon, cardamom, cloves, cumin and black pepper. Finish your dishes with authentic aroma.',
    ),
    Product(
      id: 'p5',
      name: 'Chicken Masala',
      brand: 'SpiceMart',
      weight: '100g',
      price: 65,
      mrp: 85,
      rating: 4.6,
      reviews: 2500,
      image: 'assets/images/chicken_masala.png',
      tint: Color(0xFFFFD9D6),
      weights: ['100g', '200g', '500g'],
      description:
          'Specially balanced masala to create restaurant-style chicken curry at home with rich colour and taste.',
    ),
    Product(
      id: 'p6',
      name: 'Whole Wheat Atta',
      brand: 'SpiceMart',
      weight: '5kg',
      price: 275,
      mrp: 320,
      rating: 4.7,
      reviews: 3100,
      image: 'assets/images/atta.png',
      tint: Color(0xFFFFF3C4),
      description:
          '100% whole wheat atta, stone-ground for soft, fluffy rotis that stay fresh for longer.',
    ),
    Product(
      id: 'p7',
      name: 'Pure Butter',
      brand: 'SpiceMart',
      weight: '100g',
      price: 62,
      mrp: 68,
      rating: 4.8,
      reviews: 5400,
      image: 'assets/images/butter.png',
      tint: Color(0xFFFFF9C4),
      description:
          'Creamy, pasteurised table butter made from fresh cream. Keep refrigerated.',
    ),
    Product(
      id: 'p8',
      name: 'Iodised Salt',
      brand: 'SpiceMart',
      weight: '1kg',
      price: 26,
      mrp: 28,
      rating: 4.6,
      reviews: 4200,
      image: 'assets/images/salt.png',
      tint: Color(0xFFE3F2FD),
      description:
          'Free-flowing vacuum-evaporated iodised salt for everyday cooking.',
    ),
    Product(
      id: 'p9',
      name: 'Sunflower Oil',
      brand: 'SpiceMart',
      weight: '1L',
      price: 149,
      mrp: 165,
      rating: 4.5,
      reviews: 2100,
      image: 'assets/images/oil.png',
      tint: Color(0xFFFFF59D),
      description:
          'Light, refined sunflower oil, rich in Vitamin E. Ideal for frying and daily cooking.',
    ),
  ];

  static Product? byId(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }
}
