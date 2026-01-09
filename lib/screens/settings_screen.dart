import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _lowDataMode = false;
  String _downloadPref = 'wifi';

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _lowDataMode = prefs.getBool('lowDataMode') ?? false;
      _downloadPref = prefs.getString('downloadPref') ?? 'wifi';
    });
  }

  Future<void> _saveLowDataMode(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('lowDataMode', v);
    setState(() => _lowDataMode = v);
  }

  Future<void> _saveDownloadPref(String v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('downloadPref', v);
    setState(() => _downloadPref = v);
  }

  Widget themeButton(AppState appState, String key, String label) {
    final isActive = appState.currentThemeKey == key;
    final accent = Theme.of(context).colorScheme.primary;
    return OutlinedButton(
      onPressed: () => appState.setTheme(key),
      style: OutlinedButton.styleFrom(
        backgroundColor: isActive ? accent : Colors.transparent,
        foregroundColor: isActive
            ? Colors.white
            : Theme.of(context).colorScheme.onSurface,
        side: BorderSide(
          color: isActive
              ? accent
              : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.12),
        ),
      ),
      child: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Text(
              'Theme',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                themeButton(appState, 'deep-nebula', 'Deep Nebula'),
                const SizedBox(width: 8),
                themeButton(appState, 'retro-wave', 'Retro Wave'),
                const SizedBox(width: 8),
                themeButton(appState, 'serene-flow', 'Serene Flow'),
              ],
            ),
            const SizedBox(height: 24),

            const Text(
              'Playback',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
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

            const Text(
              'Data & Downloads',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Low data mode'),
              subtitle: const Text('Reduce streaming quality to save data'),
              value: _lowDataMode,
              onChanged: (v) => _saveLowDataMode(v),
            ),
            const SizedBox(height: 8),
            const Text(
              'Download preference',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _downloadPref,
              items: const [
                DropdownMenuItem(value: 'wifi', child: Text('Wi‑Fi only')),
                DropdownMenuItem(value: 'mobile', child: Text('Mobile data')),
                DropdownMenuItem(value: 'both', child: Text('Wi‑Fi & Mobile')),
              ],
              onChanged: (v) {
                if (v != null) _saveDownloadPref(v);
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Other',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Consumer<AppState>(
              builder: (context, appState, _) {
                return Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.play_circle_outline),
                      title: const Text('Autoplay next track'),
                      trailing: Switch(
                        value: appState.autoplayEnabled,
                        onChanged: (v) => appState.setAutoplayEnabled(v),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.notifications),
                      title: const Text('Notifications'),
                      trailing: Switch(
                        value: appState.notificationsEnabled,
                        onChanged: (v) => appState.setNotificationsEnabled(v),
                      ),
                    ),
                    const Divider(height: 24),
                    ListTile(
                      leading: const Icon(Icons.delete_outline),
                      title: const Text('Clear cache'),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Clear cache?'),
                            content: const Text(
                              'This will delete all saved data including your profile.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  appState.clearCache();
                                  Navigator.pop(context);
                                  Navigator.pop(context); // Close settings
                                },
                                child: const Text('Clear'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.logout),
                      title: const Text('Log out'),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Log out?'),
                            content: const Text(
                              'You will be logged out and returned to the login screen.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  appState.logout();
                                  Navigator.pop(context);
                                  Navigator.pop(context); // Close settings
                                },
                                child: const Text('Log out'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
