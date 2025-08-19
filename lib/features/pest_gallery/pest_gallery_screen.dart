import 'package:flutter/material.dart';
import '../../data/repositories/pest_repository.dart';
import '../../data/models/pest_model.dart';
import 'pest_detail_screen.dart';

class PestGalleryScreen extends StatefulWidget {
  const PestGalleryScreen({super.key});

  @override
  State<PestGalleryScreen> createState() => _PestGalleryScreenState();
}

class _PestGalleryScreenState extends State<PestGalleryScreen> {
  late Future<List<Pest>> pestsFuture;

  @override
  void initState() {
    super.initState();
    pestsFuture = PestRepository.fetchPests();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pest Gallery', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: Colors.white,
      body: FutureBuilder<List<Pest>>(
        future: pestsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Failed to load pests: ${snapshot.error}'));
          }
          final pests = snapshot.data ?? [];
          if (pests.isEmpty) {
            return const Center(child: Text('No pests found'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: pests.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, i) {
              final pest = pests[i];
              return Material(
                color: const Color(0xFFF6F9FA),
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PestDetailScreen(pest: pest),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        // Pest Image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: pest.imageUrl != null
                              ? Image.network(
                                  pest.imageUrl!,
                                  width: 72, height: 72, fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.bug_report, size: 44, color: Colors.grey),
                                )
                              : const Icon(Icons.bug_report, size: 44, color: Colors.grey),
                        ),
                        const SizedBox(width: 16),
                        // Pest Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pest.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                pest.description ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
