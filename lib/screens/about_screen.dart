import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Version could be read from package metadata; using placeholder here.
    const version = '0.1.0 (dev)';
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'StreamMix',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('Developer:'),
            const SizedBox(height: 4),
            const Text('', style: TextStyle(fontStyle: FontStyle.italic)),
            const SizedBox(height: 12),
            Text('Version: $version'),
            const SizedBox(height: 24),
            const Text(
              'About the app',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'StreamMix is a lightweight prototype music streaming app with a points-for-streaming rewards feature.',
            ),
          ],
        ),
      ),
    );
  }
}
