import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';

class GenreDetailScreen extends StatelessWidget {
  final String genre;

  const GenreDetailScreen({super.key, required this.genre});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    // Filter songs by genre
    final songsInGenre = appState.songs
        .where((song) => song.genre == genre)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(genre),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: songsInGenre.isEmpty
          ? Center(
              child: Text(
                'No songs in $genre',
                style: TextStyle(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: songsInGenre.length,
              itemBuilder: (context, index) {
                final song = songsInGenre[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        song.cover,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      song.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(song.artist),
                    trailing: IconButton(
                      icon: const Icon(Icons.play_arrow),
                      color: Theme.of(context).colorScheme.primary,
                      onPressed: () {
                        final originalIndex = appState.songs.indexOf(song);
                        if (originalIndex >= 0) {
                          appState.playSong(originalIndex);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Playing ${song.title}')),
                          );
                        }
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
