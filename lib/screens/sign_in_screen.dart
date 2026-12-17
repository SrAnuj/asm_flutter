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

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final err = await context.read<AppState>().resetPassword(_c.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (err != null) {
      showSnack(context, err);
    } else {
      showSnack(context, 'Reset instructions sent to your registered contact');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBack: true,
      title: 'Forgot Password',
      subtitle: "We'll send you a reset link / OTP",
      child: Form(
        key: _form,
        child: Column(
          children: [
            AppTextField(
              hint: 'Mobile / Email',
              icon: Icons.alternate_email_rounded,
              controller: _c,
              validator: (v) => (v == null || v.trim().length < 5)
                  ? 'Enter a valid mobile or email'
                  : null,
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
          ],
        ),
      ),
    );
  }
}
