// data/repositories/advisory_repository.dart

import 'package:app_1/data/models/advisory_model.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdvisoryRepository {
  static final _client = Supabase.instance.client;

  /// Fetches a unique, sorted list of all available region names.
  static Future<List<String>> fetchRegions() async {
    try {
      // Use distinct() and order() for an efficient database-side operation.
      final res = await _client
          .from('advisory_centers')
          .select('distinct(region_name)')
          .order('region_name', ascending: true);

      // Convert the result to a list of strings
      final names = (res as List)
          .map((e) => (e['region_name'] ?? '') as String)
          .where((e) => e.isNotEmpty)
          .toList();
      return names;
    } catch (e) {
      debugPrint('Error fetching regions: $e');
      return []; // Return an empty list on error
    }
  }

  /// Fetches a list of advisory centers based on optional filters.
  static Future<List<AdvisoryCenter>> fetchAdvisories({
    String? region,
    String? query,
  }) async {
    try {
      var q = _client.from('advisory_centers').select();

      // Apply a region filter if provided.
      if (region != null && region.isNotEmpty) {
        q = q.eq('region_name', region);
      }

      // Apply a search query filter using an OR condition for multiple columns.
      if (query != null && query.isNotEmpty) {
        final qEsc = query.replaceAll(',', '');
        q = q.or('center_name.ilike.%$qEsc%,scientist_name.ilike.%$qEsc%');
      }

      // Always order the results for consistent display.
     // q = q.order('center_name', ascending: true);

      final res = await q.order('center_name', ascending: true); // Execute the final built query.

      // Map the dynamic list from Supabase to a list of AdvisoryCenter objects.
      return (res as List)
          .map((e) => AdvisoryCenter.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching advisories: $e');
      return []; // Return an empty list on error
    }
  }
}
