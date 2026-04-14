class APIError implements Error {
  final String message;

  final int code;

  APIError(this.message, this.code);

  @override
  String toString() {
    return 'RequestError{message: $message, statusCode: $code}';
  }

  @override
  StackTrace? get stackTrace => null;
}