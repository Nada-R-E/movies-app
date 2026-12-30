import 'dart:io';
import 'package:dio/dio.dart';
import 'failure.dart';

class ErrorHandler {
  static Failure handle(Object error) {
    if (error is FormatException) return Failure(error.message);
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return Failure(
            'The movie service took too long to respond. Try again.',
          );
        case DioExceptionType.connectionError:
          return Failure(
            'Can’t connect to the movie service. Check your internet connection.',
          );
        case DioExceptionType.badResponse:
          return Failure(
            'The movie service returned an error (${error.response?.statusCode ?? 'unknown'}).',
          );
        case DioExceptionType.cancel:
          return Failure('The request was cancelled.');
        case DioExceptionType.badCertificate:
        case DioExceptionType.unknown:
          if (error.error is SocketException) {
            return Failure(
              'Can’t connect to the movie service. Check your internet connection.',
            );
          }
          return Failure(
            'The movie service is unavailable right now. Try again later.',
          );
      }
    }
    return Failure('Something went wrong while loading movies.');
  }
}
