import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_palette.dart';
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
    const primary = AppPalette.brandBrown;
    const secondary = AppPalette.mutedSage;
    const accent = AppPalette.terracotta;
    const creative = AppPalette.darkTaupe;
    const background = AppPalette.creamBeige;
    const error = AppPalette.terracotta;

    final baseTextTheme = GoogleFonts.nunitoTextTheme();
    final textTheme = baseTextTheme.copyWith(
      displaySmall: baseTextTheme.displaySmall?.copyWith(
        fontSize: 36,
        fontWeight: FontWeight.w800,
        color: AppPalette.charcoalBlack,
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        color: AppPalette.charcoalBlack,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppPalette.charcoalBlack,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppPalette.charcoalBlack,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppPalette.darkTaupe,
      ),
    );

    final theme = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: secondary,
        tertiary: accent,
        surface: AppPalette.surface,
        error: error,
        onPrimary: Colors.white,
        onSecondary: AppPalette.charcoalBlack,
        onSurface: AppPalette.charcoalBlack,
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
          borderSide: const BorderSide(color: AppPalette.mutedSage),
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
        ChangeNotifierProvider(
          create: (_) => AudioService(),
        ),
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
