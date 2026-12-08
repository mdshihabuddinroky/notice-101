sealed class Failure implements Exception {
  const Failure();
}

final class NetworkFailure extends Failure {
  const NetworkFailure();
}

final class ServerFailure extends Failure {
  const ServerFailure([this.statusCode]);
  final int? statusCode;
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure();
}
