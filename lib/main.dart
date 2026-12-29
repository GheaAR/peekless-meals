import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'firebase_options.dart';
import 'features/onboarding/landing_screen.dart';
import 'features/onboarding/reset_password_screen.dart';
import 'features/customer/main_navigation.dart';
import 'features/admin/admin_bottom_navigation.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await Supabase.initialize(
    url: 'https://srbdybryupjurihqesdh.supabase.co',
    publishableKey: 'sb_publishable_Os74QD2LhlcEjY-srMnprw_cwArvR5h',
  );

  runApp(const PeeklessMealsApp());
}

class PeeklessMealsApp extends StatefulWidget {
  const PeeklessMealsApp({super.key});

  @override
  State<PeeklessMealsApp> createState() => _PeeklessMealsAppState();
}

class _PeeklessMealsAppState extends State<PeeklessMealsApp> {
  StreamSubscription<AuthState>? authSubscription;

  @override
  void initState() {
    super.initState();

    authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((
      data,
    ) {
      if (data.event == AuthChangeEvent.passwordRecovery) {
        navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ResetPasswordScreen()),
          (route) => false,
        );
      } else if (data.event == AuthChangeEvent.signedIn) {
        navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const _RoleGateScreen()),
          (route) => false,
        );
      }
    });
  }

  @override
  void dispose() {
    authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasSession = Supabase.instance.client.auth.currentSession != null;

    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'PeekLess Meals',
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: Colors.white,
      ),
      home: hasSession ? const _RoleGateScreen() : const LandingScreen(),
    );
  }
}

class _RoleGateScreen extends StatefulWidget {
  const _RoleGateScreen();

  @override
  State<_RoleGateScreen> createState() => _RoleGateScreenState();
}

class _RoleGateScreenState extends State<_RoleGateScreen> {
  @override
  void initState() {
    super.initState();
    _resolveAndNavigate();
  }

  Future<void> _resolveAndNavigate() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;

    if (user == null) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LandingScreen()),
      );
      return;
    }

    String role = 'customer';

    // 1. Cek dari userMetadata Auth
    final metaRole = user.userMetadata?['role']?.toString().toLowerCase();
    if (metaRole != null && metaRole.isNotEmpty) {
      role = metaRole;
    } else {
      // 2. Cek dari tabel 'users'
      try {
        final userData = await client
            .from('users')
            .select('role')
            .eq('id', user.id)
            .maybeSingle();

        final dbRole = userData?['role']?.toString().toLowerCase();
        if (dbRole != null && dbRole.isNotEmpty) {
          role = dbRole;
        }
      } catch (_) {}

      // 3. Cek dari tabel 'profiles' jika masih customer
      if (role == 'customer') {
        try {
          final profileData = await client
              .from('profiles')
              .select('role')
              .eq('id', user.id)
              .maybeSingle();

          final profileRole = profileData?['role']?.toString().toLowerCase();
          if (profileRole != null && profileRole.isNotEmpty) {
            role = profileRole;
          }
        } catch (_) {}
      }
    }

    if (!mounted) return;

    if (role == 'admin') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AdminBottomNavigation()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigation()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: CircularProgressIndicator(
          color: Color(0xFF1B5E20),
        ),
      ),
    );
  }
}