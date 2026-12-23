import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'family_draft.dart';

final draftStoreProvider = Provider<DraftStore>((ref) {
  throw StateError('DraftStore must be supplied at application startup.');
});

final familyDraftProvider =
    NotifierProvider<FamilyDraftController, FamilyDraft>(
      FamilyDraftController.new,
    );

class FamilyDraftController extends Notifier<FamilyDraft> {
  Future<void> _lastSave = Future.value();

  @override
  FamilyDraft build() => ref.read(draftStoreProvider).load();

  Future<void> update(FamilyDraft next, {FlowStep? resumeStep}) {
    final store = ref.read(draftStoreProvider);
    state = next;
    _lastSave = _lastSave
        .catchError((Object _) {})
        .then(
          (_) => store.save(
            resumeStep == null ? next : next.copyWith(step: resumeStep),
          ),
        );
    return _lastSave;
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() => switch (ref
      .read(draftStoreProvider)
      .preferences
      .getString('ailn.locale')) {
    'en' => const Locale('en'),
    'pt' => const Locale('pt', 'BR'),
    _ => const Locale('es'),
  };

  Future<void> change(Locale value) async {
    final preferences = ref.read(draftStoreProvider).preferences;
    state = value;
    await preferences.setString('ailn.locale', value.languageCode);
  }
}
