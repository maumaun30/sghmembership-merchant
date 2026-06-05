/// Normalized API error surfaced to the UI layer.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.errors});

  final String message;
  final int? statusCode;

  /// Laravel validation map: { field: [messages] }
  final Map<String, List<String>>? errors;

  bool get isUnauthorized => statusCode == 401;
  bool get isValidation => statusCode == 422;

  /// First validation message for [field], if present.
  String? fieldError(String field) => errors?[field]?.first;

  @override
  String toString() => message;
}
