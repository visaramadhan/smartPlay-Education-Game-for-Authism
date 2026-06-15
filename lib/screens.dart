import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_icons.dart';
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
      backgroundColor: const Color(0xFFF8FAFC),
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
                  child: Image.asset(
                    'assets/images/branding/smartplay_splash_screen.png',
                    width: 220,
                    height: 220,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        color: const Color(0xFF7EC8E3).withAlpha(51),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.star_rounded,
                        size: 80,
                        color: Color(0xFF7EC8E3),
                      ),
                    ),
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
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _ageCtrl = TextEditingController(text: '8');
  bool _isRegister = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final prefs = context.read<PrefsService>();
    String? error;

    if (_isRegister) {
      error = await prefs.registerUser(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        age: int.tryParse(_ageCtrl.text.trim()) ?? 8,
      );
    } else {
      error = await prefs.loginUser(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
    }

    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }

    Navigator.pushReplacementNamed(context, '/menu');
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsService>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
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
                        child: Image.asset(
                          'assets/images/branding/smartplay_panda_logo_v2.png',
                          height: 110,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _isRegister ? 'Daftar Akun' : 'Masuk ke SmartPlay',
                        style: Theme.of(context).textTheme.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isRegister
                            ? 'Buat akun sederhana untuk simpan skor dan riwayat.'
                            : 'Masuk untuk melihat riwayat aktivitas dan skoring.',
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      if (_isRegister) ...[
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(labelText: 'Nama'),
                          validator: (value) {
                            if ((value ?? '').trim().isEmpty) {
                              return 'Nama wajib diisi.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: (value) {
                          final text = (value ?? '').trim();
                          if (text.isEmpty || !text.contains('@')) {
                            return 'Email tidak valid.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: true,
                        decoration:
                            const InputDecoration(labelText: 'Password'),
                        validator: (value) {
                          if ((value ?? '').length < 4) {
                            return 'Password minimal 4 karakter.';
                          }
                          return null;
                        },
                      ),
                      if (_isRegister) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _ageCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Umur'),
                          validator: (value) {
                            final age = int.tryParse((value ?? '').trim()) ?? 0;
                            if (age < 1) {
                              return 'Umur tidak valid.';
                            }
                            return null;
                          },
                        ),
                      ],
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
                          prefs.isBusy
                              ? 'Memproses...'
                              : _isRegister
                                  ? 'Daftar'
                                  : 'Masuk',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: prefs.isBusy
                            ? null
                            : () {
                                setState(() {
                                  _isRegister = !_isRegister;
                                  _error = null;
                                });
                              },
                        child: Text(
                          _isRegister
                              ? 'Sudah punya akun? Masuk'
                              : 'Belum punya akun? Daftar',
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
    );
  }
}

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsService>();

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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/images/branding/smartplay_panda_logo_v2.png',
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: const Color(0xFF7EC8E3).withAlpha(38),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.star_rounded,
                            color: Color(0xFF7EC8E3),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SmartPlay',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            'Helo, ${prefs.userName}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          if (prefs.userEmail.isNotEmpty)
                            Text(
                              prefs.userEmail,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(217),
                        borderRadius: BorderRadius.circular(20),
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
                          Image.asset(
                            'assets/images/rewards/star_progress_bar_1.png',
                            width: 24,
                            height: 24,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.star_rounded,
                              color: Color(0xFFFFD97D),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${prefs.totalScore}/30',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                MenuCard(
                  label: 'Mari Belajar',
                  assetIconPath: 'assets/icons/learn_icon.png',
                  color: const Color(0xFF7EC8E3),
                  height: 108,
                  onTap: () => Navigator.pushNamed(context, '/mari-belajar'),
                ),
                const SizedBox(height: 16),
                MenuCard(
                  label: 'Jom Bermain',
                  assetIconPath: 'assets/icons/play_icon.png',
                  color: const Color(0xFFFFD97D),
                  height: 108,
                  onTap: () => Navigator.pushNamed(context, '/jom-bermain'),
                ),
                const SizedBox(height: 16),
                MenuCard(
                  label: 'Dunia Saya',
                  assetIconPath: 'assets/icons/world_icon.png',
                  color: const Color(0xFFCDB4DB),
                  height: 108,
                  onTap: () => Navigator.pushNamed(context, '/dunia-saya'),
                ),
                const SizedBox(height: 16),
                MenuCard(
                  label: 'Profil',
                  assetIconPath: 'assets/icons/profile_icon.png',
                  color: const Color(0xFFA8E6CF),
                  height: 108,
                  onTap: () => Navigator.pushNamed(context, '/profil'),
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    TextButton.icon(
                      onPressed: () => Navigator.pushNamed(context, '/riwayat'),
                      icon: const Icon(Icons.history_rounded, size: 20),
                      label: const Text(
                        'Riwayat',
                        style: TextStyle(fontSize: 16),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF6B7280),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => Navigator.pushNamed(context, '/kredit'),
                      icon: Image.asset(
                        'assets/icons/credit_icon.png',
                        width: 20,
                        height: 20,
                        errorBuilder: (_, __, ___) => const Icon(
                          AppIcons.credit,
                          size: 20,
                        ),
                      ),
                      label: const Text(
                        'Kredit',
                        style: TextStyle(fontSize: 16),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF6B7280),
                      ),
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

class MariBelajarScreen extends StatelessWidget {
  const MariBelajarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7EC8E3),
        foregroundColor: Colors.white,
        title: const Text('Mari Belajar'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SectionTitle(
              title: 'Pilih Topik',
              color: Color(0xFF7EC8E3),
            ),
            const SizedBox(height: 20),
            MenuCard(
              label: 'Haiwan',
              assetIconPath: 'assets/images/animals/cat.png',
              color: const Color(0xFF7EC8E3),
              height: 108,
              onTap: () => Navigator.pushNamed(context, '/haiwan'),
            ),
            const SizedBox(height: 16),
            MenuCard(
              label: 'Makanan',
              assetIconPath: 'assets/images/foods/carrot_food.png',
              color: const Color(0xFFFFB4A2),
              height: 108,
              onTap: () => Navigator.pushNamed(context, '/makanan'),
            ),
            const SizedBox(height: 16),
            MenuCard(
              label: 'Emosi',
              assetIconPath: 'assets/images/emotions/emotion_icon.png',
              color: const Color(0xFFA8E6CF),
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7EC8E3),
        foregroundColor: Colors.white,
        title: const Text('Haiwan'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Tekan kad untuk dengar bunyi',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  itemCount: kAnimals.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (ctx, i) => FlashCard(
                    name: kAnimals[i].name,
                    imagePath: kAnimals[i].imagePath,
                    audioPath: kAnimals[i].audioPath,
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

class MakananScreen extends StatelessWidget {
  const MakananScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFB4A2),
        foregroundColor: Colors.white,
        title: const Text('Makanan'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Tekan kad untuk belajar makanan',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  itemCount: kFoods.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (ctx, i) => FlashCard(
                    name: kFoods[i].name,
                    imagePath: kFoods[i].imagePath,
                    audioPath: kFoods[i].audioPath,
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

class EmosiScreen extends StatelessWidget {
  const EmosiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFA8E6CF),
        foregroundColor: const Color(0xFF1F2937),
        title: const Text('Emosi'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Tekan kad untuk baca penerangan',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  itemCount: kEmotions.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.68,
                  ),
                  itemBuilder: (ctx, i) => FlashCard(
                    name: kEmotions[i].name,
                    imagePath: kEmotions[i].imagePath,
                    audioPath: kEmotions[i].audioPath,
                    description: kEmotions[i].description,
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

class JomBermainScreen extends StatelessWidget {
  const JomBermainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD97D),
        foregroundColor: const Color(0xFF1F2937),
        title: const Text('Jom Bermain'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SectionTitle(
              title: 'Pilih Permainan',
              color: Color(0xFFFFD97D),
            ),
            const SizedBox(height: 18),
            MenuCard(
              label: 'Balloon Pop Quiz',
              icon: Icons.quiz_rounded,
              iconSize: 48,
              height: 132,
              color: const Color(0xFF7EC8E3),
              onTap: () => Navigator.pushNamed(context, '/balloon-quiz'),
            ),
            const SizedBox(height: 16),
            MenuCard(
              label: 'Feed the Animal',
              icon: Icons.favorite_rounded,
              iconSize: 48,
              height: 132,
              color: const Color(0xFFA8E6CF),
              onTap: () => Navigator.pushNamed(context, '/feed-animal'),
            ),
            const SizedBox(height: 16),
            MenuCard(
              label: 'Treasure Match',
              icon: Icons.grid_view_rounded,
              iconSize: 48,
              height: 132,
              color: const Color(0xFFFFB4A2),
              onTap: () => Navigator.pushNamed(context, '/treasure-match'),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/result'),
              icon: const Icon(Icons.bar_chart_rounded),
              label: const Text('Lihat Keputusan'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF1F2937),
                side: const BorderSide(color: Color(0xFFD9D9D9)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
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

class BalloonQuizScreen extends StatefulWidget {
  const BalloonQuizScreen({super.key});

  @override
  State<BalloonQuizScreen> createState() => _BalloonQuizScreenState();
}

class _BalloonQuizScreenState extends State<BalloonQuizScreen> {
  final _rng = Random();
  int _qIndex = 0;
  int _score = 0;
  late List<_QuizQuestion> _questions;
  int? _selectedIdx;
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

  List<_QuizQuestion> _buildQuestions() {
    final qs = <_QuizQuestion>[];
    final pool = List<AnimalModel>.from(kAnimals)..shuffle(_rng);
    for (int i = 0; i < _totalQ; i++) {
      final correct = pool[i % pool.length];
      final options = [correct];
      final others = pool.where((a) => a.name != correct.name).toList()
        ..shuffle(_rng);
      options.addAll(others.take(2));
      while (options.length < 3) {
        options.add(pool[_rng.nextInt(pool.length)]);
      }
      options.shuffle(_rng);
      qs.add(_QuizQuestion(correct: correct, options: options));
    }
    return qs;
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

  @override
  Widget build(BuildContext context) {
    if (_finished) return _buildFinished();
    final q = _questions[_qIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7EC8E3),
        foregroundColor: Colors.white,
        title: const Text('Balloon Pop Quiz'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Soalan ${_qIndex + 1}/$_totalQ',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Markah: $_score',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF7EC8E3),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: (_qIndex + 1) / _totalQ,
                    backgroundColor: Colors.white,
                    color: const Color(0xFF7EC8E3),
                    borderRadius: BorderRadius.circular(20),
                    minHeight: 10,
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                'Mana ${q.correct.name}?',
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
            ),
            if (_feedback.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _feedback,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: _feedback == 'Betul!'
                        ? const Color(0xFFA8E6CF)
                        : const Color(0xFFF6C6C6),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.7,
                ),
                itemCount: q.options.length,
                itemBuilder: (ctx, i) {
                  final opt = q.options[i];
                  final isCorrect = opt.name == q.correct.name;
                  final isSelected = _selectedIdx == i;

                  Color borderColor = const Color(0xFFD9D9D9);
                  if (_answered && isSelected) {
                    borderColor = isCorrect
                        ? const Color(0xFFA8E6CF)
                        : const Color(0xFFF6C6C6);
                  }

                  return InkWell(
                    onTap: () => _answer(i),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: borderColor, width: 3),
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
                            _balloonAssets[i % _balloonAssets.length],
                            height: 50,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 8),
                          Image.asset(
                            opt.imagePath,
                            height: 52,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.image_not_supported,
                              size: 48,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            opt.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const BackToMenuButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildFinished() {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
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
                  color: Color(0xFFFFD97D),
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

class _QuizQuestion {
  final AnimalModel correct;
  final List<AnimalModel> options;
  const _QuizQuestion({required this.correct, required this.options});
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
        backgroundColor: const Color(0xFFF8FAFC),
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
  String? _selectedAnimalName;
  String? _selectedTextName;
  List<String> _matchedPairs = [];
  bool _finished = false;
  String _feedback = '';

  static const String _bijiAsset =
      'assets/images/games/treasure_match/biji.png';
  static const int _pairsPerRound = 3;
  static const int _totalRounds = 3;

  late List<AnimalModel> _currentAnimals;
  late List<String> _shuffledNames;

  @override
  void initState() {
    super.initState();
    _setupRound();
  }

  void _setupRound() {
    final shuffled = List<AnimalModel>.from(kAnimals)..shuffle(_rng);
    _currentAnimals = shuffled.take(_pairsPerRound).toList();
    _shuffledNames = _currentAnimals.map((a) => a.name).toList()..shuffle(_rng);
    _selectedAnimalName = null;
    _selectedTextName = null;
    _matchedPairs = [];
    _feedback = '';
  }

  void _selectAnimal(String name) {
    setState(() => _selectedAnimalName = name);
    _checkMatch();
  }

  void _selectText(String name) {
    setState(() => _selectedTextName = name);
    _checkMatch();
  }

  void _checkMatch() async {
    if (_selectedAnimalName == null || _selectedTextName == null) return;
    final audio = context.read<AudioService>();

    if (_selectedAnimalName == _selectedTextName) {
      audio.playCorrect();
      setState(() {
        _score++;
        _matchedPairs.add(_selectedAnimalName!);
        _feedback = 'Betul!';
        _selectedAnimalName = null;
        _selectedTextName = null;
      });
      if (_matchedPairs.length >= _pairsPerRound) {
        await Future.delayed(const Duration(milliseconds: 700));
        if (!mounted) return;
        if (_round + 1 >= _totalRounds) {
          final finalScore = (_score * 10) ~/ (_totalRounds * _pairsPerRound);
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
      audio.playWrong();
      setState(() {
        _feedback = 'Cuba lagi';
        _selectedAnimalName = null;
        _selectedTextName = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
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
                    color: Color(0xFFFFD97D),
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
                    backgroundColor: const Color(0xFFFFD97D),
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

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFB4A2),
        foregroundColor: Colors.white,
        title: const Text('Treasure Match'),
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
                  Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(204),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFFFB4A2).withAlpha(120),
                          ),
                        ),
                        child: Image.asset(
                          _bijiAsset,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.grain_rounded,
                            size: 18,
                            color: Color(0xFFFFB4A2),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Markah: $_score',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFFFB4A2),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Text(
              'Padankan gambar dengan nama yang betul',
              style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
            ),
            if (_feedback.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  _feedback,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: _currentAnimals.map((a) {
                        final matched = _matchedPairs.contains(a.name);
                        final selected = _selectedAnimalName == a.name;
                        return InkWell(
                          onTap: matched ? null : () => _selectAnimal(a.name),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: matched
                                    ? const Color(0xFFA8E6CF)
                                    : selected
                                        ? const Color(0xFFFFB4A2)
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
                              children: [
                                Image.asset(
                                  a.imagePath,
                                  height: 64,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.image_not_supported,
                                    size: 56,
                                    color: Colors.grey,
                                  ),
                                ),
                                if (matched)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Container(
                                      width: 30,
                                      height: 30,
                                      padding: const EdgeInsets.all(3),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withAlpha(204),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: const Color(0xFFA8E6CF)
                                              .withAlpha(140),
                                        ),
                                      ),
                                      child: Image.asset(
                                        _bijiAsset,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(
                                          Icons.check_circle,
                                          color: Color(0xFFA8E6CF),
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: _shuffledNames.map((name) {
                        final matched = _matchedPairs.contains(name);
                        final selected = _selectedTextName == name;
                        return InkWell(
                          onTap: matched ? null : () => _selectText(name),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: matched
                                    ? const Color(0xFFA8E6CF)
                                    : selected
                                        ? const Color(0xFFFFB4A2)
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
                            child: Text(
                              name,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: matched
                                    ? const Color(0xFFA8E6CF)
                                    : const Color(0xFF1F2937),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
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
    );
  }
}

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  String _motivasi(int total) {
    if (total == 30) return 'Sempurna! Kamu luar biasa';
    if (total >= 26) return 'Sangat bagus! Teruskan';
    if (total >= 21) return 'Bagus! Kamu boleh buat lebih baik';
    if (total >= 11) return 'Teruskan usaha, kamu pasti boleh';
    return 'Jangan putus asa, cuba lagi';
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsService>();
    final total = prefs.totalScore;
    final stars = getStarsFromScore(total);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD97D),
        foregroundColor: const Color(0xFF1F2937),
        title: const Text('Keputusan'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Image.asset(
              'assets/images/rewards/trophy.png',
              width: 120,
              height: 120,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.emoji_events_rounded,
                size: 96,
                color: Color(0xFFFFD97D),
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
              label: 'Balloon Pop Quiz',
              score: prefs.balloonScore,
              max: 10,
              color: const Color(0xFF7EC8E3),
            ),
            const SizedBox(height: 12),
            _ScoreCard(
              label: 'Feed the Animal',
              score: prefs.feedScore,
              max: 10,
              color: const Color(0xFFA8E6CF),
            ),
            const SizedBox(height: 12),
            _ScoreCard(
              label: 'Treasure Match',
              score: prefs.treasureScore,
              max: 10,
              color: const Color(0xFFFFB4A2),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFD9D9D9)),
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
                    '$total / 30',
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF7EC8E3),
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
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7EC8E3),
        foregroundColor: Colors.white,
        title: const Text('Riwayat Aktivitas'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => prefs.refreshRemoteData(),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SectionTitle(
                    title: 'Ringkasan Skor',
                    color: Color(0xFF7EC8E3),
                  ),
                  const SizedBox(height: 16),
                  _ScoreCard(
                    label: 'Balloon Pop Quiz',
                    score: prefs.balloonScore,
                    max: 10,
                    color: const Color(0xFF7EC8E3),
                  ),
                  const SizedBox(height: 12),
                  _ScoreCard(
                    label: 'Feed the Animal',
                    score: prefs.feedScore,
                    max: 10,
                    color: const Color(0xFFA8E6CF),
                  ),
                  const SizedBox(height: 12),
                  _ScoreCard(
                    label: 'Treasure Match',
                    score: prefs.treasureScore,
                    max: 10,
                    color: const Color(0xFFFFB4A2),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFD9D9D9)),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      'Total skor: ${prefs.totalScore}/30',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1F2937),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const SectionTitle(
                    title: 'Aktivitas Terakhir',
                    color: Color(0xFFA8E6CF),
                  ),
                  const SizedBox(height: 16),
                  if (history.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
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
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFD9D9D9)),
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
                                  color: Color(0xFF6B7280),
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
                                      color: Color(0xFF6B7280),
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
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFCDB4DB),
        foregroundColor: const Color(0xFF1F2937),
        title: const Text('Dunia Saya'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SectionTitle(
              title: 'Aktiviti Santai',
              color: Color(0xFFCDB4DB),
            ),
            const SizedBox(height: 18),
            MenuCard(
              label: 'Coloring',
              assetIconPath: 'assets/images/coloring/fish_outline.png',
              iconSize: 80,
              height: 132,
              color: const Color(0xFFCDB4DB),
              onTap: () => Navigator.pushNamed(context, '/coloring'),
            ),
            const SizedBox(height: 16),
            MenuCard(
              label: 'Aquarium',
              assetIconPath: 'assets/images/aquarium/bubble.png',
              iconSize: 72,
              height: 132,
              color: const Color(0xFF7EC8E3),
              onTap: () => Navigator.pushNamed(context, '/aquarium'),
            ),
            const SizedBox(height: 16),
            MenuCard(
              label: 'Scribble',
              assetIconPath: 'assets/icons/brush_icon.png',
              iconSize: 56,
              height: 132,
              color: const Color(0xFFFFB4A2),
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
      accentColor: Color(0xFFCDB4DB),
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
      accentColor: Color(0xFFFFB4A2),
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
      accentColor: Color(0xFFA8E6CF),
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

  Color _selectedColor = const Color(0xFFFFD97D);
  String _selectedTemplateId = 'fish';
  final Map<String, Map<String, Color>> _colored = {};

  final List<Color> _palette = const [
    Color(0xFFFFD97D),
    Color(0xFF7EC8E3),
    Color(0xFFA8E6CF),
    Color(0xFFCDB4DB),
    Color(0xFFFFB4A2),
    Colors.black,
    Colors.white,
  ];

  _ColoringTemplate get _selectedTemplate =>
      _templates.firstWhere((template) => template.id == _selectedTemplateId);

  @override
  Widget build(BuildContext context) {
    final template = _selectedTemplate;
    final regionColors = _colored[template.id] ?? const <String, Color>{};

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFCDB4DB),
        foregroundColor: const Color(0xFF1F2937),
        title: const Text('Coloring'),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () => setState(() => _colored.remove(template.id)),
            style:
                TextButton.styleFrom(foregroundColor: const Color(0xFF1F2937)),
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
              color: Colors.white,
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
                          color: selected ? Colors.black : Colors.grey.shade300,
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
                    onSelected: (_) =>
                        setState(() => _selectedTemplateId = item.id),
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
                  color: Colors.white,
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
                    Text(
                      'Ketuk area di dalam garis untuk mewarnai ${template.label.toLowerCase()}.',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6B7280),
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
                        color: Color(0xFF6B7280),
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
                                : Colors.white,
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
                              color: Color(0xFF1F2937),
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
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFA8E6CF),
        foregroundColor: const Color(0xFF1F2937),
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
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              'assets/images/branding/cute_panda_mascot.png',
              width: 120,
              height: 120,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: const Color(0xFFA8E6CF).withAlpha(51),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 80,
                  color: Color(0xFFA8E6CF),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            prefs.userName,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
            textAlign: TextAlign.center,
          ),
          Text(
            prefs.userEmail,
            style: const TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
            textAlign: TextAlign.center,
          ),
          Text(
            'Umur: ${prefs.userAge} tahun',
            style: const TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          _InfoTile(
            icon: AppIcons.profile,
            label: 'Nama',
            value: prefs.userName,
            color: const Color(0xFFA8E6CF),
          ),
          const SizedBox(height: 12),
          _InfoTile(
            icon: Icons.email_rounded,
            label: 'Email',
            value: prefs.userEmail,
            color: const Color(0xFFA8E6CF),
          ),
          const SizedBox(height: 12),
          _InfoTile(
            icon: Icons.cake_rounded,
            label: 'Umur',
            value: '${prefs.userAge} tahun',
            color: const Color(0xFFA8E6CF),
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

class KreditScreen extends StatelessWidget {
  const KreditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFD9D9D9),
        foregroundColor: const Color(0xFF1F2937),
        title: const Text('Kredit'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/branding/smartplay_text_logo.png',
                width: 220,
                height: 80,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Text(
                  'SmartPlay',
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'v1.0.0',
              style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 24),
            const _CreditTile(title: 'Penyelia', value: 'Nama Penyelia'),
            const SizedBox(height: 12),
            const _CreditTile(title: 'Pembangun', value: 'Nama Anda'),
            const SizedBox(height: 12),
            const _CreditTile(title: 'Institusi', value: 'Institusi Anda'),
            const SizedBox(height: 12),
            const _CreditTile(title: 'Tahun', value: '2026'),
            const Spacer(),
            const BackToMenuButton(),
          ],
        ),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD9D9D9)),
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
              color: Color(0xFF7EC8E3),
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
