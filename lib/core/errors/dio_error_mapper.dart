import 'package:dio/dio.dart';

import '../constants/app_strings.dart';
import 'failure.dart';

/// Converts any error thrown by dio into a [Failure] with an Arabic message
/// the UI can show directly.
Failure dioErrorToFailure(Object error) {
  if (error is! DioException) {
    return const Failure(AppStrings.errorOccurred);
  }

  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return Failure(
        _serverMessage(error.response) ?? AppStrings.errorTimeout,
        statusCode: error.response?.statusCode,
        isNetwork: true,
      );

    case DioExceptionType.connectionError:
      return const Failure(AppStrings.errorNetwork, isNetwork: true);

    case DioExceptionType.badResponse:
      return _fromStatusCode(error.response);

    case DioExceptionType.cancel:
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      return const Failure(AppStrings.errorOccurred);
  }
}

Failure _fromStatusCode(Response<dynamic>? response) {
  final status = response?.statusCode;
  final serverMessage = _serverMessage(response);

  switch (status) {
    case 400:
      return Failure( 
        serverMessage ?? AppStrings.errorBadRequest,
        statusCode: status,
      );
    case 401:
      return Failure(
        serverMessage ?? AppStrings.errorUnauthorized,
        statusCode: status,
      );
    case 404:
      return Failure(
        serverMessage ?? AppStrings.errorNotFound,
        statusCode: status,
      );
    default:
      if (status != null && status >= 500) {
        return Failure(
          serverMessage ?? AppStrings.errorServer,
          statusCode: status,
        );
      }
      return Failure(
        serverMessage ?? AppStrings.errorOccurred,
        statusCode: status,
      );
  }
}

/// Many endpoints return `{ "message": "..." }` on failure — prefer it.
String? _serverMessage(Response<dynamic>? response) {
  final data = response?.data;
  if (data is Map<String, dynamic>) {
    final message = data['message'] ?? data['error'];
    if (message is String && message.trim().isNotEmpty) return message.trim();
  }
  return null;
}
