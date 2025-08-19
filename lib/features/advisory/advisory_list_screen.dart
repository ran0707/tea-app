import 'package:app_1/data/models/advisory_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart'; // Import url_launcher

import '../../core/localization/language_controller.dart';
import '../../core/localization/translation_service.dart';
import '../../core/localization/t_text.dart';
import '../../data/repositories/advisory_repository.dart';

class AdvisoryListScreen extends StatefulWidget {
  const AdvisoryListScreen({super.key});

  @override
  State<AdvisoryListScreen> createState() => _AdvisoryListScreenState();
}

class _AdvisoryListScreenState extends State<AdvisoryListScreen> {
  final TextEditingController _search = TextEditingController();
  String _selectedRegion = '';
  Future<List<String>>? _regionsFuture;
  Future<List<AdvisoryCenter>>? _listFuture;

  @override
  void initState() {
    super.initState();
    _regionsFuture = AdvisoryRepository.fetchRegions();
    _reload();
  }

  void _reload() {
    _listFuture = AdvisoryRepository.fetchAdvisories(
      region: _selectedRegion.isEmpty ? null : _selectedRegion,
      query: _search.text.trim().isEmpty ? null : _search.text.trim(),
    );
    setState(() {});
  }

  // Method to launch URLs
  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      throw 'Could not launch $uri';
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageController>().lang;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: TText('Advisory'),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search + Region filter (with a modern Card UI)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: TextField(
                        controller: _search,
                        onSubmitted: (_) => _reload(),
                        decoration: InputDecoration(
                          hintText: 'Search by center or scientist',
                          prefixIcon: const Icon(Icons.search),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FutureBuilder<List<String>>(
                    future: _regionsFuture,
                    builder: (_, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const SizedBox(
                          width: 40,
                          height: 40,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        );
                      }
                      if (snap.hasError || snap.data!.isEmpty) {
                        return const Icon(Icons.error);
                      }
                      final regions = snap.data!;
                      return DropdownButton<String>(
                        value: _selectedRegion.isEmpty ? null : _selectedRegion,
                        hint: TText('Region'),
                        items: regions
                            .map(
                              (r) => DropdownMenuItem(value: r, child: Text(r)),
                            )
                            .toList(),
                        onChanged: (v) {
                          setState(() {
                            _selectedRegion = v ?? '';
                          });
                          _reload();
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // List
            Expanded(
              child: FutureBuilder<List<AdvisoryCenter>>(
                future: _listFuture,
                builder: (_, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snap.hasError) {
                    return Center(child: Text('Failed: ${snap.error}'));
                  }
                  final centers = snap.data ?? [];
                  if (centers.isEmpty) {
                    return const Center(
                      child: TText('No advisory centers found'),
                    );
                  }
                  // ... inside your FutureBuilder for the list ...

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    itemCount: centers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final c = centers[i];
                      return FutureBuilder<List<String>>(
                        future: translationService.translateList([
                          c.centerName,
                          c.scientistName ?? '',
                          c.address ?? '',
                          c.regionName,
                        ], lang),
                        builder: (_, t) {
                          final tx = t.data;
                          final centerName = tx?[0] ?? c.centerName;
                          final scientist = tx?[1] ?? (c.scientistName ?? '');
                          final address = tx?[2] ?? (c.address ?? '');
                          final region = tx?[3] ?? c.regionName;

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.15),
                                  spreadRadius: 2,
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Top Row: Center Name and Region (Zone)
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        centerName,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black87,
                                            ),
                                      ),
                                    ),
                                    Text(
                                      region,
                                      style: const TextStyle(
                                        color: Colors.black54,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),

                                // Details section
                                if (scientist.isNotEmpty)
                                  Text(
                                    scientist,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                if (address.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      address,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ),
                                const SizedBox(height: 12),
                                const Divider(height: 1),
                                const SizedBox(height: 12),

                                // Bottom Row: Email and Phone Number
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    if ((c.email ?? '').isNotEmpty)
                                      Expanded(
                                        child: InkWell(
                                          onTap: () => launchUrl(
                                            Uri(
                                              scheme: 'mailto',
                                              path: c.email,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Icon(
                                                Icons.email,
                                                color: Colors.blue.shade700,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                c.email!,
                                                style: TextStyle(
                                                  color: Colors.blue.shade700,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    if ((c.phone ?? '').isNotEmpty)
                                      InkWell(
                                        onTap: () => launchUrl(
                                          Uri(scheme: 'tel', path: c.phone),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.phone,
                                              color: Colors.blue.shade700,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              c.phone!,
                                              style: TextStyle(
                                                color: Colors.blue.shade700,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
