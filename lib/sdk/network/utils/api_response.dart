import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart' as dio;

class ApiResponse {
  dynamic dioResponse(dio.Response response) {

    log("response.........${response.statusCode}", name: "dioResponse | ApiResponse");
    switch (response.statusCode) {
      case 200:
        var map = response.data;
        return map;
      case 400:
        throw BadRequestException("BadRequestException");
      case 401:
        throw UnauthorisedException("UnauthorisedException");
      case 403:
        throw UnauthorisedException("UnauthorisedException");
      case 500:
        throw FetchDataException(
            'Error occured while Communication with Server with StatusCode : FetchDataException');
      default:
        throw FetchDataException(
            'Error occured while Communication with Server with StatusCode : FetchDataException');
    }
  }
}

class AppException implements Exception {
  final _message;
  final _prefix;

  AppException([this._message, this._prefix]);

  String toString() {
    return "$_prefix$_message";
  }
}

class FetchDataException extends AppException {
  FetchDataException([String? message])
      : super(message??"", "Error During Communication: ");
}

class BadRequestException extends AppException {
  BadRequestException([message]) : super(message, "Invalid Request: ");
}

class UnauthorisedException extends AppException {
  UnauthorisedException([message]) : super(message, "Unauthorised: ");
}

class InvalidInputException extends AppException {
  InvalidInputException([String? message]) : super(message??"", "Invalid Input: ");
}
