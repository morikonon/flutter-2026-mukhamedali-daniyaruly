import 'api_exception.dart';

// Один текст на каждый подкласс: экраны и SnackBar'ы говорят одно и то же.
abstract final class ErrorText {
  static String of(ApiException e) => switch (e) {
    NoConnectionException() => 'You are offline. Check the connection.',
    ServerException(:final status) => 'Server error ($status). Try again.',
    NotFoundException() => 'This item is gone. Go back.',
    UnauthorizedException() => 'Your session has expired. Sign in again.',
    BadResponseException() => 'Something went wrong. We logged it.',
  };
}
