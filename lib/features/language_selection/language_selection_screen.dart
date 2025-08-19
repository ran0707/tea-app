// features/language/language_selection_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/localization/language_controller.dart';
import '../../core/localization/translation_service.dart';
import '../home/home_screen.dart';

class LanguageSelectionScreen extends StatelessWidget {
  final bool firstRun;
  const LanguageSelectionScreen({super.key, this.firstRun = false});

  static const items = [
    ['en', 'English'],
    ['ta', 'தமிழ்'],
    ['hi', 'हिन्दी'],
    ['bn', 'বাংলা'],
    ['mr', 'मराठी'],
    ['te', 'తెలుగు'],
    ['as', 'অসমীয়া'],
  ];
  static String labelFor(String code) {
    for (final row in items) {
      if (row[0] == code) return row[1];
    }
    return code; // Fallback to code if not found
  }

  Future<void> _select(BuildContext context, String code) async {
    await context.read<LanguageController>().setLang(code);
    if (!context.mounted) return;

    if (firstRun) {
      final sp = await SharedPreferences.getInstance();
      await sp.setBool('onboarded', true);
      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageController>().lang;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Choose Language',
          style: TextStyle(color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final code = items[i][0]!;
            final label = items[i][1]!;

            return ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              title: Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: FutureBuilder<String>(
                future: translationService.translate('Hello', code),
                builder: (_, snap) => Text(
                  snap.data == null && code != 'en'
                      ? '...'
                      : (snap.data ?? 'Hello'),
                  style: const TextStyle(color: Colors.black54),
                ),
              ),
              leading: Radio<String>(
                value: code,
                groupValue: lang,
                onChanged: (_) => _select(context, code),
                activeColor: const Color(0xFF27634A),
              ),
              trailing: code == lang
                  ? const Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF27634A),
                    )
                  : const SizedBox.shrink(),
              onTap: () => _select(context, code),
            );
          },
        ),
      ),
    );
  }
}
