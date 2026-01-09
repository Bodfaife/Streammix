import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';

class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final song = appState.currentSong;

    if (song == null) {
      return const Center(
        child: Text('No song selected. Go to Home to pick a song!'),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              song.cover,
              width: 260,
              height: 260,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            song.title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            song.artist,
            style: TextStyle(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 18),
          const SizedBox(height: 18),

          // Playback speed control
          Consumer<AppState>(
            builder: (context, appState, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Playback speed: ${appState.playbackSpeed.toStringAsFixed(1)}x',
                  ),
                  Slider(
                    value: appState.playbackSpeed,
                    min: 0.5,
                    max: 2.0,
                    divisions: 15,
                    onChanged: (v) => appState.setPlaybackSpeed(v),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.skip_previous, size: 36),
                color: Theme.of(context).colorScheme.onSurface,
                onPressed: () => appState.playPrevious(),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(18),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                ),
                onPressed: () => appState.togglePlay(),
                child: Icon(
                  appState.isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 32,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(Icons.skip_next, size: 36),
                color: Theme.of(context).colorScheme.onSurface,
                onPressed: () => appState.playNext(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '+20 points earned while streaming 💎',
            style: TextStyle(
              color: Colors.teal.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
