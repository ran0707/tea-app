// widgets/greetings_header.dart

import 'package:app_1/core/localization/language_controller.dart';
import 'package:app_1/core/localization/translation_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class GreetingHeader extends StatelessWidget {
  const GreetingHeader({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch the language controller to trigger a rebuild on language change
    final currentLang = context.watch<LanguageController>().lang;
    final greetingText = _getGreeting();
    final iconAsset = _getGreetingIconAsset();

    return FutureBuilder<String>(
      future: translationService.translate(greetingText, currentLang),
      builder: (context, snapshot) {
        final translatedText = snapshot.data ?? greetingText;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              translatedText,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
                fontSize: 18,
                fontFamily: 'Roboto',
              ),
            ),
            const SizedBox(width: 10),
            Image.asset(
              iconAsset,
              height: 28,
              width: 28,
              errorBuilder: (context, error, StackTrace) {
                return const Icon(Icons.error, size: 18, color: Colors.red);
              },
            ),
          ],
        );
      },
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _getGreetingIconAsset() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'assets/icons/sunrise.jpg';
    if (hour < 17) return 'assets/icons/summer.jpg';
    return 'assets/icons/half-moon.jpg';
  }
}
