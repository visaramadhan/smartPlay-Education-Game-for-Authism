// ─── lib/screens/jom_bermain/jom_bermain_screen.dart ────────────────────────

import 'package:flutter/material.dart';
import '../../widgets/back_button_widget.dart';
import '../../widgets/menu_card.dart';

class JomBermainScreen extends StatelessWidget {
  const JomBermainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF9999),
        title: const Text('Jom Bermain 🎮',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 12),
            const Text(
              'Pilih Permainan',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF6B6B)),
            ),
            const SizedBox(height: 8),
            const Text(
              'Markah kamu akan disimpan!',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Column(
                children: [
                  MenuCard(
                    label: 'Balloon Pop Quiz 🎈',
                    icon: Icons.quiz_rounded,
                    color: const Color(0xFF7EC8E3),
                    onTap: () =>
                        Navigator.pushNamed(context, '/balloon-quiz'),
                  ),
                  const SizedBox(height: 16),
                  MenuCard(
                    label: 'Feed the Animal 🐾',
                    icon: Icons.favorite_rounded,
                    color: const Color(0xFFA8D8A8),
                    onTap: () =>
                        Navigator.pushNamed(context, '/feed-animal'),
                  ),
                  const SizedBox(height: 16),
                  MenuCard(
                    label: 'Treasure Match 💎',
                    icon: Icons.grid_view_rounded,
                    color: const Color(0xFFFFCC80),
                    onTap: () =>
                        Navigator.pushNamed(context, '/treasure-match'),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/result'),
                    icon: const Icon(Icons.bar_chart_rounded),
                    label: const Text('Lihat Keputusan'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFFF9999),
                      side: const BorderSide(color: Color(0xFFFF9999)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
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

// ─── lib/screens/jom_bermain/balloon_quiz_screen.dart ───────────────────────

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/animal_model.dart';
import '../../services/audio_service.dart';
import '../../services/prefs_service.dart';
import '../../widgets/back_button_widget.dart';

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
  static const List<Color> _balloonColors = [
    Color(0xFFFF9999),
    Color(0xFF7EC8E3),
    Color(0xFFFFCC80),
    Color(0xFFA8D8A8),
  ];

  @override
  void initState() {
    super.initState();
    _questions = _buildQuestions();
  }

  List<_QuizQuestion> _buildQuestions() {
    final qs = <_QuizQuestion>[];
    final pool = List<AnimalModel>.from(kAnimals)..shuffle();
    for (int i = 0; i < _totalQ; i++) {
      final correct = pool[i % pool.length];
      final options = [correct];
      final others = pool.where((a) => a.name != correct.name).toList()
        ..shuffle();
      options.addAll(others.take(2));
      options.shuffle();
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
        _feedback = 'Betul! 🎉';
        audio.playCorrect();
      } else {
        _feedback = 'Cuba Lagi! 💪';
        audio.playWrong();
      }
    });

    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    if (_qIndex + 1 >= _totalQ) {
      context.read<PrefsService>().saveBalloonScore(_score);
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
      backgroundColor: const Color(0xFFE8F4FD),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7EC8E3),
        title: const Text('Balloon Pop Quiz 🎈',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Soalan ${_qIndex + 1}/$_totalQ',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('Markah: $_score',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF7EC8E3))),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (_qIndex + 1) / _totalQ,
                  backgroundColor: Colors.white,
                  color: const Color(0xFF7EC8E3),
                  borderRadius: BorderRadius.circular(10),
                  minHeight: 8,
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
                BoxShadow(color: Color(0x22000000), blurRadius: 8)
              ],
            ),
            child: Text(
              'Mana ${q.correct.name}?',
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          if (_feedback.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_feedback,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
            ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              itemCount: q.options.length,
              itemBuilder: (ctx, i) {
                final opt = q.options[i];
                Color bColor = _balloonColors[i % _balloonColors.length];
                bool isCorrect = opt.name == q.correct.name;
                bool isSelected = _selectedIdx == i;

                if (_answered && isSelected) {
                  bColor = isCorrect
                      ? const Color(0xFF88CC88)
                      : const Color(0xFFFF8888);
                }

                return GestureDetector(
                  onTap: () => _answer(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: bColor.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(60),
                      border: Border.all(color: bColor, width: 3),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(opt.imagePath,
                            height: 60,
                            errorBuilder: (_, __, ___) => Icon(
                                Icons.pets,
                                size: 50,
                                color: bColor)),
                        const SizedBox(height: 4),
                        Text(opt.name,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: bColor)),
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
    );
  }

  Widget _buildFinished() {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F4FD),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Tahniah! 🎉',
                style: TextStyle(
                    fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Text('Markah: $_score / $_totalQ',
                style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pushReplacementNamed(
                  context, '/jom-bermain'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7EC8E3),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text('Kembali',
                  style: TextStyle(fontSize: 18)),
            ),
          ],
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

// ─── lib/screens/jom_bermain/feed_animal_screen.dart ────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/animal_model.dart';
import '../../services/audio_service.dart';
import '../../services/prefs_service.dart';
import '../../widgets/back_button_widget.dart';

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

  // Map haiwan → makanan betul
  final Map<String, String> _pairings = {
    'Kucing': 'Susu',
    'Anjing': 'Tulang',
    'Arnab': 'Lobak',
    'Burung': 'Biji',
    'Ikan': 'Makanan Ikan',
  };

  late List<AnimalModel> _roundAnimals;
  String? _draggedFood;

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
    final foods =
        _roundAnimals.map((a) => a.food!).toList()..shuffle();
    return foods;
  }

  void _onDrop(AnimalModel animal, String food) async {
    final audio = context.read<AudioService>();
    if (_pairings[animal.name] == food) {
      setState(() {
        _score++;
        _feedback = '${animal.name} suka ${food}! 🎉';
      });
      audio.playCorrect();
    } else {
      setState(() => _feedback = 'Cuba lagi! 💪');
      audio.playWrong();
    }
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    if (_round + 1 >= _totalRounds) {
      context.read<PrefsService>().saveFeedScore(_score * 2); // max 10
      setState(() => _finished = true);
    } else {
      setState(() {
        _round++;
        _feedback = '';
        _draggedFood = null;
        _setupRound();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return Scaffold(
        backgroundColor: const Color(0xFFF0FFF0),
        body: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('Hebat! 🌟',
                style:
                    TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            Text('Markah: ${_score * 2} / 10',
                style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pushReplacementNamed(context, '/jom-bermain'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA8D8A8),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 14)),
              child: const Text('Kembali',
                  style: TextStyle(fontSize: 18)),
            ),
          ]),
        ),
      );
    }

    final foods = _currentFoods;

    return Scaffold(
      backgroundColor: const Color(0xFFF0FFF0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFA8D8A8),
        title: const Text('Feed the Animal 🐾',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Pusingan ${_round + 1}/$_totalRounds',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('Markah: $_score',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF5A9A5A))),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('Beri makanan yang betul kepada haiwan! 🍽️',
                style: TextStyle(fontSize: 14, color: Colors.grey)),
          ),
          if (_feedback.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(_feedback,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          // Haiwan (drop targets)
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
                      width: 90,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isHovered
                            ? const Color(0xFFA8D8A8).withOpacity(0.4)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isHovered
                              ? const Color(0xFF5A9A5A)
                              : Colors.grey.shade200,
                          width: 2,
                        ),
                        boxShadow: const [
                          BoxShadow(
                              color: Color(0x22000000),
                              blurRadius: 6)
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(animal.imagePath,
                              height: 65,
                              errorBuilder: (_, __, ___) => const Icon(
                                  Icons.pets, size: 60, color: Colors.grey)),
                          const SizedBox(height: 6),
                          Text(animal.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                          Text('Bagi makan!',
                              style: TextStyle(
                                  fontSize: 10, color: Colors.grey.shade500)),
                        ],
                      ),
                    );
                  },
                );
              }).toList(),
            ),
          ),
          // Makanan (draggables)
          Container(
            height: 120,
            color: const Color(0xFFE0F5E0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: foods.map((food) {
                return Draggable<String>(
                  data: food,
                  feedback: Material(
                    color: Colors.transparent,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(color: Color(0x33000000), blurRadius: 8)
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.fastfood_rounded,
                              size: 36, color: Color(0xFFFFCC80)),
                          Text(food,
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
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
    );
  }

  Widget _foodTile(String food) {
    return Container(
      width: 80,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFCC80), width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.fastfood_rounded,
              size: 32, color: Color(0xFFFFCC80)),
          Text(food,
              style: const TextStyle(
                  fontSize: 10, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ─── lib/screens/jom_bermain/treasure_match_screen.dart ─────────────────────

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/animal_model.dart';
import '../../services/audio_service.dart';
import '../../services/prefs_service.dart';
import '../../widgets/back_button_widget.dart';

class TreasureMatchScreen extends StatefulWidget {
  const TreasureMatchScreen({super.key});
  @override
  State<TreasureMatchScreen> createState() =>
      _TreasureMatchScreenState();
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

  static const int _pairsPerRound = 3;
  static const int _totalRounds = 3; // 3 rounds × ~3-4 marks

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
    _shuffledNames = _currentAnimals.map((a) => a.name).toList()
      ..shuffle(_rng);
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
        _feedback = 'Betul! 🌟';
        _selectedAnimalName = null;
        _selectedTextName = null;
      });
      if (_matchedPairs.length >= _pairsPerRound) {
        await Future.delayed(const Duration(milliseconds: 800));
        if (!mounted) return;
        if (_round + 1 >= _totalRounds) {
          final finalScore = (_score * 10) ~/ (_totalRounds * _pairsPerRound);
          context.read<PrefsService>().saveTreasureScore(finalScore.clamp(0, 10));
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
        _feedback = 'Cuba lagi! 💪';
        _selectedAnimalName = null;
        _selectedTextName = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return Scaffold(
        backgroundColor: const Color(0xFFFFF8E8),
        body: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('Luar Biasa! 💎',
                style:
                    TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            Text('Markah: $_score / ${_totalRounds * _pairsPerRound}',
                style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pushReplacementNamed(context, '/jom-bermain'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFCC80),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 14)),
              child: const Text('Kembali',
                  style: TextStyle(fontSize: 18)),
            ),
          ]),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFCC80),
        title: const Text('Treasure Match 💎',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Pusingan ${_round + 1}/$_totalRounds',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('Markah: $_score',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFBB8800))),
              ],
            ),
          ),
          const Text('Padankan gambar dengan nama yang betul!',
              style: TextStyle(fontSize: 14, color: Colors.grey)),
          if (_feedback.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(_feedback,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          Expanded(
            child: Row(
              children: [
                // Lajur gambar
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _currentAnimals.map((a) {
                      final matched = _matchedPairs.contains(a.name);
                      final selected = _selectedAnimalName == a.name;
                      return GestureDetector(
                        onTap: matched ? null : () => _selectAnimal(a.name),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: matched
                                ? const Color(0xFFA8D8A8).withOpacity(0.4)
                                : selected
                                    ? const Color(0xFFFFCC80).withOpacity(0.4)
                                    : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: matched
                                  ? const Color(0xFF5A9A5A)
                                  : selected
                                      ? const Color(0xFFBB8800)
                                      : Colors.grey.shade200,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Image.asset(a.imagePath,
                                  height: 60,
                                  errorBuilder: (_, __, ___) => const Icon(
                                      Icons.pets, size: 55, color: Colors.grey)),
                              if (matched)
                                const Icon(Icons.check_circle,
                                    color: Color(0xFF5A9A5A))
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                // Lajur nama
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _shuffledNames.map((name) {
                      final matched = _matchedPairs.contains(name);
                      final selected = _selectedTextName == name;
                      return GestureDetector(
                        onTap: matched ? null : () => _selectText(name),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: matched
                                ? const Color(0xFFA8D8A8).withOpacity(0.4)
                                : selected
                                    ? const Color(0xFFFFCC80).withOpacity(0.4)
                                    : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: matched
                                  ? const Color(0xFF5A9A5A)
                                  : selected
                                      ? const Color(0xFFBB8800)
                                      : Colors.grey.shade200,
                              width: 2,
                            ),
                          ),
                          child: Text(name,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: matched
                                    ? const Color(0xFF5A9A5A)
                                    : const Color(0xFF4A4A4A),
                              )),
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
    );
  }
}

// ─── lib/screens/jom_bermain/result_screen.dart ──────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/prefs_service.dart';
import '../../widgets/back_button_widget.dart';
import '../../widgets/star_rating_widget.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  String _motivasi(int total) {
    if (total == 30) return 'Sempurna! Kamu Luar Biasa! 🏆';
    if (total >= 26) return 'Sangat Bagus! Teruskan! 🌟';
    if (total >= 21) return 'Bagus! Kamu Boleh Buat Lebih Baik! 💪';
    if (total >= 11) return 'Teruskan Usaha! Kamu Pasti Boleh! 😊';
    return 'Jangan Putus Asa! Cuba Lagi! 🌈';
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsService>();
    final total = prefs.totalScore;
    final stars = getStarsFromScore(total);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF9999),
        title: const Text('Keputusan 🏆',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 12),
            StarRating(stars: stars),
            const SizedBox(height: 16),
            Text(_motivasi(total),
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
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
              color: const Color(0xFFA8D8A8),
            ),
            const SizedBox(height: 12),
            _ScoreCard(
              label: 'Treasure Match',
              score: prefs.treasureScore,
              max: 10,
              color: const Color(0xFFFFCC80),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFF9999).withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: const Color(0xFFFF9999).withOpacity(0.4)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Jumlah: ',
                      style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  Text('$total / 30',
                      style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFF6B6B))),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () async {
                await context.read<PrefsService>().resetScores();
              },
              child: const Text('Set Semula Markah',
                  style: TextStyle(color: Colors.grey)),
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

  const _ScoreCard(
      {required this.label,
      required this.score,
      required this.max,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 15)),
          ),
          Text('$score / $max',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
