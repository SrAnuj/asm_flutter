import 'package:authentic_spicemart/data/mock_data.dart';
import 'package:authentic_spicemart/services/auth_repository.dart';
import 'package:authentic_spicemart/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthResult> signIn(String id, String password) async {
    return const AuthResult.failure('Not implemented in tests.');
  }

  @override
  Future<AuthResult> signUp({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    return const AuthResult.failure('Not implemented in tests.');
  }

  @override
  Future<AuthResult> resetPassword(String id) async {
    return const AuthResult.failure('Not implemented in tests.');
  }

  @override
  Future<void> logout() async {}
}

void main() {
  test('product discount is calculated', () {
    expect(MockData.products.first.discount, 24);
  });

  test('cart totals, delivery fee and coupon', () {
    final s = AppState(FakeAuthRepository());

    final p = MockData.products.first;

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
