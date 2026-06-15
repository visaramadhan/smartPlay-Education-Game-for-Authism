// ─── lib/models/animal_model.dart ───────────────────────────────────────────

class AnimalModel {
  final String name;
  final String imagePath;
  final String audioPath;
  final String? food; // untuk Feed the Animal game

  const AnimalModel({
    required this.name,
    required this.imagePath,
    required this.audioPath,
    this.food,
  });
}

const List<AnimalModel> kAnimals = [
  AnimalModel(
    name: 'Kucing',
    imagePath: 'assets/images/haiwan/kucing.png',
    audioPath: 'audio/haiwan/kucing.mp3',
    food: 'Susu',
  ),
  AnimalModel(
    name: 'Anjing',
    imagePath: 'assets/images/haiwan/anjing.png',
    audioPath: 'audio/haiwan/anjing.mp3',
    food: 'Tulang',
  ),
  AnimalModel(
    name: 'Arnab',
    imagePath: 'assets/images/haiwan/arnab.png',
    audioPath: 'audio/haiwan/arnab.mp3',
    food: 'Lobak',
  ),
  AnimalModel(
    name: 'Burung',
    imagePath: 'assets/images/haiwan/burung.png',
    audioPath: 'audio/haiwan/burung.mp3',
    food: 'Biji',
  ),
  AnimalModel(
    name: 'Ikan',
    imagePath: 'assets/images/haiwan/ikan.png',
    audioPath: 'audio/haiwan/ikan.mp3',
    food: 'Makanan Ikan',
  ),
];

// ─── lib/models/food_model.dart ─────────────────────────────────────────────

class FoodModel {
  final String name;
  final String imagePath;
  final String audioPath;

  const FoodModel({
    required this.name,
    required this.imagePath,
    required this.audioPath,
  });
}

const List<FoodModel> kFoods = [
  FoodModel(
    name: 'Epal',
    imagePath: 'assets/images/makanan/epal.png',
    audioPath: 'audio/makanan/epal.mp3',
  ),
  FoodModel(
    name: 'Pisang',
    imagePath: 'assets/images/makanan/pisang.png',
    audioPath: 'audio/makanan/pisang.mp3',
  ),
  FoodModel(
    name: 'Lobak',
    imagePath: 'assets/images/makanan/lobak.png',
    audioPath: 'audio/makanan/lobak.mp3',
  ),
  FoodModel(
    name: 'Tembikai',
    imagePath: 'assets/images/makanan/tembikai.png',
    audioPath: 'audio/makanan/tembikai.mp3',
  ),
  FoodModel(
    name: 'Susu',
    imagePath: 'assets/images/makanan/susu.png',
    audioPath: 'audio/makanan/susu.mp3',
  ),
  FoodModel(
    name: 'Tulang',
    imagePath: 'assets/images/makanan/tulang.png',
    audioPath: 'audio/makanan/tulang.mp3',
  ),
  FoodModel(
    name: 'Biji',
    imagePath: 'assets/images/makanan/biji.png',
    audioPath: 'audio/makanan/biji.mp3',
  ),
  FoodModel(
    name: 'Makanan Ikan',
    imagePath: 'assets/images/makanan/makanan_ikan.png',
    audioPath: 'audio/makanan/makanan_ikan.mp3',
  ),
];

// ─── lib/models/emotion_model.dart ──────────────────────────────────────────

class EmotionModel {
  final String name;
  final String imagePath;
  final String audioPath;
  final String description;

  const EmotionModel({
    required this.name,
    required this.imagePath,
    required this.audioPath,
    required this.description,
  });
}

const List<EmotionModel> kEmotions = [
  EmotionModel(
    name: 'Gembira',
    imagePath: 'assets/images/emosi/gembira.png',
    audioPath: 'audio/emosi/gembira.mp3',
    description: 'Rasa gembira apabila sesuatu yang baik berlaku!',
  ),
  EmotionModel(
    name: 'Sedih',
    imagePath: 'assets/images/emosi/sedih.png',
    audioPath: 'audio/emosi/sedih.mp3',
    description: 'Rasa sedih apabila kita kehilangan sesuatu.',
  ),
  EmotionModel(
    name: 'Marah',
    imagePath: 'assets/images/emosi/marah.png',
    audioPath: 'audio/emosi/marah.mp3',
    description: 'Rasa marah apabila sesuatu tidak adil.',
  ),
  EmotionModel(
    name: 'Takut',
    imagePath: 'assets/images/emosi/takut.png',
    audioPath: 'audio/emosi/takut.mp3',
    description: 'Rasa takut apabila menghadapi sesuatu yang menakutkan.',
  ),
];
