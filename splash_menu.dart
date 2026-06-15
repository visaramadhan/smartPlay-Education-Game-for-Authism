// ─── lib/screens/splash_screen.dart ─────────────────────────────────────────

import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) Navigator.pushReplacementNamed(context, '/menu');
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F4FD),
      body: FadeTransition(
        opacity: _fade,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: const Color(0xFF7EC8E3),
                  borderRadius: BorderRadius.circular(35),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x337EC8E3),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(Icons.star_rounded,
                    size: 80, color: Colors.white),
              ),
              const SizedBox(height: 24),
              const Text(
                'SmartPlay',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4A90C4),
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Belajar dengan Seronok! 🌟',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF888888),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator(
                color: Color(0xFF7EC8E3),
                strokeWidth: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── lib/screens/main_menu_screen.dart ──────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/prefs_service.dart';
import '../widgets/menu_card.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsService>();

    return Scaffold(
      backgroundColor: const Color(0xFFF9F5FF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7EC8E3),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.star_rounded,
                        color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SmartPlay',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4A90C4),
                        ),
                      ),
                      Text(
                        'Helo, ${prefs.userName}! 👋',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF888888),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Skor ringkas
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD700).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            color: Color(0xFFFFD700), size: 18),
                        const SizedBox(width: 4),
                        Text(
                          '${prefs.totalScore}/30',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4A4A4A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Grid menu
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    MenuCard(
                      label: 'Mari Belajar',
                      icon: Icons.menu_book_rounded,
                      color: const Color(0xFF7EC8E3),
                      onTap: () =>
                          Navigator.pushNamed(context, '/mari-belajar'),
                    ),
                    MenuCard(
                      label: 'Jom Bermain',
                      icon: Icons.sports_esports_rounded,
                      color: const Color(0xFFFF9999),
                      onTap: () =>
                          Navigator.pushNamed(context, '/jom-bermain'),
                    ),
                    MenuCard(
                      label: 'Dunia Saya',
                      icon: Icons.palette_rounded,
                      color: const Color(0xFFA8D8A8),
                      onTap: () =>
                          Navigator.pushNamed(context, '/dunia-saya'),
                    ),
                    MenuCard(
                      label: 'Profil',
                      icon: Icons.person_rounded,
                      color: const Color(0xFFFFCC80),
                      onTap: () => Navigator.pushNamed(context, '/profil'),
                    ),
                  ],
                ),
              ),

              // Kredit
              TextButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/kredit'),
                icon: const Icon(Icons.info_outline,
                    size: 18, color: Colors.grey),
                label: const Text(
                  'Kredit',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
