import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/api_config.dart';
import '../models/models.dart';

class AuthResult {
  final bool ok;
  final String? error;
  final UserProfile? user;

  const AuthResult.success(this.user) : ok = true, error = null;

  const AuthResult.failure(this.error) : ok = false, user = null;
}

abstract class AuthRepository {
  Future<AuthResult> signIn(String id, String password);

  Future<AuthResult> signUp({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String confirmPassword,
  });

  Future<AuthResult> resetPassword(String id);

  Future<void> logout();
}

class ApiAuthRepository implements AuthRepository {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String tokenKey = 'auth_token';
  static const String userKey = 'auth_user';

  late final Dio _dio;

  ApiAuthRepository() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        sendTimeout: ApiConfig.sendTimeout,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  String _normalize(String value) => value.trim();

  bool _isEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  }

  String _extractMessage(
    dynamic data, {
    String fallback = 'Something went wrong. Please try again.',
  }) {
    if (data is Map) {
      final message = data['message'];

      if (message is String && message.trim().isNotEmpty) {
        return message;
      }

      final error = data['error'];

      if (error is String && error.trim().isNotEmpty) {
        return error;
      }

      final errors = data['errors'] ?? data['result'] ?? error;

      if (errors is Map && errors.isNotEmpty) {
        final firstValue = errors.values.first;

        if (firstValue is List && firstValue.isNotEmpty) {
          return firstValue.first.toString();
        }

        if (firstValue != null) {
          return firstValue.toString();
        }
      }
    }

    return fallback;
  }

  Map<String, dynamic>? _nestedMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return null;
  }

  String? _extractToken(Map<String, dynamic> data) {
    final nestedData = _nestedMap(data['data']);

    final token =
        data['token'] ??
        data['access_token'] ??
        nestedData?['token'] ??
        nestedData?['access_token'];

    if (token == null || token.toString().trim().isEmpty) {
      return null;
    }

    return token.toString();
  }

  Map<String, dynamic>? _extractUser(Map<String, dynamic> data) {
    final user = _nestedMap(data['user']);

    if (user != null) return user;

    final nestedData = _nestedMap(data['data']);

    if (nestedData == null) return null;

    final nestedUser = _nestedMap(nestedData['user']);

    if (nestedUser != null) return nestedUser;

    if (nestedData.containsKey('name') || nestedData.containsKey('email')) {
      return nestedData;
    }

    return null;
  }

  UserProfile _mapUser(Map<String, dynamic>? user) {
    final data = user ?? {};

    return UserProfile(
      name:
          (data['name'] ?? data['full_name'] ?? data['username'] ?? 'Customer')
              .toString(),
      phone: (data['phone'] ?? data['mobile'] ?? data['phone_number'] ?? '')
          .toString(),
      email: (data['email'] ?? '').toString(),
    );
  }

  Future<void> _saveSession({
    required String token,
    Map<String, dynamic>? user,
  }) async {
    await _storage.write(key: tokenKey, value: token);

    if (user != null) {
      await _storage.write(key: userKey, value: jsonEncode(user));
    }
  }

  AuthResult _handleDioError(DioException error, {required String fallback}) {
    if (error.response != null) {
      return AuthResult.failure(
        _extractMessage(error.response?.data, fallback: fallback),
      );
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const AuthResult.failure(
          'Connection timed out. Please try again.',
        );

      case DioExceptionType.connectionError:
        return const AuthResult.failure(
          'No internet connection. Please check your network.',
        );

      default:
        return AuthResult.failure(fallback);
    }
  }

  @override
  Future<AuthResult> signIn(String id, String password) async {
    final identifier = _normalize(id);

    if (identifier.isEmpty) {
      return const AuthResult.failure(
        'Please enter your email or mobile number.',
      );
    }

    if (password.isEmpty) {
      return const AuthResult.failure('Please enter your password.');
    }

    final loginType = _isEmail(identifier) ? 'email' : 'phone';

    return _authenticate(
      endpoint: ApiConfig.login,
      fallback: 'Unable to login. Please try again.',
      payload: {
        'username': identifier,
        'password': password,
        'user_type': 'User',
        'login_type': loginType,
      },
    );
  }

  Future<AuthResult> _authenticate({
    required String endpoint,
    required Map<String, dynamic> payload,
    required String fallback,
  }) async {
    try {
      final response = await _dio.post(endpoint, data: payload);

      if (response.data is! Map) {
        return const AuthResult.failure('Invalid server response.');
      }

      final data = Map<String, dynamic>.from(response.data);

      final success =
          data['success'] == true ||
          data['status'] == true ||
          data['status'] == 'success' ||
          response.statusCode == 200;

      if (!success) {
        return AuthResult.failure(_extractMessage(data, fallback: fallback));
      }

      final token = _extractToken(data);

      if (token == null) {
        return AuthResult.failure(
          '$fallback Authentication token was not returned.',
        );
      }

      final userData = _extractUser(data);

      await _saveSession(token: token, user: userData);

      return AuthResult.success(_mapUser(userData));
    } on DioException catch (e) {
      return _handleDioError(e, fallback: fallback);
    } catch (_) {
      return AuthResult.failure(fallback);
    }
  }

  @override
  Future<AuthResult> signUp({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final customerName = _normalize(name);
    final customerPhone = _normalize(phone);
    final customerEmail = _normalize(email);

    if (customerName.isEmpty) {
      return const AuthResult.failure('Please enter your full name.');
    }

    if (customerName.length < 3) {
      return const AuthResult.failure(
        'Name must contain at least 3 characters.',
      );
    }

    if (!RegExp(r'^[A-Za-z\s\-]+$').hasMatch(customerName)) {
      return const AuthResult.failure('Name can contain only English letters.');
    }

    if (customerEmail.isEmpty && customerPhone.isEmpty) {
      return const AuthResult.failure(
        'Please enter your email or mobile number.',
      );
    }

    if (customerEmail.isNotEmpty && !_isEmail(customerEmail)) {
      return const AuthResult.failure('Please enter a valid email address.');
    }

    if (customerPhone.isNotEmpty &&
        !RegExp(r'^[0-9+\s()\-]{10,15}$').hasMatch(customerPhone)) {
      return const AuthResult.failure('Please enter a valid mobile number.');
    }

    if (password.length < 6 || password.length > 15) {
      return const AuthResult.failure(
        'Password must be between 6 and 15 characters.',
      );
    }

    if (confirmPassword.isEmpty) {
      return const AuthResult.failure('Please confirm your password.');
    }

    if (password != confirmPassword) {
      return const AuthResult.failure(
        'Password and confirm password do not match.',
      );
    }

    final loginType = customerEmail.isNotEmpty ? 'email' : 'phone';

    return _authenticate(
      endpoint: ApiConfig.register,
      fallback: 'Unable to create your account. Please try again.',
      payload: {
        'name': customerName,
        'email': customerEmail.isEmpty ? null : customerEmail,
        'phone': customerPhone.isEmpty ? null : customerPhone,
        'password': password,
        'confirm_password': confirmPassword,
        'login_type': loginType,
      },
    );
  }

  @override
  Future<AuthResult> resetPassword(String id) async {
    final email = _normalize(id);

    if (email.isEmpty) {
      return const AuthResult.failure(
        'Please enter your registered email address.',
      );
    }

    if (!_isEmail(email)) {
      return const AuthResult.failure('Please enter a valid email address.');
    }

    try {
      final response = await _dio.post(
        '/password/email',
        data: {'email': email},
      );

      if (response.data is! Map) {
        return const AuthResult.failure(
          'Invalid server response. Please try again.',
        );
      }

      final data = Map<String, dynamic>.from(response.data);

      final success =
          data['success'] == true ||
          data['status'] == 200 ||
          data['status'] == true;

      if (!success) {
        return AuthResult.failure(
          _extractMessage(
            data,
            fallback: 'Unable to send password reset link.',
          ),
        );
      }

      return const AuthResult.success(null);
    } on DioException catch (e) {
      return _handleDioError(
        e,
        fallback: 'Unable to send password reset link.',
      );
    } catch (_) {
      return const AuthResult.failure(
        'Unable to send password reset link. Please try again.',
      );
    }
  }

  // Complete password reset using the email token.
  // This public endpoint does not require the customer's login token.
  Future<AuthResult> confirmPasswordReset({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    final normalizedEmail = _normalize(email);
    final normalizedToken = token.trim();

    if (!_isEmail(normalizedEmail)) {
      return const AuthResult.failure('The reset email address is invalid.');
    }

    if (normalizedToken.isEmpty) {
      return const AuthResult.failure('The password reset token is missing.');
    }

    if (password.length < 8) {
      return const AuthResult.failure(
        'Password must contain at least 8 characters.',
      );
    }

    if (password != passwordConfirmation) {
      return const AuthResult.failure('Password confirmation does not match.');
    }

    try {
      // Use a separate request without any Authorization header.
      final response =
          await Dio(
            BaseOptions(
              baseUrl: ApiConfig.baseUrl,
              connectTimeout: ApiConfig.connectTimeout,
              receiveTimeout: ApiConfig.receiveTimeout,
              sendTimeout: ApiConfig.sendTimeout,
              headers: {
                'Accept': 'application/json',
                'Content-Type': 'application/json',
              },
            ),
          ).post(
            '/reset-password',
            data: {
              'email': normalizedEmail,
              'token': normalizedToken,
              'password': password,
              'password_confirmation': passwordConfirmation,
            },
          );

      if (response.data is! Map) {
        return const AuthResult.failure(
          'Invalid server response. Please try again.',
        );
      }

      final data = Map<String, dynamic>.from(response.data);

      final success =
          data['success'] == true ||
          data['status'] == true ||
          response.statusCode == 200;

      if (!success) {
        return AuthResult.failure(
          _extractMessage(
            data,
            fallback: 'Unable to reset password. Please try again.',
          ),
        );
      }

      return const AuthResult.success(null);
    } on DioException catch (e) {
      return _handleDioError(
        e,
        fallback: 'Unable to reset password. The link may have expired.',
      );
    } catch (_) {
      return const AuthResult.failure(
        'Unable to reset password. Please try again.',
      );
    }
  }

  Future<String?> getToken() {
    return _storage.read(key: tokenKey);
  }

  Future<Map<String, dynamic>?> getSavedUser() async {
    final raw = await _storage.read(key: userKey);

    if (raw == null) return null;

    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();

    return token != null && token.isNotEmpty;
  }

  @override
  Future<void> logout() async {
    final token = await getToken();

    try {
      if (token != null && token.isNotEmpty) {
        await _dio.post(
          '/logout',
          options: Options(headers: {'Authorization': 'Bearer $token'}),
        );
      }
    } catch (_) {
      // Local logout must still happen if API is unavailable
      // or the server has already invalidated this token.
    } finally {
      await _storage.delete(key: tokenKey);
      await _storage.delete(key: userKey);
    }
  }
}
