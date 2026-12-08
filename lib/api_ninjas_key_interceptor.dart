import 'package:dio/dio.dart';

class ApiNinjasKeyInterceptor extends Interceptor {
  ApiNinjasKeyInterceptor([this._apiKey = '']);

  final String _apiKey;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_apiKey.isEmpty) {
      handler.reject(
        DioException(
          requestOptions: options,
          message: 'Сначала добавь API-ключ',
        ),
      );
      return;
    }

    options.headers['X-Api-Key'] = _apiKey;
    handler.next(options);
  }
}
