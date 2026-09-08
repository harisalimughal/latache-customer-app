/// The bare `{success, data, message}` envelope the password-reset endpoints
/// answer with. Both carry a null `data` — the message is the whole payload:
///
/// ```json
/// {"success": true, "data": null,
///  "message": "If an eligible account exists, password reset instructions have been sent."}
/// ```
class AuthMessageResponse {
  final bool success;
  final String message;

  const AuthMessageResponse({required this.success, required this.message});

  factory AuthMessageResponse.fromJson(Map<String, dynamic> json) =>
      AuthMessageResponse(
        success: json['success'] == true,
        message: json['message']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {'success': success, 'message': message};
}
