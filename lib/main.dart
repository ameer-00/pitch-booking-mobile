import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'api/pitch_api.dart';
import 'config.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/profile_gate.dart';
import 'theme.dart';
import 'widgets/async_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const PitchBookingApp());
}

class PitchBookingApp extends StatefulWidget {
  const PitchBookingApp({super.key});

  @override
  State<PitchBookingApp> createState() => _PitchBookingAppState();
}

class _PitchBookingAppState extends State<PitchBookingApp> {
  final _auth = FirebaseAuth.instance;
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final _authChanges = _auth.authStateChanges();
  late final _api = PitchApi(
    baseUrl: apiBaseUrl,
    getToken: () async => _auth.currentUser?.getIdToken(),
  );

  Future<void> _signOut() async {
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    await _auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      navigatorKey: _navigatorKey,
      home: StreamBuilder<User?>(
        stream: _authChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: LoadingView());
          }
          final user = snapshot.data;
          if (user == null) return const LoginScreen();
          return ProfileGate(key: ValueKey(user.uid), api: _api, onSignOut: _signOut);
        },
      ),
    );
  }
}

/// The Arabic, right-to-left app frame. Tests use it without Firebase.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.home, this.navigatorKey});

  final Widget home;
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'حجز الملاعب',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: home,
    );
  }
}
