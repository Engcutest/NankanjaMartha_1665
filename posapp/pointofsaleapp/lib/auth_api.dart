import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthUser {
  const AuthUser({required this.id, required this.name, required this.email});

  final String id;
  final String name;
  final String email;

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
  );
}

abstract interface class AuthGateway {
  Future<AuthUser?> restoreSession();

  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required bool rememberMe,
  });

  Future<AuthUser> login({
    required String name,
    required String email,
    required String password,
    required bool rememberMe,
  });
}

class AuthException implements Exception {
  const AuthException(
    this.message, {
    this.statusCode,
    this.attemptsRemaining,
    this.lockedOut = false,
  });

  final String message;
  final int? statusCode;
  final int? attemptsRemaining;
  final bool lockedOut;

  @override
  String toString() => message;
}

class AuthApi implements AuthGateway {
  AuthApi({
    http.Client? client,
    FlutterSecureStorage? secureStorage,
    String? baseUrl,
  }) : _client = client ?? http.Client(),
       _secureStorage = secureStorage ?? const FlutterSecureStorage(),
       _baseUrl = baseUrl ?? _defaultBaseUrl;

  static const _configuredBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const _tokenKey = 'pos_access_token';
  static String? _sessionToken;
  static final AuthApi instance = AuthApi();
  static String? get sessionToken => _sessionToken;

  final http.Client _client;
  final FlutterSecureStorage _secureStorage;
  final String _baseUrl;

  static String get _defaultBaseUrl {
    if (_configuredBaseUrl.isNotEmpty) return _configuredBaseUrl;
    if (kIsWeb) return 'http://localhost:8000';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'http://10.0.2.2:8000',
      _ => 'http://127.0.0.1:8000',
    };
  }

  @override
  Future<AuthUser?> restoreSession() async {
    final token = await _secureStorage.read(key: _tokenKey);
    if (token == null) return null;

    try {
      final response = await _client
          .get(
            Uri.parse('$_baseUrl/auth/me'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 401) {
        await _secureStorage.delete(key: _tokenKey);
        return null;
      }
      final decoded = jsonDecode(response.body);
      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded is! Map<String, dynamic>) {
        throw const AuthException(
          'Could not restore the saved sign-in. Please sign in again.',
        );
      }
      _sessionToken = token;
      return AuthUser.fromJson(decoded);
    } on TimeoutException {
      throw const AuthException(
        'The server took too long to respond. Please try again.',
      );
    } on http.ClientException {
      throw const AuthException(
        'Could not connect to the server. Sign in when the connection is available.',
      );
    } on FormatException {
      throw const AuthException('The server returned an invalid response.');
    }
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required bool rememberMe,
  }) async {
    final response = await _post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
    return _saveResponse(response, rememberMe);
  }

  @override
  Future<AuthUser> login({
    required String name,
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final response = await _post('/auth/login', {
      'name': name,
      'email': email,
      'password': password,
    });
    return _saveResponse(response, rememberMe);
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, String> body,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$_baseUrl$path'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const AuthException('The server returned an invalid response.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final detail = decoded['detail'];
        final detailMap = detail is Map<String, dynamic> ? detail : null;
        throw AuthException(
          detailMap?['message'] as String? ??
              (detail is String ? detail : null) ??
              'The request could not be completed.',
          statusCode: response.statusCode,
          attemptsRemaining: detailMap?['attempts_remaining'] as int?,
          lockedOut: response.statusCode == 423,
        );
      }
      return decoded;
    } on TimeoutException {
      throw const AuthException(
        'The server took too long to respond. Please try again.',
      );
    } on http.ClientException {
      throw const AuthException(
        'Could not connect to the server. Check your connection and try again.',
      );
    } on FormatException {
      throw const AuthException('The server returned an invalid response.');
    }
  }

  Future<AuthUser> _saveResponse(
    Map<String, dynamic> response,
    bool rememberMe,
  ) async {
    final token = response['access_token'] as String?;
    final userData = response['user'];
    if (token == null || userData is! Map<String, dynamic>) {
      throw const AuthException('The server returned an incomplete response.');
    }
    _sessionToken = token;
    if (rememberMe) {
      await _secureStorage.write(key: _tokenKey, value: token);
    } else {
      await _secureStorage.delete(key: _tokenKey);
    }
    return AuthUser.fromJson(userData);
  }
}
