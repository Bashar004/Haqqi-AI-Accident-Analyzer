class AuthenticationResponse {
  final String token;
  final String firstname;

  AuthenticationResponse({required this.token, required this.firstname});

  factory AuthenticationResponse.fromJson(Map<String, dynamic> json) {
    return AuthenticationResponse(
      token: json['token'] ?? '',
      firstname: json['firstname'] ?? 'User',
    );
  }
}