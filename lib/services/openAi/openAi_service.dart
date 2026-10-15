import 'dart:developer';

import 'package:latache/sdk/network/utils/config.dart';

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class OpenAiApi {
  static final ImageUrl = Uri.parse(
    "https://api.openai.com/v1/images/generations",
  );

  static final headers = {
    "Content-Type": "application/json",
    "Authorization": "Bearer $AiKey",
  };

  static final headers1 = {
    "Authorization": "Bearer $AiKey",
    "Content-Type": "application/json",
    'Transfer-Encoding': 'chunked',
  };
  static Future<String?> generateImage({required List<String> query}) async {
    try {
      var res = await http.post(
        ImageUrl,
        headers: headers,
        body: jsonEncode({
          "prompt": query.join(" "),
          "n": 1,
          "size": '1024x1024',
        }),
      );

      if (res.statusCode == 200) {
        var data = jsonDecode(res.body.toString());
        return '${data['data'][0]['url']}';
      } else {
        log("Failed to fetch image: ${res.statusCode}");
        log(res.body);
      }
    } catch (e) {
      log("Error occurred: $e");
    }
    return null;
  }

  static Future<StreamSubscription<String>> sendMessageGPT({
    required List<Map<String, String>> conversationHistory,
    required Function(String) onData,
    required Function(String) onError,
    required Function() onDone,
  }) async {
    try {
      var request =
          http.Request('POST', Uri.parse("$ChatBASE_URL/chat/completions"))
            ..headers.addAll(headers)
            ..body = jsonEncode({
              "model": 'gpt-3.5-turbo',
              "messages": conversationHistory,
              'stream': true,
              'temperature': 1,
              'n': 1,
            });

      var response = await request.send();
      if (response.statusCode == 200) {
        return response.stream
            .transform(utf8.decoder)
            .listen(
              onData,
              onError: (error) => onError(error.toString()),
              onDone: onDone,
            );
      } else {
        var responseBody = await response.stream.bytesToString();
        onError(
          "Failed to fetch response: ${response.statusCode}\n$responseBody",
        );
      }
    } catch (error) {
      onError("Error occurred: $error");
    }
    return StreamController<String>().stream.listen((_) {});
  }

  static Future<StreamSubscription<String>> sendTemplateGPT({
    required List<Map<String, Object>> msg,
    required Function(String) onData,
    required Function(String) onError,
    required Function() onDone,
  }) async {
    try {
      var request =
          http.Request('POST', Uri.parse("$ChatBASE_URL/chat/completions"))
            ..headers.addAll(headers)
            ..body = jsonEncode({
              "model": 'gpt-4o',
              "messages": msg,
              'stream': true,
            });

      var response = await request.send();
      if (response.statusCode == 200) {
        return response.stream
            .transform(utf8.decoder)
            .listen(
              onData,
              onError: (error) => onError(error.toString()),
              onDone: onDone,
            );
      } else {
        var responseBody = await response.stream.bytesToString();
        onError(
          "Failed to fetch response: ${response.statusCode}\n$responseBody",
        );
      }
    } catch (error) {
      onError("Error occurred: $error");
    }
    return StreamController<String>().stream.listen((_) {});
  }
}
