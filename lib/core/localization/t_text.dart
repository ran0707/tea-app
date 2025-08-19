import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'language_controller.dart';
import 'translation_service.dart';

class TText extends StatelessWidget {
  final String en;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const TText(
    this.en, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageController>().lang;
    return FutureBuilder<String>(
      future: translationService.translate(en, lang),
      builder: (_, snap) {
        final text = snap.data ?? (lang == 'en' ? en : '...');
        return Text(
          text,
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
        );
      },
    );
  }
}
