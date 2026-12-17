import 'package:authentic_spicemart/data/mock_data.dart';
import 'package:authentic_spicemart/services/auth_repository.dart';
import 'package:authentic_spicemart/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('product discount is calculated', () {
    expect(MockData.products.first.discount, 24);
  });

  test('cart totals, delivery fee and coupon', () {
    final s = AppState(LocalAuthRepository());
    final p = MockData.products.first; // Turmeric Powder, ₹99
    s.add(p);
    s.add(p);
    expect(s.cartCount, 2);
    expect(s.subtotal, 198);
    expect(s.deliveryFee, 40);
    expect(s.total, 238);
    expect(s.applyCoupon('spice10'), isTrue);
    expect(s.couponDiscount, 20);
    expect(s.total, 218);
  });
}
