// ─── lib/services/audio_service.dart ────────────────────────────────────────

import 'package:audioplayers/audioplayers.dart';

class AudioService {
  final AudioPlayer _player = AudioPlayer();

  Future<void> play(String assetPath) async {
    try {
      await _player.stop();
      await _player.play(AssetSource(assetPath));
    } catch (e) {
      // Fail silently jika aset belum wujud
    }
  }

  Future<void> playCorrect() async {
    await play('audio/correct.mp3');
  }

  Future<void> playWrong() async {
    await play('audio/wrong.mp3');
  }

  Future<void> playCelebration() async {
    await play('audio/celebration.mp3');
  }

  Future<void> stop() async {
    await _player.stop();
  }

  void dispose() {
    _player.dispose();
  }
}

// ─── lib/services/prefs_service.dart ────────────────────────────────────────

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefsService extends ChangeNotifier {
  static const _keyBalloon = 'score_balloon';
  static const _keyFeed = 'score_feed';
  static const _keyTreasure = 'score_treasure';
  static const _keyName = 'user_name';
  static const _keyAge = 'user_age';

  int _balloonScore = 0;
  int _feedScore = 0;
  int _treasureScore = 0;
  String _userName = 'Adik';
  int _userAge = 8;

  int get balloonScore => _balloonScore;
  int get feedScore => _feedScore;
  int get treasureScore => _treasureScore;
  int get totalScore => _balloonScore + _feedScore + _treasureScore;
  String get userName => _userName;
  int get userAge => _userAge;

  PrefsService() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _balloonScore = prefs.getInt(_keyBalloon) ?? 0;
    _feedScore = prefs.getInt(_keyFeed) ?? 0;
    _treasureScore = prefs.getInt(_keyTreasure) ?? 0;
    _userName = prefs.getString(_keyName) ?? 'Adik';
    _userAge = prefs.getInt(_keyAge) ?? 8;
    notifyListeners();
  }

  Future<void> saveBalloonScore(int score) async {
    _balloonScore = score;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyBalloon, score);
    notifyListeners();
  }

  Future<void> saveFeedScore(int score) async {
    _feedScore = score;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyFeed, score);
    notifyListeners();
  }

  Future<void> saveTreasureScore(int score) async {
    _treasureScore = score;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyTreasure, score);
    notifyListeners();
  }

  Future<void> resetScores() async {
    _balloonScore = 0;
    _feedScore = 0;
    _treasureScore = 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyBalloon, 0);
    await prefs.setInt(_keyFeed, 0);
    await prefs.setInt(_keyTreasure, 0);
    notifyListeners();
  }
}
