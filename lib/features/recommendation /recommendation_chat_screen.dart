import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';

import '../../core/localization/language_controller.dart';
import '../../core/localization/translation_service.dart';
import '../../data/models/pest_recommendation.dart';
import '../../data/repositories/pest_recommendation_repository.dart';

class RecommendationChatScreen extends StatefulWidget {
  final File imageFile;
  final String detectedClass;

  const RecommendationChatScreen({
    Key? key,
    required this.imageFile,
    required this.detectedClass,
  }) : super(key: key);

  @override
  State<RecommendationChatScreen> createState() =>
      _RecommendationChatScreenState();
}

class _RecommendationChatScreenState extends State<RecommendationChatScreen> {
  final FlutterTts _tts = FlutterTts();
  final ScrollController _scrollController = ScrollController();

  final List<String> _allMessages = [];
  String _currentMessageChunk = '';
  bool _speaking = false;
  PestRecommendation? _rec;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
    _tts.setCancelHandler(() {
      if (mounted) setState(() => _speaking = false);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadRecommendation();
      await _typeAndSpeak();
    });
  }

  @override
  void dispose() {
    _tts.stop();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadRecommendation() async {
    try {
      final rec = await PestRecommendationRepository.fetchFor(
        widget.detectedClass,
      );
      if (!mounted) return;
      setState(() => _rec = rec);
    } catch (e) {
      setState(() => _error = 'Failed to load recommendation: $e');
    }
  }

  Future<void> _speak(String text) async {
    try {
      final lang = context.read<LanguageController>().lang;
      await _tts.setLanguage(lang);
      await _tts.setSpeechRate(0.5);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(true);
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> _typeAndSpeak() async {
    final lang = context.read<LanguageController>().lang;
    final messages = await _composeMessages(lang);

    for (final message in messages) {
      if (!mounted) return;
      // Typewriter for the current message
      for (int i = 0; i <= message.length; i++) {
        await Future.delayed(const Duration(milliseconds: 16));
        if (!mounted) return;
        setState(() => _currentMessageChunk = message.substring(0, i));
      }
      _allMessages.add(_currentMessageChunk);
      _currentMessageChunk = '';
      if (!mounted) return;
      setState(() {});

      // Speak the completed message
      setState(() => _speaking = true);
      await _speak(message);
      if (mounted) setState(() => _speaking = false);

      // Short pause between bubbles
      await Future.delayed(const Duration(milliseconds: 250));
    }
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<List<String>> _composeMessages(String lang) async {
    final List<String> parts = [];
    final pestName = _rec?.pestName ?? widget.detectedClass;

    // First message: The detected pest name (translated)
    final translatedPestName = await translationService.translate(
      pestName,
      lang,
    );
    parts.add(translatedPestName);

    // Subsequent messages: Details
    if (_rec == null) {
      parts.add(
        'No specific recommendation found in the database. Try a clearer, closer photo or consult your advisory center.',
      );
    } else {
      if ((_rec!.description ?? '').trim().isNotEmpty) {
        final translatedDescription = await translationService.translate(
          _rec!.description!,
          lang,
        );
        parts.add('Description: $translatedDescription');
      }
      if ((_rec!.symptoms ?? '').trim().isNotEmpty) {
        final translatedSymptoms = await translationService.translate(
          _rec!.symptoms!,
          lang,
        );
        parts.add('Symptoms: $translatedSymptoms');
      }
      if ((_rec!.period ?? '').trim().isNotEmpty) {
        final translatedPeriod = await translationService.translate(
          _rec!.period!,
          lang,
        );
        parts.add('Period: $translatedPeriod');
      }
      if ((_rec!.management ?? '').trim().isNotEmpty) {
        final translatedManagement = await translationService.translate(
          _rec!.management!,
          lang,
        );
        parts.add('Management: $translatedManagement');
      }
    }
    return parts;
  }

  @override
  Widget build(BuildContext context) {
    final currentPestName = _rec?.pestName ?? widget.detectedClass;
    final totalMessages =
        _allMessages.length + (_currentMessageChunk.isNotEmpty ? 1 : 0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Smart Camellia – Advisor',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: Colors.black87,
                    ),
                  ),
                  const Spacer(),
                  if (_speaking)
                    const Icon(Icons.graphic_eq, color: Colors.green, size: 20),
                ],
              ),
            ),

            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),

            // Chat list
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                itemCount: totalMessages + 1, // +1 for the user's image
                itemBuilder: (context, index) {
                  if (index == 0) {
                    // User image bubble (right)
                    return Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F6F3),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        padding: const EdgeInsets.all(6),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            widget.imageFile,
                            width: 170,
                            height: 170,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    );
                  }

                  final messageIndex = index - 1;
                  String messageText;
                  if (messageIndex < _allMessages.length) {
                    messageText = _allMessages[messageIndex];
                  } else {
                    messageText = _currentMessageChunk;
                  }

                  if (messageText.isEmpty) {
                    if (messageIndex == 0) {
                      messageText = 'Detecting…';
                    } else if (messageIndex == 1) {
                      messageText = 'Preparing recommendation…';
                    } else {
                      messageText = '...';
                    }
                  }

                  return _ChatBubble.left(
                    child: Text(
                      messageText,
                      style: TextStyle(
                        fontSize: messageIndex == 0 ? 16.5 : 16,
                        fontWeight: messageIndex == 0
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: Colors.black87,
                        height: 1.35,
                      ),
                    ),
                  );
                },
              ),
            ),

            // Footer actions
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
              child: Row(
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF27634A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.camera_alt_rounded, size: 18),
                    label: const Text('Scan another'),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      side: const BorderSide(color: Color(0xFF27634A)),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      foregroundColor: const Color(0xFF27634A),
                    ),
                    onPressed: () async {
                      if (_speaking) {
                        await _tts.stop();
                        if (mounted) setState(() => _speaking = false);
                      } else {
                        final allText = _allMessages.join('\n');
                        if (mounted) setState(() => _speaking = true);
                        await _speak(allText);
                      }
                    },
                    icon: Icon(
                      _speaking ? Icons.stop_rounded : Icons.volume_up_rounded,
                      size: 18,
                    ),
                    label: Text(_speaking ? 'Stop' : 'Listen'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple chat bubble helpers (left/right)
class _ChatBubble extends StatelessWidget {
  final Widget child;
  final bool isLeft;
  const _ChatBubble._(this.child, this.isLeft);

  factory _ChatBubble.left({required Widget child}) =>
      _ChatBubble._(child, true);
  factory _ChatBubble.right({required Widget child}) =>
      _ChatBubble._(child, false);

  @override
  Widget build(BuildContext context) {
    final bg = isLeft ? const Color(0xFFDCEDF7) : const Color(0xFFE3F6F3);
    final align = isLeft ? Alignment.centerLeft : Alignment.centerRight;
    final radius = isLeft
        ? const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomRight: Radius.circular(18),
          )
        : const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomLeft: Radius.circular(18),
          );
    return Align(
      alignment: align,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: bg, borderRadius: radius),
        child: child,
      ),
    );
  }
}
