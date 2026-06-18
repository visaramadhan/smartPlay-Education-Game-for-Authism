import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AudioService extends ChangeNotifier {
  final AudioPlayer _voice = AudioPlayer();
  final AudioPlayer _sfx = AudioPlayer();
  final AudioPlayer _bgm = AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  bool _bgmStarted = false;
  bool _ttsConfigured = false;
  bool _isMuted = false;
  final Map<String, Uint8List> _assetBytesCache = {};

  static const String click = 'assets/audio/effects/click.wav';
  static const String correct = 'assets/audio/effects/pilihan_benar.wav';
  static const String wrong = 'assets/audio/effects/pilihan_salah.wav';
  static const String celebration = 'assets/audio/effects/games_selesai.wav';
  static const String aquariumFeed =
      'assets/audio/effects/feeds_ikan_click_aquarium.mp3';
  static const String scribble = 'assets/audio/effects/scribble.mp3';
  static const String backgroundMain =
      'assets/audio/effects/background_main.mp3';

  String _relativeAssetKey(String assetKey) {
    if (assetKey.startsWith('assets/')) {
      return assetKey.substring('assets/'.length);
    }
    return assetKey;
  }

  String _webUrlForAsset(String assetKey) {
    final cleaned = assetKey.startsWith('/') ? assetKey.substring(1) : assetKey;
    if (cleaned.startsWith('assets/')) return 'assets/$cleaned';
    return 'assets/assets/$cleaned';
  }

  void _logError(String action, Object error) {
    if (!kDebugMode) return;
    debugPrint('AudioService $action failed: $error');
  }

  bool get isMuted => _isMuted;

  Future<void> _selectBestMalayVoice() async {
    try {
      final dynamic rawVoices = await _tts.getVoices;
      if (rawVoices is! List) return;

      Map<String, dynamic>? bestVoice;
      for (final voice in rawVoices) {
        if (voice is! Map) continue;
        final normalized = voice.map(
          (key, value) => MapEntry(key.toString(), value),
        );
        final name = (normalized['name'] ?? '').toString().toLowerCase();
        final locale = (normalized['locale'] ?? '').toString().toLowerCase();

        final isMalayLocale = locale.contains('ms-my') ||
            locale == 'ms' ||
            locale.startsWith('ms_');
        final isMalayName = name.contains('malay') ||
            name.contains('melayu') ||
            name.contains('bahasa malaysia') ||
            name.contains('bahasa melayu');

        if (!isMalayLocale && !isMalayName) continue;

        bestVoice = normalized;
        if (locale.contains('ms-my')) break;
      }

      if (bestVoice != null) {
        await _tts.setVoice({
          'name': (bestVoice['name'] ?? '').toString(),
          'locale': (bestVoice['locale'] ?? 'ms-MY').toString(),
        });
      }
    } catch (_) {}
  }

  Future<void> _configureTts() async {
    if (_ttsConfigured) return;
    _ttsConfigured = true;
    try {
      await _tts.setLanguage('ms-MY');
      await _selectBestMalayVoice();
    } catch (_) {
      try {
        await _tts.setLanguage('en-US');
      } catch (_) {}
    }
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(kIsWeb ? 0.48 : 0.42);
    await _tts.setVolume(1.0);
    await _tts.awaitSpeakCompletion(true);
  }

  Future<Uint8List?> _loadAssetBytes(String assetKey) async {
    final cached = _assetBytesCache[assetKey];
    if (cached != null) return cached;
    try {
      final data = await rootBundle.load(assetKey);
      final bytes = data.buffer.asUint8List();
      _assetBytesCache[assetKey] = bytes;
      return bytes;
    } catch (_) {
      if (!assetKey.startsWith('assets/')) return null;
      try {
        final data =
            await rootBundle.load(assetKey.replaceFirst('assets/', ''));
        final bytes = data.buffer.asUint8List();
        _assetBytesCache[assetKey] = bytes;
        return bytes;
      } catch (_) {
        return null;
      }
    }
  }

  Future<void> play(String assetPath) async {
    if (_isMuted) return;
    await playVoice(assetPath);
  }

  Future<void> speakText(String text) async {
    if (_isMuted) return;
    final cleaned = text.trim();
    if (cleaned.isEmpty) return;
    try {
      await _configureTts();
      await _ensureBackgroundStarted();
      await _voice.stop();
      await _tts.stop();
      await _tts.speak(cleaned);
    } catch (e) {
      _logError('speakText($cleaned)', e);
    }
  }

  Future<void> speakLines(List<String> lines) async {
    final cleaned = lines
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .join(' ');
    if (cleaned.isEmpty) return;
    await speakText(cleaned);
  }

  Future<void> playVoice(String assetPath) async {
    if (_isMuted) return;
    if (assetPath.trim().isEmpty) return;
    try {
      await _voice.stop();
      await _voice.setVolume(1.0);
      if (kIsWeb) {
        await _voice.play(UrlSource(_webUrlForAsset(assetPath)));
        return;
      }
      try {
        await _voice.play(AssetSource(_relativeAssetKey(assetPath)));
      } catch (_) {
        final bytes = await _loadAssetBytes(assetPath);
        if (bytes == null) return;
        await _voice.play(BytesSource(bytes));
      }
    } catch (e) {
      _logError('playVoice($assetPath)', e);
    }
  }

  Future<void> _playSfxInternal(String assetPath) async {
    if (_isMuted) return;
    if (assetPath.trim().isEmpty) return;
    try {
      await _sfx.stop();
      await _sfx.setVolume(1.0);
      if (kIsWeb) {
        await _sfx.play(UrlSource(_webUrlForAsset(assetPath)));
        return;
      }
      try {
        await _sfx.play(AssetSource(_relativeAssetKey(assetPath)));
      } catch (_) {
        final bytes = await _loadAssetBytes(assetPath);
        if (bytes == null) return;
        await _sfx.play(BytesSource(bytes));
      }
    } catch (e) {
      _logError('_playSfxInternal($assetPath)', e);
    }
  }

  Future<void> _ensureBackgroundStarted() async {
    if (_isMuted) return;
    if (_bgmStarted) return;
    _bgmStarted = true;
    try {
      await _bgm.setReleaseMode(ReleaseMode.loop);
      await _bgm.setVolume(0.25);
      if (kIsWeb) {
        await _bgm.play(UrlSource(_webUrlForAsset(backgroundMain)));
        return;
      }
      try {
        await _bgm.play(AssetSource(_relativeAssetKey(backgroundMain)));
      } catch (_) {
        final bytes = await _loadAssetBytes(backgroundMain);
        if (bytes == null) return;
        await _bgm.play(BytesSource(bytes));
      }
    } catch (e) {
      _logError('_ensureBackgroundStarted()', e);
    }
  }

  Future<void> playSfx(String assetPath) async {
    await _ensureBackgroundStarted();
    await _playSfxInternal(assetPath);
  }

  Future<void> startBackgroundMusic() async {
    await _ensureBackgroundStarted();
  }

  Future<void> playClick() async {
    await playSfx(click);
  }

  Future<void> playCorrect() async {
    await playSfx(correct);
  }

  Future<void> playWrong() async {
    await playSfx(wrong);
  }

  Future<void> playCelebration() async {
    await playSfx(celebration);
  }

  Future<void> playAquariumFeed() async {
    await playSfx(aquariumFeed);
  }

  Future<void> playScribble() async {
    await playSfx(scribble);
  }

  Future<void> stop() async {
    await _voice.stop();
    await _sfx.stop();
    await _bgm.stop();
    await _tts.stop();
    _bgmStarted = false;
  }

  Future<void> setMuted(bool value) async {
    if (_isMuted == value) return;
    _isMuted = value;
    if (_isMuted) {
      await stop();
    } else {
      await _ensureBackgroundStarted();
    }
    notifyListeners();
  }

  Future<void> toggleMuted() async {
    await setMuted(!_isMuted);
  }

  @override
  void dispose() {
    _tts.stop();
    _voice.dispose();
    _sfx.dispose();
    _bgm.dispose();
    super.dispose();
  }
}

class ScoreSummary {
  final int balloon;
  final int feed;
  final int treasure;
  final int total;

  const ScoreSummary({
    required this.balloon,
    required this.feed,
    required this.treasure,
    required this.total,
  });

  const ScoreSummary.empty()
      : balloon = 0,
        feed = 0,
        treasure = 0,
        total = 0;

  factory ScoreSummary.fromJson(Map<String, dynamic> json) {
    return ScoreSummary(
      balloon: json['balloon'] as int? ?? 0,
      feed: json['feed'] as int? ?? 0,
      treasure: json['treasure'] as int? ?? 0,
      total: json['total'] as int? ?? 0,
    );
  }
}

class ActivityEntry {
  final String id;
  final String activityType;
  final String title;
  final String description;
  final int score;
  final int maxScore;
  final DateTime createdAt;

  const ActivityEntry({
    required this.id,
    required this.activityType,
    required this.title,
    required this.description,
    required this.score,
    required this.maxScore,
    required this.createdAt,
  });

  factory ActivityEntry.fromJson(Map<String, dynamic> json) {
    return ActivityEntry(
      id: json['id']?.toString() ?? '',
      activityType: json['activityType']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      score: json['score'] as int? ?? 0,
      maxScore: json['maxScore'] as int? ?? 0,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class AppUserSession {
  final String id;
  final String name;
  final String email;
  final int age;
  final ScoreSummary scores;

  const AppUserSession({
    required this.id,
    required this.name,
    required this.email,
    required this.age,
    required this.scores,
  });

  factory AppUserSession.fromJson(Map<String, dynamic> json) {
    return AppUserSession(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Adik',
      email: json['email']?.toString() ?? '',
      age: json['age'] as int? ?? 8,
      scores: ScoreSummary.fromJson(
        Map<String, dynamic>.from(json['scores'] as Map? ?? const {}),
      ),
    );
  }
}

class ApiService {
  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8080',
  );

  String get _baseUrl {
    final normalized = _configuredBaseUrl.trim();
    if (normalized.isEmpty) return 'http://127.0.0.1:8080';
    if (normalized.endsWith('/')) {
      return normalized.substring(0, normalized.length - 1);
    }
    return normalized;
  }

  Uri _uri(String path) => Uri.parse('$_baseUrl$path');

  Future<AppUserSession> register({
    required String name,
    required String email,
    required String password,
    required int age,
  }) async {
    final response = await http.post(
      _uri('/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'age': age,
      }),
    );
    final data = _decode(response);
    _ensureSuccess(response, data);
    return AppUserSession.fromJson(
      Map<String, dynamic>.from(data['user'] as Map? ?? const {}),
    );
  }

  Future<AppUserSession> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      _uri('/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );
    final data = _decode(response);
    _ensureSuccess(response, data);
    return AppUserSession.fromJson(
      Map<String, dynamic>.from(data['user'] as Map? ?? const {}),
    );
  }

  Future<AppUserSession> updateProfile({
    required String userId,
    required String name,
    required int age,
  }) async {
    final response = await http.patch(
      _uri('/users/$userId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'age': age}),
    );
    final data = _decode(response);
    _ensureSuccess(response, data);
    return AppUserSession.fromJson(
      Map<String, dynamic>.from(data['user'] as Map? ?? const {}),
    );
  }

  Future<void> saveActivity({
    required String userId,
    required String activityType,
    required String title,
    required String description,
    required int score,
    required int maxScore,
  }) async {
    final response = await http.post(
      _uri('/users/$userId/activities'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'activityType': activityType,
        'title': title,
        'description': description,
        'score': score,
        'maxScore': maxScore,
      }),
    );
    final data = _decode(response);
    _ensureSuccess(response, data);
  }

  Future<List<ActivityEntry>> fetchActivities(String userId) async {
    final response = await http.get(_uri('/users/$userId/activities'));
    final data = _decode(response);
    _ensureSuccess(response, data);
    final raw = List<Map<String, dynamic>>.from(
      (data['activities'] as List? ?? const []).map(
        (item) => Map<String, dynamic>.from(item as Map),
      ),
    );
    return raw.map(ActivityEntry.fromJson).toList();
  }

  Future<ScoreSummary> fetchScoreSummary(String userId) async {
    final response = await http.get(_uri('/users/$userId/scores'));
    final data = _decode(response);
    _ensureSuccess(response, data);
    return ScoreSummary.fromJson(
      Map<String, dynamic>.from(data['scores'] as Map? ?? const {}),
    );
  }

  Future<ScoreSummary> resetScores(String userId) async {
    final response = await http.post(_uri('/users/$userId/scores/reset'));
    final data = _decode(response);
    _ensureSuccess(response, data);
    return ScoreSummary.fromJson(
      Map<String, dynamic>.from(data['scores'] as Map? ?? const {}),
    );
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.body.trim().isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) return decoded;
    return <String, dynamic>{};
  }

  void _ensureSuccess(http.Response response, Map<String, dynamic> data) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    throw Exception(
      data['message']?.toString() ?? 'Gagal terhubung ke server.',
    );
  }
}

class PrefsService extends ChangeNotifier {
  static const _keyBalloon = 'score_balloon';
  static const _keyFeed = 'score_feed';
  static const _keyTreasure = 'score_treasure';
  static const _keyName = 'user_name';
  static const _keyAge = 'user_age';
  static const _keyUserId = 'user_id';
  static const _keyUserEmail = 'user_email';
  static const _keyLoggedIn = 'is_logged_in';

  final Completer<void> _readyCompleter = Completer<void>();
  static const bool _useLocalAuthOnly = true;
  ApiService? _apiService;

  int _balloonScore = 0;
  int _feedScore = 0;
  int _treasureScore = 0;
  String _userName = 'Adik';
  int _userAge = 8;
  String _userId = '';
  String _userEmail = '';
  bool _isLoggedIn = false;
  bool _isBusy = false;
  List<ActivityEntry> _activityHistory = const [];

  int get balloonScore => _balloonScore;
  int get feedScore => _feedScore;
  int get treasureScore => _treasureScore;
  int get totalScore => _balloonScore + _feedScore + _treasureScore;
  String get userName => _userName;
  int get userAge => _userAge;
  String get userId => _userId;
  String get userEmail => _userEmail;
  bool get isLoggedIn => _isLoggedIn;
  bool get isBusy => _isBusy;
  List<ActivityEntry> get activityHistory =>
      List.unmodifiable(_activityHistory);
  Future<void> get ready => _readyCompleter.future;

  PrefsService() {
    _load();
  }

  void attachApi(ApiService apiService) {
    _apiService = apiService;
    if (!_useLocalAuthOnly && _isLoggedIn) {
      unawaited(refreshRemoteData());
    }
  }

  Future<String?> registerUser({
    required String name,
    required String email,
    required String password,
    required int age,
  }) async {
    final cleanedName = name.trim();
    final cleanedEmail = email.trim();
    if (cleanedName.isEmpty ||
        cleanedEmail.isEmpty ||
        password.trim().isEmpty ||
        age < 1) {
      return 'Sila isi semua field terlebih dahulu.';
    }

    if (_useLocalAuthOnly) {
      _setBusy(true);
      try {
        await _applyLocalSession(
          name: cleanedName,
          email: cleanedEmail,
          age: age,
        );
        return null;
      } finally {
        _setBusy(false);
      }
    }

    _setBusy(true);
    try {
      final session = await _apiService!.register(
        name: name,
        email: email,
        password: password,
        age: age,
      );
      await _applySession(session);
      await refreshRemoteData();
      return null;
    } catch (e) {
      return _cleanError(e);
    } finally {
      _setBusy(false);
    }
  }

  Future<String?> loginUser({required String name}) async {
    final cleanedName = name.trim();
    if (cleanedName.isEmpty) {
      return 'Sila isi nama terlebih dahulu.';
    }

    if (_useLocalAuthOnly) {
      _setBusy(true);
      try {
        await _applyLocalSession(
          name: cleanedName,
          email: '',
          age: _userAge,
        );
        return null;
      } finally {
        _setBusy(false);
      }
    }

    if (_apiService == null) {
      return 'Server belum terhubung.';
    }

    _setBusy(true);
    try {
      final session = await _apiService!.login(
        email: cleanedName,
        password: '',
      );
      await _applySession(session);
      await refreshRemoteData();
      return null;
    } catch (e) {
      return _cleanError(e);
    } finally {
      _setBusy(false);
    }
  }

  Future<void> logout() async {
    _balloonScore = 0;
    _feedScore = 0;
    _treasureScore = 0;
    _userName = 'Adik';
    _userAge = 8;
    _userId = '';
    _userEmail = '';
    _isLoggedIn = false;
    _activityHistory = const [];

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyBalloon);
    await prefs.remove(_keyFeed);
    await prefs.remove(_keyTreasure);
    await prefs.remove(_keyName);
    await prefs.remove(_keyAge);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserEmail);
    await prefs.setBool(_keyLoggedIn, false);
    notifyListeners();
  }

  Future<void> setUserProfile({required String name, required int age}) async {
    final cleanedName = name.trim().isEmpty ? 'Adik' : name.trim();
    final cleanedAge = age.clamp(1, 99);

    if (!_useLocalAuthOnly &&
        _isLoggedIn &&
        _apiService != null &&
        _userId.isNotEmpty) {
      final session = await _apiService!.updateProfile(
        userId: _userId,
        name: cleanedName,
        age: cleanedAge,
      );
      await _applySession(session, persistScores: false);
      await _apiService!.saveActivity(
        userId: _userId,
        activityType: 'system',
        title: 'Kemas Kini Profil',
        description: 'Profil pengguna diperbarui.',
        score: 0,
        maxScore: 0,
      );
      await refreshRemoteData();
      return;
    }

    _userName = cleanedName;
    _userAge = cleanedAge;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, _userName);
    await prefs.setInt(_keyAge, _userAge);
    notifyListeners();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _balloonScore = prefs.getInt(_keyBalloon) ?? 0;
    _feedScore = prefs.getInt(_keyFeed) ?? 0;
    _treasureScore = prefs.getInt(_keyTreasure) ?? 0;
    _userName = prefs.getString(_keyName) ?? 'Adik';
    _userAge = prefs.getInt(_keyAge) ?? 8;
    _userId = prefs.getString(_keyUserId) ?? '';
    _userEmail = prefs.getString(_keyUserEmail) ?? '';
    _isLoggedIn = prefs.getBool(_keyLoggedIn) ?? false;
    if (!_readyCompleter.isCompleted) {
      _readyCompleter.complete();
    }
    notifyListeners();
  }

  Future<void> refreshRemoteData() async {
    if (_useLocalAuthOnly) return;
    if (!_isLoggedIn || _apiService == null || _userId.isEmpty) return;
    try {
      final history = await _apiService!.fetchActivities(_userId);
      final scores = await _apiService!.fetchScoreSummary(_userId);
      _activityHistory = history;
      _applyScoreSummary(scores);
      await _persistState();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> saveBalloonScore(int score) async {
    _balloonScore = score;
    await _persistState();
    notifyListeners();
    await _saveRemoteScore(
      activityType: 'balloon',
      title: 'Balloon Pop Quiz',
      description: 'Menyelesaikan Balloon Pop Quiz.',
      score: score,
      maxScore: 10,
    );
  }

  Future<void> saveFeedScore(int score) async {
    _feedScore = score;
    await _persistState();
    notifyListeners();
    await _saveRemoteScore(
      activityType: 'feed',
      title: 'Feed the Animal',
      description: 'Menyelesaikan permainan Feed the Animal.',
      score: score,
      maxScore: 10,
    );
  }

  Future<void> saveTreasureScore(int score) async {
    _treasureScore = score;
    await _persistState();
    notifyListeners();
    await _saveRemoteScore(
      activityType: 'treasure',
      title: 'Treasure Match',
      description: 'Menyelesaikan permainan Treasure Match.',
      score: score,
      maxScore: 10,
    );
  }

  Future<void> resetScores() async {
    _balloonScore = 0;
    _feedScore = 0;
    _treasureScore = 0;
    await _persistState();

    if (!_useLocalAuthOnly &&
        _isLoggedIn &&
        _apiService != null &&
        _userId.isNotEmpty) {
      final summary = await _apiService!.resetScores(_userId);
      _applyScoreSummary(summary);
      await refreshRemoteData();
    }

    notifyListeners();
  }

  Future<void> _saveRemoteScore({
    required String activityType,
    required String title,
    required String description,
    required int score,
    required int maxScore,
  }) async {
    if (_useLocalAuthOnly) return;
    if (!_isLoggedIn || _apiService == null || _userId.isEmpty) return;

    try {
      await _apiService!.saveActivity(
        userId: _userId,
        activityType: activityType,
        title: title,
        description: description,
        score: score,
        maxScore: maxScore,
      );
      await refreshRemoteData();
    } catch (_) {}
  }

  Future<void> _applySession(
    AppUserSession session, {
    bool persistScores = true,
  }) async {
    _userId = session.id;
    _userName = session.name;
    _userEmail = session.email;
    _userAge = session.age;
    _isLoggedIn = true;
    if (persistScores) {
      _applyScoreSummary(session.scores);
    }
    await _persistState();
    notifyListeners();
  }

  Future<void> _applyLocalSession({
    required String name,
    required String email,
    required int age,
  }) async {
    _userId = 'local-user';
    _userName = name.trim().isEmpty ? 'Adik' : name.trim();
    _userEmail = email.trim();
    _userAge = age.clamp(1, 99);
    _isLoggedIn = true;
    _activityHistory = const [];
    await _persistState();
    notifyListeners();
  }

  void _applyScoreSummary(ScoreSummary summary) {
    _balloonScore = summary.balloon;
    _feedScore = summary.feed;
    _treasureScore = summary.treasure;
  }

  Future<void> _persistState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyBalloon, _balloonScore);
    await prefs.setInt(_keyFeed, _feedScore);
    await prefs.setInt(_keyTreasure, _treasureScore);
    await prefs.setString(_keyName, _userName);
    await prefs.setInt(_keyAge, _userAge);
    await prefs.setString(_keyUserId, _userId);
    await prefs.setString(_keyUserEmail, _userEmail);
    await prefs.setBool(_keyLoggedIn, _isLoggedIn);
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}
