import 'dart:math' as math;
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onHostTap;
  final VoidCallback onJoinTap;
  final String playerName;
  final String avatarPath;
  final List<Map<String, dynamic>> leaderboard;

  const HomeScreen({
    Key? key,
    required this.onHostTap,
    required this.onJoinTap,
    required this.playerName,
    required this.avatarPath,
    required this.leaderboard,
  }) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  String? _pressedId;

  final List<_GameCardData> _games = const [
    _GameCardData(
      id: 'tic',
      title: 'Tic Tac Toe',
      subtitle: 'Classic duel, LAN ready.',
      icon: Icons.grid_view_rounded,
      imagePath: 'assets/tictactoe.png',
      accent: Color(0xFF8AB8FF),
      bubble: Color(0xFFEEF3FF),
    ),
    _GameCardData(
      id: 'reaction',
      title: 'Reaction Dash',
      subtitle: 'Tap first, brag later.',
      icon: Icons.flash_on_rounded,
      imagePath: 'assets/reactiontime.png',
      accent: Color(0xFF8CD7B5),
      bubble: Color(0xFFE9F7F1),
    ),
    _GameCardData(
      id: 'host',
      title: 'Host a Lobby',
      subtitle: 'Invite friends instantly.',
      icon: Icons.wifi_tethering_rounded,
      accent: Color(0xFFF3A3C4),
      bubble: Color(0xFFFFEEF4),
    ),
    _GameCardData(
      id: 'join',
      title: 'Join a Friend',
      subtitle: 'Hop into their room.',
      icon: Icons.meeting_room_rounded,
      accent: Color(0xFFB6A5FF),
      bubble: Color(0xFFF1EDFF),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleCardTap(_GameCardData data) async {
    setState(() => _pressedId = data.id);
    await Future.delayed(const Duration(milliseconds: 120));
    setState(() => _pressedId = null);

    if (!mounted) return;
    _showGameSheet(data);
  }

  void _showGameSheet(_GameCardData data) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.12),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: data.bubble,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Center(
                          child: data.imagePath != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: Image.asset(
                                    data.imagePath!,
                                    width: 56,
                                    height: 56,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Icon(
                                      data.icon,
                                      color: data.accent,
                                      size: 40,
                                    ),
                                  ),
                                )
                              : Icon(
                                  data.icon,
                                  color: data.accent,
                                  size: 40,
                                ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(data.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(
                              data.subtitle,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _SoftActionButton(
                          label: 'Host',
                          color: const Color(0xFFF6C6D6),
                          onTap: () {
                            Navigator.pop(ctx);
                            widget.onHostTap();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SoftActionButton(
                          label: 'Join',
                          color: const Color(0xFFDEE6FF),
                          onTap: () {
                            Navigator.pop(ctx);
                            widget.onJoinTap();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Cards glow and bounce on tap, then slide into the game.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _PastelBackground(),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(context)),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildGameCard(_games[index], index),
                      childCount: _games.length,
                    ),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.9,
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: _buildPlayerStrip(context)),
                const SliverToBoxAdapter(child: SizedBox(height: 22)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: AssetImage(widget.avatarPath),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hi, ${widget.playerName}!',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pick a game or host a lobby.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.65),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search, color: Color(0xFFB590A5)),
                      const SizedBox(width: 10),
                      Text(
                        'Find a game or friend',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black45),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6C6D6),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.pink.withOpacity(0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(Icons.notifications_none_rounded, color: Color(0xFF7A405A)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildLeaderboard(context),
        ],
      ),
    );
  }

  Widget _buildGameCard(_GameCardData data, int index) {
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        0.05 * index,
        math.min(0.6 + 0.1 * index, 1.0),
        curve: Curves.easeOutBack,
      ),
    );

    final isPressed = _pressedId == data.id;

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero).animate(curved),
        child: AnimatedScale(
          scale: isPressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 130),
          curve: Curves.easeOut,
          child: GestureDetector(
            onTapDown: (_) => setState(() => _pressedId = data.id),
            onTapCancel: () => setState(() => _pressedId = null),
            onTap: () => _handleCardTap(data),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.82),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.pink.withOpacity(0.08),
                    blurRadius: isPressed ? 10 : 18,
                    offset: const Offset(0, 12),
                  ),
                  BoxShadow(
                    color: Colors.white.withOpacity(0.7),
                    blurRadius: 18,
                    offset: const Offset(-4, -6),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: data.bubble,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Center(
                          child: data.imagePath != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: Image.asset(
                                    data.imagePath!,
                                    width: 56,
                                    height: 56,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Icon(
                                      data.icon,
                                      color: data.accent,
                                      size: 40,
                                    ),
                                  ),
                                )
                              : Icon(
                                  data.icon,
                                  color: data.accent,
                                  size: 40,
                                ),
                        ),
                      ),
                      const Spacer(),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 320),
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: isPressed ? data.accent : data.accent.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: data.accent.withOpacity(0.4),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    data.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF3C2F3F),
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    data.subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black54),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.person_outline_rounded, size: 18, color: Colors.black45),
                      const SizedBox(width: 6),
                      Text('Multiplayer', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.black54)),
                      const Spacer(),
                      Icon(Icons.chevron_right_rounded, color: data.accent.withOpacity(0.8)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeaderboard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.75),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.leaderboard_rounded, color: Color(0xFF7A405A)),
              const SizedBox(width: 8),
              Text(
                'Leaderboard',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...widget.leaderboard.map((entry) {
            final name = entry['name']?.toString() ?? 'Player';
            final score = entry['score'] is int ? entry['score'] as int : 0;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: const Color(0xFFF6C6D6),
                    child: Text(name.characters.first.toUpperCase()),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(name, style: Theme.of(context).textTheme.bodyMedium),
                  ),
                  Text('$score pts', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPlayerStrip(BuildContext context) {
    final avatars = widget.leaderboard
        .map((p) => _PlayerChip(
              name: p['name']?.toString() ?? 'Player',
              color: const Color(0xFFF3A3C4),
              score: p['score'] is int ? p['score'] as int : 0,
            ))
        .toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 18,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            const Icon(Icons.groups_rounded, color: Color(0xFF7A405A)),
            const SizedBox(width: 10),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: avatars
                      .map(
                        (p) => Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: p,
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PastelBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFFFF2F7),
            Color(0xFFFFF8FB),
            Color(0xFFF7F1FF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -40,
            left: -20,
            child: _GlowCircle(color: Color(0xFFF6C6D6).withOpacity(0.6), size: 180),
          ),
          Positioned(
            bottom: 80,
            right: -30,
            child: _GlowCircle(color: const Color(0xFFE6DBFF), size: 160),
          ),
          Positioned(
            bottom: -60,
            left: 40,
            child: _GlowCircle(color: const Color(0xFFD8F3E2), size: 200),
          ),
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final Color color;
  final double size;
  const _GlowCircle({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.6),
            blurRadius: 60,
            spreadRadius: 10,
          ),
        ],
      ),
    );
  }
}

class _GameCardData {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String? imagePath;
  final Color accent;
  final Color bubble;

  const _GameCardData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.imagePath,
    required this.accent,
    required this.bubble,
  });
}

class _SoftActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SoftActionButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF3C2F3F),
                ),
          ),
        ),
      ),
    );
  }
}

class _PlayerChip extends StatefulWidget {
  final String name;
  final Color color;
  final int score;

  const _PlayerChip({required this.name, required this.color, required this.score});

  @override
  State<_PlayerChip> createState() => _PlayerChipState();
}

class _PlayerChipState extends State<_PlayerChip> with SingleTickerProviderStateMixin {
  late int _score;

  @override
  void initState() {
    super.initState();
    _score = widget.score;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: widget.color.withOpacity(0.22),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: widget.color.withOpacity(0.18),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: widget.color,
            child: Text(widget.name.characters.first, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.name, style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 0.2), end: Offset.zero).animate(anim),
                    child: child,
                  ),
                ),
                child: Text(
                  '+$_score pts',
                  key: ValueKey(_score),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.black54),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
