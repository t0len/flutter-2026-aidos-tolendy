// A sealed hierarchy must live in one library, so all subclasses are here.

sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType($message)';
}

final class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'No internet connection']);
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Session expired']);
}

final class NotFoundException extends ApiException {
  const NotFoundException(super.message);
}

final class RequestException extends ApiException {
  const RequestException(this.statusCode, super.message);

  final int statusCode;
}

final class ServerException extends ApiException {
  const ServerException(this.statusCode) : super('Server error');

  final int statusCode;
}

final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}
