import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/lan_network_service.dart';

/// Simple Tic Tac Toe (3x3) using LANNetworkService
/// - Host = 'host' (X) and starts the game
/// - Client = 'client' (O)
/// - Uses JSON messages sent via network.send(jsonEncode(...))
/// - Handles incoming messages via network.onMessage

class TicTacToeScreen extends StatefulWidget {
  final LANNetworkService net;
  final String player; // 'host' or 'client'

  const TicTacToeScreen({Key? key, required this.net, required this.player})
    : super(key: key);

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  List<String> board = List<String>.filled(9, '');
  String currentTurn = 'host'; // host starts
  String status = '';

  @override
  void initState() {
    super.initState();
    status = 'Your symbol: ${symbolFor(widget.player)}';

    // Listen for moves and control messages from network
    widget.net.onMessage = (Map<String, dynamic> msg) {
      try {
        if (msg['game'] == 'tic_tac_toe') {
          final t = msg['type'] as String?;
          if (t == 'move') {
            final idx = (msg['data']?['index']) as int?;
            final from = msg['player'] as String?;
            if (idx != null && from != null) {
              _applyMoveFromNetwork(idx, from);
            }
          } else if (t == 'reset') {
            final who = msg['player'] as String?;
            // Apply reset locally (do not re-broadcast)
            _resetGame();
            setState(() => status = 'Reset by ${who ?? 'remote'}');
          }
        }
      } catch (e) {
        print('[TTT] Error handling message: $e');
      }
    };
  }

  String symbolFor(String player) => player == 'host' ? 'X' : 'O';

  void _applyMoveFromNetwork(int idx, String from) {
    // validate and apply
    if (idx < 0 || idx >= 9) return;
    if (board[idx].isNotEmpty) return; // already taken

    setState(() {
      board[idx] = symbolFor(from);
      currentTurn = (from == 'host') ? 'client' : 'host';
      status = 'Last move: ${from}';
    });
  }

  void _onCellTap(int idx) {
    if (board[idx].isNotEmpty) return;
    if (currentTurn != widget.player) return; // not your turn

    // make local move
    setState(() {
      board[idx] = symbolFor(widget.player);
      currentTurn = (widget.player == 'host') ? 'client' : 'host';
    });

    // send move via LAN as JSON
    final msg = {
      'game': 'tic_tac_toe',
      'type': 'move',
      'player': widget.player,
      'data': {'index': idx},
    };
    widget.net.send(jsonEncode(msg));
  }

  void _resetGame() {
    setState(() {
      board = List<String>.filled(9, '');
      currentTurn = 'host';
      status = 'Your symbol: ${symbolFor(widget.player)}';
    });
  }

  /// Send a reset message to other peer and reset locally
  void _sendReset() {
    // Local reset
    _resetGame();

    // Notify remote peer
    final msg = {
      'game': 'tic_tac_toe',
      'type': 'reset',
      'player': widget.player,
      'data': {},
    };
    widget.net.send(jsonEncode(msg));
  }

  String? _checkWinner() {
    final lines = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ];
    for (final l in lines) {
      final a = board[l[0]];
      final b = board[l[1]];
      final c = board[l[2]];
      if (a.isNotEmpty && a == b && b == c) return a;
    }
    if (!board.contains('')) return 'draw';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final winner = _checkWinner();
    final isYourTurn = currentTurn == widget.player && winner == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tic Tac Toe'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _sendReset),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFF2F7), Color(0xFFF7F1FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'You: ${symbolFor(widget.player)}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isYourTurn
                                ? const Color(0xFFD8F3E2)
                                : Colors.grey.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.bolt_rounded,
                                size: 16,
                                color: isYourTurn
                                    ? const Color(0xFF1B8150)
                                    : Colors.grey[600],
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isYourTurn ? 'Your turn' : 'Waiting',
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(color: Colors.black87),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      status.isEmpty ? 'Take the winning line!' : status,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.black54),
                    ),
                    if (winner != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: winner == 'draw'
                              ? const Color(0xFFE6DBFF)
                              : const Color(0xFFF6C6D6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              winner == 'draw'
                                  ? Icons.handshake_rounded
                                  : Icons.emoji_events_rounded,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              winner == 'draw' ? 'Draw!' : 'Winner: $winner',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 18),
                          ),
                        ],
                      ),
                      child: GridView.count(
                        crossAxisCount: 3,
                        padding: const EdgeInsets.all(16),
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        children: List.generate(9, (i) {
                          final mark = board[i];
                          return GestureDetector(
                            onTap: winner == null ? () => _onCellTap(i) : null,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: Colors.black12,
                                  width: 1.4,
                                ),
                                color: mark.isEmpty
                                    ? Colors.white
                                    : (mark == 'X'
                                          ? const Color(0xFFFFF2F7)
                                          : const Color(0xFFD8F3E2)),
                              ),
                              child: Center(
                                child: AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 160),
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w800,
                                    color: mark == 'X'
                                        ? const Color(0xFFF18AB7)
                                        : const Color(0xFF2E7D5A),
                                  ),
                                  child: Text(mark),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
