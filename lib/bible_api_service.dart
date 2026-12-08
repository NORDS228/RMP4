import 'package:dio/dio.dart';

import 'bible_verse.dart';

const Set<String> _oldTestamentBookCodes = {
  'GEN',
  'EXO',
  'LEV',
  'NUM',
  'DEU',
  'JOS',
  'JDG',
  'RUT',
  '1SA',
  '2SA',
  '1KI',
  '2KI',
  '1CH',
  '2CH',
  'EZR',
  'NEH',
  'EST',
  'JOB',
  'PSA',
  'PRO',
  'ECC',
  'SNG',
  'ISA',
  'JER',
  'LAM',
  'EZK',
  'DAN',
  'HOS',
  'JOL',
  'AMO',
  'OBA',
  'JON',
  'MIC',
  'NAM',
  'HAB',
  'ZEP',
  'HAG',
  'ZEC',
  'MAL',
};

class BibleApiService {
  BibleApiService(this._dio);

  final Dio _dio;

  Future<List<BibleVerse>> searchPsalmsBySituation(String query) async {
    final isEnglish = RegExp(r'[A-Za-z]').hasMatch(query);
    final response = await _dio.get<Map<String, dynamic>>(
      'biblesearch',
      queryParameters: {
        'q': query,
        'mode': isEnglish ? 'semantic' : 'keyword',
        'translation': isEnglish ? 'bsb' : 'synodal',
        'ref': isEnglish ? 'Psalms' : 'Псалтирь',
        'limit': 20,
      },
    );

    return _parseSearchResults(response.data?['results']);
  }

  Future<List<BibleVerse>> searchByReference(String reference) async {
    final isEnglish = RegExp(r'[A-Za-z]').hasMatch(reference);
    final response = await _dio.get<Map<String, dynamic>>(
      'bible',
      queryParameters: {
        'ref': reference,
        'translation': isEnglish ? 'bsb' : 'synodal',
      },
    );
    final passages = response.data?['passages'];

    if (passages is! List) {
      return const [];
    }

    return passages
        .whereType<Map<String, dynamic>>()
        .map(BibleVerse.fromPassageJson)
        .where((verse) => verse.reference.isNotEmpty && verse.text.isNotEmpty)
        .toList(growable: false);
  }

  Future<List<BiblePassage>> compareTranslations(BibleVerse verse) async {
    final originalTranslation =
        _oldTestamentBookCodes.contains(verse.bookCode.toUpperCase())
        ? 'wlc'
        : 'tr';
    final response = await _dio.get<Map<String, dynamic>>(
      'bible',
      queryParameters: {
        'ref': verse.reference,
        'translation': 'synodal,bsb,kulish,rv1909,$originalTranslation',
        'include_formatting': true,
      },
    );
    final passages = response.data?['passages'];

    if (passages is! List) {
      return const [];
    }

    return passages
        .whereType<Map<String, dynamic>>()
        .map(BiblePassage.fromJson)
        .where((passage) => passage.text.isNotEmpty)
        .toList(growable: false);
  }

  List<BibleVerse> _parseSearchResults(Object? results) {
    if (results is! List) {
      return const [];
    }

    return results
        .whereType<Map<String, dynamic>>()
        .map(BibleVerse.fromSearchJson)
        .where((verse) => verse.reference.isNotEmpty && verse.text.isNotEmpty)
        .toList(growable: false);
  }
}
