import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/host_screen.dart';
import 'screens/join_screen.dart';
import 'screens/start_screen.dart';
import 'services/lan_network_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LAN Game Hub',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF8FB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFEF7FA1),
          primary: const Color(0xFFF18AB7),
          secondary: const Color(0xFF8AB8FF),
          tertiary: const Color(0xFF8CD7B5),
          background: const Color(0xFFFFE7EC),
        ),
        textTheme: ThemeData.light().textTheme.apply(
              bodyColor: const Color(0xFF3C2F3F),
              displayColor: const Color(0xFF3C2F3F),
            ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          foregroundColor: Color(0xFF3C2F3F),
        ),
        cardColor: Colors.white.withOpacity(0.7),
        shadowColor: Colors.black.withOpacity(0.08),
        iconTheme: const IconThemeData(color: Color(0xFF3C2F3F)),
      ),
      home: const _Home(),
    );
  }
}

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  String? _playerName;
  String? _avatarPath;

  final List<Map<String, dynamic>> _leaderboard = [
    {'name': 'You', 'score': 12},
    {'name': 'Nova', 'score': 9},
    {'name': 'Milo', 'score': 7},
  ];

  void _setProfile(String name, String avatarPath) {
    setState(() {
      _playerName = name;
      _avatarPath = avatarPath;
      _leaderboard[0] = {'name': name, 'score': _leaderboard[0]['score'] ?? 0};
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_playerName == null || _avatarPath == null) {
      return StartScreen(onComplete: _setProfile);
    }

    return HomeScreen(
      playerName: _playerName!,
      avatarPath: _avatarPath!,
      leaderboard: _leaderboard,
      onHostTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HostScreen(
              onPlayerJoined: () {},
              onBackPressed: () {},
              avatarPath: _avatarPath!,
              playerName: _playerName!,
            ),
          ),
        );
      },
      onJoinTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => JoinScreen(
              networkService: LANNetworkService(),
              onConnected: () {},
              onBackPressed: () {},
              avatarPath: _avatarPath!,
              playerName: _playerName!,
            ),
          ),
        );
      },
    );
  }
}
