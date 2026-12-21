import 'dart:convert';

import 'package:familias/main.dart';
import 'package:familias/onboarding/family_draft.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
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
          .map(SuggestedPlan.forPriority)
          .toList();
      expect(
        plans.map((p) => p.course).toSet().length,
        FamilyPriority.values.length,
      );
      expect(
        SuggestedPlan.forPriority(null).course,
        'Primeros pasos para comprender el autismo',
      );
    },
  );

  test('draft round trip retains answers and stage', () async {
    final store = await makeStore();
    const draft = FamilyDraft(
      step: FlowStep.priority,
      role: 'Mamá o papá',
      nickname: 'Tomi',
      age: '3 a 5 años',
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
      await tapText(tester, 'Comenzar');
      await tapText(tester, 'Mamá o papá');
      await tapText(tester, 'Continuar');
      await tester.enterText(find.byType(TextField), 'Tomi');
      await tapText(tester, '3 a 5 años');
      await tapText(tester, 'Continuar');
      await tapText(tester, 'Organizar rutinas y cambios');
      await tapText(tester, 'Continuar');
      expect(find.text('Elegir una imagen que se entienda'), findsOneWidget);
      expect(store.load().nickname, 'Tomi');
      expect(store.load().role, 'Mamá o papá');
      expect(store.load().age, '3 a 5 años');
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
    await tapText(tester, 'Comenzar');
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
            age: '3 a 5 años',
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
      expect(find.text('Ingresá tu nombre.'), findsOneWidget);
      expect(find.text('Ingresá tu correo electrónico.'), findsOneWidget);
      expect(find.text('Elegí una contraseña.'), findsOneWidget);
      expect(find.text('Confirmá que sos una persona adulta.'), findsOneWidget);
      expect(find.text('Aceptá los términos para continuar.'), findsOneWidget);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Sofía');
      await tester.enterText(fields.at(1), 'incorrecto');
      await tester.enterText(fields.at(2), '123');
      await tapText(tester, 'Continuar');
      expect(
        find.text('Ingresá un correo válido, por ejemplo nombre@ejemplo.com.'),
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
      expect(find.text('Verificá tu correo'), findsOneWidget);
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
          'El código es incorrecto. Revisá el ejemplo e intentá otra vez.',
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
      expect(find.text('Creá tu cuenta gratis'), findsNothing);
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
      expect(find.text('Verificá tu correo'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '123456');
      await tapText(tester, 'Verificar código');
      expect(find.text('Hola, Sofia'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
