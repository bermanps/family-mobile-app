import 'dart:convert';

import '../l10n/generated/app_localizations.dart';

import 'package:shared_preferences/shared_preferences.dart';

enum FlowStep {
  welcome,
  role,
  child,
  priority,
  plan,
  createAccount,
  verification,
  home,
  existingAccount,
  recoveryRequest,
  recoveryConfirm,
  recoverySuccess,
}

enum FamilyPriority { autism, routines, communication, difficultMoments, sleep }

class FamilyDraft {
  const FamilyDraft({
    this.step = FlowStep.welcome,
    this.role,
    this.nickname = '',
    this.age,
    this.priority,
  });

  final FlowStep step;
  final String? role;
  final String nickname;
  final String? age;
  final FamilyPriority? priority;

  FamilyDraft copyWith({
    FlowStep? step,
    String? role,
    String? nickname,
    String? age,
    FamilyPriority? priority,
    bool clearRole = false,
    bool clearAge = false,
    bool clearPriority = false,
  }) => FamilyDraft(
    step: step ?? this.step,
    role: clearRole ? null : role ?? this.role,
    nickname: nickname ?? this.nickname,
    age: clearAge ? null : age ?? this.age,
    priority: clearPriority ? null : priority ?? this.priority,
  );

  Map<String, Object?> toJson() => {
    'step': step.name,
    'role': role,
    'nickname': nickname,
    'age': age,
    'priority': priority?.name,
  };

  static FamilyDraft fromJson(Map<String, dynamic> json) => FamilyDraft(
    step: FlowStep.values.asNameMap()[json['step']] ?? FlowStep.welcome,
    role: switch (json['role']) {
      'Mamá o papá' => 'parent',
      'Otro familiar' => 'relative',
      'Cuidador o cuidadora' => 'caregiver',
      final String code => code,
      _ => null,
    },
    nickname: json['nickname'] as String? ?? '',
    age: switch (json['age']) {
      'Menos de 3 años' => 'under-3',
      '3 a 5 años' => '3-5',
      '6 a 11 años' => '6-11',
      '12 años o más' => '12+',
      final String code => code,
      _ => null,
    },
    priority: FamilyPriority.values.asNameMap()[json['priority']],
  );
}

class DraftStore {
  DraftStore(this.preferences);

  final SharedPreferences preferences;
  static const key = 'ailn.onboarding.v1';

  FamilyDraft load() {
    final value = preferences.getString(key);
    if (value == null) return const FamilyDraft();
    try {
      return FamilyDraft.fromJson(jsonDecode(value) as Map<String, dynamic>);
    } on FormatException {
      return const FamilyDraft();
    } on TypeError {
      return const FamilyDraft();
    }
  }

  Future<void> save(FamilyDraft draft) async {
    // Verification and Inicio are simulated session screens, not a stored account.
    final savedDraft = switch (draft.step) {
      FlowStep.verification ||
      FlowStep.home => draft.copyWith(step: FlowStep.createAccount),
      FlowStep.recoveryRequest ||
      FlowStep.recoveryConfirm ||
      FlowStep.recoverySuccess => draft.copyWith(
        step: FlowStep.existingAccount,
      ),
      _ => draft,
    };
    await preferences.setString(key, jsonEncode(savedDraft.toJson()));
  }
}

class PriorityOption {
  const PriorityOption(this.value, this.title, this.subtitle, this.icon);
  final FamilyPriority value;
  final String title;
  final String subtitle;
  final String icon;
}

List<PriorityOption> priorities(AppLocalizations l10n) => [
  PriorityOption(
    FamilyPriority.autism,
    l10n.autismPriority,
    l10n.autismDetail,
    'book',
  ),
  PriorityOption(
    FamilyPriority.routines,
    l10n.routinePriority,
    l10n.routineDetail,
    'calendar',
  ),
  PriorityOption(
    FamilyPriority.communication,
    l10n.communicationPriority,
    l10n.communicationDetail,
    'help',
  ),
  PriorityOption(
    FamilyPriority.difficultMoments,
    l10n.difficultPriority,
    l10n.difficultDetail,
    'observe',
  ),
  PriorityOption(
    FamilyPriority.sleep,
    l10n.sleepPriority,
    l10n.sleepDetail,
    'moon',
  ),
];

class SuggestedPlan {
  const SuggestedPlan(this.reason, this.course, this.tool, this.habit);
  final String reason;
  final String course;
  final String tool;
  final String habit;

  static SuggestedPlan forPriority(
    FamilyPriority? value,
    AppLocalizations l10n,
  ) => switch (value) {
    FamilyPriority.autism => SuggestedPlan(
      l10n.autismReason,
      l10n.autismCourse,
      l10n.outing,
      l10n.observeHabit,
    ),
    FamilyPriority.routines => SuggestedPlan(
      l10n.routineReason,
      l10n.routineCourse,
      l10n.outing,
      l10n.routineHabit,
    ),
    FamilyPriority.communication => SuggestedPlan(
      l10n.communicationReason,
      l10n.communicationCourse,
      l10n.communicationTool,
      l10n.communicationHabit,
    ),
    FamilyPriority.difficultMoments => SuggestedPlan(
      l10n.difficultReason,
      l10n.difficultCourse,
      l10n.difficultTool,
      l10n.difficultHabit,
    ),
    FamilyPriority.sleep => SuggestedPlan(
      l10n.sleepReason,
      l10n.sleepCourse,
      l10n.sleepTool,
      l10n.sleepHabit,
    ),
    null => SuggestedPlan(
      l10n.generalReason,
      l10n.generalCourse,
      l10n.generalTool,
      l10n.observeHabit,
    ),
  };
}
