import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'misc_screens.dart';
import 'sign_in_screen.dart';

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
  bool _hide = true, _agree = false, _loading = false;

  @override
  void dispose() {
    for (final c in [_name, _mobile, _email, _pass]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    if (!_agree) {
      showSnack(context, 'Please accept the Terms & Privacy Policy');
      return;
    }
    setState(() => _loading = true);
    final err = await context.read<AppState>().signUp(
      _name.text.trim(),
      _mobile.text.trim(),
      _email.text.trim(),
      _pass.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (err != null) {
      showSnack(context, err);
      return;
    }
    goHome(context);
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
              validator: (v) => (v == null || v.trim().length < 3)
                  ? 'Enter your full name'
                  : null,
            ),
            const SizedBox(height: 12),
            AppTextField(
              hint: 'Mobile Number',
              icon: Icons.phone_android_rounded,
              controller: _mobile,
              type: TextInputType.phone,
              action: TextInputAction.next,
              validator: (v) =>
                  (v == null || !RegExp(r'^[6-9]\d{9}$').hasMatch(v.trim()))
                  ? 'Enter a valid 10-digit mobile number'
                  : null,
            ),
            const SizedBox(height: 12),
            AppTextField(
              hint: 'Email Address',
              icon: Icons.mail_outline_rounded,
              controller: _email,
              type: TextInputType.emailAddress,
              action: TextInputAction.next,
              validator: (v) =>
                  (v == null ||
                      !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim()))
                  ? 'Enter a valid email'
                  : null,
            ),
            const SizedBox(height: 12),
            AppTextField(
              hint: 'Password (min 6 characters)',
              icon: Icons.lock_outline_rounded,
              controller: _pass,
              obscure: _hide,
              action: TextInputAction.done,
              onSubmit: (_) => _submit(),
              validator: (v) =>
                  (v == null || v.length < 6) ? 'Minimum 6 characters' : null,
              suffix: IconButton(
                icon: Icon(
                  _hide
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: AppColors.grey,
                ),
                onPressed: () => setState(() => _hide = !_hide),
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
                  onChanged: (v) => setState(() => _agree = v ?? false),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PrivacyPolicyScreen(),
                        ),
                      ),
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
            ElevatedButton(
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
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Already have an account? ',
                  style: TextStyle(color: AppColors.grey, fontSize: 13),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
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
