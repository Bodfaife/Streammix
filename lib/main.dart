import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'screens/rewards_screen.dart';
import 'screens/now_playing_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/user_screen.dart';
import 'screens/about_screen.dart';
import 'screens/login_screen.dart';
import 'screens/search_screen.dart';
import 'widgets/mini_player.dart';
import 'services/mock_data.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:just_audio/just_audio.dart';
// note: package:just_audio_background is optional; removed import to avoid missing package during build
import 'dart:async';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // JustAudioBackground initialization is optional; skip it here to avoid requiring the package.
  // If you add the 'just_audio_background' package to pubspec.yaml, you can uncomment the block below.
  /*
  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'com.streammix.app.audio',
      androidNotificationChannelName: 'StreamMix Audio',
      androidNotificationOngoing: true,
    );
  } catch (e, s) {
    // Prevent initialization failures from crashing app startup.
    // Log to console so `flutter run` or `adb logcat` shows the cause.
    debugPrint('JustAudioBackground.init failed: $e');
    debugPrint('$s');
  }
  */
  runApp(const StreamMixApp());
}

class StreamMixApp extends StatelessWidget {
  const StreamMixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>(
      create: (_) => AppState(),
      child: Consumer<AppState>(
        builder: (context, appState, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'StreamMix',
            theme: appState.themeData,
            onGenerateRoute: (settings) {
              if (settings.name == '/home') {
                return MaterialPageRoute(builder: (_) => const MainScaffold());
              }
              return null;
            },
            home: Stack(
              children: [
                // Show LoginScreen if not logged in, otherwise MainScaffold
                appState.isLoggedIn
                    ? const MainScaffold()
                    : const LoginScreen(),
                // Mini-player floats globally above all screens when a song is selected/playing
                // Always in tree so it rebuilds when appState changes
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 80,
                  child: MiniPlayer(onTap: () {}),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;

  late final List<Widget> _screens = <Widget>[
    const HomeScreen(),
    const RewardsScreen(),
    const SearchScreen(),
    const Placeholder(), // Library
    const NowPlayingScreen(),
  ];

  void _onNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    const double navHeight = 64.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(''),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/icon.png',
                    width: 48,
                    height: 48,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'StreamMix',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('User'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const UserScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const AboutScreen()));
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // main screens
            IndexedStack(index: _selectedIndex, children: _screens),

            // Bottom navigation bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: navHeight,
                color: Theme.of(context).colorScheme.surface,
                child: BottomNavigationBar(
                  currentIndex: _selectedIndex,
                  onTap: _onNavTap,
                  type: BottomNavigationBarType.fixed,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  selectedItemColor: Theme.of(context).colorScheme.primary,
                  unselectedItemColor: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.7),
                  showUnselectedLabels: true,
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.redeem),
                      label: 'Rewards',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.search),
                      label: 'Search',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.library_music),
                      label: 'Library',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.play_circle),
                      label: 'Now',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// App-wide state (simple simulation)
class AppState extends ChangeNotifier {
  final List<Song> songs = MockData.songs;
  Song? _currentSong;

  // track the current index of the playing song
  int _currentIndex = -1;

  bool _isPlaying = false;
  String _currentTheme = 'deep-nebula';
  String _userName = 'User';
  bool _isLoggedIn = false;
  final List<int> _recent = [];
  final List<String> _recentlyListenedArtists = [];
  final List<String> _recommendedArtists = [];
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<PlayerState>? _playerStateSub;
  Duration _lastPosition = Duration.zero;
  double _playbackSpeed = 1.0;
  bool _autoplayEnabled = true;
  bool _notificationsEnabled = true;

  AppState() {
    _init();
  }

  Future<void> _init() async {
    // load prefs
    final prefs = await SharedPreferences.getInstance();
    _currentTheme = prefs.getString('theme') ?? _currentTheme;
    _userName = prefs.getString('userName') ?? _userName;
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    final recents = prefs.getStringList('recents');
    if (recents != null) {
      _recent.clear();
      _recent.addAll(
        recents.map((s) => int.tryParse(s) ?? -1).where((i) => i >= 0),
      );
    }

    // Notify listeners so UI picks up persisted theme/recents after async load
    notifyListeners();

    // load playback & preference settings
    _playbackSpeed = prefs.getDouble('playbackSpeed') ?? _playbackSpeed;
    _autoplayEnabled = prefs.getBool('autoplayEnabled') ?? _autoplayEnabled;
    _notificationsEnabled =
        prefs.getBool('notificationsEnabled') ?? _notificationsEnabled;

    // apply playback speed to player
    try {
      await _player.setSpeed(_playbackSpeed);
    } catch (e) {
      // ignore if player not ready
    }

    // listen for completion to implement autoplay behavior
    _playerStateSub = _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        if (_autoplayEnabled) {
          playNext();
        } else {
          _isPlaying = false;
          notifyListeners();
        }
      }
    });

    // listen to position to accrue points while playing
    _posSub = _player.positionStream.listen((pos) {
      if (!_isPlaying) {
        _lastPosition = pos;
        return;
      }
      final delta = pos - _lastPosition;
      if (delta.inSeconds >= 5) {
        // for every 30 seconds streamed, award 10 points
        // accumulate delta into lastPosition and compute awards
        final awards = delta.inSeconds ~/ 30;
        if (awards > 0) {
          points += awards * 10;
          _lastPosition = pos;
          notifyListeners();
        }
      }
    });
  }

  // Rewards
  int points = MockData.rewards.points;
  double cash = MockData.rewards.cash;

  Song? get currentSong => _currentSong;
  int get currentIndex => _currentIndex;
  bool get isPlaying => _isPlaying;
  String get userName => _userName;
  bool get isLoggedIn => _isLoggedIn;
  List<String> get recentlyListenedArtists => _recentlyListenedArtists;
  List<String> get recommendedArtists => _recommendedArtists;

  ThemeData get themeData {
    // Define palettes inspired by the HTML mock
    switch (_currentTheme) {
      case 'retro-wave':
        final surface = const Color(0xFF380C6D);
        final text = const Color(0xFFFFFAFF);
        final accent = const Color(0xFFFF33A1);
        final card = const Color(0xFF5C1D8D);
        final scheme = ColorScheme(
          brightness: Brightness.dark,
          primary: accent,
          onPrimary: Colors.white,
          secondary: accent,
          onSecondary: Colors.white,
          surface: surface,
          onSurface: text,
          error: Colors.red,
          onError: Colors.white,
          primaryContainer: card,
          onPrimaryContainer: Colors.white,
          secondaryContainer: card,
          onSecondaryContainer: Colors.white,
          tertiary: accent,
          onTertiary: Colors.white,
        );
        return ThemeData.from(colorScheme: scheme, useMaterial3: true);
      case 'serene-flow':
        final surface = const Color(0xFFFFFFFF);
        final text = const Color(0xFF1F2937);
        final accent = const Color(0xFF10B981);
        final card = const Color(0xFFE5E7EB);
        final scheme = ColorScheme(
          brightness: Brightness.light,
          primary: accent,
          onPrimary: Colors.white,
          secondary: accent,
          onSecondary: Colors.white,
          surface: surface,
          onSurface: text,
          error: Colors.red,
          onError: Colors.white,
          primaryContainer: card,
          onPrimaryContainer: text,
          secondaryContainer: card,
          onSecondaryContainer: text,
          tertiary: accent,
          onTertiary: text,
        );
        return ThemeData.from(colorScheme: scheme, useMaterial3: true);
      case 'deep-nebula':
      default:
        final surface = const Color(0xFF1B1A31);
        final text = const Color(0xFFEBEBFF);
        final accent = const Color(0xFF6C63FF);
        final card = const Color(0xFF282645);
        final scheme = ColorScheme(
          brightness: Brightness.dark,
          primary: accent,
          onPrimary: Colors.white,
          secondary: accent,
          onSecondary: Colors.white,
          surface: surface,
          onSurface: text,
          error: Colors.red,
          onError: Colors.white,
          primaryContainer: card,
          onPrimaryContainer: Colors.white,
          secondaryContainer: card,
          onSecondaryContainer: Colors.white,
          tertiary: accent,
          onTertiary: Colors.white,
        );
        return ThemeData.from(colorScheme: scheme, useMaterial3: true);
    }
  }

  String get currentThemeKey => _currentTheme;

  List<Song> get recents => _recent.map((i) => songs[i]).toList();

  Future<void> setTheme(String themeKey) async {
    _currentTheme = themeKey;
    // persist - await to increase likelihood the value is written before app exit
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', themeKey);
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    _userName = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', name);
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    // Simple mock login: store email and mark as logged in
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userEmail', email);
    await prefs.setBool('isLoggedIn', true);
    _isLoggedIn = true;
    notifyListeners();
  }

  Future<void> signup(String email, String password) async {
    // Simple mock signup: store email and mark as logged in
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userEmail', email);
    await prefs.setBool('isLoggedIn', true);
    _isLoggedIn = true;
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    _isLoggedIn = false;
    notifyListeners();
  }

  Future<void> clearCache() async {
    // Clear only temporary cache data (recents), not user settings or login info
    final prefs = await SharedPreferences.getInstance();
    _recent.clear();
    await prefs.setStringList('recents', []);
    notifyListeners();
  }

  Future<void> playSong(int index) async {
    _currentIndex = index;
    _currentSong = songs[index];
    _isPlaying = true;
    // update recents (unique, most-recent-first)
    _recent.remove(index);
    _recent.insert(0, index);
    if (_recent.length > 10) _recent.removeLast();
    // persist recents
    SharedPreferences.getInstance().then(
      (prefs) => prefs.setStringList(
        'recents',
        _recent.map((e) => e.toString()).toList(),
      ),
    );

    // Track recently listened artists
    final artist = _currentSong!.artist;
    _recentlyListenedArtists.remove(artist);
    _recentlyListenedArtists.insert(0, artist);
    if (_recentlyListenedArtists.length > 5) {
      _recentlyListenedArtists.removeLast();
    }

    // Generate recommended artists based on recently listened
    _generateRecommendedArtists();

    // Notify UI immediately so mini-player appears while audio loads.
    notifyListeners();

    // load audio and play (may take time); keep notifying after load completes
    try {
      await _player.setUrl(_currentSong!.audioUrl);
      // ensure speed applied after loading the source
      await _player.setSpeed(_playbackSpeed);
      await _player.play();
      _lastPosition = Duration.zero;
      notifyListeners();
    } catch (e) {
      // ignore errors for now but still notify to update any playback state
      notifyListeners();
    }
  }

  void _generateRecommendedArtists() {
    // Generate recommendations based on recently listened artists
    _recommendedArtists.clear();
    final allArtists = songs.map((s) => s.artist).toSet().toList();
    final recentArtistSet = _recentlyListenedArtists.toSet();

    // Filter out recently listened and add others as recommendations
    final recommendations = allArtists
        .where((artist) => !recentArtistSet.contains(artist))
        .take(5)
        .toList();

    _recommendedArtists.addAll(recommendations);
  }

  double get playbackSpeed => _playbackSpeed;
  bool get autoplayEnabled => _autoplayEnabled;
  bool get notificationsEnabled => _notificationsEnabled;

  Future<void> setPlaybackSpeed(double v) async {
    _playbackSpeed = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('playbackSpeed', v);
    try {
      await _player.setSpeed(v);
    } catch (e) {
      // ignore
    }
    notifyListeners();
  }

  Future<void> setAutoplayEnabled(bool v) async {
    _autoplayEnabled = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('autoplayEnabled', v);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool v) async {
    _notificationsEnabled = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', v);
    notifyListeners();
  }

  /// Play the next song in the list (wraps to start).
  Future<void> playNext() async {
    if (songs.isEmpty) return;
    final next = (_currentIndex + 1) % songs.length;
    await playSong(next);
  }

  /// Play the previous song in the list (wraps to end).
  Future<void> playPrevious() async {
    if (songs.isEmpty) return;
    final prev = (_currentIndex - 1 + songs.length) % songs.length;
    await playSong(prev);
  }

  void togglePlay() {
    _isPlaying = !_isPlaying;
    if (_isPlaying) {
      _player.play();
    } else {
      _player.pause();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _playerStateSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  bool redeem(RedemptionOption option) {
    if (points >= option.costPoints) {
      points -= option.costPoints;
      cash = points / 1000.0; // conversion as placeholder
      notifyListeners();
      return true;
    }
    return false;
  }
}
