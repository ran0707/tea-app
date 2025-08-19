import 'package:app_1/features/language_selection/language_selection_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/localization/language_controller.dart';


class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  bool _notifications = true;
  bool _useCellular = true;
  double _ttsRate = 0.5; // 0.1 - 1.0

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final sp = await SharedPreferences.getInstance();
    setState(() {
      _notifications = sp.getBool('pref_notifications') ?? true;
      _useCellular = sp.getBool('pref_cellular') ?? true;
      _ttsRate = sp.getDouble('pref_tts_rate') ?? 0.5;
    });
  }

  Future<void> _savePrefs() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool('pref_notifications', _notifications);
    await sp.setBool('pref_cellular', _useCellular);
    await sp.setDouble('pref_tts_rate', _ttsRate);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageController>().lang;
    //final currentLangLabel = LanguageSelectionScreen.labelFor(lang);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Profile & Settings'),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: [
            // Profile block
            Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Color(0xFFE3F2FD),
                  child: Icon(Icons.person, color: Colors.black87, size: 28),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ranjith Kumar',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'ranjith@example.com',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                TextButton(onPressed: () {}, child: const Text('Edit')),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),

            // Language
            ListTile(
              leading: const Icon(Icons.language_rounded),
              title: const Text('Language'),
              //subtitle: Text(currentLangLabel),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LanguageSelectionScreen(),
                  ),
                );
                setState(() {}); // refresh subtitle after change
              },
            ),
            const Divider(),

            // App settings
            const Padding(
              padding: EdgeInsets.only(top: 4, bottom: 8),
              child: Text(
                'App Settings',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Notifications'),
              value: _notifications,
              onChanged: (v) {
                setState(() => _notifications = v);
                _savePrefs();
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Use cellular data'),
              subtitle: const Text(
                'Allow data usage when Wi‑Fi is unavailable',
              ),
              value: _useCellular,
              onChanged: (v) {
                setState(() => _useCellular = v);
                _savePrefs();
              },
            ),
            const SizedBox(height: 8),
            const Text(
              'Voice speed (TTS)',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            Slider(
              value: _ttsRate,
              min: 0.1,
              max: 1.0,
              divisions: 9,
              label: _ttsRate.toStringAsFixed(1),
              onChanged: (v) {
                setState(() => _ttsRate = v);
              },
              onChangeEnd: (_) => _savePrefs(),
            ),

            const SizedBox(height: 24),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: const Text('About'),
              subtitle: const Text('Smart Camellia • v1.0.0'),
              onTap: () {},
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                // TODO: add Supabase signOut if you enable auth later
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Signed out (demo)')),
                );
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sign out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red.shade700,
                side: BorderSide(color: Colors.red.shade200),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
