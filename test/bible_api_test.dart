import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rmp4/api_ninjas_key_interceptor.dart';
import 'package:rmp4/bible_api_service.dart';
import 'package:rmp4/bible_verse.dart';

class _CapturingAdapter implements HttpClientAdapter {
  _CapturingAdapter({this.responseBody = '{"results":[]}'});

  final String responseBody;
  Map<String, dynamic>? requestHeaders;
  Uri? requestUri;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestHeaders = options.headers;
    requestUri = options.uri;
    return ResponseBody.fromString(
      responseBody,
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('BibleVerse reads search results from API Ninjas', () {
    final verse = BibleVerse.fromSearchJson({
      'reference': 'Psalm 23:1',
      'text': 'A test verse.',
      'book_code': 'PSA',
      'score': 0.92,
    });

    expect(verse.reference, 'Psalm 23:1');
    expect(verse.text, 'A test verse.');
    expect(verse.bookCode, 'PSA');
    expect(verse.score, 0.92);
  });

  test('ApiNinjasKeyInterceptor adds X-Api-Key', () async {
    final adapter = _CapturingAdapter();
    final dio = Dio()..httpClientAdapter = adapter;
    final interceptor = ApiNinjasKeyInterceptor('test-key');
    dio.interceptors.add(interceptor);

    await dio.get<Map<String, dynamic>>(
      'https://api.example.test/v1/biblesearch?q=hope',
    );

    expect(adapter.requestHeaders?['X-Api-Key'], 'test-key');
    dio.close();
  });

  test('situation search uses semantic English and limits to Psalms', () async {
    final adapter = _CapturingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/v1/'))
      ..httpClientAdapter = adapter;
    final service = BibleApiService(dio);

    await service.searchPsalmsBySituation('hope in God');

    expect(adapter.requestUri?.path, '/v1/biblesearch');
    expect(adapter.requestUri?.queryParameters['mode'], 'semantic');
    expect(adapter.requestUri?.queryParameters['translation'], 'bsb');
    expect(adapter.requestUri?.queryParameters['ref'], 'Psalms');
    dio.close();
  });

  test('Russian situation search uses the Synodal translation', () async {
    final adapter = _CapturingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/v1/'))
      ..httpClientAdapter = adapter;
    final service = BibleApiService(dio);

    await service.searchPsalmsBySituation('надежда');

    expect(adapter.requestUri?.queryParameters['mode'], 'keyword');
    expect(adapter.requestUri?.queryParameters['translation'], 'synodal');
    expect(adapter.requestUri?.queryParameters['ref'], 'Псалтирь');
    dio.close();
  });

  test(
    'translation comparison requests the Hebrew original for Psalms',
    () async {
      final adapter = _CapturingAdapter(responseBody: '{"passages":[]}');
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/v1/'))
        ..httpClientAdapter = adapter;
      final service = BibleApiService(dio);
      const verse = BibleVerse(
        reference: 'Psalm 23:1',
        text: 'A test verse.',
        bookCode: 'PSA',
      );

      await service.compareTranslations(verse);

      expect(
        adapter.requestUri?.queryParameters['translation'],
        'synodal,bsb,kulish,rv1909,wlc',
      );
      dio.close();
    },
  );

  test(
    'translation comparison requests the Greek original for the Gospels',
    () async {
      final adapter = _CapturingAdapter(responseBody: '{"passages":[]}');
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/v1/'))
        ..httpClientAdapter = adapter;
      final service = BibleApiService(dio);
      const verse = BibleVerse(
        reference: 'John 3:16',
        text: 'A test verse.',
        bookCode: 'JHN',
      );

      await service.compareTranslations(verse);

      expect(
        adapter.requestUri?.queryParameters['translation'],
        'synodal,bsb,kulish,rv1909,tr',
      );
      dio.close();
    },
  );
}
