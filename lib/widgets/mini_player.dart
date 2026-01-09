import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import 'package:logger/logger.dart';

// Create a logger instance (you can also make this global)
final logger = Logger();

class MiniPlayer extends StatefulWidget {
  final VoidCallback? onTap;
  const MiniPlayer({super.key, this.onTap});

  @override
  State<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends State<MiniPlayer> {
  Future<void> _playNextAndNotify(AppState appState) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    await appState.playNext();
    if (!mounted) return;

    messenger?.showSnackBar(
      const SnackBar(content: Text('Playing next track')),
    );
  }

  Future<void> _playPrevAndNotify(AppState appState) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    await appState.playPrevious();
    if (!mounted) return;

    messenger?.showSnackBar(
      const SnackBar(content: Text('Playing previous track')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: true);
    final song = appState.currentSong;

    // Replace print() with logger
    logger.d(
      'MiniPlayer build - currentSong: ${song?.title}, isPlaying: ${appState.isPlaying}',
    );

    if (song == null) {
      logger.w('MiniPlayer: song is null, returning shrink');
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: widget.onTap,
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0.0;
        if (v < -100) {
          _playNextAndNotify(appState);
        } else if (v > 100) {
          _playPrevAndNotify(appState);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withValues(
            alpha: Theme.of(context).brightness == Brightness.dark ? 0.18 : 0.9,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                song.cover,
                width: 12,
                height: 12,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    song.artist,
                    style: TextStyle(
                      fontSize: 4,
                      color:
                          (Theme.of(context).textTheme.bodySmall?.color ??
                                  (Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Colors.white70
                                      : Colors.black54))
                              .withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(appState.isPlaying ? Icons.pause : Icons.play_arrow),
              color: Theme.of(context).colorScheme.onSurface,
              onPressed: () => appState.togglePlay(),
            ),
          ],
        ),
      ),
    );
  }
}
