import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';

class PlaylistScreen extends StatelessWidget {
  final String title;
  final List<int> songIndices;

  const PlaylistScreen({
    super.key,
    required this.title,
    required this.songIndices,
  });

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView.builder(
        itemCount: songIndices.length,
        itemBuilder: (context, idx) {
          final sIndex = songIndices[idx];
          final s = appState.songs[sIndex];
          return ListTile(
            leading: Image.network(
              s.cover,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
            ),
            title: Text(
              s.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(s.artist),
            trailing: IconButton(
              icon: const Icon(Icons.play_arrow),
              onPressed: () {
                appState.playSong(sIndex);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Playing ${s.title}')));
              },
            ),
          );
        },
      ),
    );
  }
}
