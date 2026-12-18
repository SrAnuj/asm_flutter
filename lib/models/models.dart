import 'package:flutter/material.dart';

class Category {
  final String name;
  final IconData icon;
  final Color bg, fg;
  const Category(this.name, this.icon, this.bg, this.fg);
}

class UserProfile {
  final String name, phone, email;
  const UserProfile({required this.name, this.phone = '', this.email = ''});

  UserProfile copyWith({String? name, String? phone, String? email}) =>
      UserProfile(
        name: name ?? this.name,
        phone: phone ?? this.phone,
        email: email ?? this.email,
      );

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'email': email,
  };
  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    name: j['name'] ?? '',
    phone: j['phone'] ?? '',
    email: j['email'] ?? '',
  );
}

class Product {
  final String id, name, brand, weight, image, description;
  final int price, mrp, reviews;
  final double rating;
  final Color tint;
  final List<String> weights;
  const Product({
    required this.id,
    required this.name,
    required this.weight,
    required this.price,
    required this.mrp,
    required this.rating,
    required this.reviews,
    required this.image,
    required this.tint,
    this.brand = 'SpiceMart',
    this.description =
        'Carefully sourced, hygienically packed and delivered fresh. No added colours or preservatives. Store in a cool, dry place.',
    this.weights = const [],
  });

  static const _mult = [1.0, 1.9, 4.6];
  List<String> get options => weights.isEmpty ? [weight] : weights;
  String get defaultWeight => options.first;
  int get discount => mrp <= price ? 0 : (((mrp - price) / mrp) * 100).round();

  double _m(String w) {
    final i = options.indexOf(w);
    return _mult[(i < 0 ? 0 : i).clamp(0, 2)];
  }

  int priceFor(String w) => (price * _m(w)).round();
  int mrpFor(String w) => (mrp * _m(w)).round();
}

class CartLine {
  final Product product;
  final String weight;
  int qty;
  CartLine(this.product, this.weight, this.qty);
  String get key => '${product.id}_$weight';
  int get unitPrice => product.priceFor(weight);
  int get total => unitPrice * qty;
}

class Address {
  final String label, name, line;
  const Address(this.label, this.name, this.line);
  Map<String, dynamic> toJson() => {'label': label, 'name': name, 'line': line};
  factory Address.fromJson(Map<String, dynamic> j) =>
      Address(j['label'] ?? '', j['name'] ?? '', j['line'] ?? '');
}

class Order {
  final String id, date, status, address, payment, slot;
  final int subtotal, delivery, discount, total;
  final List<CartLine> lines;
  const Order({
    required this.id,
    required this.date,
    required this.status,
    required this.lines,
    required this.subtotal,
    required this.delivery,
    required this.discount,
    required this.total,
    required this.address,
    required this.payment,
    required this.slot,
  });
}
