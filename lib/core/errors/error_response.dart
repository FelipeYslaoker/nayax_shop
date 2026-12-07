class ErrorResponse {
  final String message;

  const ErrorResponse({required this.message});

  static ErrorResponse unknownError() {
    return const ErrorResponse(message: 'Erro Desconhecido');
  }

  factory ErrorResponse.fromMap(Map<String, dynamic> map) {
    return ErrorResponse(message: map['message'] as String);
  }
}
