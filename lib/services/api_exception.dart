enum ApiErrorType {
  network,
  sessionExpired,
  invalidCredentials,
  emailNotConfirmed,
  emailTaken,
  weakPassword,
  overlap,
  sessionNotAvailable,
  notFound,
  server,
}

/// Error de la API ya clasificado; la interfaz lo traduce con `errorMessage`.
class ApiException implements Exception {
  const ApiException(this.type, {this.statusCode, this.detail});

  final ApiErrorType type;
  final int? statusCode;
  final String? detail;

  @override
  String toString() => 'ApiException($type, $statusCode, $detail)';

  /// Clasifica la respuesta de error de Supabase Auth (GoTrue).
  factory ApiException.fromAuth(int status, Map<String, dynamic>? body) {
    final code = (body?['error_code'] ?? body?['error'] ?? '').toString();
    final msg = (body?['msg'] ?? body?['message'] ?? body?['error_description'] ?? '').toString();
    final lower = msg.toLowerCase();
    final type = switch (code) {
      'invalid_credentials' || 'invalid_grant' when !lower.contains('refresh') => ApiErrorType.invalidCredentials,
      'email_not_confirmed' => ApiErrorType.emailNotConfirmed,
      'user_already_exists' || 'email_exists' => ApiErrorType.emailTaken,
      'weak_password' => ApiErrorType.weakPassword,
      'refresh_token_not_found' ||
      'refresh_token_already_used' ||
      'session_not_found' ||
      'session_expired' ||
      'bad_jwt' => ApiErrorType.sessionExpired,
      _ when lower.contains('already registered') => ApiErrorType.emailTaken,
      _ when lower.contains('email not confirmed') => ApiErrorType.emailNotConfirmed,
      _ when lower.contains('invalid login') => ApiErrorType.invalidCredentials,
      _ when lower.contains('refresh token') => ApiErrorType.sessionExpired,
      _ when status == 401 => ApiErrorType.sessionExpired,
      _ => ApiErrorType.server,
    };
    return ApiException(type, statusCode: status, detail: msg.isEmpty ? code : msg);
  }

  /// Clasifica la respuesta de error de PostgREST.
  factory ApiException.fromRest(int status, Map<String, dynamic>? body) {
    final code = (body?['code'] ?? '').toString();
    final msg = (body?['message'] ?? '').toString();
    final type = switch (code) {
      '23P01' => ApiErrorType.overlap, // restricción sessions_no_overlap
      'P0001' when msg.contains('session_not_available') => ApiErrorType.sessionNotAvailable,
      '23505' when msg.contains('session_reports') => ApiErrorType.sessionNotAvailable,
      _ when status == 404 => ApiErrorType.notFound,
      _ => ApiErrorType.server,
    };
    return ApiException(type, statusCode: status, detail: msg.isEmpty ? code : msg);
  }
}
