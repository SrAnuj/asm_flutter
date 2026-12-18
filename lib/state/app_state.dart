import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/mock_data.dart';
import '../models/models.dart';
import '../services/auth_repository.dart';

class AppState extends ChangeNotifier {
  AppState(this.auth);

  final AuthRepository auth;
  SharedPreferences? _p;

  // ───────── Session ─────────

  UserProfile? user;
  bool isGuest = false;

  bool get loggedIn => user != null;

  String get _uid =>
      isGuest || (user?.email.isEmpty ?? true) ? 'guest' : user!.email;

  String _k(String n) => 'u_${_uid}_$n';

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();

    Map<String, dynamic>? savedSession;

    final raw = _p!.getString('session');

    if (raw != null) {
      try {
        savedSession = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } catch (_) {
        await _p!.remove('session');
      }
    }

    // Restore guest session without requiring API token.
    if (savedSession?['guest'] == true) {
      final savedUser = savedSession?['user'];

      isGuest = true;

      if (savedUser is Map) {
        user = UserProfile.fromJson(Map<String, dynamic>.from(savedUser));
      } else {
        user = const UserProfile(name: 'Guest User');
      }

      _loadUserData();
      return;
    }

    // Restore API customer session.
    if (auth is ApiAuthRepository) {
      final apiAuth = auth as ApiAuthRepository;

      final token = await apiAuth.getToken();

      if (token != null && token.trim().isNotEmpty) {
        final apiUser = await apiAuth.getSavedUser();

        final savedUser = savedSession?['user'];

        final Map<String, dynamic>? userData =
            apiUser ??
            (savedUser is Map ? Map<String, dynamic>.from(savedUser) : null);

        if (userData != null) {
          user = UserProfile(
            name:
                (userData['name'] ??
                        userData['full_name'] ??
                        userData['username'] ??
                        'Customer')
                    .toString(),
            phone:
                (userData['phone'] ??
                        userData['mobile'] ??
                        userData['phone_number'] ??
                        '')
                    .toString(),
            email: (userData['email'] ?? '').toString(),
          );

          isGuest = false;

          await _p!.setString(
            'session',
            jsonEncode({'guest': false, 'user': user!.toJson()}),
          );

          _loadUserData();
          return;
        }
      }

      // No stored API token/user: clear stale customer session.
      await _p!.remove('session');

      user = null;
      isGuest = false;
      return;
    }

    // Compatibility with LocalAuthRepository and test repositories.
    if (savedSession != null) {
      final savedUser = savedSession['user'];

      if (savedUser is Map) {
        user = UserProfile.fromJson(Map<String, dynamic>.from(savedUser));

        isGuest = false;
        _loadUserData();
      }
    }
  }

  Future<String?> signIn(String id, String password) async {
    final r = await auth.signIn(id, password);

    if (!r.ok) return r.error;

    await _startSession(r.user!, false);

    return null;
  }

  Future<String?> signUp(
    String name,
    String phone,
    String email,
    String pass,
    String confirmPass,
  ) async {
    final result = await auth.signUp(
      name: name,
      phone: phone,
      email: email,
      password: pass,
      confirmPassword: confirmPass,
    );

    if (!result.ok) return result.error;

    await _startSession(result.user!, false);
    return null;
  }

  Future<String?> resetPassword(String id) async {
    final r = await auth.resetPassword(id);
    return r.ok ? null : r.error;
  }


Future<String?> confirmPasswordReset({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    if (auth is! ApiAuthRepository) {
      return 'Password reset is not available.';
    }

    final result = await (auth as ApiAuthRepository).confirmPasswordReset(
      email: email,
      token: token,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    return result.ok ? null : result.error;
  }


  Future<void> continueAsGuest() =>
      _startSession(const UserProfile(name: 'Guest User'), true);

  Future<void> _startSession(UserProfile u, bool guest) async {
    _p ??= await SharedPreferences.getInstance();

    user = u;
    isGuest = guest;
    tab = 0;

    await _p!.setString(
      'session',
      jsonEncode({'guest': guest, 'user': u.toJson()}),
    );

    _loadUserData();
    notifyListeners();
  }

  Future<void> signOut() async {
    await _p?.remove('session');

    // Clear API token and cached API user on logout.
    if (auth is ApiAuthRepository) {
      await (auth as ApiAuthRepository).logout();
    }

    user = null;
    isGuest = false;

    cart.clear();
    wishlist.clear();
    orders.clear();

    addresses.clear();
    selectedAddress = 0;

    tab = 0;
    couponApplied = false;

    notifyListeners();
  }

  void updateProfile({String? name, String? phone, String? email}) {
    user = user?.copyWith(name: name, phone: phone, email: email);

    if (user != null) {
      _p?.setString(
        'session',
        jsonEncode({'guest': isGuest, 'user': user!.toJson()}),
      );
    }

    notifyListeners();
  }

  // ───────── Tabs ─────────

  int tab = 0;

  void setTab(int i) {
    tab = i;
    notifyListeners();
  }

  // ───────── Cart ─────────

  final Map<String, CartLine> cart = {};

  bool couponApplied = false;

  static const freeDeliveryAbove = 499;

  int get cartCount => cart.values.fold(0, (s, e) => s + e.qty);

  int get subtotal => cart.values.fold(0, (s, e) => s + e.total);

  int get deliveryFee => cart.isEmpty || subtotal >= freeDeliveryAbove ? 0 : 40;

  int get couponDiscount => couponApplied ? (subtotal * 0.10).round() : 0;

  int get total => subtotal + deliveryFee - couponDiscount;

  int get remainingForFree =>
      subtotal >= freeDeliveryAbove ? 0 : freeDeliveryAbove - subtotal;

  int qtyOf(Product p, [String? w]) =>
      cart['${p.id}_${w ?? p.defaultWeight}']?.qty ?? 0;

  void add(Product p, {String? weight, int qty = 1}) {
    final w = weight ?? p.defaultWeight;
    final k = '${p.id}_$w';

    if (cart.containsKey(k)) {
      cart[k]!.qty += qty;
    } else {
      cart[k] = CartLine(p, w, qty);
    }

    _changed();
  }

  void increase(String key) {
    cart[key]?.qty++;
    _changed();
  }

  void decrease(String key) {
    final l = cart[key];

    if (l == null) return;

    l.qty--;

    if (l.qty <= 0) cart.remove(key);

    if (cart.isEmpty) couponApplied = false;

    _changed();
  }

  void remove(String key) {
    cart.remove(key);

    if (cart.isEmpty) couponApplied = false;

    _changed();
  }

  bool applyCoupon(String code) {
    if (cart.isNotEmpty && code.trim().toUpperCase() == 'SPICE10') {
      couponApplied = true;
      _changed();
      return true;
    }

    return false;
  }

  void removeCoupon() {
    couponApplied = false;
    _changed();
  }

  void reorder(Order o) {
    for (final l in o.lines) {
      add(l.product, weight: l.weight, qty: l.qty);
    }
  }

  // ───────── Wishlist ─────────

  final Set<String> wishlist = {};

  bool isFav(Product p) => wishlist.contains(p.id);

  void toggleFav(Product p) {
    isFav(p) ? wishlist.remove(p.id) : wishlist.add(p.id);
    _changed();
  }

  List<Product> get wishProducts =>
      MockData.products.where((p) => wishlist.contains(p.id)).toList();

  // ───────── Address / slot / payment ─────────

  final List<Address> addresses = [];

  int selectedAddress = 0;

  Address? get address => addresses.isEmpty
      ? null
      : addresses[selectedAddress.clamp(0, addresses.length - 1)];

  void selectAddress(int i) {
    selectedAddress = i;
    _changed();
  }

  void addAddress(Address a) {
    addresses.add(a);
    selectedAddress = addresses.length - 1;
    _changed();
  }

  void deleteAddress(int i) {
    addresses.removeAt(i);
    selectedAddress = 0;
    _changed();
  }

  static const slots = [
    'Today, 6 PM - 9 PM',
    'Tomorrow, 9 AM - 12 PM',
    'Tomorrow, 4 PM - 7 PM',
  ];

  static const payments = [
    'UPI (PhonePe, GPay, Paytm)',
    'Cards (Visa, Mastercard)',
    'Cash on Delivery',
  ];

  String slot = slots[1];

  int payment = 0;

  void setSlot(String s) {
    slot = s;
    notifyListeners();
  }

  void setPayment(int i) {
    payment = i;
    notifyListeners();
  }

  // ───────── Orders ─────────

  final List<Order> orders = [];

  Order? placeOrder() {
    final a = address;

    if (cart.isEmpty || a == null) return null;

    final o = Order(
      id: '#ASM${12346 + orders.length}',
      date: _today(),
      status: 'Processing',
      lines: cart.values
          .map((e) => CartLine(e.product, e.weight, e.qty))
          .toList(),
      subtotal: subtotal,
      delivery: deliveryFee,
      discount: couponDiscount,
      total: total,
      address: '${a.name}, ${a.line}',
      payment: payments[payment],
      slot: slot,
    );

    orders.insert(0, o);

    cart.clear();
    couponApplied = false;

    _changed();

    return o;
  }

  String _today() {
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final d = DateTime.now();

    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }

  // ───────── Settings ─────────

  bool pushNotif = true;
  bool offers = true;

  void setPush(bool v) {
    pushNotif = v;
    _p?.setBool('push', v);
    notifyListeners();
  }

  void setOffers(bool v) {
    offers = v;
    _p?.setBool('offers', v);
    notifyListeners();
  }

  // ───────── Persistence ─────────

  void _changed() {
    notifyListeners();
    _save();
  }

  List<Map<String, dynamic>> _linesJson(Iterable<CartLine> l) =>
      l.map((e) => {'id': e.product.id, 'w': e.weight, 'q': e.qty}).toList();

  List<CartLine> _linesFrom(List l) {
    final out = <CartLine>[];

    for (final e in l) {
      final p = MockData.byId(e['id']);

      if (p != null) {
        out.add(CartLine(p, e['w'], e['q']));
      }
    }

    return out;
  }

  void _save() {
    final p = _p;

    if (p == null || !loggedIn) return;

    p.setString(_k('cart'), jsonEncode(_linesJson(cart.values)));

    p.setStringList(_k('wish'), wishlist.toList());
    p.setBool(_k('coupon'), couponApplied);
    p.setInt(_k('addr'), selectedAddress);

    p.setString(
      _k('addresses'),
      jsonEncode(addresses.map((a) => a.toJson()).toList()),
    );

    p.setString(
      _k('orders'),
      jsonEncode(
        orders
            .map(
              (o) => {
                'id': o.id,
                'date': o.date,
                'status': o.status,
                'lines': _linesJson(o.lines),
                'sub': o.subtotal,
                'fee': o.delivery,
                'disc': o.discount,
                'total': o.total,
                'addr': o.address,
                'pay': o.payment,
                'slot': o.slot,
              },
            )
            .toList(),
      ),
    );
  }

  void _loadUserData() {
    final p = _p!;

    cart.clear();
    wishlist.clear();
    orders.clear();
    addresses.clear();

    for (final l in _linesFrom(jsonDecode(p.getString(_k('cart')) ?? '[]'))) {
      cart[l.key] = l;
    }

    wishlist.addAll(p.getStringList(_k('wish')) ?? []);

    couponApplied = (p.getBool(_k('coupon')) ?? false) && cart.isNotEmpty;

    selectedAddress = p.getInt(_k('addr')) ?? 0;

    pushNotif = p.getBool('push') ?? true;
    offers = p.getBool('offers') ?? true;

    final addrRaw = p.getString(_k('addresses'));

    if (addrRaw != null) {
      addresses.addAll(
        (jsonDecode(addrRaw) as List).map(
          (e) => Address.fromJson(e as Map<String, dynamic>),
        ),
      );
    }

    final ordRaw = p.getString(_k('orders'));

    if (ordRaw != null) {
      for (final e in (jsonDecode(ordRaw) as List)) {
        orders.add(
          Order(
            id: e['id'],
            date: e['date'],
            status: e['status'],
            lines: _linesFrom(e['lines']),
            subtotal: e['sub'],
            delivery: e['fee'],
            discount: e['disc'],
            total: e['total'],
            address: e['addr'],
            payment: e['pay'],
            slot: e['slot'],
          ),
        );
      }
    } else if (user?.email == 'demo@spicemart.com') {
      // Sample history for first launch of a demo account.
      const pr = MockData.products;

      Order sample(String id, String date, String status, List<CartLine> l) {
        final sub = l.fold<int>(0, (s, e) => s + e.total);
        final fee = sub >= freeDeliveryAbove ? 0 : 40;

        return Order(
          id: id,
          date: date,
          status: status,
          lines: l,
          subtotal: sub,
          delivery: fee,
          discount: 0,
          total: sub + fee,
          address: 'Green Park, Jalandhar',
          payment: payments[0],
          slot: slots[1],
        );
      }

      orders.addAll([
        sample('#ASM12345', '24 Nov 2024', 'Processing', [
          CartLine(pr[0], '500g', 1),
          CartLine(pr[1], '500g', 1),
        ]),
        sample('#ASM12344', '20 Nov 2024', 'Delivered', [
          CartLine(pr[3], '100g', 2),
          CartLine(pr[4], '100g', 1),
          CartLine(pr[5], '5kg', 1),
        ]),
      ]);
    }

    if (addrRaw == null && user?.email == 'demo@spicemart.com') {
      addresses.addAll([
        Address(
          'Home',
          user?.name ?? '',
          '123, Green Park, Jalandhar, Punjab 144001',
        ),
      ]);
    }

    if (selectedAddress >= addresses.length) {
      selectedAddress = 0;
    }
  }
}
