import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// No description provided for @welcomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Aprendamos juntos, acompañemos en casa'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In es, this message translates to:
  /// **'Encuentra orientación sobre el autismo, ideas para practicar y apoyos para compartir los momentos cotidianos en familia.'**
  String get welcomeBody;

  /// No description provided for @learnTitle.
  ///
  /// In es, this message translates to:
  /// **'Comprende y aprende'**
  String get learnTitle;

  /// No description provided for @learnDetail.
  ///
  /// In es, this message translates to:
  /// **'Lecciones breves y recursos para resolver tus dudas.'**
  String get learnDetail;

  /// No description provided for @toolsTitle.
  ///
  /// In es, this message translates to:
  /// **'Apoyos para usar en casa'**
  String get toolsTitle;

  /// No description provided for @toolsDetail.
  ///
  /// In es, this message translates to:
  /// **'Organiza rutinas con imágenes y registra lo que observas.'**
  String get toolsDetail;

  /// No description provided for @routeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu ruta de acompañamiento'**
  String get routeTitle;

  /// No description provided for @routeDetail.
  ///
  /// In es, this message translates to:
  /// **'Encuentra un primer paso según las necesidades de tu familia.'**
  String get routeDetail;

  /// No description provided for @start.
  ///
  /// In es, this message translates to:
  /// **'Comenzar mi recorrido'**
  String get start;

  /// No description provided for @existingAccount.
  ///
  /// In es, this message translates to:
  /// **'Ya soy parte de AILN Familias'**
  String get existingAccount;

  /// No description provided for @next.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In es, this message translates to:
  /// **'Prefiero responder después'**
  String get skip;

  /// No description provided for @roleQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Quién acompaña al niño en casa?'**
  String get roleQuestion;

  /// No description provided for @roleDescription.
  ///
  /// In es, this message translates to:
  /// **'Conocer tu rol nos ayuda a orientar las actividades.'**
  String get roleDescription;

  /// No description provided for @parent.
  ///
  /// In es, this message translates to:
  /// **'Mamá o papá'**
  String get parent;

  /// No description provided for @relative.
  ///
  /// In es, this message translates to:
  /// **'Otro familiar'**
  String get relative;

  /// No description provided for @relativeDetail.
  ///
  /// In es, this message translates to:
  /// **'Abuelos, tíos u otros familiares'**
  String get relativeDetail;

  /// No description provided for @caregiver.
  ///
  /// In es, this message translates to:
  /// **'Cuidador o cuidadora'**
  String get caregiver;

  /// No description provided for @caregiverDetail.
  ///
  /// In es, this message translates to:
  /// **'Persona que participa en su cuidado cotidiano'**
  String get caregiverDetail;

  /// No description provided for @childHeading.
  ///
  /// In es, this message translates to:
  /// **'Conozcamos un poco a tu hijo o hija'**
  String get childHeading;

  /// No description provided for @childDescription.
  ///
  /// In es, this message translates to:
  /// **'Estos datos nos permiten sugerirte recursos acordes a su edad. Puedes usar un apodo.'**
  String get childDescription;

  /// No description provided for @nickname.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo le dicen en casa?'**
  String get nickname;

  /// No description provided for @nicknameHint.
  ///
  /// In es, this message translates to:
  /// **'Ej.: Tomi'**
  String get nicknameHint;

  /// No description provided for @age.
  ///
  /// In es, this message translates to:
  /// **'Edad'**
  String get age;

  /// No description provided for @underThree.
  ///
  /// In es, this message translates to:
  /// **'Menos de 3 años'**
  String get underThree;

  /// No description provided for @threeFive.
  ///
  /// In es, this message translates to:
  /// **'3 a 5 años'**
  String get threeFive;

  /// No description provided for @sixEleven.
  ///
  /// In es, this message translates to:
  /// **'6 a 11 años'**
  String get sixEleven;

  /// No description provided for @twelvePlus.
  ///
  /// In es, this message translates to:
  /// **'12 años o más'**
  String get twelvePlus;

  /// No description provided for @priorityHeading.
  ///
  /// In es, this message translates to:
  /// **'¿En qué necesita apoyo tu familia hoy?'**
  String get priorityHeading;

  /// No description provided for @priorityDescription.
  ///
  /// In es, this message translates to:
  /// **'Elige una prioridad para comenzar. Puedes volver atrás y cambiarla.'**
  String get priorityDescription;

  /// No description provided for @planHeading.
  ///
  /// In es, this message translates to:
  /// **'Ya tenemos un camino para tu familia'**
  String get planHeading;

  /// No description provided for @course.
  ///
  /// In es, this message translates to:
  /// **'Curso recomendado'**
  String get course;

  /// No description provided for @tool.
  ///
  /// In es, this message translates to:
  /// **'Primera herramienta'**
  String get tool;

  /// No description provided for @habit.
  ///
  /// In es, this message translates to:
  /// **'Hábito semanal'**
  String get habit;

  /// No description provided for @createAccount.
  ///
  /// In es, this message translates to:
  /// **'Crear mi cuenta gratis'**
  String get createAccount;

  /// No description provided for @nextStep.
  ///
  /// In es, this message translates to:
  /// **'Tu siguiente paso'**
  String get nextStep;

  /// No description provided for @homePlan.
  ///
  /// In es, this message translates to:
  /// **'Este es el plan que preparamos para tu familia.'**
  String get homePlan;

  /// No description provided for @everyday.
  ///
  /// In es, this message translates to:
  /// **'Para tu día a día'**
  String get everyday;

  /// No description provided for @homeNotice.
  ///
  /// In es, this message translates to:
  /// **'Llegaste a Inicio. El contenido completo se incorporará en las siguientes etapas.'**
  String get homeNotice;

  /// No description provided for @existingNotice.
  ///
  /// In es, this message translates to:
  /// **'El acceso a cuentas existentes estará disponible cuando se conecte el servicio de cuentas.'**
  String get existingNotice;

  /// No description provided for @trial.
  ///
  /// In es, this message translates to:
  /// **'Versión de prueba'**
  String get trial;

  /// No description provided for @backWelcome.
  ///
  /// In es, this message translates to:
  /// **'Volver a bienvenida'**
  String get backWelcome;

  /// No description provided for @back.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get back;

  /// No description provided for @saveError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos guardar tus respuestas. Intenta nuevamente.'**
  String get saveError;

  /// No description provided for @terms.
  ///
  /// In es, this message translates to:
  /// **'Términos provisionales'**
  String get terms;

  /// No description provided for @understood.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get understood;

  /// No description provided for @registerHeading.
  ///
  /// In es, this message translates to:
  /// **'Crea tu cuenta gratis'**
  String get registerHeading;

  /// No description provided for @registerDescription.
  ///
  /// In es, this message translates to:
  /// **'Un espacio para acompañar a tu familia y continuar con tu plan.'**
  String get registerDescription;

  /// No description provided for @registerNotice.
  ///
  /// In es, this message translates to:
  /// **'Usa datos de ejemplo. El registro y el correo son simulados.'**
  String get registerNotice;

  /// No description provided for @name.
  ///
  /// In es, this message translates to:
  /// **'Tu nombre'**
  String get name;

  /// No description provided for @nameHint.
  ///
  /// In es, this message translates to:
  /// **'Ej.: Sofía'**
  String get nameHint;

  /// No description provided for @nameError.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu nombre.'**
  String get nameError;

  /// No description provided for @email.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get email;

  /// No description provided for @emailHint.
  ///
  /// In es, this message translates to:
  /// **'nombre@ejemplo.com'**
  String get emailHint;

  /// No description provided for @emailRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu correo electrónico.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un correo válido, por ejemplo nombre@ejemplo.com.'**
  String get emailInvalid;

  /// No description provided for @password.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In es, this message translates to:
  /// **'Al menos 8 caracteres'**
  String get passwordHint;

  /// No description provided for @showPassword.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get hidePassword;

  /// No description provided for @passwordRequired.
  ///
  /// In es, this message translates to:
  /// **'Elige una contraseña.'**
  String get passwordRequired;

  /// No description provided for @passwordShort.
  ///
  /// In es, this message translates to:
  /// **'La contraseña debe tener al menos 8 caracteres.'**
  String get passwordShort;

  /// No description provided for @adultConsent.
  ///
  /// In es, this message translates to:
  /// **'Confirmo que soy una persona adulta.'**
  String get adultConsent;

  /// No description provided for @adultError.
  ///
  /// In es, this message translates to:
  /// **'Confirma que eres una persona adulta.'**
  String get adultError;

  /// No description provided for @termsConsent.
  ///
  /// In es, this message translates to:
  /// **'Acepto los términos de uso.'**
  String get termsConsent;

  /// No description provided for @termsError.
  ///
  /// In es, this message translates to:
  /// **'Acepta los términos para continuar.'**
  String get termsError;

  /// No description provided for @readTerms.
  ///
  /// In es, this message translates to:
  /// **'Leer términos provisionales'**
  String get readTerms;

  /// No description provided for @verifyHeading.
  ///
  /// In es, this message translates to:
  /// **'Verifica tu correo'**
  String get verifyHeading;

  /// No description provided for @verifyDescription.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el código de 6 dígitos para el correo:'**
  String get verifyDescription;

  /// No description provided for @editEmail.
  ///
  /// In es, this message translates to:
  /// **'Corregir correo'**
  String get editEmail;

  /// No description provided for @verifyNotice.
  ///
  /// In es, this message translates to:
  /// **'No se envió ningún correo. Usa el código de ejemplo que aparece abajo.'**
  String get verifyNotice;

  /// No description provided for @exampleCode.
  ///
  /// In es, this message translates to:
  /// **'Código de ejemplo'**
  String get exampleCode;

  /// No description provided for @verificationCode.
  ///
  /// In es, this message translates to:
  /// **'Código de verificación'**
  String get verificationCode;

  /// No description provided for @codeHint.
  ///
  /// In es, this message translates to:
  /// **'6 dígitos'**
  String get codeHint;

  /// No description provided for @codeRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa los 6 dígitos.'**
  String get codeRequired;

  /// No description provided for @codeIncorrect.
  ///
  /// In es, this message translates to:
  /// **'El código es incorrecto. Revisa el ejemplo e intenta otra vez.'**
  String get codeIncorrect;

  /// No description provided for @verify.
  ///
  /// In es, this message translates to:
  /// **'Verificar código'**
  String get verify;

  /// No description provided for @autismPriority.
  ///
  /// In es, this message translates to:
  /// **'Comprender el autismo'**
  String get autismPriority;

  /// No description provided for @autismDetail.
  ///
  /// In es, this message translates to:
  /// **'Conocer el diagnóstico y los apoyos'**
  String get autismDetail;

  /// No description provided for @routinePriority.
  ///
  /// In es, this message translates to:
  /// **'Organizar rutinas y cambios'**
  String get routinePriority;

  /// No description provided for @routineDetail.
  ///
  /// In es, this message translates to:
  /// **'Preparar las actividades de todos los días'**
  String get routineDetail;

  /// No description provided for @communicationPriority.
  ///
  /// In es, this message translates to:
  /// **'Acompañar la comunicación'**
  String get communicationPriority;

  /// No description provided for @communicationDetail.
  ///
  /// In es, this message translates to:
  /// **'Expresar necesidades y preferencias'**
  String get communicationDetail;

  /// No description provided for @difficultPriority.
  ///
  /// In es, this message translates to:
  /// **'Acompañar momentos difíciles'**
  String get difficultPriority;

  /// No description provided for @difficultDetail.
  ///
  /// In es, this message translates to:
  /// **'Entender el malestar y brindarle apoyo'**
  String get difficultDetail;

  /// No description provided for @sleepPriority.
  ///
  /// In es, this message translates to:
  /// **'Descanso y alimentación'**
  String get sleepPriority;

  /// No description provided for @sleepDetail.
  ///
  /// In es, this message translates to:
  /// **'Anticipar el descanso y la hora de comer'**
  String get sleepDetail;

  /// No description provided for @autismReason.
  ///
  /// In es, this message translates to:
  /// **'Comprende el autismo y qué apoyos pueden acompañar a tu hijo.'**
  String get autismReason;

  /// No description provided for @autismCourse.
  ///
  /// In es, this message translates to:
  /// **'¿Qué es el autismo?'**
  String get autismCourse;

  /// No description provided for @outing.
  ///
  /// In es, this message translates to:
  /// **'Prepararnos para salir'**
  String get outing;

  /// No description provided for @observeHabit.
  ///
  /// In es, this message translates to:
  /// **'Anotar una observación en el diario'**
  String get observeHabit;

  /// No description provided for @routineReason.
  ///
  /// In es, this message translates to:
  /// **'Usa imágenes para anticipar las actividades cotidianas.'**
  String get routineReason;

  /// No description provided for @routineCourse.
  ///
  /// In es, this message translates to:
  /// **'Elegir una imagen que se entienda'**
  String get routineCourse;

  /// No description provided for @routineHabit.
  ///
  /// In es, this message translates to:
  /// **'Anotar qué rutina funcionó esta semana'**
  String get routineHabit;

  /// No description provided for @communicationReason.
  ///
  /// In es, this message translates to:
  /// **'Explora maneras de acompañar las preferencias y necesidades.'**
  String get communicationReason;

  /// No description provided for @communicationCourse.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo puede comunicar lo que necesita?'**
  String get communicationCourse;

  /// No description provided for @communicationTool.
  ///
  /// In es, this message translates to:
  /// **'Pedir y elegir'**
  String get communicationTool;

  /// No description provided for @communicationHabit.
  ///
  /// In es, this message translates to:
  /// **'Anotar una forma de comunicación observada'**
  String get communicationHabit;

  /// No description provided for @difficultReason.
  ///
  /// In es, this message translates to:
  /// **'Observa qué ocurre antes, durante y después de una situación.'**
  String get difficultReason;

  /// No description provided for @difficultCourse.
  ///
  /// In es, this message translates to:
  /// **'¿Qué puedo observar en un momento difícil?'**
  String get difficultCourse;

  /// No description provided for @difficultTool.
  ///
  /// In es, this message translates to:
  /// **'Pedir una pausa'**
  String get difficultTool;

  /// No description provided for @difficultHabit.
  ///
  /// In es, this message translates to:
  /// **'Registrar una situación cotidiana en el diario'**
  String get difficultHabit;

  /// No description provided for @sleepReason.
  ///
  /// In es, this message translates to:
  /// **'Prepara apoyos visuales para los momentos de descanso y comida.'**
  String get sleepReason;

  /// No description provided for @sleepCourse.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo acompaño un cambio de actividad?'**
  String get sleepCourse;

  /// No description provided for @sleepTool.
  ///
  /// In es, this message translates to:
  /// **'Prepararnos para dormir'**
  String get sleepTool;

  /// No description provided for @sleepHabit.
  ///
  /// In es, this message translates to:
  /// **'Anotar cómo fue la rutina de descanso'**
  String get sleepHabit;

  /// No description provided for @generalReason.
  ///
  /// In es, this message translates to:
  /// **'Puedes empezar con estas ideas generales y ajustar tu prioridad después.'**
  String get generalReason;

  /// No description provided for @generalCourse.
  ///
  /// In es, this message translates to:
  /// **'Primeros pasos para comprender el autismo'**
  String get generalCourse;

  /// No description provided for @generalTool.
  ///
  /// In es, this message translates to:
  /// **'Una rutina sencilla en casa'**
  String get generalTool;

  /// No description provided for @questionProgress.
  ///
  /// In es, this message translates to:
  /// **'{number} de 3'**
  String questionProgress(int number);

  /// No description provided for @questionProgressLabel.
  ///
  /// In es, this message translates to:
  /// **'Progreso de preguntas, {number} de 3'**
  String questionProgressLabel(int number);

  /// No description provided for @personalPlan.
  ///
  /// In es, this message translates to:
  /// **'Estas ideas se adaptan a lo que nos contaste sobre {nickname}. {reason}'**
  String personalPlan(String nickname, String reason);

  /// No description provided for @greeting.
  ///
  /// In es, this message translates to:
  /// **'Hola, {name}'**
  String greeting(String name);

  /// No description provided for @family.
  ///
  /// In es, this message translates to:
  /// **'familia'**
  String get family;

  /// No description provided for @homePersonalPlan.
  ///
  /// In es, this message translates to:
  /// **'Este es el plan que preparamos para acompañar a {nickname}.'**
  String homePersonalPlan(String nickname);

  /// No description provided for @language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @termsBody.
  ///
  /// In es, this message translates to:
  /// **'Esta versión permite conocer el recorrido de AILN Familias con datos de ejemplo. El registro es una simulación y todavía no se crean cuentas ni se envían correos. Los términos definitivos estarán disponibles antes de habilitar el servicio. Usa información ficticia para realizar esta prueba.'**
  String get termsBody;

  /// No description provided for @loginHeading.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión'**
  String get loginHeading;

  /// No description provided for @loginDescription.
  ///
  /// In es, this message translates to:
  /// **'Continúa acompañando a tu familia.'**
  String get loginDescription;

  /// No description provided for @loginButton.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get loginButton;

  /// No description provided for @forgotPassword.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get forgotPassword;

  /// No description provided for @demoLogin.
  ///
  /// In es, this message translates to:
  /// **'Cuenta de ejemplo: sofia@example.test · Contraseña: Familias2026!'**
  String get demoLogin;

  /// No description provided for @resetHeading.
  ///
  /// In es, this message translates to:
  /// **'Recupera tu contraseña'**
  String get resetHeading;

  /// No description provided for @resetDescription.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu correo para solicitar un código de recuperación.'**
  String get resetDescription;

  /// No description provided for @sendReset.
  ///
  /// In es, this message translates to:
  /// **'Solicitar código'**
  String get sendReset;

  /// No description provided for @resetCodeHeading.
  ///
  /// In es, this message translates to:
  /// **'Crea una nueva contraseña'**
  String get resetCodeHeading;

  /// No description provided for @resetCodeDescription.
  ///
  /// In es, this message translates to:
  /// **'Si existe una cuenta con ese correo, recibirás un código de 6 dígitos. El código vence en 15 minutos.'**
  String get resetCodeDescription;

  /// No description provided for @demoReset.
  ///
  /// In es, this message translates to:
  /// **'Recuperación simulada. Código de ejemplo: 123456.'**
  String get demoReset;

  /// No description provided for @newPassword.
  ///
  /// In es, this message translates to:
  /// **'Nueva contraseña'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get confirmPassword;

  /// No description provided for @passwordMismatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden.'**
  String get passwordMismatch;

  /// No description provided for @passwordLong.
  ///
  /// In es, this message translates to:
  /// **'La contraseña debe tener como máximo 128 caracteres.'**
  String get passwordLong;

  /// No description provided for @changePassword.
  ///
  /// In es, this message translates to:
  /// **'Cambiar contraseña'**
  String get changePassword;

  /// No description provided for @newCode.
  ///
  /// In es, this message translates to:
  /// **'Solicitar otro código'**
  String get newCode;

  /// No description provided for @resetSuccess.
  ///
  /// In es, this message translates to:
  /// **'Contraseña actualizada'**
  String get resetSuccess;

  /// No description provided for @resetSuccessDescription.
  ///
  /// In es, this message translates to:
  /// **'Ya puedes acceder con tu nueva contraseña.'**
  String get resetSuccessDescription;

  /// No description provided for @invalidCredentials.
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos.'**
  String get invalidCredentials;

  /// No description provided for @weakPassword.
  ///
  /// In es, this message translates to:
  /// **'Elige otra contraseña menos común.'**
  String get weakPassword;

  /// No description provided for @expiredCode.
  ///
  /// In es, this message translates to:
  /// **'El código venció o ya no es válido. Solicita otro.'**
  String get expiredCode;

  /// No description provided for @retryLater.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos. Espera {seconds} segundos antes de reintentar.'**
  String retryLater(int seconds);

  /// No description provided for @accountNetworkError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos completar la solicitud. Comprueba tu conexión e inténtalo de nuevo.'**
  String get accountNetworkError;

  /// No description provided for @accountValidationError.
  ///
  /// In es, this message translates to:
  /// **'Revisa los datos indicados y vuelve a intentar.'**
  String get accountValidationError;

  /// No description provided for @accountBusy.
  ///
  /// In es, this message translates to:
  /// **'El servicio está ocupado. Intenta nuevamente en unos minutos.'**
  String get accountBusy;

  /// No description provided for @signOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get signOut;

  /// No description provided for @backLogin.
  ///
  /// In es, this message translates to:
  /// **'Volver a iniciar sesión'**
  String get backLogin;

  /// No description provided for @sessionExpired.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión terminó. Inicia sesión nuevamente.'**
  String get sessionExpired;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
