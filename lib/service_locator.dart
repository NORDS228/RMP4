import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'api_ninjas_key_interceptor.dart';
import 'bible_api_service.dart';

const String apiKey = String.fromEnvironment('API_NINJAS_API_KEY');
final GetIt getIt = GetIt.instance;

void setupDependencies() {
  if (!getIt.isRegistered<Dio>()) {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.api-ninjas.com/v1/',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        responseType: ResponseType.json,
      ),
    );
    final interceptor = ApiNinjasKeyInterceptor(apiKey);
    dio.interceptors.add(interceptor);
    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: false,
        requestBody: false,
        responseHeader: false,
        responseBody: true,
        error: true,
        compact: true,
      ),
    );
    getIt.registerSingleton<Dio>(dio);
    getIt.registerSingleton<ApiNinjasKeyInterceptor>(interceptor);
  }

  if (!getIt.isRegistered<BibleApiService>()) {
    getIt.registerLazySingleton<BibleApiService>(
      () => BibleApiService(getIt<Dio>()),
    );
  }
}
