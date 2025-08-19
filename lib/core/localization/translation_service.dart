// core/localization/translation_service.dart

import 'dart:collection';
import 'package:flutter/foundation.dart';
import 'package:translator/translator.dart';

class TranslationService {
  final GoogleTranslator _translator = GoogleTranslator();
  final Map<String, Map<String, String>> _cache = {};

  final Map<String, Map<String, String>> _manualTranslations = {
    'ta': {
      'Pest Gallery': 'பூச்சி காலரி',
      'Good Morning': 'காலை வணக்கம்',
      'Good Afternoon': 'மதிய வணக்கம்',
      'Good Evening': 'மாலை வணக்கம்',
      'Advisory': 'ஆலோசனை',
      'Search by center or scientist': 'மையம் அல்லது விஞ்ஞானியால் தேடு',
      'Region': 'பகுதி',
      'No advisory centers found': 'ஆலோசனை மையங்கள் எதுவும் கண்டறியப்படவில்லை',
      'Failed': 'தோல்வியுற்றது',
    },
    'hi': {
      'Pest Gallery': 'कीट गैलरी',
      'Good Morning': 'सुप्रभात',
      'Good Afternoon': 'शुभ दोपहर',
      'Good Evening': 'शुभ संध्या',
      'Advisory': 'सलाहकार',
      'Search by center or scientist': 'केंद्र या वैज्ञानिक द्वारा खोजें',
      'Region': 'क्षेत्र',
      'No advisory centers found': 'कोई सलाहकार केंद्र नहीं मिला',
      'Failed': 'विफल',
    },
    'bn': {
      'Pest Gallery': 'কীট গ্যালারি',
      'Good Morning': 'শুভ সকাল',
      'Good Afternoon': 'শুভ বিকাল',
      'Good Evening': 'শুভ সন্ধ্যা',
      'Advisory': 'পরামর্শ',
      'Search by center or scientist':
          'কেন্দ্র বা বিজ্ঞানী দ্বারা অনুসন্ধান করুন',
      'Region': 'অঞ্চল',
      'No advisory centers found': 'কোনো পরামর্শ কেন্দ্র পাওয়া যায়নি',
      'Failed': 'ব্যর্থ',
    },
    'mr': {
      'Pest Gallery': 'कीड गॅलरी',
      'Good Morning': 'शुभ प्रभात',
      'Good Afternoon': 'शुभ दुपार',
      'Good Evening': 'शुभ संध्या',
      'Advisory': 'सल्लागार',
      'Search by center or scientist': 'केंद्र किंवा शास्त्रज्ञाने शोधा',
      'Region': 'प्रदेश',
      'No advisory centers found': 'कोणतेही सल्लागार केंद्र सापडले नाही',
      'Failed': 'अयशस्वी',
    },
    'te': {
      'Pest Gallery': 'తెగులు గ్యాలరీ',
      'Good Morning': 'శుభోదయం',
      'Good Afternoon': 'శుభ మధ్యాహ్నం',
      'Good Evening': 'శుభ సాయంత్రం',
      'Advisory': 'సలహా',
      'Search by center or scientist':
          'కేంద్రం లేదా శాస్త్రవేత్త ద్వారా శోధించండి',
      'Region': 'ప్రాంతం',
      'No advisory centers found': 'సలహా కేంద్రాలు కనుగొనబడలేదు',
      'Failed': 'విఫలమైంది',
    },
    'as': {
      'Pest Gallery': 'শস্য কীট গেলাৰি',
      'Good Morning': 'শুভ পুৱা',
      'Good Afternoon': 'শুভ দুপৰীয়া',
      'Good Evening': 'শুভ সন্ধ্যা',
      'Advisory': 'পৰামৰ্শ',
      'Search by center or scientist':
          'কেন্দ্ৰ বা বিজ্ঞানীৰ দ্বাৰা অনুসন্ধান কৰক',
      'Region': 'অঞ্চল',
      'No advisory centers found': 'কোনো পৰামৰ্শ কেন্দ্ৰ পোৱা নগল',
      'Failed': 'ব্যর্থ হৈছে',
    },
  };

  Future<String> translate(String text, String target) async {
    if (text.isEmpty || target == 'en') return text;

    if (_manualTranslations.containsKey(target) &&
        _manualTranslations[target]!.containsKey(text)) {
      return _manualTranslations[target]![text]!;
    }

    final perLang = _cache.putIfAbsent(target, () => HashMap());
    if (perLang.containsKey(text)) return perLang[text]!;

    try {
      final res = await _translator.translate(text, to: target);
      perLang[text] = res.text;
      debugPrint('[i18n] "$text" -> "${res.text}" ($target)');
      return res.text;
    } catch (e) {
      debugPrint('[i18n] translate failed: $e');
      return text;
    }
  }

  Future<List<String>> translateList(List<String> texts, String target) async {
    final futures = texts.map((text) => translate(text, target));
    return Future.wait(futures);
  }
}

final translationService = TranslationService();
