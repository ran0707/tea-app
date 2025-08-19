import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/pest_recommendation.dart';

class PestRecommendationRepository {
  static final _client = Supabase.instance.client;

  /// Tries exact match first (case-insensitive), then a loose ilike.
  static Future<PestRecommendation?> fetchFor(String detectedKey) async {
    final key = detectedKey.trim();

    // 1) exact (case-insensitive)
    final exact = await _client
        .from('pest_recomendation')
        .select()
        .ilike(
          'pest_name',
          key,
        ) // case-insensitive exact; if you prefer, do .eq with lower()
        .limit(1);

    if (exact is List && exact.isNotEmpty) {
      return PestRecommendation.fromJson(exact.first as Map<String, dynamic>);
    }

    // 2) loose contains search
    final loose = await _client
        .from('pest_recomendation')
        .select()
        .ilike('pest_name', '%$key%')
        .limit(1);

    if (loose is List && loose.isNotEmpty) {
      return PestRecommendation.fromJson(loose.first as Map<String, dynamic>);
    }

    return null;
  }
}
