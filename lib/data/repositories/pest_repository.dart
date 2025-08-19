import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/pest_model.dart';

class PestRepository {
  static final _client = Supabase.instance.client;

  static Future<List<Pest>> fetchPests() async {
    final res = await _client.from('pests').select();
    return (res as List<dynamic>)
        .map((e) => Pest.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
