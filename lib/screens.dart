import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_icons.dart';
import 'core/constants/app_palette.dart';
import 'models.dart';
import 'services.dart';
import 'widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
    final prefs = context.read<PrefsService>();
    Future.wait([
      prefs.ready,
      Future<void>.delayed(const Duration(milliseconds: 2200)),
    ]).then((_) async {
      if (prefs.isLoggedIn) {
        await prefs.refreshRemoteData();
      }
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        prefs.isLoggedIn ? '/menu' : '/login',
      );
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppPalette.creamBeige,
      body: FadeTransition(
        opacity: _fade,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: _buildBrandLogo(
                    width: 320,
                    height: 160,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'SmartPlay',
                  style: textTheme.displaySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  'Belajar dengan seronok',
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                const SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    color: Color(0xFF7EC8E3),
                    strokeWidth: 3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  String? _error;
  static const String _loginBackgroundAsset =
      'assets/images/branding/background_login.jpeg';

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final prefs = context.read<PrefsService>();
    final audio = context.read<AudioService>();
    final error = await prefs.loginUser(name: _nameCtrl.text.trim());

    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }

    setState(() => _error = null);
    await audio.startBackgroundMusic();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/menu');
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsService>();

    return Scaffold(
      backgroundColor: AppPalette.creamBeige,
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(_loginBackgroundAsset),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Container(
            color: AppPalette.creamBeige.withAlpha(180),
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppPalette.surface.withAlpha(235),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: _buildBrandLogo(
                                height: 110, fit: BoxFit.contain),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Masuk ke SmartPlay',
                            style: Theme.of(context).textTheme.headlineMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Isi nama sahaja, kemudian tekan masuk untuk terus menggunakan aplikasi.',
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _nameCtrl,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submit(),
                            decoration:
                                const InputDecoration(labelText: 'Nama'),
                            validator: (value) {
                              if ((value ?? '').trim().isEmpty) {
                                return 'Nama wajib diisi.';
                              }
                              return null;
                            },
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _error!,
                              style: const TextStyle(
                                color: Color(0xFFD16B6B),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: prefs.isBusy ? null : _submit,
                            child: Text(
                              prefs.isBusy ? 'Memproses...' : 'Masuk',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const String _brandLogoAsset = 'assets/images/branding/smartplay_logo.png';

Widget _buildBrandLogo({
  double? width,
  double? height,
  BoxFit fit = BoxFit.contain,
}) {
  return Image.asset(
    _brandLogoAsset,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (_, __, ___) => SizedBox(
      width: width,
      height: height,
      child: const Center(
        child: Icon(
          Icons.image_not_supported_rounded,
          size: 48,
          color: AppPalette.brandBrown,
        ),
      ),
    ),
  );
}

class _LessonPageItem {
  final String title;
  final String imagePath;
  final String audioPath;
  final List<String> lines;

  const _LessonPageItem({
    required this.title,
    required this.imagePath,
    required this.audioPath,
    required this.lines,
  });
}

class _LessonTopicConfig {
  final String title;
  final Color color;
  final IconData icon;
  final List<String> introLines;
  final List<_LessonPageItem> items;

  const _LessonTopicConfig({
    required this.title,
    required this.color,
    required this.icon,
    required this.introLines,
    required this.items,
  });
}

const _animalLesson = _LessonTopicConfig(
  title: 'Haiwan',
  color: AppPalette.brandBrown,
  icon: AppIcons.learn,
  introLines: [
    'Mari kenali beberapa haiwan.',
    'Lihat gambar haiwan.',
    'Dengar bunyi haiwan.',
    'Tekan Mula untuk belajar.',
  ],
  items: [
    _LessonPageItem(
      title: 'Kucing',
      imagePath: 'assets/images/animals/cat.png',
      audioPath: 'assets/audio/animals/Kucing.mp3',
      lines: [
        'Ini ialah kucing.',
        'Kucing berbunyi meow.',
        'Kucing mempunyai empat kaki.',
      ],
    ),
    _LessonPageItem(
      title: 'Arnab',
      imagePath: 'assets/images/animals/rabbit.png',
      audioPath: 'assets/audio/animals/Arnab.mp3',
      lines: [
        'Ini ialah arnab.',
        'Arnab suka makan lobak.',
        'Arnab mempunyai telinga yang panjang.',
      ],
    ),
    _LessonPageItem(
      title: 'Ikan',
      imagePath: 'assets/images/animals/fish_blue.png',
      audioPath: 'assets/audio/animals/IKANN.mp3',
      lines: [
        'Ini ialah ikan.',
        'Ikan hidup di dalam air.',
        'Ikan berenang menggunakan sirip.',
      ],
    ),
    _LessonPageItem(
      title: 'Burung',
      imagePath: 'assets/images/animals/bird.png',
      audioPath: 'assets/audio/animals/BUUUURUNG.mp3',
      lines: [
        'Ini ialah burung.',
        'Burung mempunyai paruh dan sayap.',
        'Burung boleh terbang di udara.',
      ],
    ),
  ],
);

const _foodLesson = _LessonTopicConfig(
  title: 'Makanan',
  color: AppPalette.terracotta,
  icon: Icons.restaurant_menu_rounded,
  introLines: [
    'Mari kenali beberapa makanan.',
    'Lihat gambar makanan.',
    'Dengar nama makanan.',
    'Tekan Mula untuk belajar.',
  ],
  items: [
    _LessonPageItem(
      title: 'Lobak',
      imagePath: 'assets/images/foods/carrot_food.png',
      audioPath: 'assets/audio/foods/lobak.mp3',
      lines: [
        'Ini ialah lobak.',
        'Lobak ialah sejenis sayur.',
        'Lobak baik untuk kesihatan.',
      ],
    ),
    _LessonPageItem(
      title: 'Susu',
      imagePath: 'assets/images/foods/cute_milk_illustration.png',
      audioPath: 'assets/audio/foods/susu.mp3',
      lines: [
        'Ini ialah susu.',
        'Susu baik untuk pertumbuhan.',
        'Susu diminum setiap hari.',
      ],
    ),
    _LessonPageItem(
      title: 'Makanan Ikan',
      imagePath: 'assets/images/foods/fish_pellets_illustration.png',
      audioPath: 'assets/audio/foods/makanan_ikan.mp3',
      lines: [
        'Ini ialah makanan ikan.',
        'Makanan ini diberikan kepada ikan.',
        'Ikan makan pelet dengan perlahan.',
      ],
    ),
    _LessonPageItem(
      title: 'Biji',
      imagePath: 'assets/images/foods/biji.png',
      audioPath: 'assets/audio/foods/biji.mp3',
      lines: [
        'Ini ialah biji.',
        'Biji sering dimakan oleh burung.',
        'Biji juga boleh ditanam.',
      ],
    ),
  ],
);

const _emotionLesson = _LessonTopicConfig(
  title: 'Emosi',
  color: AppPalette.mutedSage,
  icon: Icons.sentiment_satisfied_alt_rounded,
  introLines: [
    'Mari kenali emosi.',
    'Emosi menunjukkan perasaan kita.',
    'Lihat gambar dan dengar audio.',
    'Tekan Mula untuk belajar.',
  ],
  items: [
    _LessonPageItem(
      title: 'Gembira',
      imagePath: 'assets/images/emotions/happy.png',
      audioPath: 'assets/audio/emotions/gembira.mp3',
      lines: [
        'Saya gembira.',
        'Saya tersenyum apabila gembira.',
      ],
    ),
    _LessonPageItem(
      title: 'Tenang',
      imagePath: 'assets/images/emotions/calm.png',
      audioPath: 'assets/audio/emotions/tenang.mp3',
      lines: [
        'Saya tenang.',
        'Saya bernafas perlahan apabila tenang.',
      ],
    ),
    _LessonPageItem(
      title: 'Teruja',
      imagePath: 'assets/images/emotions/excited.png',
      audioPath: 'assets/audio/emotions/teruja.mp3',
      lines: [
        'Saya teruja.',
        'Saya rasa seronok apabila menunggu sesuatu yang menarik.',
      ],
    ),
    _LessonPageItem(
      title: 'Bangga',
      imagePath: 'assets/images/emotions/proud.png',
      audioPath: 'assets/audio/emotions/bangga.mp3',
      lines: [
        'Saya bangga.',
        'Saya rasa bangga apabila berjaya melakukan sesuatu.',
      ],
    ),
  ],
);

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsService>();
    final audio = context.watch<AudioService>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/backgrounds/main_background.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppPalette.surface.withAlpha(236),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: () => audio.toggleMuted(),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppPalette.creamBeige,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppPalette.mutedSage.withAlpha(170),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    audio.isMuted
                                        ? Icons.volume_off_rounded
                                        : Icons.volume_up_rounded,
                                    size: 18,
                                    color: AppPalette.brandBrown,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    audio.isMuted ? 'Suara Off' : 'Suara On',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppPalette.brandBrown,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppPalette.creamBeige,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppPalette.mutedSage.withAlpha(170),
                              ),
                            ),
                            child: Text(
                              'Markah ${prefs.balloonScore + prefs.treasureScore}/20',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppPalette.brandBrown,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildBrandLogo(height: 120, fit: BoxFit.contain),
                      const SizedBox(height: 12),
                      Text(
                        'Hai, ${prefs.userName}',
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Pilih menu untuk mula belajar dan bermain.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: AppPalette.darkTaupe,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppPalette.creamBeige,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Gunakan ikon tetap di bawah untuk membuka Profile, Markah, dan Kredit.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppPalette.darkTaupe,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                MenuCard(
                  label: 'Jom Belajar',
                  icon: AppIcons.learn,
                  color: AppPalette.brandBrown,
                  height: 108,
                  onTap: () => Navigator.pushNamed(context, '/mari-belajar'),
                ),
                const SizedBox(height: 16),
                MenuCard(
                  label: 'Mari Bermain',
                  icon: AppIcons.play,
                  color: AppPalette.terracotta,
                  height: 108,
                  onTap: () => Navigator.pushNamed(context, '/jom-bermain'),
                ),
                const SizedBox(height: 16),
                MenuCard(
                  label: 'Dunia Saya',
                  icon: AppIcons.world,
                  color: AppPalette.brandBrown,
                  height: 108,
                  onTap: () => Navigator.pushNamed(context, '/dunia-saya'),
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _MenuQuickAction(
                      icon: AppIcons.profile,
                      label: 'Profile',
                      color: AppPalette.brandBrown,
                      onTap: () => Navigator.pushNamed(context, '/profil'),
                    ),
                    _MenuQuickAction(
                      icon: Icons.stars_rounded,
                      label: 'Markah',
                      color: AppPalette.terracotta,
                      onTap: () => Navigator.pushNamed(context, '/result'),
                    ),
                    _MenuQuickAction(
                      icon: AppIcons.credit,
                      label: 'Kredit',
                      color: AppPalette.darkTaupe,
                      onTap: () => Navigator.pushNamed(context, '/kredit'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuQuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MenuQuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        await context.read<AudioService>().playClick();
        if (!context.mounted) return;
        onTap();
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 96,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        decoration: BoxDecoration(
          color: AppPalette.surface.withAlpha(236),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withAlpha(120), width: 2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppPalette.charcoalBlack,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class MariBelajarScreen extends StatefulWidget {
  const MariBelajarScreen({super.key});

  @override
  State<MariBelajarScreen> createState() => _MariBelajarScreenState();
}

class _MariBelajarScreenState extends State<MariBelajarScreen> {
  static const List<String> _introLines = [
    'Mari pilih topik pembelajaran yang ingin diterokai.',
    'Setiap topik mempunyai pengenalan dan pelajaran langkah demi langkah.',
    'Tekan pada topik untuk mula belajar.',
  ];

  Future<void> _playIntro() async {
    await context.read<AudioService>().speakLines(_introLines);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.creamBeige,
      appBar: AppBar(
        backgroundColor: AppPalette.brandBrown,
        foregroundColor: Colors.white,
        title: const Text('Jom Belajar'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: _playIntro,
            icon: const Icon(Icons.volume_up_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Column(
                children: [
                  Icon(
                    AppIcons.learn,
                    size: 52,
                    color: AppPalette.brandBrown,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Mari pilih topik pembelajaran yang ingin diterokai.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Setiap topik mempunyai pengenalan dan pelajaran langkah demi langkah.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: AppPalette.darkTaupe,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const SectionTitle(
              title: 'Pilih Topik',
              color: AppPalette.brandBrown,
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _playIntro,
              icon: const Icon(Icons.record_voice_over_rounded),
              label: const Text('Dengar Penerangan'),
            ),
            const SizedBox(height: 16),
            MenuCard(
              label: 'Haiwan',
              assetIconPath: 'assets/images/animals/cat.png',
              color: AppPalette.brandBrown,
              height: 108,
              onTap: () => Navigator.pushNamed(context, '/haiwan'),
            ),
            const SizedBox(height: 16),
            MenuCard(
              label: 'Makanan',
              assetIconPath: 'assets/images/foods/carrot_food.png',
              color: AppPalette.terracotta,
              height: 108,
              onTap: () => Navigator.pushNamed(context, '/makanan'),
            ),
            const SizedBox(height: 16),
            MenuCard(
              label: 'Emosi',
              assetIconPath: 'assets/images/emotions/emotion_icon.png',
              color: AppPalette.mutedSage,
              height: 108,
              onTap: () => Navigator.pushNamed(context, '/emosi'),
            ),
            const SizedBox(height: 8),
            const BackToMenuButton(),
          ],
        ),
      ),
    );
  }
}

class HaiwanScreen extends StatelessWidget {
  const HaiwanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LessonTopicScreen(config: _animalLesson);
  }
}

class MakananScreen extends StatelessWidget {
  const MakananScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LessonTopicScreen(config: _foodLesson);
  }
}

class EmosiScreen extends StatelessWidget {
  const EmosiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LessonTopicScreen(config: _emotionLesson);
  }
}

class _LessonTopicScreen extends StatefulWidget {
  final _LessonTopicConfig config;

  const _LessonTopicScreen({required this.config});

  @override
  State<_LessonTopicScreen> createState() => _LessonTopicScreenState();
}

class _LessonTopicScreenState extends State<_LessonTopicScreen> {
  bool _started = false;
  bool _introShown = false;
  int _currentIndex = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_introShown) return;
    _introShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _showIntroDialog();
    });
  }

  Future<void> _showIntroDialog() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Menu Belajar ${widget.config.title}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: widget.config.introLines
                .map(
                  (line) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(line),
                  ),
                )
                .toList(),
          ),
          actions: [
            TextButton.icon(
              onPressed: _playIntroSummary,
              icon: const Icon(Icons.volume_up_rounded),
              label: const Text('Dengar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Mula'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _playCurrentAudio() async {
    final audio = context.read<AudioService>();
    final item = widget.config.items[_currentIndex];
    await audio.speakLines(item.lines);
    await audio.play(item.audioPath);
  }

  Future<void> _playIntroSummary() async {
    await context.read<AudioService>().speakLines(widget.config.introLines);
  }

  void _startLesson() {
    setState(() {
      _started = true;
      _currentIndex = 0;
    });
    unawaited(_playCurrentAudio());
  }

  void _goPrevious() {
    if (_currentIndex == 0) {
      setState(() => _started = false);
      return;
    }
    setState(() => _currentIndex--);
    unawaited(_playCurrentAudio());
  }

  void _goNext() {
    if (_currentIndex >= widget.config.items.length - 1) {
      Navigator.pop(context);
      return;
    }
    setState(() => _currentIndex++);
    unawaited(_playCurrentAudio());
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.config.items[_currentIndex];
    return Scaffold(
      backgroundColor: AppPalette.creamBeige,
      appBar: AppBar(
        backgroundColor: widget.config.color,
        foregroundColor: Colors.white,
        title: Text(widget.config.title),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: _started ? _playCurrentAudio : _playIntroSummary,
            icon: const Icon(Icons.volume_up_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: _started
            ? ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Langkah ${_currentIndex + 1}/${widget.config.items.length}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: widget.config.color,
                              ),
                            ),
                            Text(
                              widget.config.title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppPalette.darkTaupe,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value:
                              (_currentIndex + 1) / widget.config.items.length,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(999),
                          color: widget.config.color,
                          backgroundColor: widget.config.color.withAlpha(38),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${widget.config.title} ${_currentIndex + 1}/${widget.config.items.length}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: widget.config.color,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Image.asset(
                          item.imagePath,
                          height: 220,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Icon(
                            widget.config.icon,
                            size: 120,
                            color: widget.config.color,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ...item.lines.map(
                          (line) => Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: widget.config.color.withAlpha(28),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              line,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppPalette.charcoalBlack,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        OutlinedButton.icon(
                          onPressed: _playCurrentAudio,
                          icon: const Icon(Icons.volume_up_rounded),
                          label: const Text('Dengar Arahan'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _goPrevious,
                          child: const Text('Kembali'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _goNext,
                          child: Text(
                            _currentIndex >= widget.config.items.length - 1
                                ? 'Selesai'
                                : 'Seterusnya',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  SectionTitle(
                    title: 'Menu Belajar ${widget.config.title}',
                    color: widget.config.color,
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: _playIntroSummary,
                    icon: const Icon(Icons.record_voice_over_rounded),
                    label: const Text('Dengar Penerangan'),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: WrapAlignment.center,
                          children: widget.config.items
                              .map(
                                (entry) => ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: Container(
                                    width: 110,
                                    height: 110,
                                    color: widget.config.color.withAlpha(22),
                                    padding: const EdgeInsets.all(12),
                                    child: Image.asset(
                                      entry.imagePath,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) => Icon(
                                        widget.config.icon,
                                        size: 52,
                                        color: widget.config.color,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 20),
                        ...widget.config.introLines.map(
                          (line) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              line,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppPalette.charcoalBlack,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: _startLesson,
                          child: const Text('Mula'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const BackToMenuButton(),
                ],
              ),
      ),
    );
  }
}

class JomBermainScreen extends StatelessWidget {
  const JomBermainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.creamBeige,
      appBar: AppBar(
        backgroundColor: AppPalette.terracotta,
        foregroundColor: Colors.white,
        title: const Text('Mari Bermain'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppPalette.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Column(
                children: [
                  Icon(
                    AppIcons.play,
                    size: 52,
                    color: AppPalette.terracotta,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Pilih permainan untuk menguji kefahaman.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Sentuh jawapan yang betul dan kumpul markah terbaik.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: AppPalette.darkTaupe,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const SectionTitle(
              title: 'Pilih Permainan',
              color: AppPalette.terracotta,
            ),
            const SizedBox(height: 18),
            MenuCard(
              label: 'Balloon Pop',
              icon: Icons.quiz_rounded,
              iconSize: 48,
              height: 132,
              color: AppPalette.brandBrown,
              onTap: () => Navigator.pushNamed(context, '/balloon-quiz'),
            ),
            const SizedBox(height: 16),
            MenuCard(
              label: 'Treasure Match',
              icon: Icons.grid_view_rounded,
              iconSize: 48,
              height: 132,
              color: AppPalette.brandBrown,
              onTap: () => Navigator.pushNamed(context, '/treasure-match'),
            ),
            const SizedBox(height: 8),
            const BackToMenuButton(),
          ],
        ),
      ),
    );
  }
}

class BalloonQuizScreen extends StatefulWidget {
  const BalloonQuizScreen({super.key});

  @override
  State<BalloonQuizScreen> createState() => _BalloonQuizScreenState();
}

class _BalloonQuizScreenState extends State<BalloonQuizScreen> {
  final _rng = Random();
  int _qIndex = 0;
  int _score = 0;
  late List<_BalloonQuestion> _questions;
  int? _selectedIdx;
  String? _listeningOptionName;
  int _listenRequestId = 0;
  bool _answered = false;
  bool _finished = false;
  String _feedback = '';

  static const int _totalQ = 10;
  static const List<String> _balloonAssets = [
    'assets/images/games/balloon_pop/balloon_red.png',
    'assets/images/games/balloon_pop/balloon_blue.png',
    'assets/images/games/balloon_pop/balloon_yellow.png',
    'assets/images/games/balloon_pop/balloon_green.png',
  ];

  @override
  void initState() {
    super.initState();
    _questions = _buildQuestions();
  }

  List<_BalloonQuestion> _buildQuestions() {
    final cat = kAnimals.firstWhere((animal) => animal.name == 'Kucing');
    final rabbit = kAnimals.firstWhere((animal) => animal.name == 'Arnab');
    final fish = kAnimals.firstWhere((animal) => animal.name == 'Ikan');
    final bird = kAnimals.firstWhere((animal) => animal.name == 'Burung');
    final allAnimals = [cat, rabbit, fish, bird];

    List<AnimalModel> buildOptions(AnimalModel correct) {
      final options = [correct];
      final others = allAnimals
          .where((animal) => animal.name != correct.name)
          .toList()
        ..shuffle(_rng);
      options.addAll(others.take(2));
      options.shuffle(_rng);
      return options;
    }

    return [
      _BalloonQuestion(
        promptText: 'Apakah nama haiwan ini?',
        promptImagePath: cat.imagePath,
        correct: cat,
        options: buildOptions(cat),
      ),
      _BalloonQuestion(
        promptText: 'Apakah nama haiwan ini?',
        promptImagePath: rabbit.imagePath,
        correct: rabbit,
        options: buildOptions(rabbit),
      ),
      _BalloonQuestion(
        promptText: 'Apakah nama haiwan ini?',
        promptImagePath: fish.imagePath,
        correct: fish,
        options: buildOptions(fish),
      ),
      _BalloonQuestion(
        promptText: 'Apakah nama haiwan ini?',
        promptImagePath: bird.imagePath,
        correct: bird,
        options: buildOptions(bird),
      ),
      _BalloonQuestion(
        promptText: 'Haiwan manakah suka susu?',
        correct: cat,
        options: buildOptions(cat),
      ),
      _BalloonQuestion(
        promptText: 'Haiwan manakah suka lobak?',
        correct: rabbit,
        options: buildOptions(rabbit),
      ),
      _BalloonQuestion(
        promptText: 'Haiwan manakah hidup di dalam air?',
        correct: fish,
        options: buildOptions(fish),
      ),
      _BalloonQuestion(
        promptText: 'Haiwan manakah suka makan biji?',
        correct: bird,
        options: buildOptions(bird),
      ),
      _BalloonQuestion(
        promptText: 'Dengar audio. Haiwan manakah ini?',
        promptAudioPath: cat.audioPath,
        correct: cat,
        options: buildOptions(cat),
      ),
      _BalloonQuestion(
        promptText: 'Dengar audio. Haiwan manakah ini?',
        promptAudioPath: fish.audioPath,
        correct: fish,
        options: buildOptions(fish),
      ),
    ];
  }

  void _answer(int idx) async {
    if (_answered) return;
    final audio = context.read<AudioService>();
    final correct = _questions[_qIndex].correct;
    final chosen = _questions[_qIndex].options[idx];
    setState(() {
      _selectedIdx = idx;
      _answered = true;
      if (chosen.name == correct.name) {
        _score++;
        _feedback = 'Betul!';
        audio.playCorrect();
      } else {
        _feedback = 'Cuba lagi';
        audio.playWrong();
      }
    });

    await Future.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    if (_qIndex + 1 >= _totalQ) {
      await context.read<PrefsService>().saveBalloonScore(_score);
      setState(() => _finished = true);
    } else {
      setState(() {
        _qIndex++;
        _answered = false;
        _selectedIdx = null;
        _feedback = '';
      });
    }
  }

  Future<void> _playOptionAnimalSound(AnimalModel animal) async {
    final requestId = ++_listenRequestId;
    if (mounted) {
      setState(() => _listeningOptionName = animal.name);
    }
    await context.read<AudioService>().play(animal.audioPath);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted || requestId != _listenRequestId) return;
    setState(() => _listeningOptionName = null);
  }

  Widget _buildProgressSection({required bool compact}) {
    return Padding(
      padding:
          EdgeInsets.fromLTRB(16, compact ? 12 : 16, 16, compact ? 10 : 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Soalan ${_qIndex + 1}/$_totalQ',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: compact ? 15 : 16,
                ),
              ),
              Text(
                'Markah: $_score',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppPalette.brandBrown,
                  fontSize: compact ? 15 : 16,
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 10),
          LinearProgressIndicator(
            value: (_qIndex + 1) / _totalQ,
            backgroundColor: AppPalette.mutedSage,
            color: AppPalette.terracotta,
            borderRadius: BorderRadius.circular(20),
            minHeight: compact ? 8 : 10,
          ),
        ],
      ),
    );
  }

  Widget _buildPromptCard(
    BuildContext context,
    _BalloonQuestion q, {
    required bool compact,
  }) {
    final hasImage = q.promptImagePath != null;
    final hasAudio = q.promptAudioPath != null;
    final textOnlyQuestion = !hasImage && !hasAudio;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(compact ? 14 : 20),
      decoration: BoxDecoration(
        color: AppPalette.surface.withAlpha(236),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasImage)
            Padding(
              padding: EdgeInsets.only(bottom: compact ? 8 : 12),
              child: Image.asset(
                q.promptImagePath!,
                height: compact ? 92 : 120,
                fit: BoxFit.contain,
              ),
            ),
          Text(
            q.promptText,
            style: TextStyle(
              fontSize: compact ? (textOnlyQuestion ? 19 : 21) : 24,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
            maxLines: compact ? 3 : 4,
            overflow: TextOverflow.ellipsis,
          ),
          if (hasAudio) ...[
            SizedBox(height: compact ? 10 : 12),
            OutlinedButton.icon(
              onPressed: () =>
                  context.read<AudioService>().play(q.promptAudioPath!),
              icon: Icon(
                Icons.volume_up_rounded,
                size: compact ? 20 : 24,
              ),
              label: Text(
                'Mainkan Audio',
                style: TextStyle(fontSize: compact ? 14 : 16),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppPalette.brandBrown,
                side: BorderSide(color: AppPalette.mutedSage.withAlpha(180)),
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 14 : 18,
                  vertical: compact ? 10 : 12,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeedbackLabel({required bool compact}) {
    if (_feedback.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: compact ? 10 : 12),
      child: Text(
        _feedback,
        style: TextStyle(
          fontSize: compact ? 18 : 20,
          fontWeight: FontWeight.w700,
          color: _feedback == 'Betul!'
              ? AppPalette.brandBrown
              : AppPalette.terracotta,
        ),
      ),
    );
  }

  Widget _buildOptionsGrid(
    _BalloonQuestion q, {
    required bool forceCompactLayout,
    required bool shrinkWrap,
    ScrollPhysics? physics,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textOnlyQuestion =
            q.promptImagePath == null && q.promptAudioPath == null;
        final hasBoundedHeight = constraints.hasBoundedHeight;
        final isCompactWidth = constraints.maxWidth < 420;
        final isShortHeight = hasBoundedHeight && constraints.maxHeight < 380;
        final isVeryShortHeight =
            hasBoundedHeight && constraints.maxHeight < 320;
        final useCompactLayout = forceCompactLayout ||
            isCompactWidth ||
            isShortHeight ||
            isVeryShortHeight ||
            textOnlyQuestion;
        final crossAxisCount = useCompactLayout ? 2 : 3;
        final mainAxisExtent = isVeryShortHeight
            ? 154.0
            : isShortHeight
                ? 168.0
                : useCompactLayout
                    ? 184.0
                    : 188.0;
        final balloonHeight = isVeryShortHeight
            ? 56.0
            : isShortHeight
                ? 66.0
                : useCompactLayout
                    ? 74.0
                    : 86.0;
        final optionFontSize = isVeryShortHeight
            ? 13.0
            : isShortHeight
                ? 14.0
                : useCompactLayout
                    ? 15.0
                    : 18.0;
        final audioButtonSize = isVeryShortHeight
            ? 38.0
            : isShortHeight
                ? 42.0
                : useCompactLayout
                    ? 46.0
                    : 54.0;
        final audioIconSize = isVeryShortHeight
            ? 18.0
            : isShortHeight
                ? 20.0
                : useCompactLayout
                    ? 22.0
                    : 28.0;

        return GridView.builder(
          shrinkWrap: shrinkWrap,
          physics: physics,
          padding: EdgeInsets.fromLTRB(20, 12, 20, shrinkWrap ? 4 : 12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: mainAxisExtent,
          ),
          itemCount: q.options.length,
          itemBuilder: (ctx, i) {
            final opt = q.options[i];
            final isCorrect = opt.name == q.correct.name;
            final isSelected = _selectedIdx == i;
            final showPop = _answered && isSelected && isCorrect;
            final isListening = _listeningOptionName == opt.name;

            return Container(
              decoration: BoxDecoration(
                color: AppPalette.surface.withAlpha(232),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _answered && isSelected
                      ? isCorrect
                          ? AppPalette.brandBrown
                          : AppPalette.terracotta
                      : AppPalette.mutedSage.withAlpha(80),
                  width: 3,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  useCompactLayout ? 8 : 10,
                  useCompactLayout ? 8 : 10,
                  useCompactLayout ? 8 : 10,
                  useCompactLayout ? 8 : 10,
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _answered ? null : () => _answer(i),
                          borderRadius: BorderRadius.circular(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TweenAnimationBuilder<double>(
                                tween: Tween<double>(
                                  begin: 0,
                                  end: isListening ? 1 : 0,
                                ),
                                duration: const Duration(milliseconds: 420),
                                curve: Curves.easeInOut,
                                builder: (context, value, child) {
                                  final sway = sin(value * pi * 4) *
                                      (isListening ? 0.08 : 0.0);
                                  return Transform.translate(
                                    offset: Offset(
                                      0,
                                      isListening ? -4 * value : 0,
                                    ),
                                    child: Transform.rotate(
                                      angle: sway,
                                      child: child,
                                    ),
                                  );
                                },
                                child: Image.asset(
                                  showPop
                                      ? 'assets/images/games/balloon_pop/pop_effect.png'
                                      : _balloonAssets[
                                          i % _balloonAssets.length],
                                  height: balloonHeight,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              SizedBox(height: isVeryShortHeight ? 2 : 6),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOut,
                                style: TextStyle(
                                  fontSize: optionFontSize,
                                  fontWeight: FontWeight.w800,
                                  color: isListening
                                      ? AppPalette.brandBrown
                                      : AppPalette.charcoalBlack,
                                ),
                                child: Text(
                                  opt.name,
                                  textAlign: TextAlign.center,
                                  maxLines: useCompactLayout ? 1 : 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: useCompactLayout ? 4 : 6),
                    Center(
                      child: Tooltip(
                        message: 'Dengar bunyi ${opt.name}',
                        child: AnimatedScale(
                          scale: isListening ? 1.08 : 1,
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOutBack,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: isListening
                                  ? const [
                                      BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 10,
                                        offset: Offset(0, 4),
                                      ),
                                    ]
                                  : const [],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => _playOptionAnimalSound(opt),
                                borderRadius: BorderRadius.circular(999),
                                child: Ink(
                                  width: audioButtonSize,
                                  height: audioButtonSize,
                                  decoration: BoxDecoration(
                                    color: isListening
                                        ? AppPalette.terracotta
                                        : AppPalette.creamBeige,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isListening
                                          ? AppPalette.brandBrown
                                          : AppPalette.mutedSage,
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    isListening
                                        ? Icons.graphic_eq_rounded
                                        : Icons.volume_up_rounded,
                                    color: isListening
                                        ? Colors.white
                                        : AppPalette.brandBrown,
                                    size: audioIconSize,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return _buildFinished();
    final q = _questions[_qIndex];
    final textOnlyQuestion =
        q.promptImagePath == null && q.promptAudioPath == null;

    return Scaffold(
      backgroundColor: AppPalette.creamBeige,
      appBar: AppBar(
        backgroundColor: AppPalette.brandBrown,
        foregroundColor: Colors.white,
        title: const Text('Balloon Pop'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppPalette.creamBeige, AppPalette.surface],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final useCompactTop = constraints.maxHeight < 700 ||
                  textOnlyQuestion ||
                  q.promptAudioPath != null;
              final useScrollLayout = constraints.maxHeight < 680 ||
                  (textOnlyQuestion && constraints.maxHeight < 760);

              if (useScrollLayout) {
                return ListView(
                  padding: const EdgeInsets.only(bottom: 8),
                  children: [
                    _buildProgressSection(compact: true),
                    _buildPromptCard(context, q, compact: true),
                    _buildFeedbackLabel(compact: true),
                    _buildOptionsGrid(
                      q,
                      forceCompactLayout: true,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                    ),
                    const BackToMenuButton(),
                  ],
                );
              }

              return Column(
                children: [
                  _buildProgressSection(compact: useCompactTop),
                  _buildPromptCard(context, q, compact: useCompactTop),
                  _buildFeedbackLabel(compact: useCompactTop),
                  const SizedBox(height: 8),
                  Expanded(
                    child: _buildOptionsGrid(
                      q,
                      forceCompactLayout: useCompactTop,
                      shrinkWrap: false,
                      physics: null,
                    ),
                  ),
                  const BackToMenuButton(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFinished() {
    return Scaffold(
      backgroundColor: AppPalette.creamBeige,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/games/balloon_pop/pop_effect_stars_sparkles.png',
                width: 140,
                height: 140,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.celebration_rounded,
                  size: 120,
                  color: AppPalette.terracotta,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Tahniah!',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Text(
                'Markah: $_score / $_totalQ',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/jom-bermain'),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BalloonQuestion {
  final String promptText;
  final String? promptImagePath;
  final String? promptAudioPath;
  final AnimalModel correct;
  final List<AnimalModel> options;

  const _BalloonQuestion({
    required this.promptText,
    this.promptImagePath,
    this.promptAudioPath,
    required this.correct,
    required this.options,
  });
}

class FeedAnimalScreen extends StatefulWidget {
  const FeedAnimalScreen({super.key});

  @override
  State<FeedAnimalScreen> createState() => _FeedAnimalScreenState();
}

class _FeedAnimalScreenState extends State<FeedAnimalScreen> {
  int _score = 0;
  int _round = 0;
  String _feedback = '';
  bool _finished = false;
  static const int _totalRounds = 5;

  final Map<String, String> _pairings = {
    'Kucing': 'Susu',
    'Arnab': 'Lobak',
    'Ikan': 'Makanan Ikan',
    'Burung': 'Biji',
  };

  final Map<String, String> _foodAssets = {
    'Susu': 'assets/images/foods/cute_milk_illustration.png',
    'Lobak': 'assets/images/foods/carrot_food.png',
    'Makanan Ikan': 'assets/images/foods/fish_pellets_illustration.png',
    'Biji': 'assets/images/games/feed_animal/biji.png',
  };

  late List<AnimalModel> _roundAnimals;

  @override
  void initState() {
    super.initState();
    _setupRound();
  }

  void _setupRound() {
    final shuffled = List<AnimalModel>.from(kAnimals)..shuffle();
    _roundAnimals = shuffled.take(3).toList();
  }

  List<String> get _currentFoods {
    final foods = _roundAnimals.map((a) => a.food!).toList()..shuffle();
    return foods;
  }

  void _onDrop(AnimalModel animal, String food) async {
    final audio = context.read<AudioService>();
    if (_pairings[animal.name] == food) {
      setState(() {
        _score++;
        _feedback = '${animal.name} suka $food';
      });
      audio.playCorrect();
    } else {
      setState(() => _feedback = 'Cuba lagi');
      audio.playWrong();
    }

    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    if (_round + 1 >= _totalRounds) {
      await context.read<PrefsService>().saveFeedScore(_score * 2);
      setState(() => _finished = true);
    } else {
      setState(() {
        _round++;
        _feedback = '';
        _setupRound();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return Scaffold(
        backgroundColor: AppPalette.creamBeige,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/games/feed_animal/food_bowl.png',
                  width: 140,
                  height: 140,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.emoji_events_rounded,
                    size: 120,
                    color: Color(0xFFA8E6CF),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Hebat!',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                ),
                Text(
                  'Markah: ${_score * 2} / 10',
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.pushReplacementNamed(context, '/jom-bermain'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA8E6CF),
                    foregroundColor: const Color(0xFF1F2937),
                  ),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final foods = _currentFoods;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFA8E6CF),
        foregroundColor: const Color(0xFF1F2937),
        title: const Text('Feed the Animal'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pusingan ${_round + 1}/$_totalRounds',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  Text(
                    'Markah: $_score',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFA8E6CF),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            if (_feedback.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _feedback,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _roundAnimals.map((animal) {
                  return DragTarget<String>(
                    onAcceptWithDetails: (details) =>
                        _onDrop(animal, details.data),
                    builder: (ctx, candidateData, rejectedData) {
                      final isHovered = candidateData.isNotEmpty;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 110,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isHovered
                                ? const Color(0xFFA8E6CF)
                                : const Color(0xFFD9D9D9),
                            width: 3,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              animal.imagePath,
                              height: 70,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.pets,
                                size: 60,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              animal.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }).toList(),
              ),
            ),
            Container(
              height: 140,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(
                color: Color(0xFFFFFFFF),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: foods.map((food) {
                  return Draggable<String>(
                    data: food,
                    feedback: Material(
                      color: Colors.transparent,
                      child: _foodTile(food, isDragging: true),
                    ),
                    childWhenDragging: Opacity(
                      opacity: 0.3,
                      child: _foodTile(food),
                    ),
                    child: _foodTile(food),
                  );
                }).toList(),
              ),
            ),
            const BackToMenuButton(),
          ],
        ),
      ),
    );
  }

  Widget _foodTile(String food, {bool isDragging = false}) {
    final asset = _foodAssets[food];
    return Container(
      width: 96,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFFFD97D).withAlpha(179),
          width: 2,
        ),
        boxShadow: isDragging
            ? const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (asset != null)
            Image.asset(
              asset,
              height: 52,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.fastfood_rounded,
                size: 48,
                color: Color(0xFFFFD97D),
              ),
            )
          else
            const Icon(
              Icons.fastfood_rounded,
              size: 48,
              color: Color(0xFFFFD97D),
            ),
          const SizedBox(height: 6),
          Text(
            food,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class TreasureMatchScreen extends StatefulWidget {
  const TreasureMatchScreen({super.key});

  @override
  State<TreasureMatchScreen> createState() => _TreasureMatchScreenState();
}

class _TreasureMatchScreenState extends State<TreasureMatchScreen> {
  final _rng = Random();
  int _score = 0;
  int _round = 0;
  List<String> _matchedPairs = [];
  bool _finished = false;
  String _feedback = '';

  static const int _pairsPerRound = 3;
  static const int _totalRounds = 3;

  late List<EmotionModel> _currentEmotions;
  late List<String> _shuffledNames;

  @override
  void initState() {
    super.initState();
    _setupRound();
  }

  void _setupRound() {
    final shuffled = List<EmotionModel>.from(kEmotions)..shuffle(_rng);
    _currentEmotions = shuffled.take(_pairsPerRound).toList();
    _shuffledNames = _currentEmotions.map((emotion) => emotion.name).toList()
      ..shuffle(_rng);
    _matchedPairs = [];
    _feedback = '';
  }

  void _onDropEmotion(EmotionModel emotion, String label) async {
    final audio = context.read<AudioService>();
    if (_matchedPairs.contains(emotion.name)) return;

    if (emotion.name == label) {
      await audio.playCorrect();
      setState(() {
        _score++;
        _matchedPairs.add(emotion.name);
        _feedback = 'Betul!';
      });
      if (_matchedPairs.length >= _currentEmotions.length) {
        await Future.delayed(const Duration(milliseconds: 700));
        if (!mounted) return;
        if (_round + 1 >= _totalRounds) {
          final finalScore =
              ((_score * 10) / (_totalRounds * _pairsPerRound)).round();
          await context
              .read<PrefsService>()
              .saveTreasureScore(finalScore.clamp(0, 10));
          setState(() => _finished = true);
        } else {
          setState(() {
            _round++;
            _setupRound();
          });
        }
      }
    } else {
      await audio.playWrong();
      setState(() {
        _feedback = 'Cuba lagi';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return Scaffold(
        backgroundColor: AppPalette.creamBeige,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/games/treasure_match/treasure_chest.png',
                  width: 160,
                  height: 160,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.workspace_premium_rounded,
                    size: 120,
                    color: AppPalette.terracotta,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Luar Biasa!',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                ),
                Text(
                  'Markah: $_score / ${_totalRounds * _pairsPerRound}',
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.pushReplacementNamed(context, '/jom-bermain'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppPalette.brandBrown,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppPalette.creamBeige,
      appBar: AppBar(
        backgroundColor: AppPalette.brandBrown,
        foregroundColor: Colors.white,
        title: const Text('Treasure Match'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppPalette.creamBeige, AppPalette.surface],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pusingan ${_round + 1}/$_totalRounds',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'Markah: $_score',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppPalette.brandBrown,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Padankan layang-layang emosi dengan gambar emosi yang betul.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: AppPalette.darkTaupe),
                ),
              ),
              if (_feedback.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    _feedback,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _shuffledNames.map((name) {
                          final matched = _matchedPairs.contains(name);
                          return Draggable<String>(
                            data: name,
                            feedback: Material(
                              color: Colors.transparent,
                              child: _KiteCard(label: name, matched: matched),
                            ),
                            childWhenDragging: Opacity(
                              opacity: 0.35,
                              child: _KiteCard(label: name, matched: matched),
                            ),
                            child: _KiteCard(label: name, matched: matched),
                          );
                        }).toList(),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(14, 18, 14, 24),
                      decoration: const BoxDecoration(
                        color: AppPalette.mutedSage,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: _currentEmotions.map((emotion) {
                          return DragTarget<String>(
                            onAcceptWithDetails: (details) =>
                                _onDropEmotion(emotion, details.data),
                            builder: (ctx, candidateData, rejectedData) {
                              final isMatched =
                                  _matchedPairs.contains(emotion.name);
                              final isHovering = candidateData.isNotEmpty;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 100,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppPalette.surface,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: isMatched
                                        ? AppPalette.brandBrown
                                        : isHovering
                                            ? AppPalette.terracotta
                                            : AppPalette.mutedSage,
                                    width: 3,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.asset(
                                      emotion.imagePath,
                                      height: 82,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) => const Icon(
                                        Icons.sentiment_satisfied_alt_rounded,
                                        size: 56,
                                        color: AppPalette.terracotta,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const BackToMenuButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _KiteCard extends StatelessWidget {
  final String label;
  final bool matched;

  const _KiteCard({required this.label, required this.matched});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 104,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 18,
            decoration: BoxDecoration(
              color: matched ? AppPalette.brandBrown : AppPalette.terracotta,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          Container(
            width: 3,
            height: 28,
            color: AppPalette.darkTaupe,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
            decoration: BoxDecoration(
              color: AppPalette.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: matched ? AppPalette.brandBrown : AppPalette.mutedSage,
                width: 3,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppPalette.charcoalBlack,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  String _motivasi(int total) {
    if (total >= 19) return 'Cemerlang! Kamu sangat hebat';
    if (total >= 15) return 'Sangat bagus! Teruskan';
    if (total >= 10) return 'Bagus! Kamu semakin mahir';
    if (total >= 5) return 'Teruskan usaha, kamu pasti boleh';
    return 'Jangan putus asa, cuba lagi';
  }

  int _stars(int total) {
    if (total >= 19) return 5;
    if (total >= 15) return 4;
    if (total >= 10) return 3;
    if (total >= 5) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsService>();
    final total = prefs.balloonScore + prefs.treasureScore;
    final stars = _stars(total);

    return Scaffold(
      backgroundColor: AppPalette.creamBeige,
      appBar: AppBar(
        backgroundColor: AppPalette.brandBrown,
        foregroundColor: Colors.white,
        title: const Text('Keputusan'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppPalette.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildBrandLogo(height: 80),
                  const SizedBox(height: 14),
                  const Text(
                    'Prestasi Semasa',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Lihat markah semasa dan cuba tingkatkan pencapaian kamu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: AppPalette.darkTaupe,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Image.asset(
              'assets/images/rewards/trophy.png',
              width: 120,
              height: 120,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.emoji_events_rounded,
                size: 96,
                color: AppPalette.terracotta,
              ),
            ),
            const SizedBox(height: 12),
            StarRating(stars: stars),
            const SizedBox(height: 12),
            Text(
              _motivasi(total),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            _ScoreCard(
              label: 'Balloon Pop',
              score: prefs.balloonScore,
              max: 10,
              color: AppPalette.brandBrown,
            ),
            const SizedBox(height: 12),
            _ScoreCard(
              label: 'Treasure Match',
              score: prefs.treasureScore,
              max: 10,
              color: AppPalette.terracotta,
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppPalette.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppPalette.mutedSage.withAlpha(120)),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Jumlah: ',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '$total / 20',
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppPalette.brandBrown,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () async {
                await context.read<PrefsService>().resetScores();
              },
              child: const Text('Set Semula Markah'),
            ),
            const BackToMenuButton(),
          ],
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final String label;
  final int score;
  final int max;
  final Color color;

  const _ScoreCard({
    required this.label,
    required this.score,
    required this.max,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppPalette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(89), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
          Text(
            '$score / $max',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    final prefs = context.read<PrefsService>();
    Future.microtask(() async {
      await prefs.refreshRemoteData();
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  String _formatDateTime(DateTime value) {
    String twoDigits(int number) => number.toString().padLeft(2, '0');
    return '${twoDigits(value.day)}/${twoDigits(value.month)}/${value.year} '
        '${twoDigits(value.hour)}:${twoDigits(value.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsService>();
    final history = prefs.activityHistory;

    return Scaffold(
      backgroundColor: AppPalette.creamBeige,
      appBar: AppBar(
        backgroundColor: AppPalette.brandBrown,
        foregroundColor: Colors.white,
        title: const Text('Riwayat Aktivitas'),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppPalette.brandBrown),
            )
          : RefreshIndicator(
              onRefresh: () => prefs.refreshRemoteData(),
              color: AppPalette.brandBrown,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppPalette.surface,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.query_stats_rounded,
                          size: 52,
                          color: AppPalette.brandBrown,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Lihat markah dan riwayat permainan yang telah disimpan.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const SectionTitle(
                    title: 'Ringkasan Skor',
                    color: AppPalette.brandBrown,
                  ),
                  const SizedBox(height: 16),
                  _ScoreCard(
                    label: 'Balloon Pop',
                    score: prefs.balloonScore,
                    max: 10,
                    color: AppPalette.brandBrown,
                  ),
                  const SizedBox(height: 12),
                  _ScoreCard(
                    label: 'Treasure Match',
                    score: prefs.treasureScore,
                    max: 10,
                    color: AppPalette.terracotta,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppPalette.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppPalette.mutedSage.withAlpha(120)),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      'Total skor: ${prefs.balloonScore + prefs.treasureScore}/20',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppPalette.charcoalBlack,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const SectionTitle(
                    title: 'Aktivitas Terakhir',
                    color: AppPalette.terracotta,
                  ),
                  const SizedBox(height: 16),
                  if (history.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppPalette.surface,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Text(
                        'Belum ada riwayat aktivitas. Mainkan permainan terlebih dahulu.',
                        style: TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    ...history.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppPalette.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppPalette.mutedSage.withAlpha(120),
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.description,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppPalette.darkTaupe,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Text(
                                    'Skor: ${item.score}/${item.maxScore}',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    _formatDateTime(item.createdAt.toLocal()),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppPalette.darkTaupe,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}

class DuniaSayaScreen extends StatelessWidget {
  const DuniaSayaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.creamBeige,
      appBar: AppBar(
        backgroundColor: AppPalette.brandBrown,
        foregroundColor: Colors.white,
        title: const Text('Dunia Saya'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppPalette.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Column(
                children: [
                  Icon(
                    AppIcons.world,
                    size: 52,
                    color: AppPalette.brandBrown,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Aktiviti santai untuk bereksperimen dengan warna dan interaksi.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Pilih aktiviti yang ingin dimainkan di ruang Dunia Saya.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: AppPalette.darkTaupe,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const SectionTitle(
              title: 'Aktiviti Santai',
              color: AppPalette.brandBrown,
            ),
            const SizedBox(height: 18),
            MenuCard(
              label: 'Coloring',
              assetIconPath: 'assets/images/coloring/fish_outline.png',
              iconSize: 80,
              height: 132,
              color: AppPalette.brandBrown,
              onTap: () => Navigator.pushNamed(context, '/coloring'),
            ),
            const SizedBox(height: 16),
            MenuCard(
              label: 'Aquarium',
              assetIconPath: 'assets/images/aquarium/bubble.png',
              iconSize: 72,
              height: 132,
              color: AppPalette.mutedSage,
              onTap: () => Navigator.pushNamed(context, '/aquarium'),
            ),
            const SizedBox(height: 16),
            MenuCard(
              label: 'Scribble',
              assetIconPath: 'assets/icons/brush_icon.png',
              iconSize: 56,
              height: 132,
              color: AppPalette.terracotta,
              onTap: () => Navigator.pushNamed(context, '/scribble'),
            ),
            const SizedBox(height: 8),
            const BackToMenuButton(),
          ],
        ),
      ),
    );
  }
}

class ColoringScreen extends StatefulWidget {
  const ColoringScreen({super.key});

  @override
  State<ColoringScreen> createState() => _ColoringScreenState();
}

class _ColoringScreenState extends State<ColoringScreen> {
  static const List<_ColoringTemplate> _templates = [
    _ColoringTemplate(
      id: 'fish',
      label: 'Ikan',
      assetPath: 'assets/images/coloring/fish_outline.png',
      accentColor: AppPalette.brandBrown,
      regions: [
        _ColoringRegion(
          id: 'body',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.14, 0.30, 0.60, 0.38),
        ),
        _ColoringRegion(
          id: 'tail',
          shape: _ColoringRegionShape.polygon,
          points: [
            Offset(0.73, 0.50),
            Offset(0.91, 0.36),
            Offset(0.91, 0.64),
          ],
        ),
        _ColoringRegion(
          id: 'topFin',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.39, 0.26, 0.20, 0.11),
        ),
        _ColoringRegion(
          id: 'bottomFin',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.41, 0.63, 0.16, 0.11),
        ),
        _ColoringRegion(
          id: 'frontFin',
          shape: _ColoringRegionShape.polygon,
          points: [
            Offset(0.35, 0.64),
            Offset(0.38, 0.53),
            Offset(0.45, 0.57),
            Offset(0.41, 0.69),
          ],
        ),
        _ColoringRegion(
          id: 'eye',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.24, 0.43, 0.09, 0.09),
        ),
        _ColoringRegion(
          id: 'spot1',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.45, 0.45, 0.09, 0.09),
        ),
        _ColoringRegion(
          id: 'spot2',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.55, 0.50, 0.09, 0.09),
        ),
        _ColoringRegion(
          id: 'spot3',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.40, 0.57, 0.08, 0.08),
        ),
      ],
    ),
    _ColoringTemplate(
      id: 'house',
      label: 'Rumah',
      assetPath: 'assets/images/coloring/house_outline.png',
      accentColor: AppPalette.terracotta,
      regions: [
        _ColoringRegion(
          id: 'roof',
          shape: _ColoringRegionShape.polygon,
          points: [
            Offset(0.18, 0.44),
            Offset(0.50, 0.20),
            Offset(0.82, 0.44),
          ],
        ),
        _ColoringRegion(
          id: 'wall',
          shape: _ColoringRegionShape.rect,
          rect: Rect.fromLTWH(0.23, 0.45, 0.53, 0.36),
        ),
        _ColoringRegion(
          id: 'door',
          shape: _ColoringRegionShape.rect,
          rect: Rect.fromLTWH(0.45, 0.63, 0.13, 0.18),
        ),
        _ColoringRegion(
          id: 'windowLeft',
          shape: _ColoringRegionShape.rect,
          rect: Rect.fromLTWH(0.30, 0.53, 0.12, 0.12),
        ),
        _ColoringRegion(
          id: 'windowRight',
          shape: _ColoringRegionShape.rect,
          rect: Rect.fromLTWH(0.58, 0.53, 0.12, 0.12),
        ),
        _ColoringRegion(
          id: 'treeTop',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.10, 0.57, 0.16, 0.18),
        ),
        _ColoringRegion(
          id: 'treeTrunk',
          shape: _ColoringRegionShape.rect,
          rect: Rect.fromLTWH(0.14, 0.73, 0.05, 0.10),
        ),
        _ColoringRegion(
          id: 'sun',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.77, 0.12, 0.12, 0.12),
        ),
      ],
    ),
    _ColoringTemplate(
      id: 'tree',
      label: 'Pokok',
      assetPath: 'assets/images/coloring/tree_outline.png',
      accentColor: AppPalette.mutedSage,
      regions: [
        _ColoringRegion(
          id: 'crown',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.27, 0.09, 0.46, 0.48),
        ),
        _ColoringRegion(
          id: 'trunk',
          shape: _ColoringRegionShape.rect,
          rect: Rect.fromLTWH(0.44, 0.47, 0.12, 0.31),
        ),
        _ColoringRegion(
          id: 'fruitTopLeft',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.37, 0.32, 0.07, 0.07),
        ),
        _ColoringRegion(
          id: 'fruitTopRight',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.52, 0.30, 0.07, 0.07),
        ),
        _ColoringRegion(
          id: 'fruitBottomLeft',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.35, 0.44, 0.07, 0.07),
        ),
        _ColoringRegion(
          id: 'fruitCenter',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.46, 0.43, 0.07, 0.07),
        ),
        _ColoringRegion(
          id: 'fruitBottomRight',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.55, 0.43, 0.07, 0.07),
        ),
        _ColoringRegion(
          id: 'bushLeft',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.10, 0.74, 0.18, 0.13),
        ),
        _ColoringRegion(
          id: 'bushRight',
          shape: _ColoringRegionShape.oval,
          rect: Rect.fromLTWH(0.69, 0.74, 0.18, 0.13),
        ),
      ],
    ),
  ];

  Color _selectedColor = AppPalette.brandBrown;
  String _selectedTemplateId = 'fish';
  final Map<String, Map<String, Color>> _colored = {};
  static const List<String> _coloringIntroLines = [
    'Dengar arahan sebelum mula mewarna.',
    'Pilih warna pada palet di bahagian atas.',
    'Pilih gambar yang ingin diwarnakan.',
    'Ketuk kawasan di dalam garisan untuk mewarnai bahagian itu.',
  ];

  final List<Color> _palette = const [
    AppPalette.brandBrown,
    AppPalette.terracotta,
    AppPalette.mutedSage,
    AppPalette.darkTaupe,
    AppPalette.charcoalBlack,
    AppPalette.creamBeige,
    Colors.white,
  ];

  _ColoringTemplate get _selectedTemplate =>
      _templates.firstWhere((template) => template.id == _selectedTemplateId);

  Future<void> _playColoringIntro() async {
    final template = _selectedTemplate;
    await context.read<AudioService>().speakLines([
      ..._coloringIntroLines,
      'Sekarang kamu berada pada gambar ${template.label}.',
    ]);
  }

  Future<void> _playTemplateInstruction(_ColoringTemplate template) async {
    await context.read<AudioService>().speakLines([
      'Gambar yang dipilih ialah ${template.label}.',
      'Ketuk kawasan di dalam garisan untuk mewarnai ${template.label.toLowerCase()}.',
      'Warna hanya akan mengisi bahagian di dalam batas garis gambar.',
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final template = _selectedTemplate;
    final regionColors = _colored[template.id] ?? const <String, Color>{};

    return Scaffold(
      backgroundColor: AppPalette.creamBeige,
      appBar: AppBar(
        backgroundColor: AppPalette.brandBrown,
        foregroundColor: Colors.white,
        title: const Text('Coloring'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _playColoringIntro,
            icon: const Icon(Icons.volume_up_rounded),
          ),
          TextButton(
            onPressed: () => setState(() => _colored.remove(template.id)),
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: const Text(
              'Reset',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 8),
          children: [
            Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              color: AppPalette.surface,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _palette.length,
                itemBuilder: (ctx, i) {
                  final c = _palette[i];
                  final selected = _selectedColor == c;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      width: selected ? 46 : 36,
                      height: selected ? 46 : 36,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? AppPalette.charcoalBlack
                              : AppPalette.mutedSage,
                          width: selected ? 3 : 1,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _templates.map((item) {
                  final selected = item.id == template.id;
                  return ChoiceChip(
                    label: Text(item.label),
                    selected: selected,
                    onSelected: (_) {
                      setState(() => _selectedTemplateId = item.id);
                      unawaited(_playTemplateInstruction(item));
                    },
                    selectedColor: item.accentColor.withAlpha(56),
                    side: BorderSide(color: item.accentColor.withAlpha(120)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    labelStyle: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: item.accentColor,
                    ),
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppPalette.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: template.accentColor.withAlpha(80)),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _playColoringIntro,
                      icon: const Icon(Icons.record_voice_over_rounded),
                      label: const Text('Dengar Arahan'),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Ketuk area di dalam garis untuk mewarnai ${template.label.toLowerCase()}.',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppPalette.darkTaupe,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    AspectRatio(
                      aspectRatio: 1,
                      child: _InteractiveColoringCanvas(
                        template: template,
                        regionColors: regionColors,
                        onRegionTap: (regionId) {
                          setState(() {
                            final templateColors =
                                _colored.putIfAbsent(template.id, () => {});
                            templateColors[regionId] = _selectedColor;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      template.label,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: template.accentColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Warna hanya akan mengisi bagian di dalam batas garis gambar.',
                      style: TextStyle(
                        fontSize: 15,
                        color: AppPalette.darkTaupe,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: template.accentColor.withAlpha(34),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: template.regions
                      .map(
                        (region) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: regionColors.containsKey(region.id)
                                ? regionColors[region.id]
                                : AppPalette.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: template.accentColor.withAlpha(110),
                            ),
                          ),
                          child: Text(
                            region.label,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppPalette.charcoalBlack,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
            const BackToMenuButton(),
          ],
        ),
      ),
    );
  }
}

class _InteractiveColoringCanvas extends StatelessWidget {
  final _ColoringTemplate template;
  final Map<String, Color> regionColors;
  final ValueChanged<String> onRegionTap;

  const _InteractiveColoringCanvas({
    required this.template,
    required this.regionColors,
    required this.onRegionTap,
  });

  @override
  Widget build(BuildContext context) {
    const outlineExtractFilter = ColorFilter.matrix([
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      -0.333,
      -0.333,
      -0.333,
      1,
      0,
    ]);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD9D9D9)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              fit: StackFit.expand,
              children: [
                for (final region in template.regions)
                  _ColoringRegionLayer(
                    region: region,
                    color: regionColors[region.id] ?? Colors.transparent,
                    onTap: () => onRegionTap(region.id),
                  ),
                IgnorePointer(
                  child: ColorFiltered(
                    colorFilter: outlineExtractFilter,
                    child: Image.asset(
                      template.assetPath,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(
                          Icons.image_not_supported_rounded,
                          size: 72,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ColoringRegionLayer extends StatelessWidget {
  final _ColoringRegion region;
  final Color color;
  final VoidCallback onTap;

  const _ColoringRegionLayer({
    required this.region,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final paintColor =
        color == Colors.transparent ? color : color.withAlpha(210);
    final rect = region.rect;
    if (rect == null) {
      return Positioned.fill(
        child: _PolygonRegionWidget(
          points: region.points!,
          color: paintColor,
          onTap: onTap,
        ),
      );
    }

    final centerX = rect.left + (rect.width / 2);
    final centerY = rect.top + (rect.height / 2);
    final fillChild = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(color: paintColor),
    );

    return Align(
      alignment: Alignment(centerX * 2 - 1, centerY * 2 - 1),
      child: FractionallySizedBox(
        widthFactor: rect.width,
        heightFactor: rect.height,
        child: region.shape == _ColoringRegionShape.oval
            ? ClipOval(child: fillChild)
            : fillChild,
      ),
    );
  }
}

enum _ColoringRegionShape { oval, rect, polygon }

class _ColoringTemplate {
  final String id;
  final String label;
  final String assetPath;
  final Color accentColor;
  final List<_ColoringRegion> regions;

  const _ColoringTemplate({
    required this.id,
    required this.label,
    required this.assetPath,
    required this.accentColor,
    required this.regions,
  });
}

class _ColoringRegion {
  final String id;
  final _ColoringRegionShape shape;
  final Rect? rect;
  final List<Offset>? points;
  final String label;

  const _ColoringRegion({
    required this.id,
    required this.shape,
    this.rect,
    this.points,
    String? label,
  }) : label = label ?? id;
}

class _PolygonRegionWidget extends StatelessWidget {
  final List<Offset> points;
  final Color color;
  final VoidCallback onTap;

  const _PolygonRegionWidget({
    required this.points,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _NormalizedPolygonClipper(points),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(color: color),
      ),
    );
  }
}

class _NormalizedPolygonClipper extends CustomClipper<Path> {
  final List<Offset> points;

  const _NormalizedPolygonClipper(this.points);

  @override
  Path getClip(Size size) {
    final path = Path();
    if (points.isEmpty) {
      return path;
    }

    path.moveTo(points.first.dx * size.width, points.first.dy * size.height);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx * size.width, point.dy * size.height);
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _NormalizedPolygonClipper oldClipper) {
    return oldClipper.points != points;
  }
}

class AquariumScreen extends StatefulWidget {
  const AquariumScreen({super.key});

  @override
  State<AquariumScreen> createState() => _AquariumScreenState();
}

class _Fish {
  double x, y, dx, dy;
  final String assetPath;
  double size;
  int eaten;
  bool hasBirthed;
  DateTime lastFedAt;
  _Fish({
    required this.x,
    required this.y,
    required this.dx,
    required this.dy,
    required this.assetPath,
    required this.size,
    required this.eaten,
    required this.hasBirthed,
    required this.lastFedAt,
  });
}

class _FishFood {
  double x;
  double y;
  double vy;
  _FishFood({required this.x, required this.y, required this.vy});
}

class _AquariumScreenState extends State<AquariumScreen> {
  static const List<String> _aquariumFishAssets = [
    'assets/images/aquarium/fish_blue.png',
    'assets/images/aquarium/fish_orange.png',
    'assets/images/aquarium/fish_purple.png',
  ];
  static const String _fishFoodAsset =
      'assets/images/foods/fish_pellets_illustration.png';
  static const String _fishFoodFallbackAsset =
      'assets/images/games/feed_animal/fish_food.png';
  static const double _foodSize = 44;
  static const double _minFishSize = 1.0;
  static const double _childFishSize = 0.78;
  static const double _maxFishSize = 1.6;
  static const double _sizeStep = 0.08;
  static const int _foodsPerGrowth = 10;
  static const Duration _maxFishStarveDuration = Duration(minutes: 1);

  late List<_Fish> _fishes;
  Timer? _timer;
  final _rng = Random();
  final List<_FishFood> _foods = [];
  Size _tankSize = const Size(360, 320);

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _fishes = List.generate(
      5,
      (i) => _Fish(
        x: _rng.nextDouble() * 300 + 20,
        y: _rng.nextDouble() * 200 + 40,
        dx: (_rng.nextDouble() - 0.5) * 2,
        dy: (_rng.nextDouble() - 0.5) * 1,
        assetPath: _aquariumFishAssets[i % _aquariumFishAssets.length],
        size: _minFishSize,
        eaten: 0,
        hasBirthed: false,
        lastFedAt: now,
      ),
    );
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) => _update());
  }

  void _spawnChildNear(_Fish parent) {
    final maxX = (_tankSize.width - 20).clamp(40, 2000).toDouble();
    final maxY = (_tankSize.height - 20).clamp(40, 2000).toDouble();
    final offsetX = (_rng.nextDouble() - 0.5) * 60;
    final offsetY = (_rng.nextDouble() - 0.5) * 40;
    final now = DateTime.now();
    _fishes.add(
      _Fish(
        x: (parent.x + offsetX).clamp(20, maxX),
        y: (parent.y + offsetY).clamp(20, maxY),
        dx: (_rng.nextDouble() - 0.5) * 1.5,
        dy: (_rng.nextDouble() - 0.5) * 0.9,
        assetPath:
            _aquariumFishAssets[_rng.nextInt(_aquariumFishAssets.length)],
        size: _childFishSize,
        eaten: 0,
        hasBirthed: false,
        lastFedAt: now,
      ),
    );
  }

  void _update() {
    setState(() {
      final now = DateTime.now();
      final maxX = (_tankSize.width - 20).clamp(40, 2000).toDouble();
      final maxY = (_tankSize.height - 20).clamp(40, 2000).toDouble();

      for (final food in _foods) {
        food.vy += 0.85;
        food.y += food.vy;
        final floorY = maxY - 10;
        if (food.y > floorY) {
          food.y = floorY;
          food.vy = 0;
        }
      }

      for (var f in _fishes) {
        if (_foods.isNotEmpty) {
          _FishFood? target;
          var bestDist = double.infinity;
          for (final food in _foods) {
            final dx = food.x - f.x;
            final dy = food.y - f.y;
            final dist = sqrt(dx * dx + dy * dy);
            if (dist < bestDist) {
              bestDist = dist;
              target = food;
            }
          }

          if (target != null) {
            final eatRadius = 22 * f.size;
            if (bestDist < eatRadius) {
              _foods.remove(target);
              f.eaten++;
              f.lastFedAt = now;
              if (f.eaten % _foodsPerGrowth == 0) {
                final nextSize =
                    (f.size + _sizeStep).clamp(_minFishSize, _maxFishSize);
                final reachedMax =
                    f.size < _maxFishSize && nextSize >= _maxFishSize;
                f.size = nextSize;
                if (reachedMax && !f.hasBirthed) {
                  f.hasBirthed = true;
                  _spawnChildNear(f);
                }
              }
            } else if (bestDist > 0.0001) {
              final dx = target.x - f.x;
              final dy = target.y - f.y;
              f.dx += (dx / bestDist) * 0.35;
              f.dy += (dy / bestDist) * 0.28;
            }
          }
        } else {
          if (f.dx.abs() < 0.3) f.dx = (_rng.nextBool() ? 1 : -1) * 0.6;
          if (f.dy.abs() < 0.2) f.dy = (_rng.nextBool() ? 1 : -1) * 0.25;
        }

        f.x += f.dx;
        f.y += f.dy;
        f.dx *= 0.96;
        f.dy *= 0.96;
        if (f.x < 20 || f.x > maxX) f.dx = -f.dx;
        if (f.y < 20 || f.y > maxY) f.dy = -f.dy;
        f.x = f.x.clamp(20, maxX);
        f.y = f.y.clamp(20, maxY);
      }

      if (_fishes.isNotEmpty) {
        var currentLargest = _fishes.first.size;
        for (final fish in _fishes) {
          if (fish.size > currentLargest) currentLargest = fish.size;
        }

        if (currentLargest >= _maxFishSize) {
          _fishes.removeWhere(
            (fish) =>
                fish.size >= _maxFishSize &&
                fish.size == currentLargest &&
                now.difference(fish.lastFedAt) >= _maxFishStarveDuration,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioService>();
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7EC8E3),
        foregroundColor: Colors.white,
        title: const Text('Aquarium'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Tekan akuarium untuk jatuhkan Makanan Ikan',
                style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTapDown: (d) => setState(() {
                  audio.playAquariumFeed();
                  _foods.add(
                    _FishFood(
                      x: d.localPosition.dx,
                      y: d.localPosition.dy,
                      vy: 0,
                    ),
                  );
                }),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: const Color(0xFFD9D9D9), width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                    image: const DecorationImage(
                      image: AssetImage(
                        'assets/images/backgrounds/aquarium_background.png',
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      _tankSize =
                          Size(constraints.maxWidth, constraints.maxHeight);
                      final now = DateTime.now();
                      final double largestSize = _fishes.isEmpty
                          ? 0
                          : _fishes
                              .map((f) => f.size)
                              .reduce((a, b) => a > b ? a : b);
                      _Fish? largestMaxFish;
                      if (largestSize >= _maxFishSize - 0.0001) {
                        for (final fish in _fishes) {
                          if (fish.size < largestSize - 0.0001) continue;
                          if (largestMaxFish == null) {
                            largestMaxFish = fish;
                            continue;
                          }
                          if (fish.lastFedAt
                              .isBefore(largestMaxFish.lastFedAt)) {
                            largestMaxFish = fish;
                          }
                        }
                      }

                      final int? starveRemainingSeconds = largestMaxFish == null
                          ? null
                          : (_maxFishStarveDuration.inSeconds -
                                  now
                                      .difference(largestMaxFish.lastFedAt)
                                      .inSeconds)
                              .clamp(0, _maxFishStarveDuration.inSeconds);

                      return Stack(
                        children: [
                          if (starveRemainingSeconds != null)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(230),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color:
                                        const Color(0xFFFFB4A2).withAlpha(120),
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  'Ikan terbesar lapar: ${starveRemainingSeconds}s',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                              ),
                            ),
                          for (final food in _foods)
                            Positioned(
                              left: food.x - (_foodSize / 2),
                              top: food.y - (_foodSize / 2),
                              child: Image.asset(
                                _fishFoodAsset,
                                width: _foodSize,
                                height: _foodSize,
                                errorBuilder: (_, __, ___) => Image.asset(
                                  _fishFoodFallbackAsset,
                                  width: _foodSize,
                                  height: _foodSize,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.set_meal_rounded,
                                    size: 24,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          for (final fish in _fishes)
                            Positioned(
                              left: fish.x - 20,
                              top: fish.y - 20,
                              child: Transform.scale(
                                scaleX: fish.dx >= 0 ? 1 : -1,
                                child: Image.asset(
                                  fish.assetPath,
                                  width: 40 * fish.size,
                                  height: 40 * fish.size,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.set_meal_rounded,
                                    size: 34,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            const BackToMenuButton(),
          ],
        ),
      ),
    );
  }
}

class ScribbleScreen extends StatefulWidget {
  const ScribbleScreen({super.key});

  @override
  State<ScribbleScreen> createState() => _ScribbleScreenState();
}

class _ScribblePath {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;
  _ScribblePath({
    required this.points,
    required this.color,
    required this.strokeWidth,
  });
}

class _ScribbleScreenState extends State<ScribbleScreen> {
  final List<_ScribblePath> _paths = [];
  List<Offset> _current = [];
  Color _color = const Color(0xFF7EC8E3);
  double _strokeWidth = 5.0;

  final List<Color> _palette = const [
    Color(0xFF7EC8E3),
    Color(0xFFA8E6CF),
    Color(0xFFFFD97D),
    Color(0xFFCDB4DB),
    Color(0xFFFFB4A2),
    Colors.black,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFB4A2),
        foregroundColor: Colors.white,
        title: const Text('Scribble'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.undo, color: Colors.white),
            onPressed: () {
              if (_paths.isNotEmpty) setState(() => _paths.removeLast());
            },
          ),
          IconButton(
            icon: const Icon(AppIcons.eraser, color: Colors.white),
            onPressed: () => setState(() => _paths.clear()),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 64,
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(8),
                      itemCount: _palette.length,
                      itemBuilder: (ctx, i) {
                        final c = _palette[i];
                        final selected = _color == c;
                        return GestureDetector(
                          onTap: () => setState(() => _color = c),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            width: selected ? 44 : 34,
                            height: selected ? 44 : 34,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected
                                    ? Colors.black
                                    : Colors.grey.shade300,
                                width: selected ? 3 : 1,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Saiz',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        Slider(
                          value: _strokeWidth,
                          min: 2,
                          max: 20,
                          onChanged: (v) => setState(() => _strokeWidth = v),
                          activeColor: _color,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GestureDetector(
                onPanStart: (d) => setState(() => _current = [d.localPosition]),
                onPanUpdate: (d) =>
                    setState(() => _current.add(d.localPosition)),
                onPanEnd: (_) {
                  setState(() {
                    _paths.add(_ScribblePath(
                      points: List.from(_current),
                      color: _color,
                      strokeWidth: _strokeWidth,
                    ));
                    _current = [];
                  });
                },
                child: Container(
                  color: Colors.white,
                  child: CustomPaint(
                    painter: _ScribblePainter(
                      paths: _paths,
                      current: _current,
                      currentColor: _color,
                      currentWidth: _strokeWidth,
                    ),
                    child: Container(),
                  ),
                ),
              ),
            ),
            const BackToMenuButton(),
          ],
        ),
      ),
    );
  }
}

class _ScribblePainter extends CustomPainter {
  final List<_ScribblePath> paths;
  final List<Offset> current;
  final Color currentColor;
  final double currentWidth;

  _ScribblePainter({
    required this.paths,
    required this.current,
    required this.currentColor,
    required this.currentWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    void drawPath(List<Offset> pts, Color color, double width) {
      if (pts.isEmpty) return;
      final paint = Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final path = Path()..moveTo(pts[0].dx, pts[0].dy);
      for (int i = 1; i < pts.length; i++) {
        path.lineTo(pts[i].dx, pts[i].dy);
      }
      canvas.drawPath(path, paint);
    }

    for (final p in paths) {
      drawPath(p.points, p.color, p.strokeWidth);
    }
    drawPath(current, currentColor, currentWidth);
  }

  @override
  bool shouldRepaint(_ScribblePainter old) => true;
}

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  Future<void> _editProfile(BuildContext context) async {
    final prefs = context.read<PrefsService>();
    final nameCtrl = TextEditingController(text: prefs.userName);
    final ageCtrl = TextEditingController(text: '${prefs.userAge}');
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Kemas Kini Profil'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ageCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Umur'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final age = int.tryParse(ageCtrl.text.trim()) ?? prefs.userAge;
                await prefs.setUserProfile(name: nameCtrl.text, age: age);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
    nameCtrl.dispose();
    ageCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsService>();
    return Scaffold(
      backgroundColor: AppPalette.creamBeige,
      appBar: AppBar(
        backgroundColor: AppPalette.brandBrown,
        foregroundColor: Colors.white,
        title: const Text('Profil'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => _editProfile(context),
            icon: const Icon(Icons.edit_rounded),
          ),
          IconButton(
            onPressed: () async {
              await context.read<PrefsService>().logout();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppPalette.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    color: AppPalette.creamBeige,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppPalette.brandBrown.withAlpha(140),
                      width: 3,
                    ),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 70,
                    color: AppPalette.brandBrown,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  prefs.userName,
                  style: const TextStyle(
                      fontSize: 30, fontWeight: FontWeight.w800),
                  textAlign: TextAlign.center,
                ),
                Text(
                  prefs.userEmail,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppPalette.darkTaupe,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ProfileBadge(
                      label: 'Umur ${prefs.userAge}',
                      color: AppPalette.brandBrown,
                    ),
                    const SizedBox(width: 8),
                    _ProfileBadge(
                      label:
                          'Markah ${prefs.balloonScore + prefs.treasureScore}/20',
                      color: AppPalette.terracotta,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _buildBrandLogo(height: 72),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _InfoTile(
            icon: AppIcons.profile,
            label: 'Nama',
            value: prefs.userName,
            color: AppPalette.brandBrown,
          ),
          const SizedBox(height: 12),
          _InfoTile(
            icon: Icons.email_rounded,
            label: 'Email',
            value: prefs.userEmail,
            color: AppPalette.brandBrown,
          ),
          const SizedBox(height: 12),
          _InfoTile(
            icon: Icons.cake_rounded,
            label: 'Umur',
            value: '${prefs.userAge} tahun',
            color: AppPalette.brandBrown,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/riwayat'),
            icon: const Icon(Icons.history_rounded),
            label: const Text('Lihat Riwayat Aktivitas'),
          ),
          const SizedBox(height: 8),
          const BackToMenuButton(),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(89), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}

class _ProfileBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _ProfileBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(55),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withAlpha(120)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: Color(0xFF1F2937),
        ),
      ),
    );
  }
}

class KreditScreen extends StatelessWidget {
  const KreditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.creamBeige,
      appBar: AppBar(
        backgroundColor: AppPalette.brandBrown,
        foregroundColor: Colors.white,
        title: const Text('Kredit'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: _buildBrandLogo(
                  width: 220,
                  height: 80,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Maklumat Projek',
                style: TextStyle(
                  fontSize: 18,
                  color: AppPalette.darkTaupe,
                ),
              ),
              const SizedBox(height: 24),
              const _CreditTile(
                  title: 'Nama Pelajar', value: 'Siti Farah Diyana (080028)'),
              const SizedBox(height: 12),
              const _CreditTile(
                  title: 'Nama Penyelia', value: 'Puan Normala Binti Rahim'),
              const SizedBox(height: 12),
              const _CreditTile(
                title: 'Institusi',
                value: 'Universiti Sultan Zainal Abidin (UniSZA)',
              ),
              const SizedBox(height: 12),
              const _CreditTile(title: 'Tahun', value: '2024/2025'),
              const SizedBox(height: 12),
              const _CreditTile(title: 'Aplikasi', value: 'SmartPlay'),
              const SizedBox(height: 12),
              const BackToMenuButton(),
            ],
          ),
        ],
      ),
    );
  }
}

class _CreditTile extends StatelessWidget {
  final String title;
  final String value;

  const _CreditTile({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppPalette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppPalette.mutedSage.withAlpha(120)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppPalette.brandBrown,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
