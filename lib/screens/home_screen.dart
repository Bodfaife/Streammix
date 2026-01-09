import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import 'playlist_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    String greeting() {
      final hour = DateTime.now().hour;
      if (hour >= 5 && hour < 12) return 'Good morning';
      if (hour >= 12 && hour < 17) return 'Good afternoon';
      if (hour >= 17 && hour < 21) return 'Good evening';
      return 'Good night';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: ListView(
        children: [
          // (Theme moved to Settings - accessible from the app drawer)
          const SizedBox(height: 8),

          const SizedBox(height: 8),
          Text(
            '${greeting()}, ${appState.userName}!',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // Featured Playlists (mockup cards)
          const Text(
            'Featured Playlists',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _featuredCard(context, 'Global Top 50'),
                const SizedBox(width: 12),
                _featuredCard(context, 'Discover Weekly'),
                const SizedBox(width: 12),
                _featuredCard(context, 'Throwback R&B'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Recents section
          if (appState.recents.isNotEmpty) ...[
            const Text(
              'Recents',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 120,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: appState.recents.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, idx) {
                  final s = appState.recents[idx];
                  return GestureDetector(
                    onTap: () {
                      final origIndex = appState.songs.indexOf(s);
                      if (origIndex >= 0) appState.playSong(origIndex);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            s.cover,
                            width: 96,
                            height: 96,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: 96,
                          child: Text(
                            s.title,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],

          const Text(
            'Recommended Tracks',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ...List.generate(appState.songs.length, (i) {
            final s = appState.songs[i];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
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
                  color: Theme.of(context).colorScheme.primary,
                  onPressed: () {
                    appState.playSong(i);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Playing ${s.title}')),
                    );
                  },
                ),
              ),
            );
          }),
          const SizedBox(height: 120),
        ],
      ),
    );
  }

  Widget _featuredCard(BuildContext context, String title) {
    return GestureDetector(
      onTap: () {
        // map title to playlist indices
        final appState = Provider.of<AppState>(context, listen: false);
        List<int> indices;
        switch (title) {
          case 'Discover Weekly':
            indices = List.generate(
              appState.songs.length.clamp(0, 2),
              (i) => i,
            );
            break;
          case 'Throwback R&B':
            final len = appState.songs.length;
            indices = [
              if (len >= 2) len - 2,
              if (len >= 1) len - 1,
            ].where((i) => i >= 0).toList();
            break;
          case 'Global Top 50':
          default:
            indices = List.generate(appState.songs.length, (i) => i);
            break;
        }
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PlaylistScreen(title: title, songIndices: indices),
          ),
        );
      },
      child: Container(
        width: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: Icon(
                  Icons.music_note,
                  size: 36,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  // theme buttons moved to SettingsScreen
}
