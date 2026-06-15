class AnimalModel {
  final String name;
  final String imagePath;
  final String audioPath;
  final String? food;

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
    imagePath: 'assets/images/animals/cat.png',
    audioPath: 'assets/audio/animals/Kucing.mp3',
    food: 'Susu',
  ),
  AnimalModel(
    name: 'Arnab',
    imagePath: 'assets/images/animals/rabbit.png',
    audioPath: 'assets/audio/animals/Arnab.mp3',
    food: 'Lobak',
  ),
  AnimalModel(
    name: 'Ikan',
    imagePath: 'assets/images/animals/fish_blue.png',
    audioPath: 'assets/audio/animals/IKANN.mp3',
    food: 'Makanan Ikan',
  ),
  AnimalModel(
    name: 'Burung',
    imagePath: 'assets/images/animals/bird.png',
    audioPath: 'assets/audio/animals/BUUUURUNG.mp3',
    food: 'Biji',
  ),
];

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
    name: 'Lobak',
    imagePath: 'assets/images/foods/carrot_food.png',
    audioPath: 'assets/audio/foods/lobak.mp3',
  ),
  FoodModel(
    name: 'Susu',
    imagePath: 'assets/images/foods/cute_milk_illustration.png',
    audioPath: 'assets/audio/foods/susu.mp3',
  ),
  FoodModel(
    name: 'Makanan Ikan',
    imagePath: 'assets/images/foods/fish_pellets_illustration.png',
    audioPath: 'assets/audio/foods/makanan_ikan.mp3',
  ),
  FoodModel(
    name: 'Biji',
    imagePath: 'assets/images/foods/biji.png',
    audioPath: 'assets/audio/foods/biji.mp3',
  ),
];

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
    imagePath: 'assets/images/emotions/happy.png',
    audioPath: 'assets/audio/emotions/gembira.mp3',
    description: 'Rasa gembira apabila sesuatu yang baik berlaku.',
  ),
  EmotionModel(
    name: 'Tenang',
    imagePath: 'assets/images/emotions/calm.png',
    audioPath: 'assets/audio/emotions/tenang.mp3',
    description: 'Rasa tenang apabila kita selesa dan selamat.',
  ),
  EmotionModel(
    name: 'Teruja',
    imagePath: 'assets/images/emotions/excited.png',
    audioPath: 'assets/audio/emotions/teruja.mp3',
    description: 'Rasa teruja apabila menunggu sesuatu yang menyeronokkan.',
  ),
  EmotionModel(
    name: 'Bangga',
    imagePath: 'assets/images/emotions/proud.png',
    audioPath: 'assets/audio/emotions/bangga.mp3',
    description: 'Rasa bangga apabila berjaya melakukan sesuatu.',
  ),
];
