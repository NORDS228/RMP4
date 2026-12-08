import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'bible_api_service.dart';
import 'bible_verse.dart';
import 'service_locator.dart';
import 'verse_details_screen.dart';

class BibleSearchScreen extends StatefulWidget {
  const BibleSearchScreen({super.key, required this.hasApiKey});

  final bool hasApiKey;

  @override
  State<BibleSearchScreen> createState() => _BibleSearchScreenState();
}

class _BibleSearchScreenState extends State<BibleSearchScreen> {
  final TextEditingController searchController = TextEditingController();
  final List<BibleVerse> searchResults = [];
  final List<BibleVerse> favoriteVerses = [];
  final Map<String, String> situationQueries = const {
    'Тревога': 'do not worry about tomorrow',
    'Надежда': 'hope in God',
    'Страх': 'do not be afraid',
    'Одиночество': 'God is with me',
    'Благодарность': 'give thanks to God',
  };

  bool isLoading = false;
  bool searchByReference = false;
  bool showFavorites = false;
  String? errorMessage;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> performSearch({String? situationQuery}) async {
    if (!widget.hasApiKey) {
      setState(() {
        errorMessage =
            'API-ключ не настроен. Проверь файл lib/local_api_key.dart.';
      });
      return;
    }

    final query = (situationQuery ?? searchController.text).trim();
    if (query.isEmpty) {
      setState(() {
        errorMessage = searchByReference
            ? 'Введи ссылку, например Псалом 23:1.'
            : 'Опиши ситуацию или выбери тему ниже.';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      showFavorites = false;
    });

    try {
      final response = searchByReference
          ? await getIt<BibleApiService>().searchByReference(query)
          : await getIt<BibleApiService>().searchPsalmsBySituation(query);
      if (!mounted) {
        return;
      }
      setState(() {
        searchResults
          ..clear()
          ..addAll(response);
      });
    } on DioException catch (error) {
      if (!mounted) {
        return;
      }
      final statusCode = error.response?.statusCode;
      setState(() {
        errorMessage = statusCode == 401 || statusCode == 403
            ? 'API Ninjas не принял ключ. Проверь его и попробуй снова.'
            : statusCode == 429
            ? 'Лимит запросов API Ninjas исчерпан. Попробуй позже.'
            : 'Не удалось связаться с API Ninjas. Проверь подключение.';
        searchResults.clear();
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void toggleFavorite(BibleVerse verse) {
    setState(() {
      if (favoriteVerses.any(
        (candidate) =>
            candidate.reference == verse.reference &&
            candidate.text == verse.text,
      )) {
        favoriteVerses.removeWhere(
          (candidate) =>
              candidate.reference == verse.reference &&
              candidate.text == verse.text,
        );
      } else {
        favoriteVerses.insert(0, verse);
      }
    });
  }

  void openVerseDetails(BibleVerse verse) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            VerseDetailsScreen(verse: verse, hasApiKey: widget.hasApiKey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleVerses = showFavorites ? favoriteVerses : searchResults;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'СЛОВО РЯДОМ',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                showFavorites
                                    ? 'ИЗБРАННЫЕ МЕСТА'
                                    : 'ПСАЛМЫ ПО СИТУАЦИИ',
                                style: const TextStyle(
                                  color: Color(0xFF999999),
                                  fontSize: 11,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              showFavorites = !showFavorites;
                              errorMessage = null;
                            });
                          },
                          icon: Icon(
                            showFavorites
                                ? Icons.arrow_back
                                : Icons.bookmark_border,
                          ),
                          label: Text(
                            showFavorites
                                ? 'Поиск'
                                : 'Избранное ${favoriteVerses.length}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          label: Text('По ситуации'),
                          icon: Icon(Icons.favorite_border),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text('По ссылке'),
                          icon: Icon(Icons.menu_book_outlined),
                        ),
                      ],
                      selected: {searchByReference},
                      onSelectionChanged: (selection) {
                        setState(() {
                          searchByReference = selection.first;
                          errorMessage = null;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: searchController,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (_) => performSearch(),
                            decoration: InputDecoration(
                              hintText: searchByReference
                                  ? 'Например, Псалом 23:1'
                                  : 'Например, тревога или hope',
                              prefixIcon: const Icon(Icons.search),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: isLoading ? null : performSearch,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(54, 54),
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(4),
                              ),
                            ),
                          ),
                          child: const Icon(Icons.arrow_forward),
                        ),
                      ],
                    ),
                    if (!searchByReference) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'ПОДДЕРЖКА',
                        style: TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 11,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: situationQueries.entries.map((entry) {
                          return ActionChip(
                            label: Text(entry.key),
                            onPressed: isLoading
                                ? null
                                : () {
                                    setState(() {
                                      searchByReference = false;
                                    });
                                    performSearch(situationQuery: entry.value);
                                  },
                          );
                        }).toList(),
                      ),
                    ],
                    if (errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        errorMessage!,
                        style: const TextStyle(color: Color(0xFFFF8A80)),
                      ),
                    ],
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            if (isLoading)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: LinearProgressIndicator(minHeight: 2),
                ),
              ),
            if (!isLoading && errorMessage == null)
              if (visibleVerses.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                    child: Text(
                      showFavorites
                          ? 'Здесь пока пусто. Сохраняй стихи значком закладки.'
                          : 'Введи ситуацию или выбери ссылку на стих.',
                      style: const TextStyle(
                        color: Color(0xFF999999),
                        height: 1.5,
                      ),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final verse = visibleVerses[index];
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                      child: Material(
                        color: const Color(0xFF141414),
                        borderRadius: BorderRadius.circular(4),
                        child: InkWell(
                          onTap: () => openVerseDetails(verse),
                          borderRadius: BorderRadius.circular(4),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        verse.reference,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        verse.text,
                                        maxLines: 5,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Color(0xFFCCCCCC),
                                          height: 1.5,
                                        ),
                                      ),
                                      if (verse.score != null) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          'Совпадение по смыслу: '
                                          '${(verse.score! * 100).round()}%',
                                          style: const TextStyle(
                                            color: Color(0xFF999999),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Избранное',
                                  onPressed: () => toggleFavorite(verse),
                                  icon: Icon(
                                    favoriteVerses.any(
                                          (candidate) =>
                                              candidate.reference ==
                                                  verse.reference &&
                                              candidate.text == verse.text,
                                        )
                                        ? Icons.bookmark
                                        : Icons.bookmark_border,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }, childCount: visibleVerses.length),
                ),
          ],
        ),
      ),
    );
  }
}
