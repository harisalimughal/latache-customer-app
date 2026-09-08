/// Body of `POST api/auth/forgot-password`.
class ForgotPasswordRequest {
  final String email;

  const ForgotPasswordRequest({required this.email});

  Map<String, dynamic> toJson() => {'email': email};

  @override
  String toString() => '$runtimeType(${toJson()})';
}
