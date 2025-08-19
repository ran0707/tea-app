import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/localization/language_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://kwlgvermobiysegmjiym.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imt3bGd2ZXJtb2JpeXNlZ21qaXltIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTQ0NzQyNDksImV4cCI6MjA3MDA1MDI0OX0.QsQmnyCp8uMdC-qq_hDMSztLQxwEBQC80h9-RiZK-qA',
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => LanguageController()..load(),
      child: const TeaAdvisoryApp(),
    ),
  );
}
