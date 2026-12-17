import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'misc_screens.dart';
import 'sign_in_screen.dart';
import 'wishlist_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _edit(BuildContext context) {
    final s = context.read<AppState>();
    final name = TextEditingController(text: s.user?.name ?? '');
    final phone = TextEditingController(text: s.user?.phone ?? '');
    final email = TextEditingController(text: s.user?.email ?? '');
    final form = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheet) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(sheet).viewInsets.bottom + 20,
        ),
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Edit Profile',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              AppTextField(
                hint: 'Full Name',
                icon: Icons.person_outline,
                controller: name,
                validator: (v) => (v == null || v.trim().length < 3)
                    ? 'Enter your name'
                    : null,
              ),
              const SizedBox(height: 10),
              AppTextField(
                hint: 'Mobile Number',
                icon: Icons.phone_android,
                controller: phone,
                type: TextInputType.phone,
              ),
              const SizedBox(height: 10),
              AppTextField(
                hint: 'Email',
                icon: Icons.mail_outline,
                controller: email,
                type: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (!form.currentState!.validate()) return;
                  s.updateProfile(
                    name: name.text.trim(),
                    phone: phone.text.trim(),
                    email: email.text.trim(),
                  );
                  Navigator.pop(sheet);
                  showSnack(context, 'Profile updated');
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    void go(Widget w) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => w));
    final items = <(IconData, String, VoidCallback)>[
      (Icons.inventory_2_outlined, 'My Orders', () => s.setTab(3)),
      (
        Icons.location_on_outlined,
        'Addresses',
        () => go(const AddressesScreen()),
      ),
      (Icons.favorite_border, 'Wishlist', () => go(const WishlistScreen())),
      (
        Icons.notifications_none_rounded,
        'Notifications',
        () => go(const NotificationsScreen()),
      ),
      (
        Icons.shield_outlined,
        'Privacy Policy',
        () => go(const PrivacyPolicyScreen()),
      ),
      (
        Icons.help_outline_rounded,
        'Help & Support',
        () => go(const HelpScreen()),
      ),
      (Icons.settings_outlined, 'Settings', () => go(const SettingsScreen())),
    ];
    final name = s.user?.name ?? 'User';
    return Scaffold(
      appBar: AppBar(title: const Text('My Account')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.dark, AppColors.primary],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white,
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        s.isGuest
                            ? 'Browsing as guest'
                            : (s.user!.phone.isEmpty
                                  ? s.user!.email
                                  : '+91 ${s.user!.phone}'),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!s.isGuest)
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Colors.white),
                    onPressed: () => _edit(context),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  ListTile(
                    leading: Icon(items[i].$1, color: AppColors.text),
                    title: Text(
                      items[i].$2,
                      style: const TextStyle(fontSize: 14.5),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: AppColors.grey,
                    ),
                    onTap: items[i].$3,
                  ),
                  if (i != items.length - 1)
                    const Divider(height: 1, indent: 56),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: Icon(
                s.isGuest ? Icons.login_rounded : Icons.logout_rounded,
                color: AppColors.red,
              ),
              title: Text(
                s.isGuest ? 'Sign In / Create Account' : 'Logout',
                style: const TextStyle(
                  color: AppColors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () => showDialog(
                context: context,
                builder: (d) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: Text(s.isGuest ? 'Leave guest mode?' : 'Logout'),
                  content: Text(
                    s.isGuest
                        ? 'Your guest cart will be cleared.'
                        : 'Are you sure you want to logout?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(d),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () async {
                        Navigator.pop(d);
                        await s.signOut();
                        if (context.mounted) {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SignInScreen(),
                            ),
                            (_) => false,
                          );
                        }
                      },
                      child: Text(
                        s.isGuest ? 'Continue' : 'Logout',
                        style: const TextStyle(color: AppColors.red),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              'Authentic SpiceMart v1.0.0',
              style: TextStyle(color: AppColors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
