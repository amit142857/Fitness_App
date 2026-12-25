/// Domain-level exception thrown when a GenUI payload cannot be fetched or parsed.
class GenUiException implements Exception {
  const GenUiException(this.message, {this.cause, this.stackTrace});

  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => 'GenUiException: $message';
}

/// Thrown when a remote LLM provider has not been configured with an API key.
class GenUiUnconfiguredException extends GenUiException {
  const GenUiUnconfiguredException([
    super.message =
        'Remote AI provider is not configured. Using local MockGenUiService demo mode.',
  ]);
}
