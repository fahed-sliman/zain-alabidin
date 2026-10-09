import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../errors/app_exception.dart';
import '../errors/dio_error_mapper.dart';
import '../errors/failure.dart';
import '../services/auth_service.dart';
import 'auth_interceptor.dart';

/// Thin dio wrapper. Every repository goes through this so base URL, headers,
/// timeouts and error mapping are defined in exactly one place.
class ApiClient {
  final Dio dio;

  ApiClient({
    required AuthService authService,
    Future<void> Function(Failure failure)? onUnauthorized,
  }) : dio = Dio(
         BaseOptions(
           baseUrl: AppConfig.baseUrl,
           connectTimeout: AppConfig.connectTimeout,
           receiveTimeout: AppConfig.receiveTimeout,
           headers: AppConfig.defaultHeaders,
         ),
       ) {
    dio.interceptors.add(
      AuthInterceptor(authService: authService, onUnauthorized: onUnauthorized),
    );
  }

  /// GET and decode the JSON body as-is (`Map` for objects, `List` for
  /// collections) — repositories do the shape-specific casting.
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) {
    return _guard(
      () => dio.get<dynamic>(path, queryParameters: queryParameters),
    );
  }

  Future<dynamic> post(String path, {Object? data}) {
    return _guard(() => dio.post<dynamic>(path, data: data));
  }

  Future<dynamic> _guard(Future<Response<dynamic>> Function() run) async {
    try {
      final response = await run();
      return response.data;
    } on DioException catch (error) {
      throw AppException(dioErrorToFailure(error));
    }
  }
}
