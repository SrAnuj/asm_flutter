import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'screens/sign_in_screen.dart';
import 'screens/splash_screen.dart';
import 'services/auth_repository.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

ResetLinkData? _parseResetLink(Uri? uri) {
  if (uri == null) return null;

  if (uri.scheme != 'https' ||
      uri.host != 'asm.premierwebtechservices.com' ||
      uri.path != '/reset-password') {
    return null;
  }

  final email = uri.queryParameters['email']?.trim();
  final token = uri.queryParameters['token']?.trim();

  if (email == null || email.isEmpty || token == null || token.isEmpty) {
    return null;
  }

  return ResetLinkData(email: email, token: token);
}

class ResetLinkData {
  final String email;
  final String token;

  const ResetLinkData({required this.email, required this.token});
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  final authRepository = ApiAuthRepository();
  final state = AppState(authRepository);

  await state.load();

  // Read the link that launched the app, if any.
  ResetLinkData? initialResetLink;

  try {
    final initialUri = await AppLinks().getInitialLink();
    initialResetLink = _parseResetLink(initialUri);
  } catch (_) {
    initialResetLink = null;
  }

  runApp(
    ChangeNotifierProvider.value(
      value: state,
      child: SpiceMartApp(initialResetLink: initialResetLink),
    ),
  );
}

class SpiceMartApp extends StatefulWidget {
  final ResetLinkData? initialResetLink;

  const SpiceMartApp({super.key, this.initialResetLink});

  @override
  State<SpiceMartApp> createState() => _SpiceMartAppState();
}

class _SpiceMartAppState extends State<SpiceMartApp> {
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();

    _appLinks = AppLinks();

    _linkSubscription = _appLinks.uriLinkStream.listen(
      _handleIncomingLink,
      onError: (_) {
        // Ignore malformed or unavailable incoming links.
      },
    );
  }

  void _handleIncomingLink(Uri uri) {
    final resetLink = _parseResetLink(uri);

    if (resetLink == null) return;

    final navigator = appNavigatorKey.currentState;

    if (navigator == null) return;

    navigator.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) =>
            ResetPasswordScreen(email: resetLink.email, token: resetLink.token),
      ),
      (_) => false,
    );
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initialLink = widget.initialResetLink;

    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: 'Authentic SpiceMart',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: MediaQuery.of(
              context,
            ).textScaler.clamp(maxScaleFactor: 1.15),
          ),
          child: child!,
        );
      },
      home: initialLink != null
          ? ResetPasswordScreen(
              email: initialLink.email,
              token: initialLink.token,
            )
          : const SplashScreen(),
    );
  }
}
