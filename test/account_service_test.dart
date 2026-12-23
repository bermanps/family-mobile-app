import 'package:dio/dio.dart';
import 'package:familias/account/account_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'account transport uses the contract and rotates secure refresh tokens',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      const storage = FlutterSecureStorage();
      final requests = <RequestOptions>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            requests.add(request);
            final data = switch (request.path) {
              '/api/v1/auth/login' => {
                'accessToken': 'access-one',
                'refreshToken': 'refresh-one',
                'expiresInSeconds': 900,
                'account': {'name': 'Sofia', 'email': 'sofia@example.test'},
              },
              '/api/v1/auth/refresh-token' => {
                'accessToken': 'access-two',
                'refreshToken': 'refresh-two',
                'expiresInSeconds': 900,
                'account': null,
              },
              '/api/v1/me' => {'name': 'Sofia', 'email': 'sofia@example.test'},
              '/api/v1/auth/password-resets' => {
                'resetId': 'reset-id',
                'codeExpiresInSeconds': 900,
              },
              _ => <String, dynamic>{},
            };
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: request,
                statusCode: 200,
                data: {'success': true, 'data': data},
              ),
            );
          },
        ),
      );
      final service = DioAccountService(dio, storage);
      final account = await service.login('sofia@example.test', 'Example123!');
      expect(account.name, 'Sofia');
      expect(requests[0].data, {
        'email': 'sofia@example.test',
        'password': 'Example123!',
      });
      expect(await storage.read(key: 'ailn.refreshToken'), 'refresh-one');
      expect(await storage.readAll(), {'ailn.refreshToken': 'refresh-one'});
      expect((await service.restore())?.email, account.email);
      expect(requests[1].data, {'refreshToken': 'refresh-one'});
      expect(requests[2].headers['Authorization'], 'Bearer access-two');
      expect(await storage.read(key: 'ailn.refreshToken'), 'refresh-two');
      final challenge = await service.requestReset(account.email);
      expect(requests[3].data, {'email': account.email});
      expect(challenge.id, 'reset-id');
      await service.confirmReset(challenge.id, '123456', 'Nuevo123!');
      expect(requests[4].path, '/api/v1/auth/password-resets/reset-id/confirm');
      expect(requests[4].data, {'code': '123456', 'newPassword': 'Nuevo123!'});
      expect(await storage.readAll(), isEmpty);
      dio.close();
    },
  );

  test(
    'demo recovery invalidates old challenges and does not reveal accounts',
    () async {
      final service = DemoAccountService();
      final old = await service.requestReset(demoEmail);
      final current = await service.requestReset(demoEmail);
      await expectLater(
        service.confirmReset(old.id, demoResetCode, 'NewDemo2026!'),
        throwsA(
          isA<AccountFailure>().having((e) => e.code, 'code', 'CODE_EXPIRED'),
        ),
      );
      await service.confirmReset(current.id, demoResetCode, 'NewDemo2026!');
      await expectLater(
        service.login(demoEmail, demoPassword),
        throwsA(isA<AccountFailure>()),
      );
      expect((await service.login(demoEmail, 'NewDemo2026!')).name, 'Sofia');
      final unknown = await service.requestReset('unknown@example.test');
      await expectLater(
        service.confirmReset(unknown.id, demoResetCode, 'NewDemo2026!'),
        throwsA(
          isA<AccountFailure>().having((e) => e.code, 'code', 'CODE_INVALID'),
        ),
      );
    },
  );
}
