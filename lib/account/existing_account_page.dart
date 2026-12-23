import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../onboarding/family_draft.dart';
import 'account_flow.dart';
import 'account_service.dart';

class ExistingAccountPage extends ConsumerStatefulWidget {
  const ExistingAccountPage({
    super.key,
    required this.step,
    required this.backButton,
    required this.onGo,
    required this.onLogin,
  });

  final FlowStep step;
  final Widget backButton;
  final ValueChanged<FlowStep> onGo;
  final ValueChanged<AccountIdentity> onLogin;

  @override
  ConsumerState<ExistingAccountPage> createState() =>
      _ExistingAccountPageState();
}

class _ExistingAccountPageState extends ConsumerState<ExistingAccountPage> {
  var _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  final _confirmation = TextEditingController();
  ResetChallenge? _challenge;
  AccountFailure? _failure;
  bool _busy = false;
  bool _hidePassword = true;
  bool _passwordChanged = false;

  AppLocalizations get l10n => AppLocalizations.of(context)!;
  AccountService get service => ref.read(accountServiceProvider);

  @override
  void didUpdateWidget(covariant ExistingAccountPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step != widget.step) {
      _form = GlobalKey<FormState>();
      _failure = null;
      _hidePassword = true;
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  String? _emailError(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return l10n.emailRequired;
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return l10n.emailInvalid;
    }
    return _fieldError('email');
  }

  String? _passwordError(String? value, {required bool newPassword}) {
    if (value == null || value.isEmpty) return l10n.passwordRequired;
    if (newPassword && value.length < 8) return l10n.passwordShort;
    if (value.length > 128) return l10n.passwordLong;
    return _fieldError(newPassword ? 'newPassword' : 'password');
  }

  String? _fieldError(String field) {
    if (_failure?.fields.any(
          (key) => key.toLowerCase() == field.toLowerCase(),
        ) ==
        true) {
      return l10n.accountValidationError;
    }
    return null;
  }

  String _message(AccountFailure failure) => switch (failure.code) {
    'AUTH_INVALID_CREDENTIALS' => l10n.invalidCredentials,
    'PASSWORD_WEAK' => l10n.weakPassword,
    'CODE_INVALID' => l10n.codeIncorrect,
    'CODE_EXPIRED' => l10n.expiredCode,
    'TOO_MANY_ATTEMPTS' => l10n.retryLater(failure.retryAfter),
    'AUTH_BUSY' => l10n.accountBusy,
    'VALIDATION_ERROR' => l10n.accountValidationError,
    'AUTH_SESSION_TERMINATED' ||
    'AUTH_REFRESH_SUPERSEDED' => l10n.sessionExpired,
    _ => l10n.accountNetworkError,
  };

  void _go(FlowStep step) {
    _password.clear();
    _confirmation.clear();
    _code.clear();
    widget.onGo(step);
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _failure = null);
    if (_form.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();
    final step = widget.step;
    setState(() => _busy = true);
    try {
      switch (step) {
        case FlowStep.existingAccount:
          final identity = await service.login(
            _email.text.trim(),
            _password.text,
          );
          if (!mounted || widget.step != step) return;
          _password.clear();
          widget.onLogin(identity);
        case FlowStep.recoveryRequest:
          final challenge = await service.requestReset(_email.text.trim());
          if (!mounted || widget.step != step) return;
          _challenge = challenge;
          _go(FlowStep.recoveryConfirm);
        case FlowStep.recoveryConfirm:
          final challenge = _challenge;
          if (challenge == null ||
              DateTime.now().isAfter(challenge.expiresAt)) {
            throw const AccountFailure('CODE_EXPIRED');
          }
          await service.confirmReset(challenge.id, _code.text, _password.text);
          if (!mounted || widget.step != step) return;
          _challenge = null;
          _passwordChanged = true;
          _go(FlowStep.recoverySuccess);
        default:
          break;
      }
    } on AccountFailure catch (failure) {
      if (mounted && widget.step == step) {
        setState(() => _failure = failure);
        _form.currentState?.validate();
      }
    } catch (_) {
      if (mounted && widget.step == step) {
        setState(() => _failure = const AccountFailure('NETWORK_ERROR'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _heading(String title, String detail, IconData icon) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Align(alignment: Alignment.centerLeft, child: widget.backButton),
      const SizedBox(height: 24),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF2FB),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(
          icon,
          size: 44,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      const SizedBox(height: 20),
      Text(title, style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 10),
      Text(detail, style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: 20),
    ],
  );

  Widget _emailField() => AccountField(
    label: l10n.email,
    controller: _email,
    hint: l10n.emailHint,
    keyboardType: TextInputType.emailAddress,
    validator: _emailError,
  );

  Widget _passwordField({required bool newPassword}) => AccountField(
    label: newPassword ? l10n.newPassword : l10n.password,
    controller: _password,
    hint: l10n.passwordHint,
    obscureText: _hidePassword,
    suffixIcon: IconButton(
      tooltip: _hidePassword ? l10n.showPassword : l10n.hidePassword,
      onPressed: () => setState(() => _hidePassword = !_hidePassword),
      icon: Icon(
        _hidePassword
            ? Icons.visibility_outlined
            : Icons.visibility_off_outlined,
      ),
    ),
    validator: (value) => _passwordError(value, newPassword: newPassword),
  );

  Widget _error() => _failure == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Semantics(
            liveRegion: true,
            child: Text(
              _message(_failure!),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        );

  Widget _action(String label) => FilledButton(
    onPressed: _busy ? null : _submit,
    child: _busy
        ? const SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label),
  );

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: switch (widget.step) {
        FlowStep.existingAccount => [
          _heading(
            l10n.loginHeading,
            l10n.loginDescription,
            Icons.person_outline_rounded,
          ),
          if (service.isDemo && !_passwordChanged) ...[
            TrialNotice(message: l10n.demoLogin),
            const SizedBox(height: 20),
          ],
          _emailField(),
          _passwordField(newPassword: false),
          _error(),
          _action(l10n.loginButton),
          TextButton(
            onPressed: _busy ? null : () => _go(FlowStep.recoveryRequest),
            child: Text(l10n.forgotPassword),
          ),
        ],
        FlowStep.recoveryRequest => [
          _heading(
            l10n.resetHeading,
            l10n.resetDescription,
            Icons.lock_reset_rounded,
          ),
          _emailField(),
          _error(),
          _action(l10n.sendReset),
        ],
        FlowStep.recoveryConfirm => [
          _heading(
            l10n.resetCodeHeading,
            l10n.resetCodeDescription,
            Icons.mark_email_read_outlined,
          ),
          Text(
            _email.text.trim(),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          if (service.isDemo) ...[
            TrialNotice(message: l10n.demoReset),
            const SizedBox(height: 16),
          ],
          AccountField(
            label: l10n.verificationCode,
            controller: _code,
            hint: l10n.codeHint,
            keyboardType: TextInputType.number,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) =>
                value?.length != 6 ? l10n.codeRequired : _fieldError('code'),
          ),
          _passwordField(newPassword: true),
          AccountField(
            label: l10n.confirmPassword,
            controller: _confirmation,
            hint: l10n.passwordHint,
            obscureText: _hidePassword,
            textInputAction: TextInputAction.done,
            validator: (value) =>
                value != _password.text ? l10n.passwordMismatch : null,
          ),
          _error(),
          _action(l10n.changePassword),
          TextButton(
            onPressed: _busy ? null : () => _go(FlowStep.recoveryRequest),
            child: Text(l10n.newCode),
          ),
        ],
        FlowStep.recoverySuccess => [
          _heading(
            l10n.resetSuccess,
            l10n.resetSuccessDescription,
            Icons.check_circle_outline,
          ),
          FilledButton(
            onPressed: () => _go(FlowStep.existingAccount),
            child: Text(l10n.backLogin),
          ),
        ],
        _ => [],
      },
    ),
  );
}
