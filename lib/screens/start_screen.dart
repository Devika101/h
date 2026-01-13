import 'package:flutter/material.dart';
import 'avatar_selection_screen.dart';

class StartScreen extends StatefulWidget {
  final void Function(String name, String avatarPath) onComplete;

  const StartScreen({super.key, required this.onComplete});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  String? _avatarPath;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const AvatarSelectionScreen()),
    );
    if (result != null) {
      setState(() => _avatarPath = result);
    }
  }

  void _continue() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty || _avatarPath == null) return;
    widget.onComplete(name, _avatarPath!);
  }

  @override
  Widget build(BuildContext context) {
    final canContinue = _nameCtrl.text.trim().isNotEmpty && _avatarPath != null;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Text(
                'Welcome!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Choose an avatar and a name to get started.'),
              const SizedBox(height: 24),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Player name',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: _pickAvatar,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundImage: _avatarPath != null ? AssetImage(_avatarPath!) : null,
                        child: _avatarPath == null ? const Icon(Icons.person_outline) : null,
                      ),
                      const SizedBox(width: 14),
                      Text(
                        _avatarPath == null ? 'Pick an avatar' : 'Avatar selected',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: canContinue ? _continue : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Continue'),
              ),
              const SizedBox(height: 8),
              Text(
                'You can change these later by restarting the app.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black54),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

