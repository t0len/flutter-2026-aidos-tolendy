import '../api/api_exception.dart';

String errorMessage(ApiException error) => switch (error) {
  NoConnectionException() => 'You are offline. Check the connection and retry.',
  UnauthorizedException() => 'Your session has expired. Please sign in again.',
  NotFoundException() => 'This item is gone. Go back and refresh.',
  RequestException(:final statusCode, :final message) =>
    '$message (error $statusCode).',
  ServerException(:final statusCode) =>
    'The server failed (status $statusCode). Try again.',
  BadResponseException() => 'Something is wrong with the data. Try again.',
};
