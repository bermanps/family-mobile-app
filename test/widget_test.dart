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
    'onboarding saves answers, changes plan, and opens account placeholder',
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
}
