import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'screens/dashboard_screen.dart';
import 'providers/locale_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Temporarily disable Firebase since API keys are not provided and it causes a crash.
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => LocaleProvider())],
      child: const KidneyRiskApp(),
    ),
  );
}

class KidneyRiskApp extends StatelessWidget {
  const KidneyRiskApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF0891B2);
    const secondary = Color(0xFF22D3EE);
    const surface = Color(0xFFFFFFFF);
    const background = Color(0xFFF0FDFA);
    const foreground = Color(0xFF134E4A);

    return MaterialApp(
      title: 'CKD Risk AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        textTheme: GoogleFonts.figtreeTextTheme(
          Theme.of(context).textTheme,
        ).apply(bodyColor: foreground, displayColor: foreground),
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          primary: primary,
          secondary: secondary,
          surface: surface,
          error: const Color(0xFFDC2626),
          brightness: Brightness.light,
        ),
        cardTheme: CardThemeData(
          color: surface.withValues(alpha: 0.8), // Prepare for glassmorphism
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0x33FFFFFF)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style:
              ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(48, 52),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: GoogleFonts.figtree(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ).copyWith(
                elevation: WidgetStateProperty.resolveWith<double>((
                  Set<WidgetState> states,
                ) {
                  if (states.contains(WidgetState.hovered)) {
                    return 6.0;
                  }
                  return 0.0;
                }),
              ),
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}
