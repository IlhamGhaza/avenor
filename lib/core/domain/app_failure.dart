/// Typed domain failure hierarchy mapped from HTTP/API/storage errors.
sealed class AppFailure {
  const AppFailure();
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure();
}

final class UnauthenticatedFailure extends AppFailure {
  const UnauthenticatedFailure({this.isInvalidCredentials = false});

  final bool isInvalidCredentials;
}

final class ForbiddenFailure extends AppFailure {
  const ForbiddenFailure({this.code = 'FORBIDDEN'});

  final String code;
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure();
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure(
    this.fieldErrors, {
    this.message,
    this.code = 'VALIDATION_FAILED',
  });

  final Map<String, String> fieldErrors;
  final String? message;
  final String code;
}

final class ConflictFailure extends AppFailure {
  const ConflictFailure(this.code, {this.serverSnapshot});

  final String code;
  final Object? serverSnapshot;
}

final class RateLimitedFailure extends AppFailure {
  const RateLimitedFailure({this.retryAfterSeconds});

  final int? retryAfterSeconds;
}

final class ServerFailure extends AppFailure {
  const ServerFailure(this.requestId, {this.code = 'INTERNAL'});

  final String? requestId;
  final String code;
}

final class StorageFailure extends AppFailure {
  const StorageFailure(this.reason);

  final String reason;
}

final class UpdateRequiredFailure extends AppFailure {
  const UpdateRequiredFailure({this.minVersion, this.storeUrl});

  final String? minVersion;
  final String? storeUrl;
}
