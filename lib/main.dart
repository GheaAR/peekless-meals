import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'firebase_options.dart';
import 'features/onboarding/landing_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Supabase
  // Supabase
  await Supabase.initialize(
    url: 'https://srbdybryupjurihqesdh.supabase.co',
    publishableKey: 'sb_publishable_Os74QD2LhlcEjY-srMnprw_cwArvR5h',
  );

  runApp(const PeeklessMealsApp());
}

class PeeklessMealsApp extends StatelessWidget {
  const PeeklessMealsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PeekLess Meals',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const LandingScreen(),
    );
  }
}
