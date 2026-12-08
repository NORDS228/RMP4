import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'bible_api_service.dart';
import 'bible_verse.dart';
import 'service_locator.dart';

class VerseDetailsScreen extends StatefulWidget {
  const VerseDetailsScreen({
    super.key,
    required this.verse,
    required this.hasApiKey,
  });

  final BibleVerse verse;
  final bool hasApiKey;

  @override
  State<VerseDetailsScreen> createState() => _VerseDetailsScreenState();
}

class _VerseDetailsScreenState extends State<VerseDetailsScreen> {
  List<BiblePassage> translations = [];
  bool isLoading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.hasApiKey) {
      loadTranslations();
    }
  }

  Future<void> loadTranslations() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await getIt<BibleApiService>().compareTranslations(
        widget.verse,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        translations = response;
      });
    } on DioException {
      if (!mounted) {
        return;
      }
      setState(() {
        errorMessage = 'Не удалось загрузить переводы этого места.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('СРАВНЕНИЕ ПЕРЕВОДОВ')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text(
              widget.verse.reference,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'НАЙДЕННЫЙ СТИХ',
              style: TextStyle(
                color: Color(0xFF999999),
                fontSize: 11,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.verse.text,
              style: const TextStyle(fontSize: 17, height: 1.6),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'ДРУГИЕ ЯЗЫКИ И ОРИГИНАЛ',
                    style: TextStyle(
                      color: Color(0xFF999999),
                      fontSize: 11,
                      letterSpacing: 1.3,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Обновить переводы',
                  onPressed: isLoading ? null : loadTranslations,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: LinearProgressIndicator(minHeight: 2),
              )
            else if (errorMessage != null)
              Text(
                errorMessage!,
                style: const TextStyle(color: Color(0xFFFF8A80)),
              )
            else if (translations.isEmpty)
              const Text(
                'Переводы не найдены.',
                style: TextStyle(color: Color(0xFF999999)),
              )
            else
              ...translations.map((passage) {
                final isOriginal =
                    passage.translationId == 'wlc' ||
                    passage.translationId == 'tr';
                return Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141414),
                    borderRadius: BorderRadius.circular(4),
                    border: isOriginal
                        ? Border.all(color: const Color(0xFF777777))
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              passage.translationName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (isOriginal)
                            const Text(
                              'ОРИГИНАЛ',
                              style: TextStyle(
                                color: Color(0xFFBBBBBB),
                                fontSize: 10,
                                letterSpacing: 1,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${passage.reference} · ${passage.language.toUpperCase()}',
                        style: const TextStyle(
                          color: Color(0xFF888888),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SelectableText(
                        passage.text,
                        style: const TextStyle(height: 1.6),
                      ),
                    ],
                  ),
                );
              }),
            const SizedBox(height: 12),
            const Text(
              'Оригинал показан на древнееврейском для Ветхого Завета '
              'или на греческом для Нового Завета.',
              style: TextStyle(color: Color(0xFF888888), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
