import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'main_shell.dart';
import 'sign_up_screen.dart';

class AuthScaffold extends StatelessWidget {
  final String title, subtitle;
  final Widget child;
  final bool showBack;
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.showBack = false,
  });
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: showBack
          ? AppBar(
              backgroundColor: Colors.transparent,
              scrolledUnderElevation: 0,
            )
          : null,
      extendBodyBehindAppBar: showBack,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFF1F8E9)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  children: [
                    const LogoBadge(size: 104),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 26),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void goHome(BuildContext context) => Navigator.pushAndRemoveUntil(
  context,
  MaterialPageRoute(builder: (_) => const MainShell()),
  (_) => false,
);

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _pass = TextEditingController();
  bool _hide = true, _loading = false;

  @override
  void dispose() {
    _id.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final err = await context.read<AppState>().signIn(_id.text, _pass.text);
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
      title: 'Welcome Back',
      subtitle: 'Sign in to continue',
      child: Form(
        key: _form,
        child: Column(
          children: [
            AppTextField(
              hint: 'Mobile / Email',
              icon: Icons.person_outline_rounded,
              controller: _id,
              type: TextInputType.emailAddress,
              action: TextInputAction.next,
              validator: (v) => (v == null || v.trim().length < 5)
                  ? 'Enter a valid mobile number or email'
                  : null,
            ),
            const SizedBox(height: 14),
            AppTextField(
              hint: 'Password',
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
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ForgotPasswordScreen(),
                  ),
                ),
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 4),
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
                  : const Text('Sign In'),
            ),
            if (kDebugMode) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  _id.text = 'demo@spicemart.com';
                  _pass.text = '123456';
                },
                child: const Text(
                  'Fill demo account (debug only)',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
            const SizedBox(height: 14),
            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or', style: TextStyle(color: AppColors.grey)),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 14),
            PrimaryButton(
              label: 'Continue as Guest',
              outlined: true,
              height: 50,
              onPressed: () async {
                await context.read<AppState>().continueAsGuest();
                if (context.mounted) goHome(context);
              },
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Don't have an account? ",
                  style: TextStyle(color: AppColors.grey, fontSize: 13),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SignUpScreen()),
                  ),
                  child: const Text(
                    'Create Account',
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

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _c = TextEditingController();
  final _form = GlobalKey<FormState>();

  bool _loading = false;

  bool _isEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();

    if (!_form.currentState!.validate()) return;

    setState(() => _loading = true);

    final err = await context.read<AppState>().resetPassword(_c.text.trim());

    if (!mounted) return;

    setState(() => _loading = false);

    if (err != null) {
      showSnack(context, err);
      return;
    }

    showSnack(
      context,
      'Password reset link has been sent to your registered email.',
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBack: true,
      title: 'Forgot Password',
      subtitle: 'Enter your registered email to receive a reset link.',
      child: Form(
        key: _form,
        child: Column(
          children: [
            AppTextField(
              hint: 'Registered Email Address',
              icon: Icons.email_outlined,
              controller: _c,
              type: TextInputType.emailAddress,
              action: TextInputAction.done,
              onSubmit: (_) => _send(),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your email address.';
                }

                if (!_isEmail(value)) {
                  return 'Please enter a valid email address.';
                }

                return null;
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loading ? null : _send,
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Send Reset Link'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _loading ? null : () => Navigator.pop(context),
              child: const Text('Back to Sign In'),
            ),
          ],
        ),
      ),
    );
  }
}



class ResetPasswordScreen extends StatefulWidget {
  final String email;
  final String token;

  const ResetPasswordScreen({
    super.key,
    required this.email,
    required this.token,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  bool _hidePassword = true;
  bool _hideConfirmation = true;
  bool _loading = false;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_form.currentState!.validate()) return;

    setState(() => _loading = true);

    final error = await context.read<AppState>().confirmPasswordReset(
      email: widget.email,
      token: widget.token,
      password: _password.text,
      passwordConfirmation: _confirmation.text,
    );

    if (!mounted) return;

    setState(() => _loading = false);

    if (error != null) {
      showSnack(context, error);
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_outline_rounded,
          color: AppColors.primary,
          size: 48,
        ),
        title: const Text('Password Updated'),
        content: const Text(
          'Your password has been changed successfully. '
          'Please sign in using your new password.',
          textAlign: TextAlign.center,
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Continue to Sign In'),
          ),
        ],
      ),
    );

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SignInScreen()),
      (_) => false,
    );
  }

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBack: false,
      title: 'Create New Password',
      subtitle: 'Choose a strong password for your account.',
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.email_outlined, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.email,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AppTextField(
              hint: 'New Password',
              icon: Icons.lock_outline_rounded,
              controller: _password,
              obscure: _hidePassword,
              action: TextInputAction.next,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your new password.';
                }

                if (value.length < 8) {
                  return 'Password must contain at least 8 characters.';
                }

                return null;
              },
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
            const SizedBox(height: 14),
            AppTextField(
              hint: 'Confirm New Password',
              icon: Icons.lock_reset_rounded,
              controller: _confirmation,
              obscure: _hideConfirmation,
              action: TextInputAction.done,
              onSubmit: (_) => _submit(),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please confirm your new password.';
                }

                if (value != _password.text) {
                  return 'Password confirmation does not match.';
                }

                return null;
              },
              suffix: IconButton(
                icon: Icon(
                  _hideConfirmation
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: AppColors.grey,
                ),
                onPressed: () {
                  setState(() {
                    _hideConfirmation = !_hideConfirmation;
                  });
                },
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Password must be at least 8 characters long.',
              style: TextStyle(fontSize: 12, color: AppColors.grey),
            ),
            const SizedBox(height: 22),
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
                  : const Text('Update Password'),
            ),
          ],
        ),
      ),
    );
  }
}
