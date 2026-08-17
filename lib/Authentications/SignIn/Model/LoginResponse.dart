
class LoginResponse {
  bool? status;
  LoginData ? message;

  LoginResponse({this.status, this.message});

  LoginResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message =
    json['message'] != null ? LoginData .fromJson(json['message']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.message != null) {
      data['message'] = this.message!.toJson();
    }
    return data;
  }
}

class LoginData  {
  int? id;
  String? name;
  String? email;
  String? password;
  int? role;
  int? status;
  String? apiToken;

  LoginData (
      {this.id,
        this.name,
        this.email,
        this.password,
        this.role,
        this.status,
        this.apiToken});

  LoginData .fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    password = json['password'];
    role = json['role'];
    status = json['status'];
    apiToken = json['api_token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['email'] = this.email;
    data['password'] = this.password;
    data['role'] = this.role;
    data['status'] = this.status;
    data['api_token'] = this.apiToken;
    return data;
  }
}