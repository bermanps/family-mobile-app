import 'dart:convert';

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
    role: json['role'] as String?,
    nickname: json['nickname'] as String? ?? '',
    age: json['age'] as String?,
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

const priorities = [
  PriorityOption(
    FamilyPriority.autism,
    'Comprender el autismo',
    'Conocer el diagnóstico y los apoyos',
    'book',
  ),
  PriorityOption(
    FamilyPriority.routines,
    'Organizar rutinas y cambios',
    'Preparar las actividades de todos los días',
    'calendar',
  ),
  PriorityOption(
    FamilyPriority.communication,
    'Acompañar la comunicación',
    'Expresar necesidades y preferencias',
    'help',
  ),
  PriorityOption(
    FamilyPriority.difficultMoments,
    'Acompañar momentos difíciles',
    'Entender el malestar y brindarle apoyo',
    'observe',
  ),
  PriorityOption(
    FamilyPriority.sleep,
    'Descanso y alimentación',
    'Anticipar el descanso y la hora de comer',
    'moon',
  ),
];

class SuggestedPlan {
  const SuggestedPlan(this.reason, this.course, this.tool, this.habit);
  final String reason;
  final String course;
  final String tool;
  final String habit;

  static SuggestedPlan forPriority(FamilyPriority? value) => switch (value) {
    FamilyPriority.autism => const SuggestedPlan(
      'Comprendé el autismo y qué apoyos pueden acompañar a tu hijo.',
      '¿Qué es el autismo?',
      'Prepararnos para salir',
      'Anotar una observación en el diario',
    ),
    FamilyPriority.routines => const SuggestedPlan(
      'Usá imágenes para anticipar las actividades cotidianas.',
      'Elegir una imagen que se entienda',
      'Prepararnos para salir',
      'Anotar qué rutina funcionó esta semana',
    ),
    FamilyPriority.communication => const SuggestedPlan(
      'Explorá maneras de acompañar las preferencias y necesidades.',
      '¿Cómo puede comunicar lo que necesita?',
      'Pedir y elegir',
      'Anotar una forma de comunicación observada',
    ),
    FamilyPriority.difficultMoments => const SuggestedPlan(
      'Observá qué ocurre antes, durante y después de una situación.',
      '¿Qué puedo observar en un momento difícil?',
      'Pedir una pausa',
      'Registrar una situación cotidiana en el diario',
    ),
    FamilyPriority.sleep => const SuggestedPlan(
      'Prepará apoyos visuales para los momentos de descanso y comida.',
      '¿Cómo acompaño un cambio de actividad?',
      'Prepararnos para dormir',
      'Anotar cómo fue la rutina de descanso',
    ),
    null => const SuggestedPlan(
      'Podés empezar con estas ideas generales y ajustar tu prioridad después.',
      'Primeros pasos para comprender el autismo',
      'Una rutina sencilla en casa',
      'Anotar una observación en el diario',
    ),
  };
}
