// features/home/home_screen.dart

import 'package:app_1/core/localization/translation_service.dart';
import 'package:app_1/features/advisory/advisory_list_screen.dart';
import 'package:app_1/features/profile/user_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:app_1/core/localization/language_controller.dart';
import 'package:app_1/features/pest_gallery/pest_gallery_screen.dart';
import 'package:app_1/features/scan/scan_screen.dart';

import 'widgets/feature_card.dart';
import 'widgets/weather_card.dart';
import 'widgets/history_log.dart';
import 'widgets/smart_bottom_nav.dart';
import 'widgets/banner.dart';
import 'widgets/greetings_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentLang = context.watch<LanguageController>().lang;

    final logs = [
      PredictionLog(
        label: 'Healthy',
        date: '20/08/25',
        icon: Icons.eco_rounded,
        confidence: 0.97,
      ),
      PredictionLog(
        label: 'TMB Detected',
        date: '19/08/25',
        icon: Icons.bug_report_rounded,
        confidence: 0.87,
      ),
      PredictionLog(
        label: 'Red Spider',
        date: '18/08/25',
        icon: Icons.bug_report_outlined,
        confidence: 0.75,
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 58,
        titleSpacing: 0,
        title: const Padding(
          padding: EdgeInsets.only(left: 14),
          child: GreetingHeader(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18.0),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const UserProfileScreen(),
                  ),
                );
              },
            child: CircleAvatar(
              backgroundColor: const Color(0xFFE3F2FD),
              radius: 21,
              child: Icon(Icons.person, color: Colors.black87, size: 22),
            ),
          ),
          )
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FutureBuilder<String>(
                      future: translationService.translate(
                        'Pest Gallery',
                        currentLang,
                      ),
                      builder: (context, snapshot) {
                        return FeatureCard(
                          title: snapshot.data ?? 'Pest Gallery',
                          icon: Symbols.pest_control,
                          color: const Color.fromARGB(255, 250, 166, 70),
                          textColor: Colors.black,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PestGalleryScreen(),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: FutureBuilder<String>(
                      future: translationService.translate(
                        'Advisory',
                        currentLang,
                      ),
                      builder: (context, snapshot) {
                        return FeatureCard(
                          title: snapshot.data ?? 'Advisory',
                          icon: Symbols.support_agent_rounded,
                          color: const Color.fromARGB(255, 68, 192, 124),
                          textColor: Colors.black,
                          onTap: () {
                             Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AdvisoryListScreen(),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: FutureBuilder<String>(
                      future: translationService.translate(
                        'Tea Market',
                        currentLang,
                      ),
                      builder: (context, snapshot) {
                        return FeatureCard(
                          title: snapshot.data ?? 'Tea Market',
                          icon: Symbols.psychiatry,
                          color: const Color(0xFFee6055),
                          textColor: Colors.black,
                          onTap: () {},
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const WeatherCardLive(),
              const SizedBox(height: 24),
              // This banner needs to be translated also, use the same FutureBuilder pattern
              const HowToScanBanner(),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    FutureBuilder<String>(
                      future: translationService.translate(
                        'Prediction History',
                        currentLang,
                      ),
                      builder: (context, snapshot) {
                        return Text(
                          snapshot.data ?? 'Prediction History',
                          style: const TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                            fontFamily: 'Roboto',
                          ),
                        );
                      },
                    ),
                    GestureDetector(
                      onTap: () {},
                      child: FutureBuilder<String>(
                        future: translationService.translate(
                          'See more',
                          currentLang,
                        ),
                        builder: (context, snapshot) {
                          return Text(
                            snapshot.data ?? 'See more',
                            style: const TextStyle(
                              color: Color(0xFF1976D2),
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              HistoryLog(logs: logs, showDivider: true),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
      floatingActionButton: SafeArea(
        minimum: const EdgeInsets.only(bottom: 8),
        child: FloatingActionButton(
          backgroundColor: const Color(0xFF388E3C),
          elevation: 0,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ScanScreen()),
            );
          },
          child: const Icon(
            Symbols.camera_alt_rounded,
            size: 28,
            color: Colors.white,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SmartBottomNav(selectedIndex: 0, onTabSelected: (i) {}),
        ),
      ),
    );
  }
}
