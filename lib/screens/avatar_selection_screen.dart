import 'package:flutter/material.dart';

class AvatarSelectionScreen extends StatelessWidget {
  const AvatarSelectionScreen({super.key});

  static const List<String> _avatarPaths = [
    'assets/a1.jpg',
    'assets/a2.jpg',
    'assets/a3.png',
    'assets/a4.png',
    'assets/a5.png',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Avatar'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Pick an avatar before you jump into a lobby.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                ),
                itemCount: _avatarPaths.length,
                itemBuilder: (context, index) {
                  final path = _avatarPaths[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(context, path);
                    },
                    child: Hero(
                      tag: 'avatar_$path',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          path,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

