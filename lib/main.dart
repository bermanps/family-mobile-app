import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'account/account_flow.dart';
import 'account/account_service.dart';
import 'account/existing_account_page.dart';
import 'onboarding/family_draft.dart';
import 'onboarding/onboarding_state.dart';
import 'l10n/generated/app_localizations.dart';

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
  Widget build(BuildContext context) => ProviderScope(
    overrides: [draftStoreProvider.overrideWithValue(store)],
    child: const _FamiliasRouterApp(),
  );
}

extension FlowLocation on FlowStep {
  String get path => switch (this) {
    FlowStep.welcome => '/',
    FlowStep.role => '/onboarding/role',
    FlowStep.child => '/onboarding/child',
    FlowStep.priority => '/onboarding/priority',
    FlowStep.plan => '/onboarding/plan',
    FlowStep.createAccount => '/account/register',
    FlowStep.verification => '/account/verify',
    FlowStep.home => '/home',
    FlowStep.existingAccount => '/account/login',
    FlowStep.recoveryRequest => '/account/recovery',
    FlowStep.recoveryConfirm => '/account/recovery/confirm',
    FlowStep.recoverySuccess => '/account/recovery/success',
  };
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: ref.read(familyDraftProvider).step.path,
    redirect: (context, state) {
      final allowed = ref.read(familyDraftProvider).step.path;
      return state.uri.path == allowed ? null : allowed;
    },
    routes: [
      for (final step in FlowStep.values)
        GoRoute(
          path: step.path,
          pageBuilder: (context, state) => NoTransitionPage<void>(
            // The flow keeps its in-memory controllers when a route changes.
            key: const ValueKey('family-flow'),
            child: OnboardingScreen(step: step),
          ),
        ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _FamiliasRouterApp extends ConsumerWidget {
  const _FamiliasRouterApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    routerConfig: ref.watch(routerProvider),
    title: 'AILN Familias',
    debugShowCheckedModeBanner: false,
    locale: ref.watch(localeProvider),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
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
  );
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, required this.step});
  final FlowStep step;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  AppLocalizations get l10n => AppLocalizations.of(context)!;
  FamilyDraft get draft => ref.read(familyDraftProvider);
  late TextEditingController nickname;
  final registration = RegistrationDraft();
  AccountIdentity? signedIn;
  bool restoring = false;
  final scroll = ScrollController();

  @override
  void initState() {
    super.initState();

    nickname = TextEditingController(text: draft.nickname);
    final service = ref.read(accountServiceProvider);
    if (!service.isDemo) {
      restoring = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          final identity = await service.restore();
          if (mounted && identity != null) enterAccount(identity);
        } catch (_) {
          if (mounted) go(FlowStep.existingAccount);
        } finally {
          if (mounted) setState(() => restoring = false);
        }
      });
    }
  }

  @override
  void dispose() {
    nickname.dispose();
    registration.dispose();
    scroll.dispose();
    super.dispose();
  }

  void update(FamilyDraft next, {FlowStep? resumeStep}) {
    unawaited(
      ref
          .read(familyDraftProvider.notifier)
          .update(next, resumeStep: resumeStep)
          .catchError((Object error) {
            if (mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(l10n.saveError)));
            }
          }),
    );
  }

  void go(FlowStep step, {FamilyDraft? next, FlowStep? resumeStep}) {
    FocusScope.of(context).unfocus();
    update((next ?? draft).copyWith(step: step), resumeStep: resumeStep);
    if (scroll.hasClients) scroll.jumpTo(0);
    context.go(step.path);
  }

  void enterAccount(AccountIdentity identity) {
    signedIn = identity;
    registration.password.clear();
    nickname.clear();
    go(
      FlowStep.home,
      next: const FamilyDraft(),
      resumeStep: FlowStep.existingAccount,
    );
  }

  void back() {
    if (widget.step == FlowStep.home) return;
    final previous = switch (widget.step) {
      FlowStep.welcome => FlowStep.welcome,
      FlowStep.role || FlowStep.existingAccount => FlowStep.welcome,
      FlowStep.child => FlowStep.role,
      FlowStep.priority => FlowStep.child,
      FlowStep.plan => FlowStep.priority,
      FlowStep.createAccount => FlowStep.plan,
      FlowStep.verification => FlowStep.createAccount,
      FlowStep.recoveryRequest ||
      FlowStep.recoverySuccess => FlowStep.existingAccount,
      FlowStep.recoveryConfirm => FlowStep.recoveryRequest,
      FlowStep.home => FlowStep.home,
    };
    go(previous);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(familyDraftProvider);
    if (restoring) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return PopScope(
      canPop: widget.step == FlowStep.welcome || widget.step == FlowStep.home,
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
                    child: switch (widget.step) {
                      FlowStep.createAccount ||
                      FlowStep.verification ||
                      FlowStep.existingAccount ||
                      FlowStep.recoveryRequest ||
                      FlowStep.recoveryConfirm ||
                      FlowStep.recoverySuccess => stepPage(),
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
  }

  Widget stepPage() => switch (widget.step) {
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
    FlowStep.existingAccount ||
    FlowStep.recoveryRequest ||
    FlowStep.recoveryConfirm ||
    FlowStep.recoverySuccess => ExistingAccountPage(
      step: widget.step,
      backButton: BackControl(onPressed: back),
      onGo: (step) => go(step),
      onLogin: enterAccount,
    ),
  };

  Widget title(String text) =>
      Text(text, style: Theme.of(context).textTheme.headlineMedium);
  Widget body(String text) =>
      Text(text, style: Theme.of(context).textTheme.bodyLarge);

  Widget welcome() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                'assets/logo.png',
                width: 210,
                fit: BoxFit.contain,
                semanticLabel: 'Autismo International Learning Network',
              ),
            ),
          ),
          PopupMenuButton<Locale>(
            tooltip: l10n.language,
            icon: const Icon(Icons.language, color: Color(0xFF0F3B7D)),
            onSelected: (value) =>
                unawaited(ref.read(localeProvider.notifier).change(value)),
            itemBuilder: (_) => const [
              PopupMenuItem(value: Locale('es'), child: Text('Español')),
              PopupMenuItem(value: Locale('en'), child: Text('English')),
              PopupMenuItem(
                value: Locale('pt', 'BR'),
                child: Text('Português (Brasil)'),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: 14),
      const BrandStripe(flushEdges: true),
      const SizedBox(height: 24),
      Text(
        l10n.welcomeTitle,
        style: Theme.of(context).textTheme.headlineMedium
            ?.copyWith(color: const Color(0xFF0F3B7D), height: 1.16),
      ),
      const SizedBox(height: 16),
      Text(
        l10n.welcomeBody,
        style: const TextStyle(
          color: Color(0xFF566173),
          fontSize: 15,
          height: 1.5,
        ),
      ),
      const SizedBox(height: 22),
      Benefit(icon: 'book', title: l10n.learnTitle, detail: l10n.learnDetail),
      Benefit(
        icon: 'calendar',
        title: l10n.toolsTitle,
        detail: l10n.toolsDetail,
      ),
      Benefit(icon: 'family', title: l10n.routeTitle, detail: l10n.routeDetail),
      const Spacer(),
      const SizedBox(height: 20),
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF0F3B7D),
          minimumSize: const Size.fromHeight(44),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: () => go(FlowStep.role),
        child: Text(l10n.start, textAlign: TextAlign.center),
      ),
      const SizedBox(height: 12),
      TextButton(
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFF0F3B7D),
          minimumSize: const Size.fromHeight(44),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        onPressed: () => go(FlowStep.existingAccount),
        child: Text(l10n.existingAccount, textAlign: TextAlign.center),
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
              label: l10n.questionProgressLabel(number),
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
            l10n.questionProgress(number),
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
      FilledButton(onPressed: next, child: Text(l10n.next)),
      const SizedBox(height: 6),
      TextButton(onPressed: skip, child: Text(l10n.skip)),
    ],
  );

  Widget rolePage() => question(
    number: 1,
    heading: l10n.roleQuestion,
    description: l10n.roleDescription,
    options: [
      for (final (code, label, detail) in [
        ('parent', l10n.parent, ''),
        ('relative', l10n.relative, l10n.relativeDetail),
        ('caregiver', l10n.caregiver, l10n.caregiverDetail),
      ])
        ChoiceCard(
          title: label,
          detail: detail,
          icon: 'family',
          selected: draft.role == code,
          onTap: () => update(draft.copyWith(role: code)),
        ),
    ],
    next: () => go(FlowStep.child),
    skip: () => go(FlowStep.child, next: draft.copyWith(clearRole: true)),
  );

  Widget childPage() => question(
    number: 2,
    heading: l10n.childHeading,
    description: l10n.childDescription,
    options: [
      Text(l10n.nickname, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      TextField(
        controller: nickname,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        maxLength: 40,
        onChanged: (value) => update(draft.copyWith(nickname: value)),
        decoration: InputDecoration(
          hintText: l10n.nicknameHint,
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
      Text(l10n.age, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      for (final (code, age) in [
        ('under-3', l10n.underThree),
        ('3-5', l10n.threeFive),
        ('6-11', l10n.sixEleven),
        ('12+', l10n.twelvePlus),
      ])
        ChoiceCard(
          title: age,
          selected: draft.age == code,
          onTap: () => update(draft.copyWith(age: code)),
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
    heading: l10n.priorityHeading,
    description: l10n.priorityDescription,
    options: [
      for (final option in priorities(l10n))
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
    final plan = SuggestedPlan.forPriority(draft.priority, l10n);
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
        title(l10n.planHeading),
        const SizedBox(height: 12),
        body(
          draft.nickname.isEmpty
              ? plan.reason
              : l10n.personalPlan(draft.nickname, plan.reason),
        ),
        const SizedBox(height: 20),
        PlanCard(
          number: '1 · ${l10n.course}',
          title: plan.course,
          icon: 'book',
        ),
        PlanCard(
          number: '2 · ${l10n.tool}',
          title: plan.tool,
          icon: 'calendar',
        ),
        PlanCard(
          number: '3 · ${l10n.habit}',
          title: plan.habit,
          icon: 'observe',
        ),
        const Spacer(),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => go(FlowStep.createAccount),
          child: Text(l10n.createAccount),
        ),
      ],
    );
  }

  Widget homePage() {
    final plan = SuggestedPlan.forPriority(draft.priority, l10n);
    final name = signedIn?.name ?? registration.name.text.trim();
    final avatar = CircleAvatar(
      backgroundColor: const Color(0xFFE2EFFB),
      foregroundColor: brandBlue,
      child: Text(name.isEmpty ? 'F' : name.characters.first.toUpperCase()),
    );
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
            if (signedIn == null)
              avatar
            else
              PopupMenuButton<String>(
                tooltip: l10n.signOut,
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'logout', child: Text(l10n.signOut)),
                ],
                onSelected: (_) async {
                  try {
                    await ref.read(accountServiceProvider).logout();
                    if (!mounted) return;
                    signedIn = null;
                    go(FlowStep.welcome, next: const FamilyDraft());
                  } catch (_) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.accountNetworkError)),
                      );
                    }
                  }
                },
                child: avatar,
              ),
          ],
        ),
        const SizedBox(height: 18),
        const BrandStripe(),
        const SizedBox(height: 24),
        Text(
          l10n.greeting(name.isEmpty ? l10n.family : name),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 6),
        title(l10n.nextStep),
        const SizedBox(height: 12),
        body(
          draft.nickname.isEmpty
              ? l10n.homePlan
              : l10n.homePersonalPlan(draft.nickname),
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
                    Text(
                      l10n.course,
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
        Text(l10n.everyday, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        PlanCard(number: l10n.tool, title: plan.tool, icon: 'calendar'),
        PlanCard(number: l10n.habit, title: plan.habit, icon: 'observe'),
        const Spacer(),
        const SizedBox(height: 14),
        TrialNotice(message: l10n.homeNotice),
      ],
    );
  }
}

class BrandStripe extends StatelessWidget {
  const BrandStripe({super.key, this.flushEdges = false});
  final bool flushEdges;
  @override
  Widget build(BuildContext context) => Row(
    spacing: flushEdges ? 6 : 0,
    children: [
      for (final color in [
        green,
        Color(0xFF198FCF),
        Color(0xFFF4AC00),
        Color(0xFFED0418),
      ])
        Expanded(
          child: Container(
            height: 6,
            margin: EdgeInsets.symmetric(horizontal: flushEdges ? 0 : 3),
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
    tooltip: AppLocalizations.of(context)!.back,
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
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Pictogram(icon, size: 42),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                detail,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Color(0xFF566173),
                ),
              ),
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
