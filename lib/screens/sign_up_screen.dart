import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'misc_screens.dart';
import 'main_shell.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirmPass = TextEditingController();

  bool _hidePassword = true;
  bool _hideConfirmPassword = true;
  bool _agree = false;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    _email.dispose();
    _pass.dispose();
    _confirmPass.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';

    if (name.length < 3) {
      return 'Enter your full name (minimum 3 characters)';
    }

    if (!RegExp(r'^[A-Za-z\s\-]+$').hasMatch(name)) {
      return 'Name can contain only letters';
    }

    return null;
  }

  String? _validateMobile(String? value) {
    final mobile = value?.trim() ?? '';

    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(mobile)) {
      return 'Enter a valid 10-digit mobile number';
    }

    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';

    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }

    if (password.length > 15) {
      return 'Password cannot exceed 15 characters';
    }

    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != _pass.text) {
      return 'Passwords do not match';
    }

    return null;
  }

  Future<void> _submit() async {
    if (_loading) return;

    FocusScope.of(context).unfocus();

    if (!_form.currentState!.validate()) return;

    if (!_agree) {
      showSnack(context, 'Please accept the Terms & Privacy Policy');
      return;
    }

    setState(() => _loading = true);

    try {
      final error = await context.read<AppState>().signUp(
        _name.text.trim(),
        _mobile.text.trim(),
        _email.text.trim().toLowerCase(),
        _pass.text,
        _confirmPass.text,
      );

      if (!mounted) return;

      if (error != null) {
        showSnack(context, error);
        return;
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    } catch (_) {
      if (mounted) {
        showSnack(context, 'Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBack: true,
      title: 'Create Account',
      subtitle: 'Join us for a better shopping experience',
      child: Form(
        key: _form,
        child: Column(
          children: [
            AppTextField(
              hint: 'Full Name',
              icon: Icons.person_outline_rounded,
              controller: _name,
              action: TextInputAction.next,
              validator: _validateName,
            ),

            const SizedBox(height: 12),

            AppTextField(
              hint: 'Mobile Number',
              icon: Icons.phone_android_rounded,
              controller: _mobile,
              type: TextInputType.phone,
              action: TextInputAction.next,
              validator: _validateMobile,
            ),

            const SizedBox(height: 12),

            AppTextField(
              hint: 'Email Address',
              icon: Icons.mail_outline_rounded,
              controller: _email,
              type: TextInputType.emailAddress,
              action: TextInputAction.next,
              validator: _validateEmail,
            ),

            const SizedBox(height: 12),

            AppTextField(
              hint: 'Password (6–15 characters)',
              icon: Icons.lock_outline_rounded,
              controller: _pass,
              obscure: _hidePassword,
              action: TextInputAction.next,
              validator: _validatePassword,
              suffix: IconButton(
                icon: Icon(
                  _hidePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: AppColors.grey,
                ),
                onPressed: () {
                  setState(() => _hidePassword = !_hidePassword);
                },
              ),
            ),

            const SizedBox(height: 12),

            AppTextField(
              hint: 'Confirm Password',
              icon: Icons.lock_reset_rounded,
              controller: _confirmPass,
              obscure: _hideConfirmPassword,
              action: TextInputAction.done,
              onSubmit: (_) => _submit(),
              validator: _validateConfirmPassword,
              suffix: IconButton(
                icon: Icon(
                  _hideConfirmPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: AppColors.grey,
                ),
                onPressed: () {
                  setState(() {
                    _hideConfirmPassword = !_hideConfirmPassword;
                  });
                },
              ),
            ),

            const SizedBox(height: 6),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: _agree,
                  activeColor: AppColors.primary,
                  visualDensity: VisualDensity.compact,
                  onChanged: _loading
                      ? null
                      : (value) {
                          setState(() => _agree = value ?? false);
                        },
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: GestureDetector(
                      onTap: _loading
                          ? null
                          : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PrivacyPolicyScreen(),
                                ),
                              );
                            },
                      child: const Text.rich(
                        TextSpan(
                          style: TextStyle(fontSize: 12, color: AppColors.grey),
                          children: [
                            TextSpan(text: 'I agree to the '),
                            TextSpan(
                              text: 'Terms & Conditions',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextSpan(text: ' and '),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Create Account'),
              ),
            ),

            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Already have an account? ',
                  style: TextStyle(color: AppColors.grey, fontSize: 13),
                ),
                GestureDetector(
                  onTap: _loading ? null : () => Navigator.pop(context),
                  child: const Text(
                    'Sign In',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
