import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:nayax_shop/core/errors/error_response.dart';

class ErrorMapper {
  static ErrorResponse fromException(
    Object exception, {
    StackTrace? stackTrace,
    String? operation,
  }) {
    if (exception is ErrorResponse) {
      return exception;
    }

    if (exception is DioException) {
      developer.log(
        '${operation ?? exception.requestOptions.method} '
        '| tipo=${exception.type.name} '
        '| status=${exception.response?.statusCode ?? 'indisponível'}',
        name: 'ErrorMapper',
        stackTrace: stackTrace ?? exception.stackTrace,
      );

      final data = exception.response?.data;
      final message = data is Map ? data['message'] : null;
      if (message is String && message.trim().isNotEmpty) {
        return ErrorResponse(message: message);
      }

      final fallbackMessage = _externalFailureMessage(exception.type);
      return fallbackMessage == null
          ? ErrorResponse.unknownError()
          : ErrorResponse(message: fallbackMessage);
    }

    developer.log(
      '${operation ?? 'indisponível'} | tipo=${exception.runtimeType}',
      name: 'ErrorMapper',
      stackTrace:
          stackTrace ?? (exception is Error ? exception.stackTrace : null),
    );
    return ErrorResponse.unknownError();
  }

  static String? _externalFailureMessage(DioExceptionType type) {
    return switch (type) {
      DioExceptionType.connectionError =>
        'Could not connect to the server. Check your connection and try again.',
      DioExceptionType.connectionTimeout =>
        'Connecting to the server took too long. Try again.',
      DioExceptionType.sendTimeout =>
        'Sending the request took too long. Try again.',
      DioExceptionType.receiveTimeout =>
        'The server took too long to respond. Try again.',
      DioExceptionType.transformTimeout =>
        'Processing the response took too long. Try again.',
      DioExceptionType.badCertificate =>
        'Could not verify the server’s security certificate.',
      DioExceptionType.cancel => 'The request was canceled.',
      DioExceptionType.badResponse || DioExceptionType.unknown => null,
    };
  }
}
