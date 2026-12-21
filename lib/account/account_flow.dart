import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const exampleVerificationCode = '123456';

/// The account form is a local demonstration. Its fields deliberately live
/// only in memory until a real account service is available.
class RegistrationDraft {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  bool isAdult = false;
  bool acceptsTerms = false;

  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
  }
}

class TrialNotice extends StatelessWidget {
  const TrialNotice({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF2FB),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline_rounded,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Versión de prueba',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(message),
            ],
          ),
        ),
      ],
    ),
  );
}

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({
    super.key,
    required this.draft,
    required this.backButton,
    required this.onContinue,
  });
  final RegistrationDraft draft;
  final Widget backButton;
  final VoidCallback onContinue;

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final formKey = GlobalKey<FormState>();
  bool hidePassword = true;

  void submit() {
    if (!formKey.currentState!.validate()) return;
    widget.onContinue();
  }

  void readTerms() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Términos provisionales'),
        content: const SingleChildScrollView(
          child: Text(
            'Esta versión permite conocer el recorrido de AILN Familias con datos de ejemplo. '
            'El registro es una simulación y todavía no se crean cuentas ni se envían correos. '
            'Los términos definitivos estarán disponibles antes de habilitar el servicio. '
            'Usá información ficticia para realizar esta prueba.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(alignment: Alignment.centerLeft, child: widget.backButton),
        const SizedBox(height: 20),
        Text(
          'Creá tu cuenta gratis',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 10),
        Text(
          'Un espacio para acompañar a tu familia y continuar con tu plan.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        const TrialNotice(
          message:
              'Usá datos de ejemplo. El registro y el correo son simulados.',
        ),
        const SizedBox(height: 20),
        AccountField(
          label: 'Tu nombre',
          controller: widget.draft.name,
          hint: 'Ej.: Sofía',
          textCapitalization: TextCapitalization.words,
          validator: (value) => value == null || value.trim().isEmpty
              ? 'Ingresá tu nombre.'
              : null,
        ),
        AccountField(
          label: 'Correo electrónico',
          controller: widget.draft.email,
          hint: 'nombre@ejemplo.com',
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            final email = value?.trim() ?? '';
            if (email.isEmpty) return 'Ingresá tu correo electrónico.';
            if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
              return 'Ingresá un correo válido, por ejemplo nombre@ejemplo.com.';
            }
            return null;
          },
        ),
        AccountField(
          label: 'Contraseña',
          controller: widget.draft.password,
          hint: 'Al menos 8 caracteres',
          obscureText: hidePassword,
          textInputAction: TextInputAction.done,
          suffixIcon: IconButton(
            tooltip: hidePassword ? 'Mostrar contraseña' : 'Ocultar contraseña',
            onPressed: () => setState(() => hidePassword = !hidePassword),
            icon: Icon(
              hidePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Elegí una contraseña.';
            if (value.length < 8) {
              return 'La contraseña debe tener al menos 8 caracteres.';
            }
            return null;
          },
        ),
        ConsentField(
          label: 'Confirmo que soy una persona adulta.',
          value: widget.draft.isAdult,
          onChanged: (value) => widget.draft.isAdult = value,
          error: 'Confirmá que sos una persona adulta.',
        ),
        ConsentField(
          label: 'Acepto los términos de uso.',
          value: widget.draft.acceptsTerms,
          onChanged: (value) => widget.draft.acceptsTerms = value,
          error: 'Aceptá los términos para continuar.',
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: readTerms,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 48),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const Text('Leer términos provisionales'),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: submit, child: const Text('Continuar')),
      ],
    ),
  );
}

class AccountField extends StatelessWidget {
  const AccountField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.inputFormatters,
    this.maxLength,
  });
  final String label, hint;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          validator: validator,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autocorrect:
              !obscureText && keyboardType != TextInputType.emailAddress,
          enableSuggestions: !obscureText,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: const Color(0xFFF4F8FC),
            errorMaxLines: 5,
            counterText: '',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ],
    ),
  );
}

class ConsentField extends StatelessWidget {
  const ConsentField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.error,
  });
  final String label, error;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => FormField<bool>(
    initialValue: value,
    validator: (checked) => checked == true ? null : error,
    builder: (field) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckboxListTile(
          value: field.value ?? false,
          onChanged: (checked) {
            final next = checked ?? false;
            field.didChange(next);
            onChanged(next);
          },
          title: Text(label),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        if (field.hasError)
          Padding(
            padding: const EdgeInsets.only(left: 14, bottom: 8),
            child: Text(
              field.errorText!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    ),
  );
}

class VerificationPage extends StatefulWidget {
  const VerificationPage({
    super.key,
    required this.email,
    required this.backButton,
    required this.onEditEmail,
    required this.onVerified,
  });
  final String email;
  final Widget backButton;
  final VoidCallback onEditEmail, onVerified;

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  final formKey = GlobalKey<FormState>();
  final code = TextEditingController();

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(alignment: Alignment.centerLeft, child: widget.backButton),
        const SizedBox(height: 24),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FB),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.mark_email_read_outlined,
              size: 44,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Verificá tu correo',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 10),
        Text(
          'Ingresá el código de 6 dígitos para el correo:',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 6),
        Text(widget.email, style: Theme.of(context).textTheme.titleMedium),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: widget.onEditEmail,
            child: const Text('Corregir correo'),
          ),
        ),
        const SizedBox(height: 12),
        const TrialNotice(
          message: 'No se envió ningún correo. Usá el código de ejemplo que aparece abajo.',
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F8FC),
            border: Border.all(color: const Color(0xFFD8E3EF)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Código de ejemplo'),
              const SizedBox(height: 6),
              Text(
                exampleVerificationCode,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        AccountField(
          label: 'Código de verificación',
          controller: code,
          hint: '6 dígitos',
          keyboardType: TextInputType.number,
          maxLength: 6,
          textInputAction: TextInputAction.done,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (value) {
            if (value == null || value.length != 6) {
              return 'Ingresá los 6 dígitos.';
            }
            if (value != exampleVerificationCode) {
              return 'El código es incorrecto. Revisá el ejemplo e intentá otra vez.';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) widget.onVerified();
          },
          child: const Text('Verificar código'),
        ),
      ],
    ),
  );
}
