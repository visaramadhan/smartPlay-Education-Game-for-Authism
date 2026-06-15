// ─── lib/screens/dunia_saya/dunia_saya_screen.dart ──────────────────────────

import 'package:flutter/material.dart';
import '../../widgets/back_button_widget.dart';
import '../../widgets/menu_card.dart';

class DuniaSayaScreen extends StatelessWidget {
  const DuniaSayaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FFF5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFA8D8A8),
        title: const Text('Dunia Saya 🌍',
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
              'Aktiviti Santai — Tiada Markah! 🌟',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Column(
                children: [
                  MenuCard(
                    label: 'Coloring World 🎨',
                    icon: Icons.brush_rounded,
                    color: const Color(0xFFFF9999),
                    onTap: () => Navigator.pushNamed(context, '/coloring'),
                  ),
                  const SizedBox(height: 16),
                  MenuCard(
                    label: 'Virtual Aquarium 🐟',
                    icon: Icons.waves_rounded,
                    color: const Color(0xFF7EC8E3),
                    onTap: () => Navigator.pushNamed(context, '/aquarium'),
                  ),
                  const SizedBox(height: 16),
                  MenuCard(
                    label: 'Scribble Board ✏️',
                    icon: Icons.edit_rounded,
                    color: const Color(0xFFFFCC80),
                    onTap: () => Navigator.pushNamed(context, '/scribble'),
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

// ─── lib/screens/dunia_saya/coloring_screen.dart ────────────────────────────

import 'package:flutter/material.dart';
import '../../widgets/back_button_widget.dart';

class ColoringScreen extends StatefulWidget {
  const ColoringScreen({super.key});
  @override
  State<ColoringScreen> createState() => _ColoringScreenState();
}

class _ColoringScreenState extends State<ColoringScreen> {
  Color _selectedColor = Colors.red;
  final Map<String, Color> _colored = {};

  final List<Color> _palette = const [
    Colors.red, Colors.orange, Colors.yellow, Colors.green,
    Colors.blue, Colors.purple, Colors.pink, Colors.brown,
    Colors.black, Colors.white,
  ];

  final List<Map<String, dynamic>> _areas = [
    {'id': 'a', 'label': '🌞 Matahari', 'defaultColor': Color(0xFFFFEE99)},
    {'id': 'b', 'label': '☁️ Awan', 'defaultColor': Color(0xFFDDEEFF)},
    {'id': 'c', 'label': '🌳 Pokok', 'defaultColor': Color(0xFFAADD99)},
    {'id': 'd', 'label': '🌸 Bunga', 'defaultColor': Color(0xFFFFCCDD)},
    {'id': 'e', 'label': '🏠 Rumah', 'defaultColor': Color(0xFFFFCCAA)},
    {'id': 'f', 'label': '🌿 Rumput', 'defaultColor': Color(0xFFBBEEBB)},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF9999),
        title: const Text('Coloring World 🎨',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () => setState(() => _colored.clear()),
            child: const Text('Reset',
                style: TextStyle(color: Colors.white, fontSize: 14)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Palet warna
          Container(
            height: 60,
            color: Colors.white,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(8),
              itemCount: _palette.length,
              itemBuilder: (ctx, i) {
                final c = _palette[i];
                final selected = _selectedColor == c;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = c),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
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
          // Kawasan mewarna
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.2,
              ),
              itemCount: _areas.length,
              itemBuilder: (ctx, i) {
                final area = _areas[i];
                final areaColor = _colored[area['id']] ??
                    area['defaultColor'] as Color;
                return GestureDetector(
                  onTap: () => setState(
                      () => _colored[area['id']] = _selectedColor),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: areaColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.grey.shade300, width: 2),
                    ),
                    child: Center(
                      child: Text(
                        area['label'] as String,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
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
}

// ─── lib/screens/dunia_saya/aquarium_screen.dart ────────────────────────────

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../widgets/back_button_widget.dart';

class _Fish {
  double x, y, dx, dy;
  Color color;
  _Fish({required this.x, required this.y, required this.dx,
      required this.dy, required this.color});
}

class AquariumScreen extends StatefulWidget {
  const AquariumScreen({super.key});
  @override
  State<AquariumScreen> createState() => _AquariumScreenState();
}

class _AquariumScreenState extends State<AquariumScreen> {
  late List<_Fish> _fishes;
  Timer? _timer;
  final _rng = Random();
  List<Offset> _foodPositions = [];

  static const _fishColors = [
    Color(0xFFFF9999), Color(0xFF7EC8E3),
    Color(0xFFFFCC80), Color(0xFFA8D8A8), Color(0xFFCC99FF),
  ];

  @override
  void initState() {
    super.initState();
    _fishes = List.generate(
      5,
      (i) => _Fish(
        x: _rng.nextDouble() * 300 + 20,
        y: _rng.nextDouble() * 200 + 40,
        dx: (_rng.nextDouble() - 0.5) * 2,
        dy: (_rng.nextDouble() - 0.5) * 1,
        color: _fishColors[i % _fishColors.length],
      ),
    );
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) => _update());
  }

  void _update() {
    setState(() {
      for (var f in _fishes) {
        if (_foodPositions.isNotEmpty) {
          final food = _foodPositions.first;
          final dx = food.dx - f.x;
          final dy = food.dy - f.y;
          final dist = sqrt(dx * dx + dy * dy);
          if (dist < 10) {
            _foodPositions.removeAt(0);
          } else {
            f.dx += (dx / dist) * 0.3;
            f.dy += (dy / dist) * 0.3;
          }
        }
        f.x += f.dx;
        f.y += f.dy;
        f.dx *= 0.99;
        f.dy *= 0.99;
        if (f.x < 10 || f.x > 340) f.dx = -f.dx;
        if (f.y < 10 || f.y > 300) f.dy = -f.dy;
        f.x = f.x.clamp(10, 340);
        f.y = f.y.clamp(10, 300);
        if (f.dx.abs() < 0.3) f.dx = (_rng.nextBool() ? 1 : -1) * 0.5;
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
    return Scaffold(
      backgroundColor: const Color(0xFFE8F4FD),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7EC8E3),
        title: const Text('Virtual Aquarium 🐟',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Tekan akuarium untuk bagi makanan!',
                style: TextStyle(fontSize: 14, color: Colors.grey)),
          ),
          Expanded(
            child: GestureDetector(
              onTapDown: (d) => setState(() =>
                  _foodPositions.add(d.localPosition)),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF4AADCC), Color(0xFF1A6688)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: const Color(0xFF1A6688), width: 3),
                ),
                child: Stack(
                  children: [
                    // Rumput laut
                    for (int i = 0; i < 5; i++)
                      Positioned(
                        bottom: 0,
                        left: i * 60.0 + 20,
                        child: Text('🌿',
                            style: TextStyle(
                                fontSize: 28 + (i % 2) * 8.0)),
                      ),
                    // Makanan
                    for (final f in _foodPositions)
                      Positioned(
                        left: f.dx - 8,
                        top: f.dy - 8,
                        child: const Text('🟤',
                            style: TextStyle(fontSize: 12)),
                      ),
                    // Ikan
                    for (final fish in _fishes)
                      Positioned(
                        left: fish.x - 15,
                        top: fish.y - 15,
                        child: Transform.scale(
                          scaleX: fish.dx >= 0 ? 1 : -1,
                          child: Text('🐟',
                              style: TextStyle(
                                  fontSize: 28,
                                  color: fish.color)),
                        ),
                      ),
                    // Gelembung
                    for (int i = 0; i < 6; i++)
                      Positioned(
                        left: i * 50.0 + 15,
                        top: 30.0 + (i % 3) * 40,
                        child: const Text('○',
                            style: TextStyle(
                                color: Colors.white54, fontSize: 14)),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const BackToMenuButton(),
        ],
      ),
    );
  }
}

// ─── lib/screens/dunia_saya/scribble_screen.dart ────────────────────────────

import 'package:flutter/material.dart';
import '../../widgets/back_button_widget.dart';

class ScribbleScreen extends StatefulWidget {
  const ScribbleScreen({super.key});
  @override
  State<ScribbleScreen> createState() => _ScribbleScreenState();
}

class _ScribblePath {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;
  _ScribblePath(
      {required this.points,
      required this.color,
      required this.strokeWidth});
}

class _ScribbleScreenState extends State<ScribbleScreen> {
  final List<_ScribblePath> _paths = [];
  List<Offset> _current = [];
  Color _color = Colors.blue;
  double _strokeWidth = 5.0;

  final List<Color> _palette = const [
    Colors.red, Colors.orange, Colors.yellow, Colors.green,
    Colors.blue, Colors.purple, Colors.pink, Colors.brown, Colors.black,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFCC80),
        title: const Text('Scribble Board ✏️',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.undo, color: Colors.white),
            onPressed: () {
              if (_paths.isNotEmpty)
                setState(() => _paths.removeLast());
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever, color: Colors.white),
            onPressed: () => setState(() => _paths.clear()),
          ),
        ],
      ),
      body: Column(
        children: [
          // Palet
          Container(
            height: 60,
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
                      return GestureDetector(
                        onTap: () => setState(() => _color = c),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          margin:
                              const EdgeInsets.symmetric(horizontal: 4),
                          width: _color == c ? 44 : 34,
                          height: _color == c ? 44 : 34,
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _color == c
                                  ? Colors.black
                                  : Colors.grey.shade300,
                              width: _color == c ? 3 : 1,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Saiz pen
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Saiz:',
                        style: TextStyle(fontSize: 10)),
                    Slider(
                      value: _strokeWidth,
                      min: 2,
                      max: 20,
                      onChanged: (v) =>
                          setState(() => _strokeWidth = v),
                      activeColor: _color,
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Kanvas
          Expanded(
            child: GestureDetector(
              onPanStart: (d) =>
                  setState(() => _current = [d.localPosition]),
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
                      paths: _paths, current: _current,
                      currentColor: _color,
                      currentWidth: _strokeWidth),
                  child: Container(),
                ),
              ),
            ),
          ),
          const BackToMenuButton(),
        ],
      ),
    );
  }
}

class _ScribblePainter extends CustomPainter {
  final List<_ScribblePath> paths;
  final List<Offset> current;
  final Color currentColor;
  final double currentWidth;

  _ScribblePainter(
      {required this.paths,
      required this.current,
      required this.currentColor,
      required this.currentWidth});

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

    for (final p in paths) drawPath(p.points, p.color, p.strokeWidth);
    drawPath(current, currentColor, currentWidth);
  }

  @override
  bool shouldRepaint(_ScribblePainter old) => true;
}

// ─── lib/screens/profil_screen.dart ─────────────────────────────────────────

import 'package:flutter/material.dart';
import '../widgets/back_button_widget.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFCC80),
        title: const Text('Profil 👤',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 24),
            CircleAvatar(
              radius: 60,
              backgroundColor: const Color(0xFFFFCC80).withOpacity(0.3),
              child: const Text('😊', style: TextStyle(fontSize: 56)),
            ),
            const SizedBox(height: 16),
            const Text('Ahmad Irfan',
                style: TextStyle(
                    fontSize: 26, fontWeight: FontWeight.bold)),
            const Text('Umur: 8 Tahun',
                style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 32),
            _InfoTile(icon: Icons.person_rounded, label: 'Nama', value: 'Ahmad Irfan'),
            const SizedBox(height: 12),
            _InfoTile(icon: Icons.cake_rounded, label: 'Umur', value: '8 Tahun'),
            const SizedBox(height: 12),
            _InfoTile(icon: Icons.school_rounded, label: 'Sekolah', value: 'SK Taman Damai'),
            const Spacer(),
            const BackToMenuButton(),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoTile(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Color(0x11000000), blurRadius: 6)
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFFFCC80), size: 26),
          const SizedBox(width: 12),
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 15)),
          const Spacer(),
          Text(value, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

// ─── lib/screens/kredit_screen.dart ─────────────────────────────────────────

import 'package:flutter/material.dart';
import '../widgets/back_button_widget.dart';

class KreditScreen extends StatelessWidget {
  const KreditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F8FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7EC8E3),
        title: const Text('Kredit 📋',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 24),
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFF7EC8E3).withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: const Color(0xFF7EC8E3), width: 2),
              ),
              child: const Center(
                child: Text('🎓',
                    style: TextStyle(fontSize: 48)),
              ),
            ),
            const SizedBox(height: 24),
            const Text('SmartPlay',
                style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.bold,
                    color: Color(0xFF4A90C4))),
            const Text('v1.0.0',
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 32),
            _CreditTile(
                title: 'Penyelia',
                value: 'Dr. Nor Azwani Binti Mohd Radzi'),
            const SizedBox(height: 12),
            _CreditTile(
                title: 'Pembangun',
                value: 'Nur Aisyah Binti Ahmad\nD21ABC12345'),
            const SizedBox(height: 12),
            _CreditTile(
                title: 'Institusi',
                value: 'Politeknik / Universiti\nKuala Lumpur, Malaysia'),
            const SizedBox(height: 12),
            _CreditTile(
                title: 'Tahun', value: '2024 / 2025'),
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
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Color(0x11000000), blurRadius: 6)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF7EC8E3),
                  fontSize: 12)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
