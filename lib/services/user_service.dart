import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/user.dart';

/// An error with a message that is safe to show to the user.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class UserService {
  UserService({http.Client? client}) : _client = client ?? http.Client();

  static final Uri _usersUri = Uri.parse(
    'https://jsonplaceholder.typicode.com/users',
  );
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;

  Future<List<User>> fetchUsers() async {
    try {
      final response = await _client
          .get(_usersUri, headers: _headers)
          .timeout(_timeout);

      if (response.statusCode != 200) {
        throw ApiException(
          'The server returned an error (${response.statusCode}). '
          'Please try again later.',
        );
      }

      final data = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
      return data
          .map((item) => User.fromJson(item as Map<String, dynamic>))
          .toList();
    } on TimeoutException {
      throw const ApiException('The request took too long. Please try again.');
    } on http.ClientException {
      throw const ApiException(
        'Could not reach the server. Check your internet connection.',
      );
    } on FormatException {
      throw const ApiException('Received an unexpected response.');
    } on TypeError {
      // The JSON was valid but did not have the expected shape.
      throw const ApiException('Received an unexpected response.');
    }
  }

  // The API can reject Dart's default User-Agent on mobile. Browsers set their
  // own, so it is left out on web.
  Map<String, String> get _headers => {
    'Accept': 'application/json',
    if (!kIsWeb) 'User-Agent': 'FlutterUserDirectory/1.0',
  };

  void dispose() => _client.close();
}
