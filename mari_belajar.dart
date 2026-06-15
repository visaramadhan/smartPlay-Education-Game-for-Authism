// ─── lib/screens/mari_belajar/mari_belajar_screen.dart ──────────────────────

import 'package:flutter/material.dart';
import '../../widgets/back_button_widget.dart';
import '../../widgets/menu_card.dart';

class MariBelajarScreen extends StatelessWidget {
  const MariBelajarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F4FD),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7EC8E3),
        title: const Text('Mari Belajar 📚',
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
              'Pilih Topik Pembelajaran',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4A90C4)),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  MenuCard(
                    label: 'Haiwan 🐾',
                    icon: Icons.pets_rounded,
                    color: const Color(0xFFA8D8A8),
                    onTap: () => Navigator.pushNamed(context, '/haiwan'),
                  ),
                  MenuCard(
                    label: 'Makanan 🍎',
                    icon: Icons.restaurant_rounded,
                    color: const Color(0xFFFFCC80),
                    onTap: () => Navigator.pushNamed(context, '/makanan'),
                  ),
                  MenuCard(
                    label: 'Emosi 😊',
                    icon: Icons.emoji_emotions_rounded,
                    color: const Color(0xFFFF9999),
                    onTap: () => Navigator.pushNamed(context, '/emosi'),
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

// ─── lib/screens/mari_belajar/haiwan_screen.dart ────────────────────────────

import 'package:flutter/material.dart';
import '../../models/animal_model.dart';
import '../../widgets/back_button_widget.dart';
import '../../widgets/flash_card_widget.dart';

class HaiwanScreen extends StatelessWidget {
  const HaiwanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FFF0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFA8D8A8),
        title: const Text('Haiwan 🐾',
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
            padding: EdgeInsets.all(16),
            child: Text(
              'Tekan kad untuk dengar nama haiwan!',
              style: TextStyle(fontSize: 15, color: Colors.grey),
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
                  childAspectRatio: 0.8,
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
    );
  }
}

// ─── lib/screens/mari_belajar/makanan_screen.dart ───────────────────────────

import 'package:flutter/material.dart';
import '../../models/food_model.dart';
import '../../widgets/back_button_widget.dart';
import '../../widgets/flash_card_widget.dart';

class MakananScreen extends StatelessWidget {
  const MakananScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFCC80),
        title: const Text('Makanan 🍎',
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
            padding: EdgeInsets.all(16),
            child: Text(
              'Tekan kad untuk dengar nama makanan!',
              style: TextStyle(fontSize: 15, color: Colors.grey),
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
                  childAspectRatio: 0.8,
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
    );
  }
}

// ─── lib/screens/mari_belajar/emosi_screen.dart ─────────────────────────────

import 'package:flutter/material.dart';
import '../../models/emotion_model.dart';
import '../../widgets/back_button_widget.dart';
import '../../widgets/flash_card_widget.dart';

class EmosiScreen extends StatelessWidget {
  const EmosiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF9999),
        title: const Text('Emosi 😊',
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
            padding: EdgeInsets.all(16),
            child: Text(
              'Tekan kad untuk tahu tentang perasaan!',
              style: TextStyle(fontSize: 15, color: Colors.grey),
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
                  childAspectRatio: 0.75,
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
    );
  }
}
