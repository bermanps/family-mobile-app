import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'account/account_flow.dart';
import 'onboarding/family_draft.dart';

const brandBlue = Color(0xFF12386E);
const ink = Color(0xFF172D4B);
const muted = Color(0xFF526479);
const background = Color(0xFFF4F8FC);
const green = Color(0xFF29974C);
const border = Color(0xFFD8E3EF);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = DraftStore(await SharedPreferences.getInstance());
  runApp(FamiliasApp(store: store));
}

class FamiliasApp extends StatelessWidget {
  const FamiliasApp({super.key, required this.store});
  final DraftStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'AILN Familias',
    debugShowCheckedModeBanner: false,
    locale: const Locale('es'),
    supportedLocales: const [Locale('es')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: brandBlue)
          .copyWith(primary: brandBlue),
      scaffoldBackgroundColor: Colors.white,
      useMaterial3: true,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: brandBlue,
          fontSize: 30,
          height: 1.15,
          fontWeight: FontWeight.w800,
        ),
        titleMedium: TextStyle(
          color: ink,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: TextStyle(color: muted, fontSize: 16, height: 1.45),
        bodyMedium: TextStyle(color: muted, fontSize: 14, height: 1.4),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          foregroundColor: brandBlue,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    ),
    home: OnboardingScreen(store: store),
  );
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.store});
  final DraftStore store;
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late FamilyDraft draft;
  late TextEditingController nickname;
  final registration = RegistrationDraft();
  final scroll = ScrollController();
  Future<void> lastSave = Future.value();

  @override
  void initState() {
    super.initState();
    draft = widget.store.load();
    nickname = TextEditingController(text: draft.nickname);
  }

  @override
  void dispose() {
    nickname.dispose();
    registration.dispose();
    scroll.dispose();
    super.dispose();
  }

  void update(FamilyDraft next) {
    setState(() => draft = next);
    lastSave = lastSave
        .catchError((Object _) {})
        .then((_) => widget.store.save(next));
    unawaited(
      lastSave.catchError((Object error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'No pudimos guardar tus respuestas. Intentá nuevamente.',
              ),
            ),
          );
        }
      }),
    );
  }

  void go(FlowStep step, {FamilyDraft? next}) {
    FocusScope.of(context).unfocus();
    update((next ?? draft).copyWith(step: step));
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void back() {
    if (draft.step == FlowStep.home) return;
    final previous = switch (draft.step) {
      FlowStep.welcome => FlowStep.welcome,
      FlowStep.role || FlowStep.existingAccount => FlowStep.welcome,
      FlowStep.child => FlowStep.role,
      FlowStep.priority => FlowStep.child,
      FlowStep.plan => FlowStep.priority,
      FlowStep.createAccount => FlowStep.plan,
      FlowStep.verification => FlowStep.createAccount,
      FlowStep.home => FlowStep.home,
    };
    go(previous);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: draft.step == FlowStep.welcome || draft.step == FlowStep.home,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) back();
    },
    child: Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                controller: scroll,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 18),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 42)
                        .clamp(0, double.infinity)
                        .toDouble(),
                  ),
                  child: switch (draft.step) {
                    FlowStep.createAccount ||
                    FlowStep.verification => stepPage(),
                    _ => IntrinsicHeight(child: stepPage()),
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget stepPage() => switch (draft.step) {
    FlowStep.welcome => welcome(),
    FlowStep.role => rolePage(),
    FlowStep.child => childPage(),
    FlowStep.priority => priorityPage(),
    FlowStep.plan => planPage(),
    FlowStep.createAccount => RegistrationPage(
      draft: registration,
      backButton: BackControl(onPressed: back),
      onContinue: () => go(FlowStep.verification),
    ),
    FlowStep.verification => VerificationPage(
      email: registration.email.text.trim(),
      backButton: BackControl(onPressed: back),
      onEditEmail: back,
      onVerified: () {
        registration.password.clear();
        go(FlowStep.home);
      },
    ),
    FlowStep.home => homePage(),
    FlowStep.existingAccount => existingAccountPage(),
  };

  Widget title(String text) =>
      Text(text, style: Theme.of(context).textTheme.headlineMedium);
  Widget body(String text) =>
      Text(text, style: Theme.of(context).textTheme.bodyLarge);

  Widget welcome() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Image.asset(
          'assets/logo.png',
          width: 224,
          fit: BoxFit.contain,
          semanticLabel: 'Autismo International Learning Network',
        ),
      ),
      const SizedBox(height: 20),
      const BrandStripe(),
      const SizedBox(height: 24),
      title('Aprendamos juntos, acompañemos en casa'),
      const SizedBox(height: 16),
      body(
        'Encontrá orientación sobre el autismo, ideas para practicar y apoyos para compartir los momentos cotidianos en familia.',
      ),
      const SizedBox(height: 22),
      const Benefit(
        icon: 'book',
        title: 'Comprendé y aprendé',
        detail: 'Lecciones breves y recursos para resolver tus dudas.',
      ),
      const Benefit(
        icon: 'calendar',
        title: 'Apoyos para usar en casa',
        detail: 'Organizá rutinas con imágenes y registrá lo que observás.',
      ),
      const Benefit(
        icon: 'family',
        title: 'Tu ruta de acompañamiento',
        detail: 'Encontrá un primer paso según las necesidades de tu familia.',
      ),
      const Spacer(),
      const SizedBox(height: 24),
      FilledButton(
        onPressed: () => go(FlowStep.role),
        child: const Text('Comenzar'),
      ),
      const SizedBox(height: 6),
      TextButton(
        onPressed: () => go(FlowStep.existingAccount),
        child: const Text('Ya tengo cuenta'),
      ),
    ],
  );

  Widget question({
    required int number,
    required String heading,
    required String description,
    required List<Widget> options,
    required VoidCallback next,
    required VoidCallback skip,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          BackControl(onPressed: back),
          const SizedBox(width: 12),
          Expanded(
            child: Semantics(
              label: 'Progreso de preguntas, $number de 3',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: number / 3,
                  minHeight: 8,
                  color: green,
                  backgroundColor: border,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$number de 3',
            style: const TextStyle(color: muted, fontWeight: FontWeight.w700),
          ),
        ],
      ),
      const SizedBox(height: 26),
      title(heading),
      const SizedBox(height: 12),
      body(description),
      const SizedBox(height: 20),
      ...options,
      const Spacer(),
      const SizedBox(height: 24),
      FilledButton(onPressed: next, child: const Text('Continuar')),
      const SizedBox(height: 6),
      TextButton(
        onPressed: skip,
        child: const Text('Prefiero responder después'),
      ),
    ],
  );

  Widget rolePage() => question(
    number: 1,
    heading: '¿Quién acompaña al niño en casa?',
    description: 'Conocer tu rol nos ayuda a orientar las actividades.',
    options: [
      for (final (label, detail) in const [
        ('Mamá o papá', ''),
        ('Otro familiar', 'Abuelos, tíos u otros familiares'),
        (
          'Cuidador o cuidadora',
          'Persona que participa en su cuidado cotidiano',
        ),
      ])
        ChoiceCard(
          title: label,
          detail: detail,
          icon: 'family',
          selected: draft.role == label,
          onTap: () => update(draft.copyWith(role: label)),
        ),
    ],
    next: () => go(FlowStep.child),
    skip: () => go(FlowStep.child, next: draft.copyWith(clearRole: true)),
  );

  Widget childPage() => question(
    number: 2,
    heading: 'Conozcamos un poco a tu hijo o hija',
    description: 'Estos datos nos permiten sugerirte recursos acordes a su edad. Podés usar un apodo.',
    options: [
      Text(
        '¿Cómo le dicen en casa?',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 8),
      TextField(
        controller: nickname,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        maxLength: 40,
        onChanged: (value) => update(draft.copyWith(nickname: value)),
        decoration: InputDecoration(
          hintText: 'Ej.: Tomi',
          counterText: '',
          filled: true,
          fillColor: background,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: border),
          ),
        ),
      ),
      const SizedBox(height: 20),
      Text('Edad', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      for (final age in const [
        'Menos de 3 años',
        '3 a 5 años',
        '6 a 11 años',
        '12 años o más',
      ])
        ChoiceCard(
          title: age,
          selected: draft.age == age,
          onTap: () => update(draft.copyWith(age: age)),
        ),
    ],
    next: () => go(
      FlowStep.priority,
      next: draft.copyWith(nickname: nickname.text.trim()),
    ),
    skip: () {
      nickname.clear();
      go(FlowStep.priority, next: draft.copyWith(nickname: '', clearAge: true));
    },
  );

  Widget priorityPage() => question(
    number: 3,
    heading: '¿En qué necesita apoyo tu familia hoy?',
    description:
        'Elegí una prioridad para comenzar. Podés volver atrás y cambiarla.',
    options: [
      for (final option in priorities)
        ChoiceCard(
          title: option.title,
          detail: option.subtitle,
          icon: option.icon,
          selected: draft.priority == option.value,
          onTap: () => update(draft.copyWith(priority: option.value)),
        ),
    ],
    next: () => go(FlowStep.plan),
    skip: () => go(FlowStep.plan, next: draft.copyWith(clearPriority: true)),
  );

  Widget planPage() {
    final plan = SuggestedPlan.forPriority(draft.priority);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            BackControl(onPressed: back),
            const SizedBox(width: 12),
            Expanded(
              child: Image.asset(
                'assets/logo.png',
                height: 44,
                alignment: Alignment.centerLeft,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const BrandStripe(),
        const SizedBox(height: 24),
        title('Ya tenemos un camino para tu familia'),
        const SizedBox(height: 12),
        body(
          draft.nickname.isEmpty
              ? plan.reason
              : 'Estas ideas se adaptan a lo que nos contaste sobre ${draft.nickname}. ${plan.reason}',
        ),
        const SizedBox(height: 20),
        PlanCard(
          number: '1 · Curso recomendado',
          title: plan.course,
          icon: 'book',
        ),
        PlanCard(
          number: '2 · Primera herramienta',
          title: plan.tool,
          icon: 'calendar',
        ),
        PlanCard(
          number: '3 · Hábito semanal',
          title: plan.habit,
          icon: 'observe',
        ),
        const Spacer(),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => go(FlowStep.createAccount),
          child: const Text('Crear mi cuenta gratis'),
        ),
      ],
    );
  }

  Widget homePage() {
    final plan = SuggestedPlan.forPriority(draft.priority);
    final name = registration.name.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Image.asset(
                'assets/logo.png',
                height: 45,
                alignment: Alignment.centerLeft,
              ),
            ),
            const SizedBox(width: 14),
            CircleAvatar(
              backgroundColor: const Color(0xFFE2EFFB),
              foregroundColor: brandBlue,
              child: Text(
                name.isEmpty ? 'F' : name.characters.first.toUpperCase(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const BrandStripe(),
        const SizedBox(height: 24),
        Text(
          'Hola, ${name.isEmpty ? 'familia' : name}',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 6),
        title('Tu siguiente paso'),
        const SizedBox(height: 12),
        body(
          draft.nickname.isEmpty
              ? 'Este es el plan que preparamos para tu familia.'
              : 'Este es el plan que preparamos para acompañar a ${draft.nickname}.',
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: brandBlue,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Curso recomendado',
                      style: TextStyle(
                        color: Color(0xFFBDE0FA),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      plan.course,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      plan.reason,
                      style: const TextStyle(color: Colors.white, height: 1.45),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Pictogram('book', size: 56),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Para tu día a día',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        PlanCard(
          number: 'Primera herramienta',
          title: plan.tool,
          icon: 'calendar',
        ),
        PlanCard(number: 'Hábito semanal', title: plan.habit, icon: 'observe'),
        const Spacer(),
        const SizedBox(height: 14),
        const TrialNotice(
          message: 'Llegaste a Inicio. El contenido completo se incorporará en las siguientes etapas.',
        ),
      ],
    );
  }

  Widget existingAccountPage() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: BackControl(onPressed: back),
      ),
      const SizedBox(height: 30),
      const Align(
        alignment: Alignment.centerLeft,
        child: Pictogram('family', size: 72),
      ),
      const SizedBox(height: 20),
      title('Ya tengo cuenta'),
      const SizedBox(height: 12),
      body(
        'El acceso a cuentas existentes estará disponible cuando se conecte el servicio de cuentas.',
      ),
      const SizedBox(height: 20),
      const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Versión de prueba'),
        ),
      ),
      const Spacer(),
      FilledButton(onPressed: back, child: const Text('Volver a bienvenida')),
    ],
  );
}

class BrandStripe extends StatelessWidget {
  const BrandStripe({super.key});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final color in const [
        green,
        Color(0xFF198FCF),
        Color(0xFFF4AC00),
        Color(0xFFED0418),
      ])
        Expanded(
          child: Container(
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
    ],
  );
}

class BackControl extends StatelessWidget {
  const BackControl({super.key, required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    onPressed: onPressed,
    tooltip: 'Volver',
    icon: const Icon(Icons.arrow_back_rounded),
    style: IconButton.styleFrom(
      backgroundColor: background,
      foregroundColor: brandBlue,
      minimumSize: const Size(48, 48),
    ),
  );
}

class Pictogram extends StatelessWidget {
  const Pictogram(this.name, {super.key, this.size = 46});
  final String name;
  final double size;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(
        'assets/$name.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
      ),
    ),
  );
}

class Benefit extends StatelessWidget {
  const Benefit({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
  });
  final String icon, title, detail;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Pictogram(icon, size: 52),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(detail),
            ],
          ),
        ),
      ],
    ),
  );
}

class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.title,
    this.detail = '',
    this.icon,
    required this.selected,
    required this.onTap,
  });
  final String title, detail;
  final String? icon;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? const Color(0xFFE2EFFB) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(
            color: selected ? brandBlue : border,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                if (icon != null) ...[
                  Pictogram(icon!),
                  const SizedBox(width: 12),
                ] else ...[
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: selected ? brandBlue : muted,
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (detail.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(detail),
                      ],
                    ],
                  ),
                ),
                if (selected && icon != null)
                  const Icon(Icons.check_circle_rounded, color: brandBlue),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class PlanCard extends StatelessWidget {
  const PlanCard({
    super.key,
    required this.number,
    required this.title,
    required this.icon,
  });
  final String number, title, icon;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1029426B),
          blurRadius: 10,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Row(
      children: [
        Pictogram(icon, size: 54),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                number,
                style: const TextStyle(
                  color: Color(0xFF286458),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ],
    ),
  );
}
