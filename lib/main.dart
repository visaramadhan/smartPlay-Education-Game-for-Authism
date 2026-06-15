import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'screens.dart';
import 'services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const SmartPlayApp());
}

class SmartPlayApp extends StatelessWidget {
  const SmartPlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF7EC8E3);
    const secondary = Color(0xFFA8E6CF);
    const accent = Color(0xFFFFD97D);
    const creative = Color(0xFFCDB4DB);
    const background = Color(0xFFF8FAFC);
    const error = Color(0xFFF6C6C6);

    final baseTextTheme = GoogleFonts.nunitoTextTheme();
    final textTheme = baseTextTheme.copyWith(
      displaySmall: baseTextTheme.displaySmall?.copyWith(
        fontSize: 36,
        fontWeight: FontWeight.w800,
        color: const Color(0xFF1F2937),
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF1F2937),
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF1F2937),
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF1F2937),
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF6B7280),
      ),
    );

    final theme = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: secondary,
        tertiary: accent,
        surface: Colors.white,
        error: error,
      ),
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          elevation: 2,
          shadowColor: Colors.black12,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFFD9D9D9)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
      ),
      extensions: const <ThemeExtension<dynamic>>[],
    );

    return MultiProvider(
      providers: [
        Provider(create: (_) => ApiService()),
        ChangeNotifierProxyProvider<ApiService, PrefsService>(
          create: (_) => PrefsService(),
          update: (_, apiService, prefsService) {
            final prefs = prefsService ?? PrefsService();
            prefs.attachApi(apiService);
            return prefs;
          },
        ),
        Provider(create: (_) => AudioService()),
      ],
      child: MaterialApp(
        title: 'SmartPlay',
        debugShowCheckedModeBanner: false,
        theme: theme.copyWith(
          colorScheme: theme.colorScheme.copyWith(tertiary: creative),
        ),
        initialRoute: '/',
        routes: {
          '/': (ctx) => const SplashScreen(),
          '/login': (ctx) => const AuthScreen(),
          '/menu': (ctx) => const MainMenuScreen(),
          '/mari-belajar': (ctx) => const MariBelajarScreen(),
          '/haiwan': (ctx) => const HaiwanScreen(),
          '/makanan': (ctx) => const MakananScreen(),
          '/emosi': (ctx) => const EmosiScreen(),
          '/jom-bermain': (ctx) => const JomBermainScreen(),
          '/balloon-quiz': (ctx) => const BalloonQuizScreen(),
          '/feed-animal': (ctx) => const FeedAnimalScreen(),
          '/treasure-match': (ctx) => const TreasureMatchScreen(),
          '/result': (ctx) => const ResultScreen(),
          '/dunia-saya': (ctx) => const DuniaSayaScreen(),
          '/coloring': (ctx) => const ColoringScreen(),
          '/aquarium': (ctx) => const AquariumScreen(),
          '/scribble': (ctx) => const ScribbleScreen(),
          '/profil': (ctx) => const ProfilScreen(),
          '/riwayat': (ctx) => const RiwayatScreen(),
          '/kredit': (ctx) => const KreditScreen(),
        },
      ),
    );
  }
}
