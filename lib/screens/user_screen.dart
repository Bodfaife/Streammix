import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import 'package:provider/provider.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  final TextEditingController _nameCtl = TextEditingController();
  String _created = '';
  String _accountType = 'free';
  List<String> _playlists = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('userName') ?? 'User';
    final created = prefs.getString('userCreated') ?? '';
    final acc = prefs.getString('accountType') ?? 'free';
    final pls = prefs.getStringList('userPlaylists') ?? [];
    if (created.isEmpty) {
      final now = DateTime.now().toIso8601String();
      await prefs.setString('userCreated', now);
      if (!mounted) return;
      setState(() {
        _created = now;
      });
    } else {
      if (!mounted) return;
      setState(() {
        _created = created;
      });
    }
    if (!mounted) return;
    setState(() {
      _nameCtl.text = name;
      _accountType = acc;
      _playlists = pls;
    });
  }

  Future<void> _saveName() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final appState = Provider.of<AppState>(context, listen: false);
    await appState.setUserName(_nameCtl.text.trim());
    if (!mounted) return;
    messenger?.showSnackBar(const SnackBar(content: Text('Name saved')));
  }

  Future<void> _addPlaylist() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) {
        final ctl = TextEditingController();
        return AlertDialog(
          title: const Text('New playlist'),
          content: TextField(
            controller: ctl,
            decoration: const InputDecoration(hintText: 'Playlist name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, ctl.text.trim()),
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
    if (name != null && name.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      _playlists.add(name);
      await prefs.setStringList('userPlaylists', _playlists);
      if (!mounted) return;
      setState(() {});
    }
  }

  String _formatDate(String isoString) {
    if (isoString.isEmpty) return 'Unknown';
    try {
      final date = DateTime.parse(isoString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Unknown';
    }
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Text(
              'Account',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameCtl,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _saveName,
              child: const Text('Save name'),
            ),
            const SizedBox(height: 12),
            Text('Created: ${_formatDate(_created)}'),
            const SizedBox(height: 12),
            const Text(
              'Account type',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              _accountType == 'premium' ? 'Premium' : 'Free',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: _accountType == 'premium'
                    ? Colors.amber
                    : Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Playlists',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ..._playlists.map((p) => ListTile(title: Text(p))),
            TextButton.icon(
              onPressed: _addPlaylist,
              icon: const Icon(Icons.add),
              label: const Text('Add playlist'),
            ),
          ],
        ),
      ),
    );
  }
}
