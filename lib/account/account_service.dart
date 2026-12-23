import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const demoEmail = 'sofia@example.test';
const demoPassword = 'Familias2026!';
const demoResetCode = '123456';

class AccountFailure implements Exception {
  const AccountFailure(
    this.code, {
    this.retryAfter = 0,
    this.fields = const {},
  });
  final String code;
  final int retryAfter;
  final Set<String> fields;
}

class AccountIdentity {
  const AccountIdentity(this.name, this.email);
  final String name;
  final String email;
}

class ResetChallenge {
  ResetChallenge(this.id, int expiresInSeconds)
    : expiresAt = DateTime.now().add(Duration(seconds: expiresInSeconds));
  final String id;
  final DateTime expiresAt;
}

abstract interface class AccountService {
  bool get isDemo;
  Future<AccountIdentity?> restore();
  Future<AccountIdentity> login(String email, String password);
  Future<ResetChallenge> requestReset(String email);
  Future<void> confirmReset(String id, String code, String newPassword);
  Future<void> logout();
}

final accountServiceProvider = Provider<AccountService>((ref) {
  const url = String.fromEnvironment('AILN_API_BASE_URL');
  if (url.isEmpty) return DemoAccountService();
  final uri = Uri.parse(url);
  if (uri.scheme != 'https' || !uri.hasAuthority) {
    throw ArgumentError('AILN_API_BASE_URL must use HTTPS.');
  }
  final dio = Dio(
    BaseOptions(
      baseUrl: url.replaceFirst(RegExp(r'/+$'), ''),
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      contentType: Headers.jsonContentType,
    ),
  );
  ref.onDispose(dio.close);
  return DioAccountService(dio, const FlutterSecureStorage());
});

class DioAccountService implements AccountService {
  DioAccountService(this._dio, this._storage);
  final Dio _dio;
  final FlutterSecureStorage _storage;
  String? _accessToken;
  DateTime? _accessExpiresAt;
  Future<void>? _refreshInFlight;
  static const _refreshKey = 'ailn.refreshToken';

  @override
  bool get isDemo => false;

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic>? body, {
    String? accessToken,
  }) async {
    for (var attempt = 0; ; attempt++) {
      try {
        final response = await _dio.post<Map<String, dynamic>>(
          '/api/v1$path',
          data: body,
          options: Options(
            headers: {
              if (accessToken != null) 'Authorization': 'Bearer $accessToken',
            },
          ),
        );
        final payload = response.data;
        if (payload?['success'] != true) {
          throw const AccountFailure('INVALID_RESPONSE');
        }
        return (payload!['data'] as Map<String, dynamic>?) ?? {};
      } on DioException catch (error) {
        final payload = error.response?.data;
        final code = payload is Map ? payload['code'] : null;
        final retryAfter =
            int.tryParse(error.response?.headers.value('retry-after') ?? '') ??
            0;
        if (code == 'AUTH_BUSY' && attempt < 3) {
          final seconds = retryAfter > 0 ? retryAfter : 1;
          await Future<void>.delayed(
            Duration(seconds: seconds * (1 << attempt)),
          );
          continue;
        }
        final errors = payload is Map ? payload['errors'] : null;
        throw AccountFailure(
          code is String ? code : 'NETWORK_ERROR',
          retryAfter: retryAfter,
          fields: errors is Map
              ? errors.keys.map((key) => key.toString()).toSet()
              : {},
        );
      }
    }
  }

  @override
  Future<AccountIdentity> login(String email, String password) async {
    final data = await _post('/auth/login', {
      'email': email,
      'password': password,
    });
    final account = data['account'];
    if (account is! Map ||
        account['name'] is! String ||
        account['email'] is! String) {
      throw const AccountFailure('INVALID_RESPONSE');
    }
    await _saveTokens(data);
    return AccountIdentity(
      account['name'] as String,
      account['email'] as String,
    );
  }

  Future<void> _saveTokens(Map<String, dynamic> data) async {
    final access = data['accessToken'];
    final refresh = data['refreshToken'];
    final expires = data['expiresInSeconds'];
    if (access is! String ||
        access.isEmpty ||
        refresh is! String ||
        refresh.isEmpty ||
        expires is! int ||
        expires <= 0) {
      throw const AccountFailure('INVALID_RESPONSE');
    }
    await _storage.write(key: _refreshKey, value: refresh);
    _accessToken = access;
    _accessExpiresAt = DateTime.now().add(Duration(seconds: expires));
  }

  Future<void> _clearSession() async {
    _accessToken = null;
    _accessExpiresAt = null;
    await _storage.delete(key: _refreshKey);
  }

  Future<void> _refresh() {
    return _refreshInFlight ??= _performRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
  }

  Future<void> _performRefresh() async {
    final refresh = await _storage.read(key: _refreshKey);
    if (refresh == null) throw const AccountFailure('AUTH_SESSION_TERMINATED');
    try {
      await _saveTokens(
        await _post('/auth/refresh-token', {'refreshToken': refresh}),
      );
    } on AccountFailure catch (failure) {
      // A lost response may have consumed the single-use token. Never replay it.
      if (failure.code != 'AUTH_BUSY' && failure.code != 'TOO_MANY_ATTEMPTS') {
        await _clearSession();
      }
      rethrow;
    }
  }

  @override
  Future<AccountIdentity?> restore() async {
    if (await _storage.read(key: _refreshKey) == null) return null;
    await _refresh();
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/me',
        options: Options(headers: {'Authorization': 'Bearer $_accessToken'}),
      );
      final data = response.data?['data'];
      if (response.data?['success'] != true ||
          data is! Map ||
          data['name'] is! String ||
          data['email'] is! String) {
        throw const AccountFailure('INVALID_RESPONSE');
      }
      return AccountIdentity(data['name'] as String, data['email'] as String);
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) await _clearSession();
      throw const AccountFailure('NETWORK_ERROR');
    }
  }

  @override
  Future<ResetChallenge> requestReset(String email) async {
    final data = await _post('/auth/password-resets', {'email': email});
    final id = data['resetId'];
    final expires = data['codeExpiresInSeconds'];
    if (id is! String || id.isEmpty || expires is! int || expires <= 0) {
      throw const AccountFailure('INVALID_RESPONSE');
    }
    return ResetChallenge(id, expires);
  }

  @override
  Future<void> confirmReset(String id, String code, String newPassword) async {
    await _post('/auth/password-resets/${Uri.encodeComponent(id)}/confirm', {
      'code': code,
      'newPassword': newPassword,
    });
    await _clearSession();
  }

  @override
  Future<void> logout() async {
    if (_accessToken != null &&
        _accessExpiresAt?.isAfter(DateTime.now()) != true) {
      await _refresh();
    }
    final token = _accessToken;
    if (token != null) await _post('/auth/logout', null, accessToken: token);
    await _clearSession();
  }
}

/// Local test double. No real accounts or email delivery are involved.
class DemoAccountService implements AccountService {
  String _password = demoPassword;
  int _request = 0;
  int _attempts = 0;
  ResetChallenge? _challenge;
  bool _knownAccount = false;

  @override
  bool get isDemo => true;

  @override
  Future<AccountIdentity?> restore() async => null;

  @override
  Future<AccountIdentity> login(String email, String password) async {
    if (email.toLowerCase() != demoEmail || password != _password) {
      throw const AccountFailure('AUTH_INVALID_CREDENTIALS');
    }
    return const AccountIdentity('Sofia', demoEmail);
  }

  @override
  Future<ResetChallenge> requestReset(String email) async {
    _knownAccount = email.toLowerCase() == demoEmail;
    _attempts = 0;
    return _challenge = ResetChallenge('demo-${++_request}', 900);
  }

  @override
  Future<void> confirmReset(String id, String code, String newPassword) async {
    final challenge = _challenge;
    if (challenge == null ||
        challenge.id != id ||
        DateTime.now().isAfter(challenge.expiresAt)) {
      throw const AccountFailure('CODE_EXPIRED');
    }
    if (_attempts >= 5) throw const AccountFailure('CODE_EXPIRED');
    if (code != demoResetCode || !_knownAccount) {
      _attempts++;
      throw const AccountFailure('CODE_INVALID');
    }
    if (newPassword.length < 8 ||
        newPassword.length > 128 ||
        const [
          'password',
          'password123',
          '12345678',
          'qwerty123',
        ].contains(newPassword.toLowerCase())) {
      throw const AccountFailure('PASSWORD_WEAK');
    }
    _password = newPassword;
    _challenge = null;
  }

  @override
  Future<void> logout() async {}
}
