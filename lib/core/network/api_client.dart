import 'dart:convert';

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

  Future<dynamic> post(String path, {Object? data, Duration? receiveTimeout}) {
    return _guard(
      () => dio.post<dynamic>(
        path,
        data: data,
        options: receiveTimeout == null
            ? null
            : Options(receiveTimeout: receiveTimeout),
      ),
    );
  }

  /// PATCH an existing resource. [data] may be a JSON map or a [FormData].
  Future<dynamic> patch(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) {
    return _guard(
      () => dio.patch<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
      ),
    );
  }

  /// DELETE a resource.
  Future<dynamic> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) {
    return _guard(
      () => dio.delete<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
      ),
    );
  }

  /// POST `multipart/form-data`, preserving repeated array fields.
  ///
  /// Use this for endpoints that accept file uploads or array form fields.
  Future<dynamic> postMultipart(
    String path, {
    Map<String, dynamic>? fields,
    Map<String, dynamic>? files,
    Duration? receiveTimeout,
  }) {
    return _guard(
      () => dio.post<dynamic>(
        path,
        data: multipartBody(fields: fields, files: files),
        options: receiveTimeout == null
            ? null
            : Options(receiveTimeout: receiveTimeout),
      ),
    );
  }

  /// PATCH `multipart/form-data`, preserving repeated array fields.
  Future<dynamic> patchMultipart(
    String path, {
    Map<String, dynamic>? fields,
    Map<String, dynamic>? files,
  }) {
    return _guard(
      () => dio.patch<dynamic>(
        path,
        data: multipartBody(fields: fields, files: files),
      ),
    );
  }

  /// POST a prebuilt [FormData] (used when a field repeats, e.g. attachments).
  Future<dynamic> postFormData(
    String path,
    FormData data, {
    Duration? receiveTimeout,
  }) {
    return _guard(
      () => dio.post<dynamic>(
        path,
        data: data,
        options: receiveTimeout == null
            ? null
            : Options(receiveTimeout: receiveTimeout),
      ),
    );
  }

  /// PATCH a prebuilt [FormData].
  Future<dynamic> patchFormData(String path, FormData data) {
    return _guard(() => dio.patch<dynamic>(path, data: data));
  }

  /// Builds a Dio [FormData] where list values become repeated form fields.
  ///
  /// Backend DTOs increasingly expect integer arrays; sending repeated string
  /// parts keeps the request correct without inventing a custom encoder.
  static FormData multipartBody({
    Map<String, dynamic>? fields,
    Map<String, dynamic>? files,
  }) {
    final body = <String, dynamic>{};
    fields?.forEach((key, value) {
      if (value is List) {
        // Backend DTOs accept JSON-encoded arrays in multipart text fields.
        body[key] = jsonEncode(value);
      } else {
        body[key] = value;
      }
    });
    if (files != null) body.addAll(files);
    return FormData.fromMap(body);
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
