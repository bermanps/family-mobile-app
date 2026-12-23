import 'dart:convert';

import 'package:familias/main.dart';
import 'package:familias/account/account_service.dart';
import 'package:familias/l10n/generated/app_localizations_es.dart';
import 'package:familias/onboarding/family_draft.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<DraftStore> makeStore([Map<String, Object> initial = const {}]) async {
    SharedPreferences.setMockInitialValues(initial);
    return DraftStore(await SharedPreferences.getInstance());
  }

  Future<void> tapText(WidgetTester tester, String label) async {
    final finder = find.text(label);
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  test(
    'each priority maps to a different course and a general plan is available',
    () {
      final plans = FamilyPriority.values
          .map(
            (priority) =>
                SuggestedPlan.forPriority(priority, AppLocalizationsEs()),
          )
          .toList();
      expect(
        plans.map((p) => p.course).toSet().length,
        FamilyPriority.values.length,
      );
      expect(
        SuggestedPlan.forPriority(null, AppLocalizationsEs()).course,
        'Primeros pasos para comprender el autismo',
      );
    },
  );

  test('draft round trip retains answers and stage', () async {
    final store = await makeStore();
    const draft = FamilyDraft(
      step: FlowStep.priority,
      role: 'parent',
      nickname: 'Tomi',
      age: '3-5',
      priority: FamilyPriority.routines,
    );
    await store.save(draft);
    final restored = store.load();
    expect(restored.toJson(), draft.toJson());
  });

  testWidgets(
    'onboarding saves answers, changes plan, and opens registration',
    (tester) async {
      final store = await makeStore();
      await tester.pumpWidget(FamiliasApp(store: store));
      await tester.pumpAndSettle();
      await tapText(tester, 'Comenzar mi recorrido');
      await tapText(tester, 'Mamá o papá');
      await tapText(tester, 'Continuar');
      await tester.enterText(find.byType(TextField), 'Tomi');
      await tapText(tester, '3 a 5 años');
      await tapText(tester, 'Continuar');
      await tapText(tester, 'Organizar rutinas y cambios');
      await tapText(tester, 'Continuar');
      expect(find.text('Elegir una imagen que se entienda'), findsOneWidget);
      expect(store.load().nickname, 'Tomi');
      expect(store.load().role, 'parent');
      expect(store.load().age, '3-5');
      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Acompañar la comunicación');
      await tapText(tester, 'Continuar');
      expect(find.text('Pedir y elegir'), findsOneWidget);
      await tapText(tester, 'Crear mi cuenta gratis');
      expect(find.text('Versión de prueba'), findsOneWidget);
      expect(store.load().priority, FamilyPriority.communication);
    },
  );

  testWidgets('skipping all questions gives a general plan', (tester) async {
    final store = await makeStore();
    await tester.pumpWidget(FamiliasApp(store: store));
    await tester.pumpAndSettle();
    await tapText(tester, 'Comenzar mi recorrido');
    for (var i = 0; i < 3; i++) {
      await tapText(tester, 'Prefiero responder después');
    }
    expect(
      find.text('Primeros pasos para comprender el autismo'),
      findsOneWidget,
    );
    expect(store.load().priority, isNull);
  });

  testWidgets(
    'saved draft restores on launch with large text and a keyboard inset',
    (tester) async {
      final store = await makeStore({
        DraftStore.key: jsonEncode(
          const FamilyDraft(
            step: FlowStep.child,
            nickname: 'Tomi',
            age: '3-5',
          ).toJson(),
        ),
      });
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(FamiliasApp(store: store));
      await tester.pumpAndSettle();
      expect(find.text('Tomi'), findsOneWidget);
      await tapText(tester, 'Continuar');
      expect(
        find.text('¿En qué necesita apoyo tu familia hoy?'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'registration validates all inputs and accepts corrected details',
    (tester) async {
      final store = await makeStore({
        DraftStore.key: jsonEncode(
          const FamilyDraft(
            step: FlowStep.createAccount,
            nickname: 'Tomi',
            priority: FamilyPriority.routines,
          ).toJson(),
        ),
      });
      await tester.pumpWidget(FamiliasApp(store: store));
      await tester.pumpAndSettle();
      await tapText(tester, 'Continuar');
      expect(find.text('Ingresa tu nombre.'), findsOneWidget);
      expect(find.text('Ingresa tu correo electrónico.'), findsOneWidget);
      expect(find.text('Elige una contraseña.'), findsOneWidget);
      expect(
        find.text('Confirma que eres una persona adulta.'),
        findsOneWidget,
      );
      expect(find.text('Acepta los términos para continuar.'), findsOneWidget);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Sofía');
      await tester.enterText(fields.at(1), 'incorrecto');
      await tester.enterText(fields.at(2), '123');
      await tapText(tester, 'Continuar');
      expect(
        find.text('Ingresa un correo válido, por ejemplo nombre@ejemplo.com.'),
        findsOneWidget,
      );
      expect(
        find.text('La contraseña debe tener al menos 8 caracteres.'),
        findsOneWidget,
      );
      await tester.enterText(fields.at(1), 'sofia@example.test');
      await tester.enterText(fields.at(2), 'demo1234');
      await tester.ensureVisible(find.byTooltip('Mostrar contraseña'));
      await tester.tap(find.byTooltip('Mostrar contraseña'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Ocultar contraseña'), findsOneWidget);
      await tapText(tester, 'Confirmo que soy una persona adulta.');
      await tapText(tester, 'Acepto los términos de uso.');
      await tapText(tester, 'Continuar');
      expect(find.text('Verifica tu correo'), findsOneWidget);
      expect(find.text('sofia@example.test'), findsOneWidget);
    },
  );

  testWidgets(
    'correct email, retry wrong code, and reach Inicio with the plan',
    (tester) async {
      final store = await makeStore({
        DraftStore.key: jsonEncode(
          const FamilyDraft(
            step: FlowStep.createAccount,
            nickname: 'Tomi',
            priority: FamilyPriority.communication,
          ).toJson(),
        ),
      });
      await tester.pumpWidget(FamiliasApp(store: store));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Sofia');
      await tester.enterText(fields.at(1), 'sofia@example.test');
      await tester.enterText(fields.at(2), 'example123');
      await tapText(tester, 'Confirmo que soy una persona adulta.');
      await tapText(tester, 'Acepto los términos de uso.');
      await tapText(tester, 'Continuar');
      await tapText(tester, 'Corregir correo');
      expect(find.text('Sofia'), findsOneWidget);
      expect(find.text('sofia@example.test'), findsOneWidget);
      await tester.enterText(fields.at(1), 'nuevo@example.test');
      await tapText(tester, 'Continuar');
      expect(find.text('nuevo@example.test'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '654321');
      await tapText(tester, 'Verificar código');
      expect(
        find.text(
          'El código es incorrecto. Revisa el ejemplo e intenta otra vez.',
        ),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextFormField), '123456');
      await tapText(tester, 'Verificar código');
      expect(find.text('Hola, Sofia'), findsOneWidget);
      expect(find.text('Pedir y elegir'), findsOneWidget);
      expect(find.text('Tu siguiente paso'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Crea tu cuenta gratis'), findsNothing);
      final saved = store.preferences.getString(DraftStore.key)!;
      expect(saved, isNot(contains('example123')));
      expect(saved, isNot(contains('nuevo@example.test')));
      expect(store.load().step, FlowStep.createAccount);
      expect(store.load().priority, FamilyPriority.communication);
    },
  );

  testWidgets(
    'registration can reach continue with maximum text and keyboard inset',
    (tester) async {
      final store = await makeStore({
        DraftStore.key: jsonEncode(
          const FamilyDraft(step: FlowStep.createAccount).toJson(),
        ),
      });
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(FamiliasApp(store: store));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Sofia');
      await tester.enterText(fields.at(1), 'sofia@example.test');
      await tester.enterText(fields.at(2), 'example123');
      await tapText(tester, 'Confirmo que soy una persona adulta.');
      await tapText(tester, 'Acepto los términos de uso.');
      await tapText(tester, 'Continuar');
      expect(find.text('Verifica tu correo'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '123456');
      await tapText(tester, 'Verificar código');
      expect(find.text('Hola, Sofia'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  for (final (
        language,
        start,
        next,
        skip,
        create,
        adult,
        terms,
        verify,
        greeting,
        error,
      )
      in [
        (
          'en',
          'Start my journey',
          'Continue',
          "I'd rather answer later",
          'Create my free account',
          'I confirm that I am an adult.',
          'I accept the terms of use.',
          'Verify code',
          'Hello, Sofia',
          'Enter your name.',
        ),
        (
          'pt',
          'Começar minha jornada',
          'Continuar',
          'Prefiro responder depois',
          'Criar minha conta grátis',
          'Confirmo que sou uma pessoa adulta.',
          'Aceito os termos de uso.',
          'Verificar código',
          'Olá, Sofia',
          'Digite seu nome.',
        ),
      ]) {
    testWidgets('complete localized onboarding and registration in $language', (
      tester,
    ) async {
      final store = await makeStore({'ailn.locale': language});
      await tester.pumpWidget(FamiliasApp(store: store));
      await tester.pumpAndSettle();
      await tapText(tester, start);
      for (var i = 0; i < 3; i++) {
        await tapText(tester, skip);
      }
      await tapText(tester, create);
      await tapText(tester, next);
      expect(find.text(error), findsOneWidget);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Sofia');
      await tester.enterText(fields.at(1), 'sofia@example.test');
      await tester.enterText(fields.at(2), 'demo1234');
      await tapText(tester, adult);
      await tapText(tester, terms);
      await tapText(tester, next);
      await tester.enterText(find.byType(TextFormField), '123456');
      await tapText(tester, verify);
      expect(find.text(greeting), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets(
    'router preserves the allowed step and rejects direct access to Home',
    (tester) async {
      final store = await makeStore();
      await tester.pumpWidget(FamiliasApp(store: store));
      await tester.pumpAndSettle();
      final router = GoRouter.of(tester.element(find.byType(OnboardingScreen)));
      router.go('/home');
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/');
      await tapText(tester, 'Comenzar mi recorrido');
      expect(
        router.routeInformationProvider.value.uri.path,
        '/onboarding/role',
      );
      await tapText(tester, 'Mamá o papá');
      await tapText(tester, 'Continuar');
      expect(
        router.routeInformationProvider.value.uri.path,
        '/onboarding/child',
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        '/onboarding/role',
      );
      expect(store.load().role, 'parent');
      expect(tester.takeException(), isNull);
    },
  );
  for (final (
        language,
        existing,
        login,
        forgot,
        request,
        change,
        backLogin,
        invalid,
        wrongCode,
        success,
        greeting,
      )
      in [
        (
          'es',
          'Ya soy parte de AILN Familias',
          'Entrar',
          '¿Olvidaste tu contraseña?',
          'Solicitar código',
          'Cambiar contraseña',
          'Volver a iniciar sesión',
          'Correo o contraseña incorrectos.',
          'El código es incorrecto. Revisa el ejemplo e intenta otra vez.',
          'Contraseña actualizada',
          'Hola, Sofia',
        ),
        (
          'en',
          "I'm already part of AILN Families",
          'Sign in',
          'Forgot your password?',
          'Request code',
          'Change password',
          'Back to sign in',
          'Incorrect email or password.',
          'The code is incorrect. Check the example and try again.',
          'Password updated',
          'Hello, Sofia',
        ),
        (
          'pt',
          'Já faço parte do AILN Famílias',
          'Entrar',
          'Esqueceu sua senha?',
          'Solicitar código',
          'Alterar senha',
          'Voltar para entrar',
          'E-mail ou senha incorretos.',
          'O código está incorreto. Confira o exemplo e tente novamente.',
          'Senha atualizada',
          'Olá, Sofia',
        ),
      ]) {
    testWidgets('existing account and recovery in $language', (tester) async {
      final store = await makeStore({'ailn.locale': language});
      await tester.pumpWidget(FamiliasApp(store: store));
      await tester.pumpAndSettle();
      Future<void> button(String label) async {
        final finder = find.widgetWithText(FilledButton, label);
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tapText(tester, existing);
      await tester.enterText(find.byType(TextFormField).at(0), demoEmail);
      await tester.enterText(find.byType(TextFormField).at(1), 'incorrect123');
      await button(login);
      expect(find.text(invalid), findsOneWidget);
      await tapText(tester, forgot);
      expect(find.text(demoEmail), findsOneWidget);
      await button(request);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), '654321');
      await tester.enterText(fields.at(1), 'Nueva2026!');
      await tester.enterText(fields.at(2), 'Nueva2026!');
      await button(change);
      expect(find.text(wrongCode), findsOneWidget);
      await tester.enterText(fields.at(0), demoResetCode);
      await button(change);
      expect(find.text(success), findsOneWidget);
      await button(backLogin);
      expect(find.text(demoEmail), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(1), demoPassword);
      await button(login);
      expect(find.text(invalid), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(1), 'Nueva2026!');
      await button(login);
      expect(find.text(greeting), findsOneWidget);
      expect(store.load().step, FlowStep.existingAccount);
      expect(tester.takeException(), isNull);
    });
  }
}
