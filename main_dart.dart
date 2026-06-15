import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'services/prefs_service.dart';
import 'services/audio_service.dart';
import 'screens/splash_screen.dart';
import 'screens/main_menu_screen.dart';
import 'screens/mari_belajar/mari_belajar_screen.dart';
import 'screens/mari_belajar/haiwan_screen.dart';
import 'screens/mari_belajar/makanan_screen.dart';
import 'screens/mari_belajar/emosi_screen.dart';
import 'screens/jom_bermain/jom_bermain_screen.dart';
import 'screens/jom_bermain/balloon_quiz_screen.dart';
import 'screens/jom_bermain/feed_animal_screen.dart';
import 'screens/jom_bermain/treasure_match_screen.dart';
import 'screens/jom_bermain/result_screen.dart';
import 'screens/dunia_saya/dunia_saya_screen.dart';
import 'screens/dunia_saya/coloring_screen.dart';
import 'screens/dunia_saya/aquarium_screen.dart';
import 'screens/dunia_saya/scribble_screen.dart';
import 'screens/profil_screen.dart';
import 'screens/kredit_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const SmartPlayApp());
}

class SmartPlayApp extends StatelessWidget {
  const SmartPlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PrefsService()),
        Provider(create: (_) => AudioService()),
      ],
      child: MaterialApp(
        title: 'SmartPlay',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF7EC8E3),
            brightness: Brightness.light,
          ),
          fontFamily: 'Nunito',
          scaffoldBackgroundColor: const Color(0xFFF9F5FF),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (ctx) => const SplashScreen(),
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
          '/kredit': (ctx) => const KreditScreen(),
        },
      ),
    );
  }
}
