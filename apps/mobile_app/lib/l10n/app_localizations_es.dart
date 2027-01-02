// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get petsConsentFullText =>
      'Para darte una orientación más precisa, el asistente puede leer el historial clínico de tu animal. Cuando haces una pregunta, puede leer las tres entradas más recientes, con el título, la categoría (visita, prueba, vacuna, tratamiento o documento), la fecha del evento, la descripción y el texto de los documentos adjuntos, aunque no estén relacionados con la pregunta. También puede leer las enfermedades previas que sigan en curso, con el nombre y la fecha de inicio, como máximo cinco. Además, lee las notas que escribiste en la ficha del animal y los recordatorios activos, tratamientos incluidos. Si pides que explique una prueba, puede leer los documentos relacionados, como máximo dos. De un documento muy largo solo lee el principio. Lo que lee se envía a un proveedor externo de inteligencia artificial que escribe la respuesta: Anthropic. Pertenece a una empresa estadounidense y trata los datos en Estados Unidos, fuera de la Unión Europea: el envío está sujeto a un contrato y protegido por las garantías que la ley europea prevé para estas transferencias. Antes del envío quitamos nombres, datos de contacto y otros datos que te identifican, pero no podemos reconocerlos todos. Quokka lo usa solo para responderte y para preparar el resumen para el veterinario que puedes pedir. Puedes retirar el consentimiento en cualquier momento desde la ficha del animal o los Ajustes: se aplica a las solicitudes posteriores.';

  @override
  String get appTitle => 'Quokka';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonConfirm => 'Confirmar';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonBack => 'Atrás';

  @override
  String get commonOpenCalendar => 'Abrir el calendario';

  @override
  String get commonNext => 'Siguiente';

  @override
  String get commonSkip => 'Saltar';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonRemove => 'Quitar';

  @override
  String get commonDecrease => 'Disminuir';

  @override
  String get commonIncrease => 'Aumentar';

  @override
  String get commonAdd => 'Añadir';

  @override
  String get commonYes => 'Sí';

  @override
  String get commonNo => 'No';

  @override
  String get commonLoading => 'Cargando…';

  @override
  String get commonContinue => 'Continuar';

  @override
  String commonExample(String value) {
    return 'Ej. $value';
  }

  @override
  String get unsavedLeaveTitle => '¿Salir sin guardar?';

  @override
  String get unsavedLeave => 'Salir';

  @override
  String get unsavedStay => 'Quedarme';

  @override
  String get commonShare => 'Compartir';

  @override
  String get commonMoreInfo => 'Más información';

  @override
  String get languagePickerTitle => 'Elige tu idioma';

  @override
  String get languageSectionTitle => 'Idioma';

  @override
  String get languageSectionHint =>
      'Al cambiar el idioma también cambian las unidades predeterminadas, si no las has elegido.';

  @override
  String get authBannerCheckFieldsTitle => 'Revisa los campos';

  @override
  String get authLoginFieldsInvalidMessage =>
      'Introduce un correo válido y una contraseña de al menos 6 caracteres.';

  @override
  String get authLoginLoadingTitle => 'Iniciando sesión';

  @override
  String get authLoginLoadingMessage => 'Comprobando tus credenciales.';

  @override
  String get authLoginSlowMessage =>
      'El servicio responde despacio. Un momento más.';

  @override
  String get authLoginFailureTitle => 'No se pudo iniciar sesión';

  @override
  String get authLoginTitle => 'Qué alegría verte de nuevo.';

  @override
  String get authEmailLabel => 'Correo electrónico';

  @override
  String get authEmailRequired => 'Introduce tu correo electrónico.';

  @override
  String get authEmailInvalid => 'Correo electrónico no válido.';

  @override
  String get authPasswordLabel => 'Contraseña';

  @override
  String get authPasswordHint => 'Al menos 6 caracteres';

  @override
  String get authPasswordRequiredLogin => 'Introduce tu contraseña.';

  @override
  String get authPasswordRequiredNew => 'Introduce una contraseña.';

  @override
  String get authPasswordMinLength => 'Mínimo 6 caracteres.';

  @override
  String get authPasswordShow => 'Mostrar contraseña';

  @override
  String get authPasswordHide => 'Ocultar contraseña';

  @override
  String get authRememberMe => 'Mantener la sesión iniciada';

  @override
  String get authForgotPasswordLink => '¿Has olvidado tu contraseña?';

  @override
  String get authLoginButton => 'Iniciar sesión';

  @override
  String get authNoAccountRegisterLink => '¿Aún no tienes cuenta? Regístrate';

  @override
  String get authTermsOfServiceLabel => 'Términos del servicio';

  @override
  String get authPrivacyPolicyLabel => 'Política de privacidad';

  @override
  String authTermsAcceptance(String terms, String privacy) {
    return 'Acepto los $terms y la $privacy';
  }

  @override
  String get authRegisterCheckTitle => 'Una última comprobación';

  @override
  String get authRegisterTermsRequired =>
      'Acepta la política de privacidad y el aviso para continuar.';

  @override
  String get authRegisterFieldsInvalid =>
      'Revisa los campos: el nombre, el correo y la contraseña deben ser válidos.';

  @override
  String get authRegisterLoadingTitle => 'Creando la cuenta';

  @override
  String get authRegisterLoadingMessage =>
      'Creando tu cuenta y preparando tu sesión.';

  @override
  String get authRegisterSuccessTitle => 'Cuenta lista';

  @override
  String get authRegisterSuccessMessage =>
      'Registro completado. Te llevo a la página de inicio.';

  @override
  String get authRegisterFailureTitle => 'No se pudo crear la cuenta';

  @override
  String get authRegisterTitle => 'Crea tu perfil.';

  @override
  String get authNameLabel => 'Nombre';

  @override
  String get authNameRequired => 'Introduce tu nombre.';

  @override
  String get authConfirmPasswordLabel => 'Confirmar contraseña';

  @override
  String get authPasswordsMismatch => 'Las contraseñas no coinciden.';

  @override
  String get authRegisterButton => 'Crear cuenta';

  @override
  String get authHaveAccountLoginLink => '¿Ya tienes cuenta? Inicia sesión';

  @override
  String get authResetInvalidTitle => 'Correo no válido';

  @override
  String get authResetInvalidMessage =>
      'Introduce una dirección de correo válida para continuar.';

  @override
  String get authResetLoadingTitle => 'Enviando';

  @override
  String get authResetLoadingMessage =>
      'Preparando la solicitud de recuperación de contraseña.';

  @override
  String get authResetSuccessTitle => 'Correo enviado';

  @override
  String get authResetSuccessMessage =>
      'Si la cuenta existe, recibirás un enlace para recuperar el acceso.';

  @override
  String get authResetFailureTitle => 'No se pudo enviar';

  @override
  String get authResetTitle => 'Recupera tu acceso.';

  @override
  String get authResetSubtitle => 'Te enviaremos un enlace por correo.';

  @override
  String get authResetSendButton => 'Enviar enlace';

  @override
  String get authBackToLoginLink => 'Volver al inicio de sesión';

  @override
  String get authSetPasswordLoadingTitle => 'Actualizando';

  @override
  String get authSetPasswordLoadingMessage => 'Guardando la nueva contraseña.';

  @override
  String get authSetPasswordFailureTitle => 'No se pudo actualizar';

  @override
  String get authSetPasswordTitle => 'Establece una nueva contraseña.';

  @override
  String get authNewPasswordLabel => 'Nueva contraseña';

  @override
  String get authSetPasswordSaveButton => 'Guardar nueva contraseña';

  @override
  String get authLegalShareTooltip => 'Compartir o descargar';

  @override
  String get authLegalLoadError =>
      'No puedo cargar el texto ahora. Inténtalo en unos instantes.';

  @override
  String get authLegalReadFullText => 'Lee el texto completo';

  @override
  String get authLegalReadFullTextError =>
      'No pude abrir la página. Inténtalo más tarde.';

  @override
  String get authLegalPreparingNotice =>
      'La política de privacidad completa se está ultimando y estará disponible aquí pronto, con opción de descarga. Mientras tanto, en resumen: una parte de tus datos (preguntas y texto de los documentos adjuntos) se envía a proveedores de inteligencia artificial que tratan los datos en Estados Unidos. Puedes pedir acceso, corrección, eliminación o una copia de tus datos desde Ajustes → Contáctanos, descargarlos desde Ajustes → Cuenta → Descargar mis datos o eliminar tu cuenta. También puedes presentar una reclamación ante la autoridad de protección de datos de tu país (en Italia, el Garante).';

  @override
  String get authHubTitle => 'Entiende a tu animal';

  @override
  String get authHubCreateAccount => 'Crear cuenta';

  @override
  String get authDeviceLimitNotice =>
      'Se ha cerrado tu sesión en este dispositivo: tu cuenta se abrió en otro dispositivo y tu plan admite un número limitado de dispositivos. Puedes volver a iniciar sesión cuando quieras.';

  @override
  String get authErrorEmailExists =>
      'Ya existe una cuenta con este correo. Intenta iniciar sesión.';

  @override
  String get authErrorWeakPassword =>
      'La contraseña es demasiado débil: usa al menos 6 caracteres, preferiblemente con números o mayúsculas.';

  @override
  String get authErrorEmailInvalid =>
      'La dirección de correo no parece válida.';

  @override
  String get authErrorNoConnection =>
      'Sin conexión. Comprueba la red e inténtalo de nuevo.';

  @override
  String get authErrorLinkExpired =>
      'El enlace ya no es válido o ya se ha usado. Solicita uno nuevo desde la pantalla de recuperación.';

  @override
  String get authErrorRateLimit =>
      'Has solicitado demasiados correos en poco tiempo. Espera unos minutos e inténtalo de nuevo.';

  @override
  String get authErrorInvalidCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Confirma primero tu correo: revisa tu bandeja de entrada y abre el enlace que te enviamos.';

  @override
  String get authErrorEmailNotFound => 'No existe una cuenta con este correo.';

  @override
  String get authErrorServerBusy =>
      'Ahora mismo el servicio responde con dificultad. No depende de ti: inténtalo de nuevo en un minuto.';

  @override
  String get authErrorGeneric =>
      'Algo no ha salido como esperábamos. Inténtalo de nuevo en unos instantes.';

  @override
  String get authNetworkTimeout =>
      'La solicitud tardó demasiado. Inténtalo de nuevo.';

  @override
  String get authNetworkUnexpected => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get consentsErrorLoad =>
      'No pude cargar tus consentimientos. Inténtalo de nuevo.';

  @override
  String get consentsErrorSave =>
      'No pude guardar tu elección. Inténtalo de nuevo.';

  @override
  String get billingErrorStatus =>
      'No pude comprobar tu suscripción. Inténtalo de nuevo.';

  @override
  String get billingErrorSelectPlan =>
      'No pude guardar el plan elegido. Inténtalo de nuevo.';

  @override
  String get billingIncludedPets => 'Perfiles de tus mascotas';

  @override
  String get billingIncludedAssistant => 'Asistente para entender a tu animal';

  @override
  String get billingIncludedChatMedia => 'PDF y dictado por voz en el chat';

  @override
  String get billingIncludedReminders => 'Recordatorios';

  @override
  String get billingIncludedNearbyServices =>
      'Servicios cercanos para mascotas';

  @override
  String get billingPlanBadgeRecommended => 'Recomendado';

  @override
  String get billingIncludedInAllPlans => 'Incluido en todos los planes';

  @override
  String billingLimitPets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hasta $count mascotas',
      one: '1 mascota',
    );
    return '$_temp0';
  }

  @override
  String billingLimitChatsPerPet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hasta $count chats por mascota',
      one: '1 chat por mascota',
    );
    return '$_temp0';
  }

  @override
  String billingLimitQuestions(int perWeek, int perMonth) {
    return '$perWeek preguntas a la semana · $perMonth al mes';
  }

  @override
  String billingLimitDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hasta $count dispositivos',
      one: '1 dispositivo a la vez',
    );
    return '$_temp0';
  }

  @override
  String billingPricePerMonth(String amount) {
    return '$amount/mes';
  }

  @override
  String billingPricePerYear(String amount) {
    return '$amount/año';
  }

  @override
  String get billingAccountStatusNotice =>
      'Tu suscripción se gestiona desde tu cuenta de Quokka en el sitio web.';

  @override
  String get billingOpenAccount => 'Abrir tu cuenta';

  @override
  String get billingOpenAccountError =>
      'No pude abrir la página. Inténtalo más tarde.';

  @override
  String get billingTitle => 'Suscripción y pagos';

  @override
  String billingPlanSwitched(String plan) {
    return 'Ahora tienes el plan $plan.';
  }

  @override
  String get billingPaymentHistory => 'Historial de pagos';

  @override
  String get billingComparePlans => 'Comparar planes';

  @override
  String get billingPaymentMethodsSection => 'Métodos de pago';

  @override
  String get billingInvoicingSection => 'Facturación';

  @override
  String get billingTrialBannerTitle => 'Prueba gratuita activa';

  @override
  String billingTrialBannerDaysLeft(int days) {
    return 'Te quedan $days días gratis, sin tarjeta. Elige un plan cuando quieras o al terminar la prueba.';
  }

  @override
  String get billingTrialBannerEnding =>
      'Tu prueba gratuita está a punto de terminar: elige un plan para seguir usando Quokka.';

  @override
  String get billingDeveloperBanner =>
      'Cuenta de desarrollador: acceso ilimitado, no se requiere plan.';

  @override
  String get billingCurrentPlanLabel => 'Tu plan';

  @override
  String get billingTrialPlanName => 'Prueba gratuita';

  @override
  String get billingNoPlanName => 'Sin plan';

  @override
  String billingRenewalOn(String date) {
    return 'Renovación el $date';
  }

  @override
  String get billingCycleMonthly => 'Mensual';

  @override
  String get billingCycleYearly => 'Anual';

  @override
  String get billingCurrentPlanButton => 'Plan actual';

  @override
  String billingSwitchToPlan(String plan) {
    return 'Cambiar a $plan';
  }

  @override
  String billingCardExpires(String expiry) {
    return 'Caduca $expiry';
  }

  @override
  String billingCardExpiresDefault(String expiry) {
    return 'Caduca $expiry · Predeterminada';
  }

  @override
  String get billingSetDefault => 'Establecer como predeterminada';

  @override
  String get billingRemove => 'Eliminar';

  @override
  String get billingAddPaymentMethod => 'Añadir método de pago';

  @override
  String get billingCardBrandLabel => 'Red de tarjeta';

  @override
  String get billingCardLast4Label => 'Últimos 4 dígitos';

  @override
  String get billingCardLast4Error => 'Introduce 4 dígitos';

  @override
  String get billingExpiryMonthLabel => 'Mes';

  @override
  String get billingExpiryYearLabel => 'Año';

  @override
  String get billingPaywallTitle => 'Tu prueba gratuita ha terminado.';

  @override
  String get billingPaywallDataTitle => 'Tus datos';

  @override
  String get billingPaywallDataBody =>
      'Incluso sin un plan puedes descargar tus datos o eliminar tu cuenta.';

  @override
  String get billingPaywallEmergencyTitle => 'Si tu mascota está en peligro';

  @override
  String get billingPaywallEmergencyBody =>
      'Llama de inmediato a tu veterinario o a una clínica veterinaria de urgencias. Quokka no sustituye una visita al veterinario.';

  @override
  String get billingPlanLimitReached =>
      'Tu plan ha alcanzado este límite. Cambia a un plan superior en Ajustes.';

  @override
  String billingPlanOverPetsWarning(int count, int limit, String plan) {
    return 'Tienes $count animales y el plan $plan permite $limit. No borramos ni movemos nada: todos tus animales se quedan donde están, pero no podrás añadir más hasta que tengas menos de $limit.';
  }

  @override
  String get billingPlanOverPetsConfirm => 'Cambiar de plan';

  @override
  String get billingTestPeriodTitle => 'Fase de pruebas';

  @override
  String billingTestPeriodBody(String plan) {
    return 'Estás usando Quokka con el plan $plan, sin pagar: durante las pruebas todos tienen el mismo plan y no hay nada que elegir ni pagar.';
  }

  @override
  String billingTestPeriodShort(String plan) {
    return '$plan · pruebas';
  }

  @override
  String get billingActionNeedsPlan =>
      'Para hacerlo hace falta un plan. Elige uno en Ajustes → Suscripción y pagos.';

  @override
  String get marketplaceLimitedNotice =>
      'Con un plan ves los detalles y publicas anuncios.';

  @override
  String get marketplaceLimitedSeePlans => 'Ver los planes';

  @override
  String get eventsNeedsPlan =>
      'Los eventos forman parte de los planes. Elige un plan para verlos.';

  @override
  String get billingPaywallBrowseMarketplace =>
      'Explorar los anuncios del mercadillo';

  @override
  String billingChoosePlan(String plan) {
    return 'Elegir $plan';
  }

  @override
  String billingTrialDialogTitle(int daysLeft) {
    String _temp0 = intl.Intl.pluralLogic(
      daysLeft,
      locale: localeName,
      other: 'Te quedan $daysLeft días de prueba',
      one: 'Último día de prueba',
    );
    return '$_temp0';
  }

  @override
  String get billingTrialDialogBody =>
      'Al terminar la prueba necesitas un plan para seguir usando Quokka. Elige el que mejor te vaya: Plus, Pro o Ultra.';

  @override
  String get billingTrialDialogLater => 'Más tarde';

  @override
  String get billingTrialDialogSeePlans => 'Ver planes';

  @override
  String get firstRunWelcomeTitle => 'Te damos la bienvenida a Quokka.';

  @override
  String get firstRunPlanIntroSubtitle =>
      'Elige cómo empezar: prueba todo gratis durante 14 días sin tarjeta o elige un plan ahora.';

  @override
  String get firstRunPlanOrChoose => 'O ELIGE UN PLAN AHORA';

  @override
  String get firstRunTrialCardTitle => 'Prueba gratuita — 14 días';

  @override
  String get firstRunTrialCardBody =>
      'No se requiere tarjeta. Al finalizar los 14 días, te pediremos que elijas un plan para continuar.';

  @override
  String get firstRunTrialStartButton => 'Iniciar prueba gratuita';

  @override
  String get firstRunPlanSelectButton => 'Elegir';

  @override
  String get firstRunAddPetTitle => 'Añade tu primer animal';

  @override
  String get firstRunAddPetBody => 'Solo necesitas dos minutos.';

  @override
  String get firstRunAddPetNow => 'Añadir ahora';

  @override
  String get firstRunAddPetLater => 'Saltar por ahora';

  @override
  String get firstRunNotificationsTitle => 'No te pierdas los recordatorios';

  @override
  String get firstRunNotificationsBody =>
      'Te avisamos de vacunas, medicamentos y visitas.';

  @override
  String get firstRunNotificationsEnable => 'Activar notificaciones';

  @override
  String get firstRunNotificationsLater => 'Ahora no';

  @override
  String get firstRunTutorialPetsTitle => 'Un perfil para cada animal';

  @override
  String get firstRunTutorialPetsBody =>
      'Todo sobre tu animal en un solo lugar.';

  @override
  String get firstRunTutorialAssistantTitle => 'Entiende a tu animal';

  @override
  String get firstRunTutorialAssistantBody =>
      'Pregunta por qué lo hace y cómo ayudarlo.';

  @override
  String get firstRunTutorialRemindersTitle => 'No olvides ninguna fecha';

  @override
  String get firstRunTutorialRemindersBody =>
      'Quokka te avisa en el momento adecuado.';

  @override
  String get firstRunTutorialStart => 'Empezar';

  @override
  String get chatLoadingTitle => 'Abriendo la conversación';

  @override
  String get chatLoadingSubtitle =>
      'Cargando el hilo y el último contexto disponible.';

  @override
  String get chatEmptyTitle => 'La conversación está vacía';

  @override
  String get chatEmptySubtitle => 'Escribe tu primera pregunta.';

  @override
  String get chatNotHelpfulButton => 'No me ha ayudado';

  @override
  String get chatNotHelpfulSemantics =>
      'Avisa de que esta respuesta no te ha servido';

  @override
  String get chatNotHelpfulRetry =>
      'Lo intento de nuevo con más atención: dime qué no te ha servido.';

  @override
  String get chatNotHelpfulFailed =>
      'No hemos podido enviar el aviso. Inténtalo de nuevo.';

  @override
  String get chatEmptyAction => 'Escribir ahora';

  @override
  String chatEmptyGreeting(String pet) {
    return 'Hola, tengo una pregunta sobre $pet.';
  }

  @override
  String get chatConversationNotFound => 'Conversación no encontrada';

  @override
  String get chatErrorTitle => 'Conversación no disponible';

  @override
  String get chatErrorSubtitle => 'Algo salió mal al recuperar el hilo.';

  @override
  String get chatErrorAction => 'Volver a los chats';

  @override
  String get chatMessageEditAction => 'Editar mensaje';

  @override
  String get chatMessageEditHint =>
      'La respuesta y los mensajes posteriores se sustituirán.';

  @override
  String chatComposerHint(String pet) {
    return 'Escribe una pregunta sobre $pet';
  }

  @override
  String chatNewConversationOnPet(String pet) {
    return 'Nueva conversación sobre $pet';
  }

  @override
  String get chatNewConversationPrompt => '¿Qué quieres entender?';

  @override
  String chatExampleBored(String pet) {
    return '¿Cómo sé si $pet se aburre?';
  }

  @override
  String chatExampleLeash(String pet) {
    return '¿Por qué $pet tira de la correa?';
  }

  @override
  String chatExampleDuties(String pet) {
    return '¿Cuáles son mis deberes con $pet?';
  }

  @override
  String chatExampleScratching(String pet) {
    return '¿Por qué $pet araña el sofá?';
  }

  @override
  String chatExamplePlayIndoors(String pet) {
    return '¿Cómo puedo hacer que $pet juegue en casa?';
  }

  @override
  String get chatExampleLitterBox => '¿Dónde conviene poner el arenero?';

  @override
  String chatExampleThumping(String pet) {
    return '¿Por qué $pet golpea el suelo con las patas?';
  }

  @override
  String chatExampleSpace(String pet) {
    return '¿Cuánto espacio necesita $pet?';
  }

  @override
  String chatExampleTrust(String pet) {
    return '¿Cómo me gano la confianza de $pet?';
  }

  @override
  String chatExampleSounds(String pet) {
    return '¿Qué me quiere decir $pet con sus sonidos?';
  }

  @override
  String chatExampleHiding(String pet) {
    return '¿Por qué $pet se esconde a menudo?';
  }

  @override
  String chatExampleHabitat(String pet) {
    return '¿Cómo sé si el entorno es adecuado para $pet?';
  }

  @override
  String get chatExampleTankWater => '¿Cada cuánto cambio el agua del acuario?';

  @override
  String get chatExampleTankMates => '¿Qué peces pueden vivir juntos?';

  @override
  String get chatExampleTankPlants => '¿Qué plantas elijo para el acuario?';

  @override
  String get chatTypingText => 'Escribiendo una respuesta…';

  @override
  String get chatTypingSlowText =>
      'Está tardando más de lo habitual. La respuesta llegará pronto...';

  @override
  String chatDefaultTitle(String pet) {
    return 'Chat con $pet';
  }

  @override
  String get chatListeningText => 'Escuchando… toca para detener';

  @override
  String get chatTranscribingText => 'Transcribiendo…';

  @override
  String get chatEditingLabel => 'Edición del mensaje';

  @override
  String get chatListeningHint => 'Escuchando…';

  @override
  String get chatTranscribingHint => 'Transcribiendo el mensaje…';

  @override
  String get chatAddPhotoTooltip => 'Añadir una foto';

  @override
  String get chatStopRecordingTooltip => 'Detener y transcribir';

  @override
  String get chatVoiceMessageTooltip => 'Dictar un mensaje';

  @override
  String get chatMicPermissionNeeded =>
      'Se necesita permiso para usar el micrófono.';

  @override
  String get chatMicStartFailed =>
      'No puedo iniciar el micrófono. Inténtalo de nuevo.';

  @override
  String get chatPhotoAnalyzing => 'Subiendo la foto…';

  @override
  String get chatPhotoReady => 'Foto lista para enviar';

  @override
  String get chatRemovePhotoTooltip => 'Quitar foto';

  @override
  String chatRecordingSemantics(String listening, int minutes, String seconds) {
    return '$listening, $minutes minutos y $seconds segundos';
  }

  @override
  String get chatCancelEditTooltip => 'Cancelar edición';

  @override
  String get chatSendTooltip => 'Enviar el mensaje';

  @override
  String get chatMenuTooltip => 'Opciones del chat';

  @override
  String get chatMenuRename => 'Renombrar';

  @override
  String get chatMenuExport => 'Exportar chat';

  @override
  String get chatMenuSummary => 'Resumen';

  @override
  String get chatExportOpenFirst => 'Abre el chat para exportarlo.';

  @override
  String get chatSenderYou => 'Tú';

  @override
  String get chatSenderAssistant => 'Asistente';

  @override
  String get chatLimitNoticeLabel => 'Aviso';

  @override
  String get billingQuestionsCountNote =>
      'También cuentan como preguntas tus respuestas a las preguntas de aclaración del chat.';

  @override
  String renewalNoticesGoTo(String email) {
    return 'Los avisos de renovación llegan a $email.';
  }

  @override
  String get usageMeterTitle => 'Tu consumo';

  @override
  String get usageQuestionsWeek => 'Preguntas esta semana';

  @override
  String get usageQuestionsMonth => 'Preguntas este mes';

  @override
  String get usageDeepAnswersMonth => 'Respuestas en profundidad este mes';

  @override
  String usageOfTotal(int used, int limit) {
    return '$used de $limit';
  }

  @override
  String get usageResetsFriday => 'Se reinicia el viernes a las 6:00';

  @override
  String usageResetsFirstOfMonth(String month) {
    return 'Se reinicia el 1 de $month a las 6:00';
  }

  @override
  String usageNudgeLine(String label, int used, int limit, String resets) {
    return '$label: $used de $limit. $resets.';
  }

  @override
  String get chatLimitComposerClosed =>
      'Has alcanzado el límite de tu plan: no puedes enviar más preguntas hasta que el contador vuelva a empezar.';

  @override
  String chatLimitComposerClosedUntil(String day, String time) {
    return 'Has alcanzado el límite de tu plan: el contador vuelve a empezar el $day a las $time.';
  }

  @override
  String get chatRenameTitle => 'Renombrar chat';

  @override
  String get chatRenameFieldLabel => 'Título';

  @override
  String get chatSummaryLoading => 'Preparando el resumen…';

  @override
  String get chatSummaryTitle => 'Resumen para el veterinario';

  @override
  String get chatSummaryDisclaimer =>
      'Este resumen se genera automáticamente y no es un diagnóstico. Consulta al veterinario para decisiones clínicas.';

  @override
  String get chatSummaryEmpty => 'No hay resumen disponible.';

  @override
  String get chatDeleteTitle => '¿Eliminar este chat?';

  @override
  String get chatDeleteBody => 'La conversación y sus mensajes se eliminarán.';

  @override
  String get chatFallbackPetName => 'tu mascota';

  @override
  String get chatNewConversation => 'Nueva conversación';

  @override
  String chatNewConversationTitle(String pet) {
    return '$pet - nueva conversación';
  }

  @override
  String chatSavedConversationTitle(String pet) {
    return '$pet - conversación';
  }

  @override
  String chatRetitled(String subject) {
    return 'Chat - $subject';
  }

  @override
  String get chatStatusSaved => 'Conversación guardada';

  @override
  String get chatStatusSent => 'Mensaje enviado';

  @override
  String get chatStatusEdited => 'Mensaje editado';

  @override
  String get chatStatusReplyReady => 'Respuesta lista';

  @override
  String get chatTimeYesterday => 'ayer';

  @override
  String get chatTimeNow => 'ahora';

  @override
  String get chatSummaryNotYet =>
      'El resumen estará disponible después del primer mensaje.';

  @override
  String get chatEditMessageMissing =>
      'Este mensaje ya no está en la conversación.';

  @override
  String get chatEmptyThreadPreview => 'Nuevo hilo listo para usar.';

  @override
  String chatDemoReplyAppetite(String pet) {
    return 'Para $pet, vigilaría el apetito, el agua y la energía durante las próximas 24 horas. Si empeora, contacta al veterinario.';
  }

  @override
  String get chatDemoReplyVomiting =>
      'Si hay vómitos o diarrea, vigila la hidratación y contacta al veterinario si los síntomas se repiten o empeoran.';

  @override
  String chatDemoReplyVaccine(String pet) {
    return 'Puedo ayudarte a programar el refuerzo de $pet y añadir un recordatorio en Inicio.';
  }

  @override
  String chatDemoReplyWeight(String pet) {
    return 'Podemos programar controles de peso de $pet y compararlos con la última visita para ver si cambia la tendencia.';
  }

  @override
  String chatDemoReplyDefault(String pet) {
    return 'Anotado: prepararé un resumen breve de $pet para que tengas un plan práctico y claro.';
  }

  @override
  String get chatErrorContactAssistant =>
      'No pude contactar al asistente. Inténtalo de nuevo.';

  @override
  String get chatErrorAssistantTimeout =>
      'El asistente no respondió a tiempo. Toca Reintentar: si la respuesta ya está lista, la recuperaré.';

  @override
  String get chatErrorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get chatErrorRequestTimeout =>
      'La solicitud caducó. Inténtalo de nuevo.';

  @override
  String get chatErrorEditFailed =>
      'No pude editar el mensaje. Inténtalo de nuevo.';

  @override
  String get chatErrorEditNetwork =>
      'No pude editar el mensaje. Comprueba la conexión.';

  @override
  String chatErrorMessageTooLong(int max) {
    return 'El mensaje es demasiado largo: puedes escribir como máximo $max caracteres. Acórtalo y envíalo de nuevo.';
  }

  @override
  String chatInputLimitReached(int max) {
    return 'Has alcanzado el límite de $max caracteres.';
  }

  @override
  String get chatErrorPetBootstrap =>
      'No pude preparar el perfil de la mascota.';

  @override
  String get chatErrorTitleEmpty => 'El título no puede estar vacío.';

  @override
  String get chatErrorRenameFailed =>
      'No pude renombrar el chat. Inténtalo de nuevo.';

  @override
  String get chatErrorRenameNetwork =>
      'No pude renombrar el chat. Comprueba la conexión.';

  @override
  String get chatErrorSummaryEmpty =>
      'Escribe al menos un mensaje para obtener un resumen.';

  @override
  String get chatErrorSummaryModel =>
      'El modelo no respondió. Inténtalo en unos instantes.';

  @override
  String get chatErrorSummaryFailed =>
      'No pude preparar el resumen. Inténtalo de nuevo.';

  @override
  String get chatErrorSummaryNetwork =>
      'No pude preparar el resumen. Comprueba la conexión.';

  @override
  String get chatErrorDeleteFailed => 'No pude eliminar el chat del servidor.';

  @override
  String get chatErrorListChats => 'No pude cargar tus chats.';

  @override
  String get chatErrorListPets => 'No pude cargar tus mascotas.';

  @override
  String chatErrorConversationLimit(String max) {
    return 'Has alcanzado el máximo de conversaciones ($max) para esta mascota. Cierra una para crear otra.';
  }

  @override
  String get chatErrorConversationNotFound => 'Esta conversación ya no existe.';

  @override
  String get chatErrorAttachmentOffline =>
      'Estás sin conexión o la conexión es inestable. Inténtalo cuando vuelvas a estar en línea.';

  @override
  String get chatErrorAttachmentDownload => 'No pude descargar el archivo.';

  @override
  String get chatErrorAttachmentTooLarge =>
      'El archivo es demasiado grande (máximo 4 MB).';

  @override
  String get chatErrorAttachmentUnsupported =>
      'Este tipo de archivo no es compatible. Puedes subir fotos (JPG, PNG, WEBP) o PDF.';

  @override
  String get chatErrorPdfTooManyPages =>
      'El PDF supera el límite de 30 páginas.';

  @override
  String get chatErrorPdfUnreadable =>
      'No puedo leer este PDF: puede estar dañado o protegido con contraseña.';

  @override
  String get chatErrorAttachmentUpload =>
      'No pude subir el archivo. Inténtalo de nuevo.';

  @override
  String get chatErrorTranscribe => 'No pude transcribir el mensaje de voz.';

  @override
  String get chatSeedConv1Title => 'Moka - apetito y control';

  @override
  String get chatSeedConv1Subtitle =>
      'Ligera pérdida de apetito, seguimiento y plan de acción.';

  @override
  String get chatSeedConv1Preview =>
      'Si sigue activo, podemos observar hasta mañana, anotando el apetito y el agua.';

  @override
  String get chatSeedConv1Status => 'Contexto activo de la mascota';

  @override
  String get chatSeedConv1Msg1 =>
      'Cuéntame qué observas: apetito, energía, agua y heces ayudan a saber si hace falta una visita o basta con vigilar.';

  @override
  String get chatSeedConv1Msg2 =>
      'Desde ayer come menos pero sigue activo. ¿Debo preocuparme ya?';

  @override
  String get chatSeedConv1Msg3 =>
      'Sin vómitos, apatía ni dolor evidente, suele ser útil vigilar durante 24 horas y anotar apetito, agua y heces. Si empeora, contacta al veterinario.';

  @override
  String get chatSeedConv1Msg4 =>
      'Un plan breve: comidas pequeñas, agua siempre disponible y comprobar la temperatura si parece más decaído de lo habitual.';

  @override
  String get chatSeedConv2Title => 'Moka - recordatorio de vacuna';

  @override
  String get chatSeedConv2Subtitle =>
      'Refuerzo anual con nota sobre el antiparasitario.';

  @override
  String get chatSeedConv2Preview =>
      'He programado el refuerzo y un recordatorio de seguimiento para la próxima semana.';

  @override
  String get chatSeedConv2Status => 'Recordatorio activo';

  @override
  String get chatSeedConv2Msg1 =>
      'He programado el refuerzo y añadido una nota sobre el antiparasitario. También podemos coordinar la próxima revisión.';

  @override
  String get chatSeedConv2Msg2 =>
      'Perfecto, ¿puedes avisarme también una semana antes?';

  @override
  String get chatSeedConv2Msg3 =>
      'Claro. Prepararé también una nota visual con el vencimiento más cercano para que lo veas en Inicio.';

  @override
  String get chatSeedConv3Title => 'Moka - informe de visita';

  @override
  String get chatSeedConv3Subtitle =>
      'Resumen del control, tratamiento leve y próxima acción.';

  @override
  String get chatSeedConv3Preview =>
      'Puedo resumir el informe en tres puntos: estado, tratamiento y próxima revisión.';

  @override
  String get chatSeedConv3Status => 'Informe subido';

  @override
  String get chatSeedConv3Msg1 =>
      'Puedo resumir el informe en tres puntos: estado clínico, tratamiento y próximos controles. También puedo preparar una versión breve para compartir.';

  @override
  String get chatSeedConv3Msg2 => 'Sí, dame la versión breve.';

  @override
  String get chatSeedConv3Msg3 =>
      'En breve: estado estable, tratamiento leve durante unos días y seguimiento ya programado.';

  @override
  String get chatSeedAgo2Min => 'hace 2 min';

  @override
  String get chatSeedAgo3Days => 'hace 3 días';

  @override
  String get marketplacePermissionDenied =>
      'Solo quien publicó el anuncio puede editarlo o eliminarlo.';

  @override
  String get marketplaceCategoryKennelsCarriers =>
      'Camas, casetas y transportines';

  @override
  String get marketplaceCategoryLeashesCollars => 'Correas, collares y arneses';

  @override
  String get marketplaceCategoryToys => 'Juguetes';

  @override
  String get marketplaceCategoryClothing => 'Ropa';

  @override
  String get marketplaceCategoryFeeding => 'Cuencos y alimentación';

  @override
  String get marketplaceCategoryHygieneGrooming => 'Higiene y peluquería';

  @override
  String get marketplaceCategoryAquariumsTerrariums => 'Acuarios y terrarios';

  @override
  String get marketplaceCategoryCagesAviaries => 'Jaulas y aviarios';

  @override
  String get marketplaceOther => 'Otro';

  @override
  String get marketplaceConditionNew => 'Nuevo';

  @override
  String get marketplaceConditionLikeNew => 'Como nuevo';

  @override
  String get marketplaceConditionGood => 'Bueno';

  @override
  String get marketplaceConditionWorn => 'Usado';

  @override
  String get marketplaceSpeciesAll => 'Todas las especies';

  @override
  String get marketplaceSpeciesDog => 'Perro';

  @override
  String get marketplaceSpeciesCat => 'Gato';

  @override
  String get marketplaceSpeciesSmallMammal => 'Pequeños mamíferos';

  @override
  String get marketplaceSpeciesBird => 'Ave';

  @override
  String get marketplaceSpeciesReptileAmphibian => 'Reptiles y anfibios';

  @override
  String get marketplaceSpeciesFish => 'Pez';

  @override
  String get marketplacePriceGift => 'Se regala';

  @override
  String get marketplaceDemoBedTitle => 'Cama acolchada (demo)';

  @override
  String get marketplaceDemoBedDescription => 'Poco usada, tamaño mediano.';

  @override
  String get marketplaceDemoBedArea => 'Centro, Milán';

  @override
  String get marketplaceDemoScratcherTitle => 'Rascador de dos niveles (demo)';

  @override
  String get marketplaceDemoScratcherArea => 'Città Studi, Milán';

  @override
  String get marketplacePageTitle => 'Mercadillo de segunda mano';

  @override
  String get marketplaceMapAction => 'Mapa';

  @override
  String get marketplaceNewListing => 'Nuevo anuncio';

  @override
  String get marketplaceRules =>
      'El mercadillo solo tiene objetos para animales. No se pueden vender, regalar ni intercambiar animales, en ningún país.';

  @override
  String get marketplaceNoAnimalsMessage =>
      'En el mercadillo solo se venden objetos para animales, no animales.';

  @override
  String get marketplaceNoContactsMessage =>
      'No incluyas teléfonos, correos, sitios web ni perfiles sociales en el anuncio.';

  @override
  String get marketplaceNoMedicinesMessage =>
      'Anuncio no publicado: el texto nombra un medicamento o un producto con principios activos (por ejemplo, un collar o una pipeta antiparasitarios, o un champú medicado), que no se admiten en el mercadillo.';

  @override
  String get marketplaceBackendUnavailable =>
      'No se puede acceder al mercadillo ahora mismo. Inténtalo de nuevo en un momento.';

  @override
  String get marketplaceEmptyFiltered =>
      'Todavía no hay anuncios con estos filtros.';

  @override
  String get marketplaceNeedsLocation =>
      'Indica tu ubicación para ver los anuncios cercanos.';

  @override
  String get marketplaceSetLocationAction => 'Indicar mi ubicación';

  @override
  String get marketplaceDistanceOther => 'Otro';

  @override
  String marketplaceDistanceOtherValue(String distance) {
    return 'Otro: $distance';
  }

  @override
  String get marketplaceDistanceDialogTitle => 'Distancia máxima';

  @override
  String marketplaceDistanceDialogHelp(int min, int max, String unit) {
    return 'Escribe un número entero de $min a $max $unit.';
  }

  @override
  String marketplaceDistanceDialogInvalid(int min, int max, String unit) {
    return 'Valor no válido: escribe un número entero de $min a $max $unit.';
  }

  @override
  String get marketplaceLoadError =>
      'No puedo cargar los anuncios. Comprueba la conexión.';

  @override
  String get marketplaceFilterAllCategories => 'Todas';

  @override
  String get marketplaceFilterAllSpecies => 'Todas las mascotas';

  @override
  String get marketplaceReportListing => 'Denunciar anuncio';

  @override
  String get marketplaceReasonSpam => 'Spam';

  @override
  String get marketplaceReasonScam => 'Estafa';

  @override
  String get marketplaceReasonProhibitedItem => 'Artículo no permitido';

  @override
  String get marketplaceReasonInappropriate => 'Contenido inapropiado';

  @override
  String get marketplaceReasonSellsAnimals => 'Vende animales';

  @override
  String get marketplaceReportRemoved =>
      'Gracias, el anuncio se ha eliminado tras las denuncias recibidas.';

  @override
  String get marketplaceReportSent => 'Denuncia enviada, gracias.';

  @override
  String get marketplaceDeleteConfirmTitle => '¿Eliminar el anuncio?';

  @override
  String marketplaceDeleteConfirmBody(String title) {
    return '\"$title\" y sus fotos se eliminarán. No se puede deshacer.';
  }

  @override
  String get marketplaceDeleteFailed =>
      'No pude eliminar el anuncio. Inténtalo de nuevo.';

  @override
  String get marketplaceDeleted => 'Anuncio eliminado.';

  @override
  String marketplaceDetailApproxZone(String city) {
    return '$city · zona aproximada';
  }

  @override
  String marketplaceDetailForSpecies(String species) {
    return 'Para: $species';
  }

  @override
  String get marketplaceEditListing => 'Editar anuncio';

  @override
  String get marketplaceDeleting => 'Eliminando...';

  @override
  String get marketplaceDeleteListing => 'Eliminar anuncio';

  @override
  String get marketplaceReporting => 'Enviando denuncia...';

  @override
  String get marketplaceMapTitle => 'Mapa del mercadillo';

  @override
  String marketplaceListingsCount(int count) {
    return '$count anuncios';
  }

  @override
  String marketplaceMapClusterTitle(int count) {
    return '$count anuncios en esta zona';
  }

  @override
  String get marketplaceMapEmpty => 'No hay anuncios con estos filtros.';

  @override
  String marketplaceMapSummary(int count) {
    return '$count anuncios · posiciones aproximadas (alrededor de 1 km)';
  }

  @override
  String get marketplaceLocationErrorWithHome =>
      'No puedo detectar tu ubicación. Comprueba los permisos o usa tu residencia.';

  @override
  String get marketplaceLocationErrorNoHome =>
      'No puedo detectar tu ubicación. Es necesaria para mostrar el anuncio en la zona aproximada correcta. Comprueba los permisos e inténtalo de nuevo.';

  @override
  String get marketplaceCameraOpenError => 'No puedo abrir la cámara.';

  @override
  String get marketplaceGalleryOpenError => 'No puedo abrir la galería.';

  @override
  String marketplacePhotosSkipped(int count) {
    return 'Se omitieron $count fotos ilegibles.';
  }

  @override
  String marketplacePhotosMaxReached(int max) {
    return 'Puedes añadir como máximo $max fotos.';
  }

  @override
  String get marketplaceZoneWait =>
      'Espera a que se encuentre la zona e inténtalo de nuevo.';

  @override
  String get marketplaceSaveFailed =>
      'No pude guardar el anuncio. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get marketplacePriceRequired =>
      'Introduce un precio o elige \"Se regala\"';

  @override
  String get marketplacePriceInvalid => 'Introduce un precio válido';

  @override
  String get marketplacePriceNegative => 'El precio no puede ser negativo';

  @override
  String get marketplacePriceZero => 'Para regalarlo, elige \"Se regala\"';

  @override
  String get marketplacePriceTooHigh => 'Precio demasiado alto';

  @override
  String get marketplaceFieldTitle => 'Título';

  @override
  String get marketplaceTitleRequired => 'Introduce un título';

  @override
  String get marketplaceFieldDescription => 'Descripción (opcional)';

  @override
  String get marketplaceFieldCategory => 'Categoría';

  @override
  String get marketplaceCategoryRequired => 'Elige una categoría';

  @override
  String get marketplaceConditionLabel => 'Estado';

  @override
  String get marketplaceSpeciesLabel => 'Para qué mascotas';

  @override
  String get marketplaceSpeciesRequired =>
      'Indica para qué mascotas es, o elige \"Todas las especies\"';

  @override
  String marketplaceFieldPrice(String currency) {
    return 'Precio ($currency)';
  }

  @override
  String get marketplaceSaving => 'Guardando…';

  @override
  String get marketplaceSaveChanges => 'Guardar cambios';

  @override
  String get marketplacePublish => 'Publicar anuncio';

  @override
  String marketplacePhotosTitle(int count, int max) {
    return 'Fotos ($count/$max)';
  }

  @override
  String get marketplaceTakePhoto => 'Tomar foto';

  @override
  String get marketplaceFromGallery => 'Desde la galería';

  @override
  String get marketplacePhotosPrivacy =>
      'Antes de subirlas, eliminamos los datos ocultos de las fotos (ubicación, dispositivo y fecha).';

  @override
  String get marketplaceLocationTitle => 'Ubicación';

  @override
  String get marketplaceLocationKeep => 'Zona actual del anuncio';

  @override
  String get marketplaceLocationNow => 'Mi ubicación actual';

  @override
  String get marketplaceLocationHome => 'Residencia';

  @override
  String get marketplaceLocationHomeHint =>
      'Para usar tu residencia, indícala en Ajustes → Ubicación.';

  @override
  String get marketplaceLocationSearching => 'Buscando tu zona...';

  @override
  String get marketplaceZoneLabel => 'Zona mostrada (barrio o municipio)';

  @override
  String get marketplaceZoneHelper => 'Sin calle ni número';

  @override
  String get marketplacePrivacyApproxOnMap =>
      'El anuncio aparece en el mapa en un punto aproximado (alrededor de 1 km), nunca en tu dirección.';

  @override
  String get marketplacePrivacyApproxAlways =>
      'Por tu privacidad, la ubicación del anuncio siempre es aproximada (alrededor de 1 km), nunca tu dirección exacta.';

  @override
  String get medicalActionOpen => 'Abrir';

  @override
  String get medicalActionSend => 'Enviar';

  @override
  String get medicalActionRename => 'Renombrar';

  @override
  String get medicalFileUnavailable =>
      'El archivo no está disponible ahora. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get medicalPdfOpenFailed =>
      'No pude abrir el PDF. Inténtalo de nuevo o usa Enviar.';

  @override
  String get medicalNoPdfAppTitle =>
      'No hay ninguna aplicación para abrir el PDF';

  @override
  String get medicalNoPdfAppBody =>
      'Este dispositivo no tiene una app para abrir PDF. Puedes enviar el archivo a una app que lo abra.';

  @override
  String get medicalPreparingFiles => 'Preparando archivos para enviar…';

  @override
  String get medicalNoFilesToSend =>
      'No hay archivos disponibles para enviar. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String medicalFilesMissing(int count) {
    return 'No se incluyeron $count archivos no disponibles.';
  }

  @override
  String get medicalDeleteConfirmTitle => '¿Eliminar este documento?';

  @override
  String medicalDeleteConfirmBody(String title) {
    return '\"$title\" se eliminará definitivamente.';
  }

  @override
  String get medicalDeleting => 'Eliminando el informe…';

  @override
  String get medicalRenameTitle => 'Renombrar informe';

  @override
  String get medicalRenameFieldLabel => 'Nombre del archivo';

  @override
  String get medicalDefaultRecordTitle => 'Informe clínico';

  @override
  String get medicalSaveNoSession =>
      'Acceso no disponible: vuelve a iniciar sesión e inténtalo de nuevo.';

  @override
  String medicalSavePetNotSynced(String petName) {
    return 'El perfil de $petName no está sincronizado con el servidor. Resuélvelo antes de subir informes.';
  }

  @override
  String get medicalSaveFailed =>
      'No pude guardar el informe en el servidor. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get medicalRenameFailed =>
      'No pude renombrar el informe. Inténtalo de nuevo.';

  @override
  String get medicalDeleteFailed =>
      'No pude eliminar el informe. Inténtalo de nuevo.';

  @override
  String get medicalRecordMetaNotUploaded => 'Archivo no subido al servidor';

  @override
  String get medicalRecordMetaAnalysisFailed =>
      'Archivo guardado, lectura automática fallida';

  @override
  String get medicalRecordMetaPhotosOff =>
      'Archivo guardado. Por ahora el asistente no lee las fotos';

  @override
  String get medicalRecordMetaUploadedNow => 'Subido por ti ahora';

  @override
  String get medicalRecordBadgeNotUploaded => 'No subido';

  @override
  String get medicalRecordBadgeNew => 'Nuevo';

  @override
  String get medicalRecordSourceLocalOnly => 'Solo en este teléfono';

  @override
  String get medicalRecordSourceUploadedByYou => 'Subido por ti';

  @override
  String get medicalTimelineImported => 'Importado';

  @override
  String get medicalTimelineUpload => 'Carga';

  @override
  String get medicalTimelineFailed => 'Fallido';

  @override
  String get medicalTimelineCompleted => 'Completado';

  @override
  String get medicalTimelineReadyToSend => 'Listo para enviar';

  @override
  String get medicalTimelineAvailable => 'Disponible';

  @override
  String medicalUploadForPet(String petName) {
    return 'Para $petName · PDF, JPG o PNG';
  }

  @override
  String get medicalUploadAction => 'Subir';

  @override
  String get medicalUploadPickPrompt => 'Toca para elegir un archivo';

  @override
  String get medicalUploadPickHint => 'PDF, JPG o PNG desde tu dispositivo';

  @override
  String get medicalUploadChange => 'Cambiar';

  @override
  String get medicalUploadFailedTitle => 'El archivo no se ha subido';

  @override
  String medicalUploadFailedBody(String reason) {
    return '$reason También puedes guardarlo solo en este teléfono: se marcará como «No subido» y no estará disponible en otros dispositivos.';
  }

  @override
  String get medicalUploadFailedDefaultReason =>
      'Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get medicalUploadSaveLocalOnly => 'Guardar solo en el teléfono';

  @override
  String get homeGreeting => 'Buenos días';

  @override
  String get homeAskQuokka => 'Pregunta a Quokka';

  @override
  String get homeNewsTitle => 'Curiosidades para tus animales';

  @override
  String get homeNewsUnavailable =>
      'Las noticias no están disponibles ahora. Inténtalo más tarde.';

  @override
  String get homeNewsMore => 'Descubrir más noticias';

  @override
  String homeTodayLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hoy: $count cosas por hacer',
      one: 'Hoy: 1 cosa por hacer',
      zero: 'Hoy no hay nada en el calendario',
    );
    return '$_temp0';
  }

  @override
  String get homeArcLabel => 'Actividades de hoy';

  @override
  String get homeTodayAllDone => 'Hoy: todo hecho';

  @override
  String get homeNextTitle => 'Próximo';

  @override
  String homeTodayDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'hechas',
      one: 'hecha',
    );
    return '$done de $total $_temp0';
  }

  @override
  String get homeNowTitle => 'Ahora';

  @override
  String get homeOverdueLabel => 'Atrasado';

  @override
  String get homeGreetingEvening => 'Buenas tardes';

  @override
  String get remindersSavingLabel => 'Guardando…';

  @override
  String get homeNowDone => 'Hecho';

  @override
  String homeNowTomorrow(String time) {
    return 'Mañana, $time';
  }

  @override
  String get homeNowAllDay => 'Durante el día';

  @override
  String homeNowProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done actividades hechas de $total hoy',
      one: '1 actividad hecha de $total hoy',
    );
    return '$_temp0';
  }

  @override
  String get shellTabHome => 'Inicio';

  @override
  String get shellTabPets => 'Animales';

  @override
  String get shellTabActivities => 'Actividades';

  @override
  String get shellTabSettings => 'Ajustes';

  @override
  String get shellInterruptedWalkTitle => 'Paseo interrumpido';

  @override
  String shellInterruptedWalkBody(String distance) {
    return 'Ha quedado un paseo en curso ($distance hasta ahora). ¿Quieres reanudarlo?';
  }

  @override
  String get shellInterruptedWalkDiscard => 'Descartar';

  @override
  String get shellInterruptedWalkResume => 'Reanudar';

  @override
  String shellWalkPausedBanner(String distance) {
    return 'Paseo en pausa · $distance';
  }

  @override
  String shellWalkActiveBanner(String elapsed, String distance) {
    return 'Paseo en curso · $elapsed · $distance';
  }

  @override
  String get splashMessageUnderstand => 'Entender es querer.';

  @override
  String get splashMessageWalks => '¡Registra los paseos con tu perro!';

  @override
  String get splashMessageVet =>
      '¿Por qué lo hace? Pregúntaselo al asistente, a cualquier hora';

  @override
  String get splashMessageReminders =>
      'No olvides un vencimiento: recordatorios y calendario';

  @override
  String get splashMessageRecords => 'Ten los informes siempre a mano';

  @override
  String get splashMessageNearby =>
      'Descubre actividades cercanas para mascotas';

  @override
  String get splashMessageNews => 'Sigue las novedades del mundo animal';

  @override
  String get splashMessageProfiles =>
      '¡Un perfil para cada amigo de cuatro patas (o con aletas)!';

  @override
  String get splashMessageHealthBook =>
      'Informes y vacunas siempre contigo, sin papeles sueltos';

  @override
  String get splashMessageDuties =>
      'Microchip, correa, viajes: tus deberes explicados con sencillez';

  @override
  String get splashMessageVaccines =>
      'Vacunas, desparasitación y visitas: te las recordamos';

  @override
  String get splashMessageSpecies =>
      'Perro, gato, conejo, loro o pez: aquí hay sitio para todos';

  @override
  String get sharedGuestName => 'Invitado';

  @override
  String get sharedComingSoon => 'Próximamente';

  @override
  String get sharedLoadingLabel => 'Carga';

  @override
  String get sharedAttachmentTooLarge =>
      'El archivo es demasiado grande (máximo 4 MB).';

  @override
  String get sharedAttachmentInvalidPdf =>
      'Este archivo no parece un PDF válido.';

  @override
  String get sharedAiNotReviewed => 'Respuesta automática, no revisada';

  @override
  String get petsAgeLessThanMonth => 'Menos de un mes';

  @override
  String petsAgeMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mes',
    );
    return '$_temp0';
  }

  @override
  String petsAgeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count años',
      one: '1 año',
    );
    return '$_temp0';
  }

  @override
  String petsSpeciesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count especies',
      one: '1 especie',
    );
    return '$_temp0';
  }

  @override
  String petsFishCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peces',
      one: '1 pez',
    );
    return '$_temp0';
  }

  @override
  String petsAquariumSummary(String species, String fish) {
    return '$species · $fish';
  }

  @override
  String get petsBreedUnspecified => 'Raza no especificada';

  @override
  String get petsBreedMixedDog => 'Mestizo / cruce';

  @override
  String get petsBreedMixedCat => 'Mestizo / europeo común';

  @override
  String get petsBreedOtherDogCat => 'Otra raza (escríbela)';

  @override
  String get petsBreedOtherSpecies => 'Otra especie (escríbela)';

  @override
  String get petsBreedGenericRabbit => 'Conejo común / mestizo';

  @override
  String get petsBreedGenericRodent => 'Otro roedor';

  @override
  String get petsBreedGenericSmallMammal => 'Otro mamífero pequeño';

  @override
  String get petsBreedGenericBird => 'Otra ave';

  @override
  String get petsBreedGenericReptile => 'Otro reptil';

  @override
  String get petsBreedGenericAmphibian => 'Otro anfibio';

  @override
  String get petsBreedGenericFish => 'Pez genérico (especie desconocida)';

  @override
  String get petsBreedGenericAnimal => 'Otro animal';

  @override
  String get petsSpeciesUnspecified => 'Especie no especificada';

  @override
  String petsBreedOtherWithSize(String size) {
    return 'Otros · Tamaño $size';
  }

  @override
  String get petsHabitatAquarium => 'Acuario';

  @override
  String get petsHabitatTerrarium => 'Terrario';

  @override
  String get petsHabitatAviary => 'Aviario';

  @override
  String get petsHabitatGeneric => 'Hábitat';

  @override
  String get petsCreateTitle => 'Crear un perfil de mascota';

  @override
  String get petsCreateFormTitle => 'Nuevo perfil';

  @override
  String get petsCreateSubmit => 'Guardar perfil';

  @override
  String get petsCreateUnsyncedSnack =>
      'El perfil se ha guardado en el teléfono, pero no en el servidor. Ábrelo desde la lista y toca Reintentar.';

  @override
  String petsEditTitle(String name) {
    return 'Editar $name';
  }

  @override
  String get petsEditFormTitle => 'Perfil';

  @override
  String get petsEditSubmit => 'Guardar cambios';

  @override
  String get petsPhotoNotSaved =>
      'La foto no se ha guardado: añádela de nuevo desde «Editar».';

  @override
  String get petsEditUnsyncedSnack =>
      'Los cambios se han guardado en el teléfono, pero no en el servidor. Abre el perfil y toca Reintentar.';

  @override
  String get petsEditDeleteTitle => '¿Eliminar este perfil?';

  @override
  String petsEditDeleteMessage(String name) {
    return 'El perfil de \"$name\" se eliminará definitivamente junto con sus datos.';
  }

  @override
  String get petsEditDeleteConfirm => 'Eliminar';

  @override
  String get petsEditDeleteAction => 'Eliminar perfil';

  @override
  String get petsEditMemorialAction => 'Mover a recuerdos';

  @override
  String get petsFormAddSpecies => 'Añadir especie';

  @override
  String get petsFormIdentityColor => 'Color identificativo';

  @override
  String get petsIdentityColorGreen => 'Verde';

  @override
  String get petsIdentityColorAmber => 'Ámbar';

  @override
  String get petsIdentityColorBlue => 'Azul';

  @override
  String get petsIdentityColorTerracotta => 'Terracota';

  @override
  String get petsIdentityColorTeal => 'Verde azulado';

  @override
  String get petsIdentityColorViolet => 'Violeta';

  @override
  String get petsIdentityColorCoral => 'Coral';

  @override
  String get petsIdentityColorOlive => 'Verde oliva';

  @override
  String get petsFormNameLabel => 'Nombre';

  @override
  String get petsFormNameHint => 'Ej. Moka';

  @override
  String get petsFormNameError => 'Introduce el nombre de la mascota.';

  @override
  String get petsFormSpeciesLabel => 'Tipo de animal';

  @override
  String get petsFormSpeciesError => 'Selecciona el tipo de animal.';

  @override
  String get petsFormProfileType => '¿Qué quieres registrar?';

  @override
  String get petsFormFishSingleTitle => 'Pez';

  @override
  String get petsFormFishSingleBody => 'Un solo pez.';

  @override
  String get petsFormFishAquariumBody => 'Varios peces juntos.';

  @override
  String get petsFormAquariumPopulation => 'Población del acuario';

  @override
  String get petsFormNoSpeciesYet => 'Aún no se ha añadido ninguna especie.';

  @override
  String get petsFormAquariumNeedsSpecies =>
      'Añade al menos una especie al acuario.';

  @override
  String get petsFormBreedLabel => 'Raza';

  @override
  String get petsFormBreedSelectSpeciesFirst =>
      'Selecciona primero el tipo de animal';

  @override
  String get petsFormBreedSpeciesLabel => 'Especie';

  @override
  String get petsFormBreedRequired => 'Elige la raza.';

  @override
  String get petsFormBreedSpeciesRequired => 'Elige la especie.';

  @override
  String get petsFormBreedTextRequired => 'Escribe la raza.';

  @override
  String get petsFormBreedSpeciesTextRequired => 'Escribe la especie.';

  @override
  String get petsFormBreedSpeciesPlaceholder => 'Selecciona una especie';

  @override
  String get petsFormOtherSpeciesDialogTitle => '¿Qué especie?';

  @override
  String get petsFormBreedPlaceholder => 'Selecciona una raza';

  @override
  String get petsFormBreedSearchHint => 'Buscar una raza';

  @override
  String get petsFormBreedSearchHintScientific =>
      'Buscar (también por nombre científico)';

  @override
  String get petsFormOtherBreedLabel => '¿Qué raza?';

  @override
  String get petsFormOtherBreedHint => 'Ej. cruce de caniche';

  @override
  String get petsFormOtherSpeciesLabel => '¿Qué especie?';

  @override
  String get petsFormOtherSpeciesHint => 'Ej. nombre común o científico';

  @override
  String get petsFormBirthDateLabel => 'Fecha de nacimiento';

  @override
  String get petsFormBirthDateHint => 'dd/mm/aaaa';

  @override
  String get petsFormBirthDateRequired => 'Selecciona la fecha de nacimiento.';

  @override
  String get petsFormBirthDateInvalid => 'Fecha no válida (dd/mm/aaaa).';

  @override
  String get petsFormBirthDateFuture =>
      'La fecha de nacimiento no puede estar en el futuro.';

  @override
  String get petsFormSexLabel => 'Sexo';

  @override
  String get petsFormSexUnknown => 'Desconocido';

  @override
  String get petsFormWeightLabelKg => 'Peso (opcional, kg)';

  @override
  String get petsFormWeightLabelLb => 'Peso (opcional, lb)';

  @override
  String get petsFormWeightHintKg => 'Ej. 18,4';

  @override
  String get petsFormWeightLabelG => 'Peso (opcional, g)';

  @override
  String get petsFormWeightHintG => 'Ej. 35';

  @override
  String get petsFormWeightHintLb => 'Ej. 40,5';

  @override
  String get petsFormWeightInvalid => 'Introduce un peso válido.';

  @override
  String get petsFormWeightPositive => 'El peso debe ser mayor que cero.';

  @override
  String get petsFormNotesLabel => 'Notas';

  @override
  String get petsFormNotesHint => 'Dieta, medicamentos, carácter';

  @override
  String get petsFormSaving => 'Guardando…';

  @override
  String get petsFormPhotoAdd => 'Añadir foto';

  @override
  String get petsFormPhotoChange => 'Cambiar foto';

  @override
  String get petsFormPhotoRemove => 'Eliminar';

  @override
  String get petsFormHabitatLength => 'Longitud';

  @override
  String get petsFormHabitatWidth => 'Anchura';

  @override
  String get petsFormHabitatHeight => 'Altura';

  @override
  String get petsFormHabitatUsGallons => 'Galones de EE. UU.';

  @override
  String get petsFormHabitatLiters => 'Litros';

  @override
  String get petsFormHabitatVolumeHint => 'Modificable';

  @override
  String get petsFormHabitatTemperature => 'Temperatura';

  @override
  String get petsFormHabitatTemperatureHintF => 'Ej. 75-79°F';

  @override
  String get petsFormHabitatTemperatureHintC => 'Ej. 24-26°C';

  @override
  String get petsFormHabitatSubstrate => 'Sustrato';

  @override
  String get petsFormHabitatSubstrateHint => 'Ej. grava fina, fibra de coco';

  @override
  String get petsFormHabitatEquipment => 'Equipamiento';

  @override
  String get petsFormHabitatEquipmentHint =>
      'Filtro, iluminación, calentador, plantas, lámpara UVB, perchas…';

  @override
  String get petsDetailTitleFallback => 'Detalles de la mascota';

  @override
  String get petsDetailGalleryTooltip => 'Galería de fotos';

  @override
  String get petsDetailBackToList => 'Volver a la lista';

  @override
  String get petsDetailEmptyTitle => 'Ninguna mascota seleccionada';

  @override
  String get petsDetailTabReminders => 'Recordatorios';

  @override
  String get petsDetailTabChat => 'Chat';

  @override
  String get petsDetailTabRecords => 'Informes';

  @override
  String get petsDetailTabWalks => 'Paseos';

  @override
  String get petsDetailHabitatTapForDetails => 'Toca para ver los detalles';

  @override
  String get petsDetailHabitatDimensions => 'Dimensiones';

  @override
  String get petsDetailHabitatVolume => 'Volumen';

  @override
  String get petsDetailPopulation => 'Población';

  @override
  String get petsDetailRemindersNew => 'Nuevo recordatorio';

  @override
  String petsDetailRemindersEmpty(String petName) {
    return 'Aún no hay recordatorios para $petName.';
  }

  @override
  String get petsDetailChatNew => 'Nuevo chat';

  @override
  String petsDetailChatEmpty(String petName) {
    return 'Aún no hay conversaciones para $petName.';
  }

  @override
  String petsDetailChatDeleteFailed(String error) {
    return 'El chat se ha eliminado aquí, pero no del servidor: $error';
  }

  @override
  String get petsDetailChatDeleteTitle => '¿Eliminar este chat?';

  @override
  String petsDetailChatDeleteMessage(String title) {
    return '\"$title\" se eliminará definitivamente.';
  }

  @override
  String get petsDetailChatLimitTitle => 'Límite de chats alcanzado';

  @override
  String petsDetailChatLimitMessage(int max, String petName) {
    return 'Puedes tener hasta $max conversaciones activas para $petName. Elimina un chat para abrir uno nuevo.';
  }

  @override
  String get petsDetailChatLimitOk => 'Entendido';

  @override
  String get petsDetailChatLimitChoose => 'Eliminar un chat antiguo';

  @override
  String petsDetailChatFull(int max) {
    return 'Tienes $max chats, el máximo por animal: desliza hacia la izquierda el que ya no necesites para eliminarlo.';
  }

  @override
  String get petsDetailRecordsSendTitle => 'Enviar archivo';

  @override
  String get petsDetailRecordsSend => 'Enviar';

  @override
  String get petsDetailRecordsLoadError =>
      'No se pueden leer los informes. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String petsDetailSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '1 seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get petsDetailWalksStart => 'Iniciar paseo';

  @override
  String get petsDetailWalksBadges => 'Insignias';

  @override
  String petsDetailWalksEmpty(String petName) {
    return 'Aún no hay paseos para $petName.';
  }

  @override
  String get petsDetailWalksRecords => 'Récords 🏆';

  @override
  String get petsDetailWalksFavorites => 'Favoritos ⭐';

  @override
  String get petsDetailWalksRecent => 'Recientes';

  @override
  String get petsDetailWalkLongest => 'Más largo';

  @override
  String get petsDetailWalkLongestDuration => 'Mayor duración';

  @override
  String get petsDetailWalkLongestAndDuration => 'Más largo · Mayor duración';

  @override
  String petsDetailWalkStatusActive(String distance, String elapsed) {
    return 'Paseo en curso · $distance · $elapsed';
  }

  @override
  String petsDetailWalkStatusPaused(String distance, String elapsed) {
    return 'En pausa · $distance · $elapsed';
  }

  @override
  String get petsDetailWalkUnfavoriteTitle => '¿Quitar de favoritos?';

  @override
  String get petsDetailWalkUnfavoriteMessage =>
      'Si no es también un récord o uno de los 3 últimos paseos, su mapa podría eliminarse en la próxima limpieza automática.';

  @override
  String get petsDetailWalkUnfavoriteConfirm => 'Quitar de favoritos';

  @override
  String get petsDetailWalkFavoriteTooltip => 'Añadir a favoritos';

  @override
  String get petsDetailWalkDeleteTitle => '¿Eliminar este paseo?';

  @override
  String petsDetailWalkDeleteMessage(String date, String distance) {
    return 'El paseo del $date ($distance) se eliminará definitivamente.';
  }

  @override
  String petsDetailWalkSteps(int count) {
    return '~$count pasos';
  }

  @override
  String get petsDetailUnsyncedBanner =>
      'Sin sincronizar: los cambios solo están en este teléfono.';

  @override
  String get petsDetailUnsyncedRetryFailed =>
      'El servidor sigue sin estar disponible. Inténtalo más tarde.';

  @override
  String get petsDemoDeleteFailed =>
      'No pude eliminar el perfil. Inténtalo de nuevo.';

  @override
  String get petsDemoNextVisitToPlan => 'Por programar';

  @override
  String get petsValueSpeciesDog => 'Perro';

  @override
  String get petsValueSpeciesCat => 'Gato';

  @override
  String get petsValueSpeciesSmallMammals => 'Pequeños mamíferos';

  @override
  String get petsValueSpeciesBird => 'Ave';

  @override
  String get petsValueSpeciesReptiles => 'Reptiles y anfibios';

  @override
  String get petsValueSpeciesFish => 'Pez';

  @override
  String get petsValueSpeciesOther => 'Otro';

  @override
  String get petsValueSpeciesAll => 'Todos';

  @override
  String get petsValueSexMale => 'Macho';

  @override
  String get petsValueSexFemale => 'Hembra';

  @override
  String get petsValueSexMaleIntact => 'Macho entero';

  @override
  String get petsValueSexMaleNeutered => 'Macho castrado';

  @override
  String get petsValueSexFemaleIntact => 'Hembra entera';

  @override
  String get petsValueSexFemaleSpayed => 'Hembra esterilizada';

  @override
  String get petsValueDogSizeToy => 'Toy';

  @override
  String get petsValueDogSizeSmall => 'Pequeño';

  @override
  String get petsValueDogSizeMedium => 'Mediano';

  @override
  String get petsValueDogSizeLarge => 'Grande';

  @override
  String get petsValueDogSizeGiant => 'Gigante';

  @override
  String get petsListTitle => 'Animales';

  @override
  String get petsListErrorDefault =>
      'Ahora mismo no se pueden cargar los perfiles de mascotas.';

  @override
  String get petsListEmptyTitle => 'Aún no hay mascotas';

  @override
  String get petsListEmptySubtitle => 'Crea el primer perfil.';

  @override
  String get petsListEmptyAction => 'Crear mascota';

  @override
  String get petsListFilterEmpty => 'Ninguna mascota coincide con este filtro.';

  @override
  String petsMemoriesRemoveTitle(String name) {
    return '¿Eliminar para siempre el recuerdo de $name?';
  }

  @override
  String petsMemoriesRemoveBody(String name) {
    return 'El perfil, las fotos, los paseos, los documentos y los recordatorios de $name se borrarán y no se podrán recuperar. Si quieres conservar una copia, descarga antes fotos y documentos.';
  }

  @override
  String get petsMemoriesRemoveConfirm => 'Eliminar para siempre';

  @override
  String get petsMemoriesTitle => 'Recuerdos';

  @override
  String get petsMemoriesEmpty => 'Aquí todavía no hay ningún recuerdo.';

  @override
  String petsMemoriesWithUsUntil(String date) {
    return 'Hasta el $date';
  }

  @override
  String petsMemoriesWithUsRange(String from, String to) {
    return 'Del $from al $to';
  }

  @override
  String get petsListEmptyOnlyMemoriesTitle => 'Ningún animal en la lista';

  @override
  String get petsListEmptyOnlyMemoriesSubtitle =>
      'Cuando quieras, podrás añadir un nuevo perfil.';

  @override
  String get petsListEmptyOnlyMemoriesAction => 'Añadir un animal';

  @override
  String memorialMoveSorry(String name) {
    return 'Lo sentimos mucho por $name.';
  }

  @override
  String memorialMoveBody(String name) {
    return 'Aquí puedes guardar su recuerdo. $name saldrá de la lista Animales y ya no te enviaremos recordatorios, avisos de medicamentos ni felicitaciones para $name. Perfil, fotos, paseos y documentos se quedan en tu cuenta hasta que los elimines: puedes volver a verlos y descargarlos cuando quieras.';
  }

  @override
  String get memorialMoveDateLabel => 'Fecha de la pérdida';

  @override
  String get memorialMoveDateHelp => 'También vale una fecha aproximada.';

  @override
  String get memorialMoveContinue => 'Continuar';

  @override
  String get memorialRemindTitle => '¿Quieres que Quokka te ayude a recordar?';

  @override
  String get memorialRemindBody =>
      'Un recuerdo en los días especiales, con sus fotos.';

  @override
  String get memorialRemindBirthday => 'El día del cumpleaños';

  @override
  String get memorialRemindBirthdayHelp =>
      'Con la foto de perfil y las fotos de los cumpleaños pasados.';

  @override
  String get memorialRemindWalks => 'Los paseos favoritos';

  @override
  String get memorialRemindWalksHelp =>
      'El día de un paseo guardado entre los favoritos, con el recorrido y las fotos de ese día.';

  @override
  String get memorialRemindPhotos => 'Las fotos de este día';

  @override
  String get memorialRemindPhotosHelp =>
      'Cuando hay fotos hechas ese día en años pasados. Como mucho una vez por semana.';

  @override
  String get memorialMoveConfirm => 'Mover a Recuerdos';

  @override
  String memorialMoveDone(String name) {
    return '$name está ahora en Recuerdos.';
  }

  @override
  String get memorialUndo => 'Deshacer';

  @override
  String get memorialPagePhotos => 'Fotos';

  @override
  String get memorialPageNoPhotos => 'Todavía no hay fotos.';

  @override
  String get memorialPageOpenGallery => 'Todas las fotos';

  @override
  String get memorialPageWalks => 'Paseos favoritos';

  @override
  String memorialPageWalksTogether(int count, String distance) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hicieron juntos $count paseos, $distance.',
      one: 'Hicieron juntos 1 paseo, $distance.',
    );
    return '$_temp0';
  }

  @override
  String get memorialPageReminders => 'Recordatorios del recuerdo';

  @override
  String get memorialPageRecords => 'Documentos e historia clínica';

  @override
  String get memorialPageProfile => 'Ficha';

  @override
  String memorialPageChipNote(String name, String sex) {
    String _temp0 = intl.Intl.selectLogic(
      sex,
      {
        'other':
            'Si el microchip de $name estaba inscrito en un registro de animales de compañía, normalmente hay que comunicar el fallecimiento: tu veterinario o el organismo que lleva el registro en tu país (en Italia, la ASL o el ayuntamiento) te dirán cómo y en qué plazo.',
      },
    );
    return '$_temp0';
  }

  @override
  String get memorialPageBirthdayPhotos => 'Las fotos de sus cumpleaños';

  @override
  String get memorialPageNoBirthdayPhotos =>
      'Todavía no hay fotos de los cumpleaños pasados.';

  @override
  String get memorialPageOnThisDay => 'Fotos de este día';

  @override
  String get memorialPageWalkPhotos => 'Las fotos de ese paseo';

  @override
  String get memorialPageOpenWalk => 'Volver a ver el recorrido';

  @override
  String get petInMemoriesWrite =>
      'Este animal está en Recuerdos, que son de solo lectura: no se pueden añadir ni modificar datos. Si lo has movido por error, devuélvelo a Animales.';

  @override
  String memorialRestoreShortcut(String sex) {
    String _temp0 = intl.Intl.selectLogic(
      sex,
      {
        'female': '¿La has movido por error? Devolver a Animales',
        'other': '¿Lo has movido por error? Devolver a Animales',
      },
    );
    return '$_temp0';
  }

  @override
  String memorialReadOnlyNote(String name) {
    return 'El recuerdo de $name es de solo lectura.';
  }

  @override
  String memorialChatReadOnly(String name) {
    return '$name está en Recuerdos: conversación de solo lectura.';
  }

  @override
  String memorialRestoreTitle(String name) {
    return '¿Devolver a $name a la lista Animales?';
  }

  @override
  String memorialRestoreBody(String name) {
    return 'Si el cambio fue un error, $name vuelve a la lista Animales con todos sus datos. También se reactivan los recordatorios y medicamentos que estaban en curso: revísalos, algunas fechas pueden haber pasado ya.';
  }

  @override
  String get memorialRestoreConfirm => 'Devolver';

  @override
  String memorialRestoreDone(String name) {
    return '$name vuelve a estar entre tus animales.';
  }

  @override
  String get billingPetsMemorialNote => 'Los animales en Recuerdos no cuentan.';

  @override
  String memorialRestoreBlockedUpgrade(String name, int limit, String plan) {
    return '$name se queda en Recuerdos: no se pierde nada. Para devolver a $name a tus animales hace falta una plaza libre: tu plan permite $limit y todas están ocupadas. Puedes liberar una plaza o pasar al plan $plan en Ajustes → Suscripción y pagos.';
  }

  @override
  String memorialRestoreBlockedFull(String name, int limit) {
    return '$name se queda en Recuerdos: no se pierde nada. Para devolver a $name a tus animales hace falta una plaza libre: tu plan permite $limit y todas están ocupadas. Para liberar una, pasa a Recuerdos un animal que ya no está contigo o elimina uno.';
  }

  @override
  String memorialMoveReturnNeedsPlace(String name) {
    return 'Si algún día quieres devolver a $name a tus animales, hará falta una plaza libre en tu plan.';
  }

  @override
  String memorialMoveReturnNeedsPlan(String name) {
    return 'Si algún día quieres devolver a $name a tus animales, tendrás que elegir un plan con una plaza libre.';
  }

  @override
  String get billingPlanLimitPets =>
      'Tu plan ha alcanzado el número máximo de animales. Los animales en Recuerdos, los que ya no están contigo, no cuentan. Cambia a un plan superior en Ajustes.';

  @override
  String memorialMoveBlockedFull(String name, int limit) {
    return 'Por ahora $name se queda entre tus animales, con todos sus datos: no se pierde nada. Recuerdos tiene plazas para $limit animales y todas están ocupadas. Se libera una plaza con «Eliminar para siempre» en la página de un recuerdo, solo si lo deseas y cuando te parezca el momento. Mientras tanto, si los recordatorios de $name te pesan, puedes eliminarlos en Recordatorios.';
  }

  @override
  String get billingPlanLimitMemorials =>
      'En Recuerdos ya no quedan plazas libres. Se libera una plaza con «Eliminar para siempre» en la página de un recuerdo.';

  @override
  String get billingPaywallMoveToMemories =>
      '¿Hay un animal que ya no está contigo? Pásalo a Recuerdos';

  @override
  String get memorialChoosePrompt => '¿Qué animal ya no está contigo?';

  @override
  String get memorialChooseEmpty => 'No hay animales para pasar a Recuerdos.';

  @override
  String get memorialSaveFailed =>
      'No he podido guardar. Revisa la conexión y vuelve a intentarlo.';

  @override
  String get petsMemoriesRemoveAction => 'Eliminar para siempre';

  @override
  String notificationsMemoryBirthdayTitle(String petName) {
    return 'Hoy es el cumpleaños de $petName';
  }

  @override
  String get notificationsMemoryBirthdayBody =>
      'Si te apetece, sus fotos están aquí.';

  @override
  String notificationsMemoryWalkTitle(int count, String petName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count años, un paseo con $petName',
      one: 'Hace un año, un paseo con $petName',
    );
    return '$_temp0';
  }

  @override
  String get notificationsMemoryWalkBody =>
      'Uno de sus paseos favoritos. Si te apetece, puedes volver a verlo.';

  @override
  String notificationsMemoryPhotosTitle(int count, String petName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count años, con $petName',
      one: 'Hace un año, con $petName',
    );
    return '$_temp0';
  }

  @override
  String get notificationsMemoryPhotosBody =>
      'Hay fotos de este día. Si te apetece, están aquí.';

  @override
  String get notificationsChannelMemoriesName => 'Recuerdos';

  @override
  String get notificationsChannelMemoriesDescription =>
      'Un recuerdo en los días especiales de los animales en Recuerdos, solo si lo has elegido.';

  @override
  String get petsMediaGalleryTitle => 'Galería';

  @override
  String get petsMediaFoldersLoading => 'Cargando carpetas…';

  @override
  String get petsMediaFoldersEmpty => 'Añade un animal.';

  @override
  String get petsMediaFolderCounting => 'Contando fotos…';

  @override
  String petsMediaCountPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String petsMediaCountVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vídeos',
      one: '1 vídeo',
    );
    return '$_temp0';
  }

  @override
  String petsMediaCountPhotosAndVideos(String photos, String videos) {
    return '$photos · $videos';
  }

  @override
  String get petsMediaVideoSemantics => 'Vídeo';

  @override
  String get petsMediaDeleteVideoTitle => '¿Eliminar este vídeo?';

  @override
  String get petsMediaDeletePhotoTitle => '¿Eliminar esta foto?';

  @override
  String get petsMediaDeleteVideoBody =>
      'El vídeo se eliminará definitivamente de la galería.';

  @override
  String get petsMediaDeletePhotoBody =>
      'La foto se eliminará definitivamente de la galería.';

  @override
  String get petsMediaOperationFailed =>
      'No se pudo completar la operación. Inténtalo de nuevo.';

  @override
  String get petsMediaSetAsProfile => 'Establecer como foto de perfil';

  @override
  String get petsMediaDeleteVideoAction => 'Eliminar vídeo';

  @override
  String get petsMediaDeletePhotoAction => 'Eliminar foto';

  @override
  String get petsMediaImportFromGallery => 'Importar desde la galería';

  @override
  String get petsMediaTakePhoto => 'Hacer foto';

  @override
  String get petsMediaRecordVideo => 'Grabar vídeo';

  @override
  String petsMediaRecordVideoLimit(int seconds) {
    return 'Hasta $seconds segundos';
  }

  @override
  String petsMediaGalleryOf(String name) {
    return 'Galería de $name';
  }

  @override
  String get petsMediaGalleryEmpty => 'Todavía no hay fotos ni vídeos.';

  @override
  String get petsMediaVideoPlaybackFailed => 'No puedo reproducir este vídeo.';

  @override
  String get petsMediaVideoLoading => 'Cargando vídeo...';

  @override
  String get petsMediaCancelling => 'Cancelando...';

  @override
  String get petsMediaPreparingFile => 'Preparando archivo...';

  @override
  String petsMediaPreparingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Preparando $count archivos...',
      one: 'Preparando archivo...',
    );
    return '$_temp0';
  }

  @override
  String get petsMediaUploadingFile => 'Subiendo archivo...';

  @override
  String petsMediaUploadingProgress(int current, int total) {
    return 'Subiendo $current de $total...';
  }

  @override
  String get petsMediaUploadingVideo => 'Subiendo vídeo...';

  @override
  String petsMediaUploadingVideoOf(int current, int total) {
    return 'Subiendo vídeo $current de $total...';
  }

  @override
  String petsMediaReducingVideo(int percent) {
    return 'Comprimiendo vídeo... $percent%';
  }

  @override
  String petsMediaReducingVideoOf(int current, int total, int percent) {
    return 'Comprimiendo vídeo $current de $total... $percent%';
  }

  @override
  String petsMediaImportJoin(String first, String second) {
    return '$first y $second';
  }

  @override
  String petsMediaImportDone(String list) {
    return 'Subidos: $list';
  }

  @override
  String get petsMediaImportCancelled => 'Carga cancelada.';

  @override
  String petsMediaImportCancelledWith(String done) {
    return 'Carga cancelada. $done.';
  }

  @override
  String get petsMediaImportNothingToAdd => 'Nada que añadir.';

  @override
  String petsMediaImportProblemMore(String problem, int count) {
    return '$problem ($count más sin añadir)';
  }

  @override
  String petsMediaImportDoneWithProblem(String done, String problem) {
    return '$done. $problem';
  }

  @override
  String petsMediaPhotoAddedTo(String name) {
    return 'Foto añadida a la galería de $name';
  }

  @override
  String petsMediaVideoAddedTo(String name) {
    return 'Vídeo añadido a la galería de $name';
  }

  @override
  String petsMediaImportFileFailed(String file) {
    return 'No pude subir $file.';
  }

  @override
  String get petsMediaImportUnnamedFile => 'un archivo';

  @override
  String get petsMediaPhotoSaveOffline =>
      'No se pueden guardar fotos sin conexión.';

  @override
  String get petsMediaVideoSaveOffline =>
      'No se pueden guardar vídeos sin conexión.';

  @override
  String petsMediaImportRefused(String file, String message) {
    return '$file: $message';
  }

  @override
  String get petsMediaVideoUnsupportedFormat =>
      'Formato de vídeo no compatible: usa MP4 o MOV.';

  @override
  String petsMediaVideoTooBigSource(int size, int max) {
    return 'Vídeo demasiado grande ($size MB): el máximo es $max MB.';
  }

  @override
  String petsMediaVideoTooBigBrowser(int size, int max) {
    return 'Vídeo demasiado grande ($size MB): el máximo en el navegador es $max MB. La app móvil comprime los vídeos automáticamente.';
  }

  @override
  String get petsMediaVideoUnreadable => 'No puedo leer este vídeo.';

  @override
  String petsMediaVideoTooLong(int seconds) {
    return 'Vídeo demasiado largo: el máximo es $seconds segundos.';
  }

  @override
  String petsMediaVideoTooBigReduced(int size, int max) {
    return 'Incluso comprimido, el vídeo ocupa $size MB (máximo $max MB). Prueba con un clip más corto.';
  }

  @override
  String petsMediaVideoTooBigNotReduced(int size, int max) {
    return 'No pude comprimir el vídeo y ocupa $size MB (máximo $max MB). Prueba con un clip más corto.';
  }

  @override
  String petsConsentSemanticsExpanded(String name) {
    return 'Consentimiento para leer el historial de $name. Toca para cerrar el texto completo';
  }

  @override
  String petsConsentSemanticsCollapsed(String name) {
    return 'Consentimiento para leer el historial de $name. Toca para leer el texto completo';
  }

  @override
  String petsConsentCardTitle(String name) {
    return 'Historial clínico de $name';
  }

  @override
  String get petsConsentReadHow => 'Lee cómo se utiliza';

  @override
  String petsConsentSwitchSemantics(String name) {
    return 'Permite al asistente leer el historial de $name';
  }

  @override
  String get petsConsentWithoutConsent =>
      'Sin consentimiento, el asistente no ve los títulos ni el contenido de los informes.';

  @override
  String get petsConsentSaveFailed =>
      'No pude guardar el consentimiento. Inténtalo de nuevo.';

  @override
  String get petsConsentStatusUnavailable =>
      'Estado del consentimiento no disponible: comprueba la conexión.';

  @override
  String get petsConsentSlowConnection =>
      'Conexión lenta. El consentimiento no se guardó. Inténtalo de nuevo.';

  @override
  String get petsConsentOffline =>
      'Estás sin conexión: el consentimiento no se guardó. Inténtalo con conexión.';

  @override
  String get placesDetailBarrierFence => 'Vallado';

  @override
  String get placesDetailBarrierWall => 'Cerrado con muro';

  @override
  String get placesDetailBarrierHedge => 'Delimitado por seto';

  @override
  String get placesDetailSurfaceGrass => 'Suelo de césped';

  @override
  String get placesDetailSurfaceGround => 'Suelo de tierra';

  @override
  String get placesDetailSurfaceSand => 'Suelo de arena';

  @override
  String get placesDetailSurfaceGravel => 'Suelo de grava';

  @override
  String get placesDetailSurfaceAsphalt => 'Suelo asfaltado';

  @override
  String get placesDetailSurfacePaved => 'Suelo pavimentado';

  @override
  String get placesDetailAccessFree => 'Acceso público';

  @override
  String get placesDetailAccessPermissive => 'Acceso permitido';

  @override
  String get placesDetailAccessCustomers => 'Solo clientes';

  @override
  String get placesDetailAccessPrivate => 'Área privada';

  @override
  String get placesDetailWheelchairYes => 'Accesible en silla de ruedas';

  @override
  String get placesDetailWheelchairLimited =>
      'Accesibilidad parcial en silla de ruedas';

  @override
  String get placesDetailWheelchairNo => 'No accesible en silla de ruedas';

  @override
  String get placesDetailDrinkingWaterYes => 'Agua potable';

  @override
  String get placesDetailDrinkingWaterNo => 'Sin agua potable';

  @override
  String get placesDetailLitYes => 'Iluminado';

  @override
  String get placesDetailLitNo => 'Sin iluminación';

  @override
  String get placesDetailDogUnleashed => 'Perros sin correa';

  @override
  String get placesDetailAdoptionYes => 'Adopciones disponibles';

  @override
  String get placesDetailAdoptionNo => 'No ofrece adopciones';

  @override
  String placesPendingDogPark(String progress) {
    return 'Informado por usuarios: comprueba que sea un área pública ($progress)';
  }

  @override
  String placesPendingPlace(String progress) {
    return 'Informado por usuarios · pendiente de confirmación ($progress)';
  }

  @override
  String placesMailRemoveSubject(String id) {
    return 'Parque canino que retirar del radar ($id)';
  }

  @override
  String placesMailRemoveBody(String name, String position, String id) {
    return 'Esta área informada por usuarios no es un parque canino público.\n\nNombre: $name\nUbicación: $position\nIdentificador: $id\n\nMotivo: ';
  }

  @override
  String get placesWithdrawTitle => '¿Retirar el informe?';

  @override
  String get placesWithdrawBody =>
      'El informe se eliminará y dejará de ser visible para todos.';

  @override
  String get placesWithdrawConfirm => 'Retirar';

  @override
  String get placesWithdrawnSnack => 'Informe retirado.';

  @override
  String get placesVoteConfirmedSnack => 'Gracias, confirmación registrada.';

  @override
  String get placesVoteDeniedSnack => 'Gracias, registrado.';

  @override
  String placesRatedSnack(int stars) {
    return 'Valoración registrada: $stars de 5.';
  }

  @override
  String get placesReportsInactiveSnack =>
      'Los informes no están activos ahora.';

  @override
  String get placesReportProblemTitle => '¿Qué problema tiene este lugar?';

  @override
  String get placesReportAlreadyKnown =>
      'Ya se había informado: tu informe cuenta como confirmación.';

  @override
  String get placesReportSent =>
      'Informe enviado. Se aplicará cuando otros usuarios lo confirmen.';

  @override
  String get placesSheetPendingQuestion => '¿Este lugar existe realmente aquí?';

  @override
  String get placesSheetNotPublicWrite => '¿No es un área pública? Escríbenos';

  @override
  String placesSheetClosedReported(String progress) {
    return 'Informado como cerrado ($progress)';
  }

  @override
  String get placesSheetClosedQuestion => '¿Ha cerrado realmente?';

  @override
  String placesSheetOpeningHours(String hours) {
    return 'Horario indicado: $hours';
  }

  @override
  String get placesActionCall => 'Llamar';

  @override
  String get placesActionDirections => 'Indicaciones';

  @override
  String get placesActionWebsite => 'Sitio web';

  @override
  String get placesDisclaimerCommunity =>
      'Lugar informado por usuarios: compruébalo antes de ir.';

  @override
  String get placesDisclaimerClinic =>
      'En caso de urgencia, llama antes de salir: los horarios y contactos proceden de datos abiertos y no están verificados por Quokka.';

  @override
  String get placesDisclaimerGeneric =>
      'Los horarios y contactos proceden de datos abiertos y Quokka no los verifica.';

  @override
  String placesSourceLine(String source) {
    return 'Fuente: $source';
  }

  @override
  String placesAlsoIn(String sources) {
    return 'También aparece en: $sources';
  }

  @override
  String get placesReportProblemAction => 'Informar de un problema';

  @override
  String get placesBannerWithdrawing => 'Retirando informe…';

  @override
  String get placesBannerYouReported =>
      'Lo has informado tú: se necesitan confirmaciones de otros usuarios.';

  @override
  String get placesBannerConfirmedSaving => 'Lo has confirmado. Guardando…';

  @override
  String get placesBannerConfirmedChange =>
      'Lo has confirmado. Puedes cambiar de opinión.';

  @override
  String get placesBannerDeniedSaving =>
      'Has indicado que no es así. Guardando…';

  @override
  String get placesBannerDeniedChange =>
      'Has indicado que no es así. Puedes cambiar de opinión.';

  @override
  String get placesBannerWithdrawButton => 'Retirar mi informe';

  @override
  String get placesBannerConfirm => 'Confirmar';

  @override
  String get placesBannerDeny => 'No es así';

  @override
  String placesVotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votos',
      one: '1 voto',
    );
    return '$_temp0';
  }

  @override
  String placesRatingAverage(String average, String votes) {
    return 'Valoración de la comunidad: $average de 5 · $votes';
  }

  @override
  String get placesRatingNone => 'Valoración de la comunidad: aún no hay votos';

  @override
  String placesRatingBelowThreshold(String votes) {
    return 'Valoración de la comunidad: $votes · la media aparece a partir de 3 votos';
  }

  @override
  String placesRateStarTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dar $count estrellas',
      one: 'Dar 1 estrella',
    );
    return '$_temp0';
  }

  @override
  String placesRatingSaving(int stars) {
    return 'Tu valoración: $stars de 5. Guardando…';
  }

  @override
  String placesRatingYours(int stars) {
    return 'Tu valoración: $stars de 5. Toca una estrella para cambiarla.';
  }

  @override
  String get placesRatingPrompt => 'Valora este parque canino.';

  @override
  String get placesExpiryToday => 'Caduca hoy si nadie lo confirma.';

  @override
  String placesExpiryDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Caduca en $days días si nadie lo confirma.',
      one: 'Caduca en 1 día si nadie lo confirma.',
    );
    return '$_temp0';
  }

  @override
  String get placesProblemClosed => 'Ha cerrado o ya no existe';

  @override
  String get placesProblemDuplicate => 'Es un duplicado de otro lugar';

  @override
  String get placesProblemWrongPosition => 'La ubicación es incorrecta';

  @override
  String get placesCategoryVeterinary => 'Veterinarios';

  @override
  String get placesCategoryShop => 'Tiendas';

  @override
  String get placesCategoryDogPark => 'Parques caninos';

  @override
  String get placesCategoryShelter => 'Refugios y adopciones';

  @override
  String get placesCategoryAssociation => 'Asociaciones';

  @override
  String get placesCategoryGrooming => 'Peluquerías';

  @override
  String get placesCategoryHotel => 'Residencias';

  @override
  String get placesCategorySchool => 'Adiestramiento';

  @override
  String get placesCategoryPetSitting => 'Cuidador de mascotas';

  @override
  String get placesCategoryBreeder => 'Criadores';

  @override
  String get placesCategoryOther => 'Otros servicios';

  @override
  String get placesTypeVeterinary => 'Veterinario';

  @override
  String get placesTypeGrooming => 'Peluquería';

  @override
  String get placesTypeShop => 'Tienda de mascotas';

  @override
  String get placesTypeSchool => 'Adiestramiento';

  @override
  String get placesTypePetSitting => 'Cuidador de mascotas';

  @override
  String get placesTypeBreeder => 'Criador';

  @override
  String get placesTypeHotel => 'Residencia de mascotas';

  @override
  String get placesTypeDogPark => 'Parque canino';

  @override
  String get placesTypeShelter => 'Refugio de animales';

  @override
  String get placesTypeAssociation => 'Asociación animalista';

  @override
  String get placesTypeOther => 'Servicio para mascotas';

  @override
  String get placesHours247 => 'Indicado como abierto las 24 horas';

  @override
  String get placesHoursHolidays => 'Festivos';

  @override
  String get placesHoursClosed => 'cerrado';

  @override
  String get placesSourcesTitle => 'Fuentes de datos';

  @override
  String get placesSourcesIntro =>
      'Los lugares del radar proceden de datos abiertos. Cada ficha indica su fuente. Los horarios y contactos pueden estar desactualizados.';

  @override
  String get placesSourcesNoContact =>
      '¿Has encontrado un dato incorrecto? Usa «Informar de un problema» en la ficha.';

  @override
  String placesSourcesContact(String email) {
    return '¿Hay un dato incorrecto o eres el titular y quieres corregir o retirar una ficha? Escribe a $email.';
  }

  @override
  String placesSourceLicense(String license) {
    return 'Licencia: $license';
  }

  @override
  String placesSourceVersion(String release, String date) {
    return 'Versión $release, importada el $date';
  }

  @override
  String get placesSourceLicenseLink => 'Licencia y condiciones';

  @override
  String get placesSourceLicenseTextLink => 'Texto de la licencia';

  @override
  String get placesSourcesMunicipalProcessed =>
      'Quokka procesa los datos de los ayuntamientos: cada zona se muestra con un punto y, si también está en OpenStreetMap, las dos fichas se unen.';

  @override
  String get placesSourceProcessedByQuokka => 'Datos procesados por Quokka';

  @override
  String get placesSourceOsmDescription =>
      'Mapa libre mantenido por voluntarios. Incluye parques caninos y algunos veterinarios, tiendas y servicios, con detalles añadidos por voluntarios.';

  @override
  String get placesSourceOvertureDescription =>
      'Directorio abierto de negocios. Incluye veterinarios, peluquerías, tiendas, residencias y adiestradores que no aparecen en OpenStreetMap.';

  @override
  String get placesSourceBolognaDescription =>
      'Lista oficial de áreas caninas del Ayuntamiento de Bolonia.';

  @override
  String get placesSourceTorinoDescription =>
      'Lista oficial de parques caninos de la Ciudad de Turín.';

  @override
  String get placesSourceMilanoDescription =>
      'Lista oficial de parques caninos del Ayuntamiento de Milán.';

  @override
  String get placesSourceBolognaAttribution =>
      'Ayuntamiento de Bolonia, áreas caninas (opendata.comune.bologna.it), licencia CC BY 4.0';

  @override
  String get placesSourceTorinoAttribution =>
      'Città di Torino - www.comune.torino.it, parques caninos (aperto.comune.torino.it), licencia CC BY 4.0, datos de 2019';

  @override
  String get placesSourceMilanoAttribution =>
      'Ayuntamiento de Milán, ubicación de parques caninos (dati.comune.milano.it), licencia CC BY 4.0. Incluye datos procesados CC BY 3.0 de dati.gov.it';

  @override
  String get placesSourceLicenseCcBy =>
      'Creative Commons Atribución 4.0 (CC BY 4.0)';

  @override
  String get placesSourceUsersName => 'Usuarios de Quokka';

  @override
  String get placesSourceUsersDescription =>
      'Lugares informados por usuarios y confirmados por otros usuarios.';

  @override
  String get placesSourceUsersAttribution => 'Informado por usuarios de Quokka';

  @override
  String placesMapTitle(String radius) {
    return 'Mapa · $radius';
  }

  @override
  String placesMapClusterSemantics(int count) {
    return '$count lugares cercanos';
  }

  @override
  String placesMapMarkerPending(String category, String label) {
    return '$category, pendiente de confirmación: $label';
  }

  @override
  String placesMapMarker(String category, String label) {
    return '$category: $label';
  }

  @override
  String get placesReportTitle => 'Informar de un lugar que falta';

  @override
  String get placesReportUnavailable =>
      'Los informes no están disponibles ahora. Inténtalo más tarde.';

  @override
  String get placesReportWhatIs => '¿Qué es?';

  @override
  String get placesReportNameOptional => 'Nombre (opcional)';

  @override
  String get placesReportNameLabel => 'Nombre del letrero';

  @override
  String get placesReportNameHelper =>
      'Solo el nombre: sin teléfonos, direcciones ni nombres de personas.';

  @override
  String get placesReportWhere => '¿Dónde está?';

  @override
  String get placesReportMapHint => 'Mueve el mapa hasta el lugar.';

  @override
  String get placesReportSubmit => 'Enviar informe';

  @override
  String placesReportFootnote(int days) {
    return 'El informe será visible para todos como pendiente de confirmación. Otros usuarios deben confirmarlo. Se elimina automáticamente si nadie lo confirma en $days días. Puedes retirarlo cuando quieras desde su ficha. Tu nombre no aparece.';
  }

  @override
  String placesReportSentExpiry(int days) {
    return 'Informe enviado. Se eliminará si nadie lo confirma en $days días.';
  }

  @override
  String get placesRulesTitle => 'Antes de informar o votar';

  @override
  String get placesRulesCheckbox =>
      'He leído las reglas e informaré o votaré de buena fe.';

  @override
  String get placesRulesAccept => 'Aceptar';

  @override
  String get placesRulesFallback =>
      'Informa solo de lo que hayas comprobado en persona. Para negocios, escribe solo el nombre del letrero, sin teléfonos, direcciones privadas ni datos de otras personas. Los informes quedan pendientes hasta que otros usuarios los confirmen. Los informes falsos o repetidos pueden causar la suspensión de la cuenta. Los informes y votos se publican sin tu nombre.';

  @override
  String get placesErrSignedOutContribute =>
      'Inicia sesión para informar o votar.';

  @override
  String get placesErrOperationFailed =>
      'No se pudo completar la operación. Inténtalo de nuevo.';

  @override
  String get placesErrTimeout =>
      'La solicitud tardó demasiado. Inténtalo de nuevo.';

  @override
  String get placesErrNotConfigured =>
      'Vista previa sin backend: los lugares mostrados son ejemplos.';

  @override
  String get placesErrSignedOut =>
      'Inicia sesión para ver servicios cercanos para mascotas.';

  @override
  String get placesErrPreparing =>
      'Los servicios de esta zona aún se están preparando. Inténtalo en unos instantes.';

  @override
  String get placesErrSessionExpired =>
      'Tu sesión ya no es válida: sal y vuelve a iniciar sesión para ver servicios cercanos.';

  @override
  String get placesErrLoadFailed =>
      'No pude cargar los servicios cercanos. Inténtalo de nuevo.';

  @override
  String get placesBackendRulesRequired =>
      'Acepta las reglas antes de informar o votar.';

  @override
  String get placesBackendReportClosed => 'Este informe ya está cerrado.';

  @override
  String get placesBackendReportExpired =>
      'Este informe caducó porque nadie lo confirmó.';

  @override
  String get placesBackendOwnReportVote =>
      'No puedes confirmar tu propio informe.';

  @override
  String get placesBackendKindNotActive =>
      'Este tipo de informe no está activo.';

  @override
  String get placesBackendCategoryNotReportable =>
      'No se puede informar de esta categoría.';

  @override
  String get placesBackendTargetRequired =>
      'Indica el lugar al que se refiere el informe.';

  @override
  String get placesBackendPendingUseDeny =>
      'Para un lugar pendiente de confirmación, usa «No es así» en su ficha.';

  @override
  String get placesBackendAlreadyReported => 'Ya has enviado este informe.';

  @override
  String placesBackendDailyLimit(int count) {
    return 'Puedes enviar como máximo $count informes al día.';
  }

  @override
  String get placesBackendReportNotFound => 'Informe no encontrado.';

  @override
  String get placesBackendWithdrawOwnOnly =>
      'Solo puedes retirar tu propio informe.';

  @override
  String get placesBackendWithdrawClosed =>
      'Este informe ya está cerrado y no se puede retirar.';

  @override
  String get placesBackendRatingsOff => 'Las valoraciones no están activas.';

  @override
  String get placesBackendRatePublicOnly =>
      'Solo se pueden valorar parques caninos públicos.';

  @override
  String get placesBackendDogParkNotFound => 'Parque canino no encontrado.';

  @override
  String get placesBackendContributionsOff =>
      'Los informes y votos aún no están activos.';

  @override
  String get placesBackendNameRequired =>
      'Escribe el nombre del negocio tal como aparece en el letrero.';

  @override
  String placesBackendNameTooLong(int count) {
    return 'El nombre puede tener como máximo $count caracteres.';
  }

  @override
  String get placesBackendNameNoContacts =>
      'No incluyas teléfonos, correos ni sitios web en el nombre.';

  @override
  String get placesBackendNameBlockedWords =>
      'El nombre contiene palabras no permitidas.';

  @override
  String get eventsTitle => 'Eventos';

  @override
  String get eventsSearching => 'Buscando eventos…';

  @override
  String get eventsAllRegions => 'Todas las regiones';

  @override
  String get eventsAllTypes => 'Todos los tipos';

  @override
  String get eventsReset => 'Restablecer';

  @override
  String get eventsDisclaimer =>
      'Las fechas y lugares pueden cambiar: consulta siempre el sitio del organizador.';

  @override
  String get eventsPickRegionTitle => 'Región';

  @override
  String get eventsPickTypeTitle => 'Tipo de evento';

  @override
  String get eventsPickDatesHelp => 'Elige un período';

  @override
  String get eventsPeriodToday => 'Hoy';

  @override
  String get eventsPeriodWeekend => 'Este fin de semana';

  @override
  String get eventsPeriodMonth => 'Este mes';

  @override
  String get eventsPeriodCustom => 'Elige las fechas';

  @override
  String get eventsPickDatesSave => 'Aplicar';

  @override
  String get eventsStatusCancelled => 'Cancelado';

  @override
  String get eventsStatusPostponed => 'Aplazado';

  @override
  String eventsOrganizedBy(String name) {
    return 'Organizado por $name';
  }

  @override
  String get eventsSuggestAction => 'Sugerir un evento';

  @override
  String get eventsSuggestTitle => 'Sugerir un evento';

  @override
  String get eventsSuggestIntro => 'Lo comprobamos antes de publicarlo.';

  @override
  String get eventsSuggestPrivacy =>
      'Escribe solo información sobre el evento: sin nombres de personas, correos ni teléfonos.';

  @override
  String get eventsSuggestFieldTitle => 'Nombre del evento';

  @override
  String get eventsSuggestFieldType => 'Tipo de evento';

  @override
  String get eventsSuggestFieldDates => 'Fechas';

  @override
  String get eventsSuggestPickDates => 'Elige las fechas';

  @override
  String get eventsSuggestFieldCountry => 'País';

  @override
  String get eventsSuggestFieldRegion => 'Región (opcional)';

  @override
  String get eventsSuggestRegionNone => 'Sin indicar';

  @override
  String get eventsSuggestFieldCity => 'Ciudad';

  @override
  String get eventsSuggestFieldProvince => 'Provincia (siglas, ej. MO)';

  @override
  String get eventsSuggestFieldVenue =>
      'Lugar, por ejemplo el recinto ferial (opcional)';

  @override
  String get eventsSuggestFieldLink => 'Enlace a la página del evento';

  @override
  String get eventsSuggestRequired => 'Campo obligatorio';

  @override
  String get eventsSuggestInvalidLink =>
      'Introduce una dirección que empiece por http:// o https://';

  @override
  String get eventsSuggestInvalidProvince => 'Usa las siglas de dos letras';

  @override
  String get eventsSuggestSend => 'Enviar sugerencia';

  @override
  String get eventsSuggestThanks =>
      '¡Gracias! Comprobaremos el evento antes de publicarlo.';

  @override
  String get eventsSuggestNeedLogin => 'Inicia sesión para sugerir un evento.';

  @override
  String get eventsSuggestLimit =>
      'Ya has enviado las sugerencias de hoy: inténtalo mañana.';

  @override
  String get eventsSuggestError =>
      'No pude enviar la sugerencia. Inténtalo más tarde.';

  @override
  String get eventsInviteTitle => '¿Falta un evento?';

  @override
  String get eventsInviteBody => 'Sugiérelo: lo comprobamos y lo publicamos.';

  @override
  String get eventsCalendarsTitle => 'Dónde encontrar eventos';

  @override
  String get eventsCalendarsHomeOnly => 'Página principal';

  @override
  String get eventsLoadError =>
      'No puedo cargar los eventos. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String eventsWindowDefault(int days) {
    return 'Próximos $days días';
  }

  @override
  String get eventsEmptyFiltered =>
      'No hay eventos con estos filtros en el período elegido';

  @override
  String eventsEmptyDefault(int days) {
    return 'No hay eventos en los próximos $days días';
  }

  @override
  String get eventsEmptyPeriod => 'No hay eventos en el período elegido';

  @override
  String get eventsNoneInCountry => 'Todavía no tenemos eventos para tu país.';

  @override
  String get eventsCountryOnlyNote =>
      'Solo mostramos eventos de tu país, el del idioma que elegiste en la app.';

  @override
  String eventsScopeNote(String distance) {
    return 'Mostramos los eventos de tu país (el del idioma que elegiste en la app), los internacionales y los del otro lado de la frontera a menos de $distance de la ubicación que indicaste en Ajustes.';
  }

  @override
  String get eventsLevelLocal => 'Local';

  @override
  String get eventsLevelProvincial => 'Provincial';

  @override
  String get eventsLevelRegional => 'Regional';

  @override
  String get eventsLevelNational => 'Nacional';

  @override
  String get eventsLevelInternational => 'Internacional';

  @override
  String get eventsTypePetFair => 'Feria de mascotas';

  @override
  String get eventsTypeDogShow => 'Exposición canina';

  @override
  String get eventsTypeBreedGathering => 'Encuentro de raza';

  @override
  String get eventsTypeCatShow => 'Exposición felina';

  @override
  String get eventsTypeWorkTrial => 'Prueba de trabajo';

  @override
  String get eventsTypeDogSport => 'Deportes caninos';

  @override
  String get eventsTypeAdoptionDay => 'Jornada de adopción';

  @override
  String get eventsTypeShelterOpenDay =>
      'Jornada de puertas abiertas del refugio';

  @override
  String get eventsTypeMicrochipDay => 'Jornada de microchip';

  @override
  String get eventsTypeVaccinationCampaign => 'Campaña de vacunación';

  @override
  String get eventsTypeGroupWalk => 'Paseo en grupo';

  @override
  String get eventsTypeCourseSeminar => 'Curso o seminario';

  @override
  String get eventsTypeMarket => 'Mercadillo';

  @override
  String get eventsTypeCharityEvent => 'Evento benéfico';

  @override
  String get eventsTypeAquariumExpo => 'Acuariofilia';

  @override
  String get eventsTypeReptileExpo => 'Terrariofilia';

  @override
  String get eventsTypeBirdShow => 'Ornitología';

  @override
  String get eventsTypeEquestrian => 'Ecuestre';

  @override
  String get eventsTypeOther => 'Otro';

  @override
  String get localActivitiesKindEvent => 'Evento';

  @override
  String get localActivitiesKindService => 'Servicio';

  @override
  String get localEventsTitle => 'Cerca de mí';

  @override
  String get localEventsAround => 'Buscar alrededor de';

  @override
  String get localEventsAroundHere => 'Mi posición ahora';

  @override
  String get localEventsAroundAddress => 'Otra dirección';

  @override
  String get localEventsAroundMap => 'Un punto en el mapa';

  @override
  String get localEventsAroundNote =>
      'Vale mientras sigas en esta página: tu residencia no cambia.';

  @override
  String get localEventsAroundSearch => 'Buscar aquí';

  @override
  String get localEventsLocating => 'Buscando tu ubicación…';

  @override
  String get localEventsConsentTitle => '¿Usar tu ubicación?';

  @override
  String get localEventsConsentBody =>
      'Quokka usa la ubicación del teléfono solo mientras utilizas la app para mostrar servicios cercanos. También puedes indicar una dirección.';

  @override
  String get localEventsConsentChooseAddress => 'Elegir una dirección';

  @override
  String get localEventsConsentAllow => 'Permitir';

  @override
  String get localEventsReportMissing => 'Informar de un lugar ausente';

  @override
  String get localEventsServicesHeader => 'Servicios de la zona';

  @override
  String get localEventsClinicsHeader => 'Clínicas y consultas';

  @override
  String get localEventsNoClinics =>
      'No se encontraron clínicas con estos filtros.';

  @override
  String get localEventsNoServices =>
      'No se han encontrado servicios con estos filtros.';

  @override
  String get localEventsNoServicesNearby =>
      'Por ahora no hay servicios para animales cerca.';

  @override
  String get localEventsAll => 'Todos';

  @override
  String get localEventsMapFullscreen => 'Abrir el mapa a pantalla completa';

  @override
  String get mapReportError => 'Informar de un error en el mapa';

  @override
  String get localEventsNoLocationTitle => 'Configurar una ubicación';

  @override
  String get localEventsNoLocationBody =>
      'Necesitamos tu ubicación para mostrar qué hay cerca. Permite el acceso o elige una dirección.';

  @override
  String localEventsSearchingRadius(String radius) {
    return 'Buscando en un radio de $radius… Puede tardar un minuto.';
  }

  @override
  String get localEventsSearchingNearby =>
      'Buscando servicios en tu zona. La primera búsqueda puede tardar unos segundos.';

  @override
  String get localEventsCoverageLimited =>
      'Los datos de servicios de esta zona aún se están preparando: puede que veas pocos lugares o ninguno.';

  @override
  String get localEventsCoverageUnsupported =>
      'El radar aún no cubre este país.';

  @override
  String get localEventsStale =>
      'No pude actualizar los servicios de esta zona. Ves los últimos datos disponibles, que podrían estar desactualizados.';

  @override
  String localEventsPartialRadius(String radius) {
    return 'Por ahora hay servicios disponibles en un radio de $radius. Reintenta pronto para el radio completo.';
  }

  @override
  String get localEventsShowLess => 'Mostrar menos';

  @override
  String localEventsShowAllCount(int count) {
    return 'Mostrar todos ($count)';
  }

  @override
  String localEventsShowAllCategory(String category, int count) {
    return 'Mostrar todos: $category ($count)';
  }

  @override
  String localEventsCategoryNone(String category, String radius) {
    return '$category: ninguno en $radius';
  }

  @override
  String localEventsCategoryCount(String category, int count) {
    return '$category ($count)';
  }

  @override
  String localEventsSectionExpand(String section) {
    return 'Abrir $section';
  }

  @override
  String localEventsSectionCollapse(String section) {
    return 'Cerrar $section';
  }

  @override
  String localEventsCallTooltip(String name) {
    return 'Llamar a $name';
  }

  @override
  String localEventsDirectionsTooltip(String name) {
    return 'Indicaciones para $name';
  }

  @override
  String get remindersRelativeToday => 'Hoy';

  @override
  String get remindersRelativeTomorrow => 'mañana';

  @override
  String get remindersRelativeYesterday => 'ayer';

  @override
  String remindersRelativeInDays(int days) {
    return 'en $days días';
  }

  @override
  String remindersRelativeDaysAgo(int days) {
    return 'hace $days días';
  }

  @override
  String get remindersKindEvent => 'Evento';

  @override
  String remindersKindRecurring(String interval, String end) {
    return 'Recurrente · $interval$end';
  }

  @override
  String remindersCourseStarts(String day) {
    return 'Empieza $day';
  }

  @override
  String get remindersCourseCompleted => 'Completado';

  @override
  String remindersCourseLastDay(String date) {
    return 'Último día: $date';
  }

  @override
  String remindersCourseDayOf(int day, int total) {
    return 'Día $day de $total';
  }

  @override
  String remindersKindCourse(int days) {
    return 'Tratamiento · $days días';
  }

  @override
  String remindersKindCourseWithTimes(int days, String times) {
    return 'Tratamiento · $days días · $times';
  }

  @override
  String remindersIntervalEveryDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value días',
      one: '1 día',
    );
    return 'cada $_temp0';
  }

  @override
  String remindersIntervalEveryMonths(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value meses',
      one: '1 mes',
    );
    return 'cada $_temp0';
  }

  @override
  String remindersEndAfterTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veces',
      one: '1 vez',
    );
    return ' · durante $_temp0';
  }

  @override
  String remindersEndUntilDate(String date) {
    return ' · hasta el $date';
  }

  @override
  String get remindersMenuTooltip => 'Opciones del recordatorio';

  @override
  String get remindersMenuMarkDone => 'Marcar como hecho';

  @override
  String get remindersDeleteConfirmTitle => '¿Eliminar este recordatorio?';

  @override
  String remindersDeleteConfirmBody(String title) {
    return '\"$title\" se eliminará definitivamente.';
  }

  @override
  String get remindersErrorPetNotSynced =>
      'El perfil de la mascota no está sincronizado con el servidor. Resuélvelo antes de crear recordatorios.';

  @override
  String get remindersErrorSaveFailed =>
      'No se pudo guardar el recordatorio. Inténtalo de nuevo.';

  @override
  String get remindersErrorDeleteFailed =>
      'No pude eliminar el recordatorio. Inténtalo de nuevo.';

  @override
  String get petNewsTitle => 'Noticias';

  @override
  String get petNewsLoading => 'Cargando noticias...';

  @override
  String get petNewsEmpty =>
      'No hay noticias disponibles para esta categoría ahora.';

  @override
  String get petNewsEmptyLocal => 'Todavía no tenemos noticias para tu país.';

  @override
  String get petNewsCategoryAll => 'Todos';

  @override
  String get petNewsCategoryDog => 'Perro';

  @override
  String get petNewsCategoryCat => 'Gato';

  @override
  String get petNewsCategorySmallMammals => 'Pequeños mamíferos';

  @override
  String get petNewsCategoryBird => 'Ave';

  @override
  String get petNewsCategoryReptiles => 'Reptiles y anfibios';

  @override
  String get petNewsCategoryFish => 'Pez';

  @override
  String get petNewsCategoryOther => 'Otro';

  @override
  String get petNewsCategoryGeneral => 'General';

  @override
  String get petNewsForAllAnimals => 'Para todos los animales';

  @override
  String get didYouKnowLabel => '¿Lo sabías?';

  @override
  String didYouKnowSource(String publisher, String title, String date) {
    return 'Fuente: $publisher, «$title», leída el $date; hechos resumidos por Quokka.';
  }

  @override
  String didYouKnowSourceArticle(String authors, String year, String title,
      String journal, String date, String licence) {
    return 'Fuente: $authors ($year), «$title», $journal, $licence, leída el $date; texto resumido y traducido por Quokka (modificado).';
  }

  @override
  String get didYouKnowOpenSource => 'Abrir la fuente';

  @override
  String get didYouKnowOpenLicence => 'Leer la licencia';

  @override
  String get activitiesTitle => 'Actividades';

  @override
  String get activitiesNearbyTitle => 'Cerca de mí';

  @override
  String get activitiesEventsTitle => 'Eventos';

  @override
  String get activitiesGalleryTitle => 'Galería';

  @override
  String get activitiesMarketplaceTitle => 'Mercadillo de segunda mano';

  @override
  String get activitiesPetFriendTitle => 'Pet friend';

  @override
  String get activitiesComingSoonBadge => 'Próximamente';

  @override
  String get activitiesPetFriendDescription =>
      'Pronto podrás organizar salidas con otros responsables.';

  @override
  String get remindersTitle => 'Recordatorios';

  @override
  String get remindersChoosePet => '¿Para qué animal?';

  @override
  String get remindersChoosePetForNew => 'Nuevo recordatorio: ¿para quién?';

  @override
  String get remindersNeedPetFirst =>
      'Añade primero un animal: cada recordatorio está vinculado a uno de ellos.';

  @override
  String get remindersLoadingTitle => 'Cargando recordatorios';

  @override
  String get remindersSyncErrorTitle =>
      'No se pudieron sincronizar los recordatorios.';

  @override
  String get remindersSyncErrorBody =>
      'La fuente de demostración sigue disponible. Reintenta cuando vuelva la conexión.';

  @override
  String get remindersFilterAll => 'Todos';

  @override
  String get remindersFilterEvents => 'Eventos';

  @override
  String get remindersFilterRecurring => 'Recurrentes';

  @override
  String get remindersFilterCourses => 'Ciclos';

  @override
  String get calendarTitle => 'Calendario';

  @override
  String remindersAddOnDay(String day, String date) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'other': 'Añadir el $date',
      },
    );
    return '$_temp0';
  }

  @override
  String get remindersNothingThisDay => 'Día libre';

  @override
  String get remindersTodayCapitalized => 'Hoy';

  @override
  String get remindersEditTitle => 'Editar recordatorio';

  @override
  String get remindersDosePickerHelp => 'Hora de la dosis';

  @override
  String get remindersDateRequired => 'Introduce una fecha.';

  @override
  String get remindersDateInvalid => 'Fecha no válida (dd/mm/aaaa).';

  @override
  String get remindersDatePast =>
      'Esta fecha ya ha pasado: elige hoy o un día posterior.';

  @override
  String get remindersTimePast =>
      'Esta hora ya ha pasado: elige una hora posterior.';

  @override
  String get remindersFormKind => 'Tipo';

  @override
  String get remindersFormTitleLabel => 'Título';

  @override
  String get remindersFormTitleHint => 'Ej. Refuerzo de vacuna';

  @override
  String remindersFormTitleHintWithPet(String petName) {
    return 'Ej. Refuerzo de vacuna de $petName';
  }

  @override
  String get remindersTitleRequired => 'Introduce un título.';

  @override
  String get remindersFieldDate => 'Fecha';

  @override
  String get remindersFieldNextDue => 'Próximo vencimiento';

  @override
  String get remindersFieldStartDate => 'Fecha de inicio';

  @override
  String get remindersFieldTime => 'Hora';

  @override
  String get remindersAllDay => 'Todo el día';

  @override
  String get remindersAddTime => 'Añadir hora';

  @override
  String get remindersRepeats => 'Se repite';

  @override
  String get remindersCustomNumberHint => 'Número';

  @override
  String get remindersRecurrenceEndLabel => 'Fin de la repetición';

  @override
  String get remindersOccurrenceCountHint => 'Número de veces';

  @override
  String get remindersLastDate => 'Última fecha';

  @override
  String get remindersLastDateTooEarly =>
      'No puede ser antes del próximo vencimiento.';

  @override
  String remindersNumberRange(int min, int max) {
    return 'Escribe un número de $min a $max.';
  }

  @override
  String get remindersCourseDuration => 'Duración del ciclo';

  @override
  String get remindersDoseTimes => 'Horarios de las dosis';

  @override
  String get remindersAddDoseTime => 'Añadir horario';

  @override
  String get remindersNoDoseTimesNote => 'Aviso a las 9:00.';

  @override
  String get remindersFormNote => 'Nota';

  @override
  String get remindersFormNoteHint => 'Ej. Llevar la cartilla sanitaria';

  @override
  String get remindersKindOptionRecurring => 'Recurrente';

  @override
  String get remindersKindOptionCourse => 'Ciclo';

  @override
  String get remindersDatePlaceholder => 'dd/mm/aaaa';

  @override
  String get remindersPreset7Days => '7 días';

  @override
  String get remindersPreset30Days => '30 días';

  @override
  String get remindersPreset6Months => '6 meses';

  @override
  String get remindersPreset12Months => '12 meses';

  @override
  String get remindersPresetCustom => 'Personalizado';

  @override
  String get remindersEndAlways => 'Siempre';

  @override
  String get remindersEndAfterN => 'Durante N veces';

  @override
  String get remindersEndUntil => 'Hasta una fecha';

  @override
  String get remindersUnitDays => 'Días';

  @override
  String get remindersUnitMonths => 'Meses';

  @override
  String get remindersOneDayLess => 'Un día menos';

  @override
  String remindersDurationRange(int min, int max) {
    return 'De $min a $max días.';
  }

  @override
  String remindersDurationUnit(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return '$_temp0';
  }

  @override
  String get remindersOneDayMore => 'Un día más';

  @override
  String get remindersNotFoundTitle => 'Recordatorio no encontrado';

  @override
  String get remindersNotFoundSubtitle =>
      'Este recordatorio ya no está disponible.';

  @override
  String get remindersNotFoundPanelTitle =>
      'No hay recordatorios para mostrar.';

  @override
  String get remindersNotFoundBody =>
      'Puede que se haya eliminado o que aún no esté sincronizado.';

  @override
  String get remindersBackToList => 'Volver a la lista';

  @override
  String get remindersDetailTitle => 'Detalle del recordatorio';

  @override
  String get remindersSummaryTitle => 'Resumen del recordatorio';

  @override
  String get remindersSummaryPet => 'Animal';

  @override
  String get remindersSummaryStatus => 'Estado';

  @override
  String get remindersSummaryWhen => 'Cuándo';

  @override
  String get remindersStatusToDo => 'Pendiente';

  @override
  String get remindersMarkToDo => 'Marcar como pendiente';

  @override
  String get remindersReopened => 'Vuelve a estar pendiente.';

  @override
  String get remindersReopenedRecordStays =>
      'Vuelve a estar pendiente. En el historial queda la entrada ya registrada.';

  @override
  String get remindersDeleteButton => 'Eliminar recordatorio';

  @override
  String get remindersCreateTitle => 'Crear recordatorio';

  @override
  String remindersCreateTitleForPet(String petName) {
    return 'Nuevo recordatorio para $petName';
  }

  @override
  String get settingsUnitSystemMetricLabel => 'Métrico';

  @override
  String get settingsUnitSystemUkLabel => 'Reino Unido';

  @override
  String get settingsUnitSystemUsLabel => 'EE. UU.';

  @override
  String get settingsUnitSystemMetricDescription => 'km, kg, °C, litros';

  @override
  String get settingsUnitSystemUkDescription => 'millas, libras, °C, litros';

  @override
  String get settingsUnitSystemUsDescription =>
      'millas, libras, °F, galones de EE. UU.';

  @override
  String settingsVolumeLiters(int liters) {
    return '$liters litros';
  }

  @override
  String get settingsTextSizeSmall => 'Pequeño';

  @override
  String get settingsTextSizeNormal => 'Normal';

  @override
  String get settingsTextSizeLarge => 'Grande';

  @override
  String get settingsTextSizeExtraLarge => 'Muy grande';

  @override
  String get settingsLocationPickerTitle => 'Elegir en el mapa';

  @override
  String get settingsLocationPickerHint =>
      'Mueve el mapa hasta el punto correcto.';

  @override
  String get mapCenterOnMe => 'Centrar en mi posición';

  @override
  String get settingsLocationPickerConfirm => 'Confirmar este punto';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsNumericDatePattern => 'dd/MM/yyyy';

  @override
  String get settingsGuestInitial => 'I';

  @override
  String get settingsGuestName => 'Invitado';

  @override
  String get settingsNoActiveSession => 'No hay una sesión activa';

  @override
  String get settingsSectionSubscription => 'Suscripción';

  @override
  String get settingsSubscriptionAndPayments => 'Suscripción y pagos';

  @override
  String settingsTrialExpiresOn(String date) {
    return 'Prueba · caduca el $date';
  }

  @override
  String get settingsSectionPushNotifications => 'Notificaciones';

  @override
  String get settingsNotificationsToggle => 'Notificaciones';

  @override
  String get settingsSectionLayout => 'Aspecto';

  @override
  String get settingsThemeTitle => 'Tema';

  @override
  String get settingsThemePhone => 'Como el teléfono';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsLayoutWeekStartTitle => 'Inicio de la semana';

  @override
  String get settingsLayoutChatTextSizeTitle => 'Tamaño del texto del chat';

  @override
  String get settingsLayoutChatTextSizePreview =>
      'Así se verán los mensajes del chat.';

  @override
  String get settingsLayoutUnitsTitle => 'Unidad de medida';

  @override
  String get settingsFestiveBackgrounds => 'Fondos de las fiestas';

  @override
  String get settingsSectionPhotosVideos => 'Fotos y vídeos';

  @override
  String get settingsGallerySaveTitle => 'Guardar fotos en la galería';

  @override
  String get settingsGallerySaveSubtitle =>
      'Copia fotos y vídeos en el álbum «Quokka».';

  @override
  String get settingsSectionLocation => 'Ubicación';

  @override
  String get settingsLocationIntro =>
      'Se usa para personalizar eventos y noticias de tu zona.';

  @override
  String get settingsLocationReferenceTitle => 'Ubicación de referencia';

  @override
  String get settingsLocationModeCurrent => 'Actual';

  @override
  String get settingsLocationModeHome => 'Residencia';

  @override
  String get settingsLocationCurrentTitle => 'Ubicación actual';

  @override
  String get settingsLocationDetecting => 'Detectando ubicación…';

  @override
  String get settingsLocationCurrentNotSet => 'Aún no configurada';

  @override
  String get settingsLocationRefresh => 'Actualizar';

  @override
  String get settingsLocationHomeTitle => 'Residencia habitual';

  @override
  String get settingsLocationHomeNotSet => 'No configurada';

  @override
  String get settingsLocationSet => 'Configurar';

  @override
  String get settingsLocationErrorPermissionDenied =>
      'Permiso de ubicación denegado. Actívalo en los ajustes del dispositivo para usar la ubicación actual.';

  @override
  String get settingsLocationErrorServiceDisabled =>
      'La ubicación está desactivada en este dispositivo.';

  @override
  String get settingsLocationErrorTimeout =>
      'No se pudo detectar la ubicación a tiempo. Inténtalo de nuevo.';

  @override
  String get settingsLocationErrorUnsupported =>
      'La ubicación no está disponible en este dispositivo o navegador.';

  @override
  String get settingsSectionPermissions => 'Permisos y consentimientos';

  @override
  String get settingsConsentsUnavailable => 'No disponibles por el momento';

  @override
  String get settingsConsentsTapToRetry => 'Toca para volver a intentarlo';

  @override
  String get settingsConsentTerms => 'Términos del servicio';

  @override
  String get settingsConsentPrivacy => 'Política de privacidad';

  @override
  String get settingsConsentMarketingEmail =>
      'Correos de marketing: novedades y consejos de Quokka';

  @override
  String get settingsConsentAnalytics => 'Análisis de uso';

  @override
  String settingsConsentAccepted(String version, String date) {
    return 'Aceptados $version el $date';
  }

  @override
  String get settingsConsentToConfirm => 'Pendiente de confirmar';

  @override
  String get settingsClinicalConsentSection => 'Historial clínico y asistente';

  @override
  String get settingsPrivacyPolicyFullTitle =>
      'Política de privacidad completa';

  @override
  String get settingsSectionSupport => 'Asistencia';

  @override
  String get settingsHelpCenterTitle => 'Centro de ayuda';

  @override
  String get settingsContactUs => 'Contáctanos';

  @override
  String get settingsContactUnavailable =>
      'El contacto de asistencia no está disponible en este momento. Inténtalo más tarde.';

  @override
  String settingsContactWriteTo(String email) {
    return 'Escribe a $email para cualquier consulta.';
  }

  @override
  String get settingsRateApp => 'Valora la app';

  @override
  String get settingsRateAppThanks => '¡Gracias por tu apoyo! ⭐';

  @override
  String get settingsSectionInfo => 'Información';

  @override
  String get settingsSourcesLicencesTitle => 'Fuentes y licencias';

  @override
  String get settingsDataSourcesTitle => 'Fuentes de datos';

  @override
  String get settingsDataSourcesSubtitle =>
      'De dónde procede la información de los lugares del radar';

  @override
  String get settingsAppVersion => 'Versión de la app';

  @override
  String get settingsSectionAccount => 'Cuenta';

  @override
  String get settingsLogout => 'Cerrar sesión';

  @override
  String get settingsLogoutConfirmBody =>
      '¿Quieres cerrar la sesión de esta cuenta?';

  @override
  String get settingsHomeCountryDefault => 'Italia';

  @override
  String get settingsHomeAddressNotFound =>
      'No se encuentra esta dirección. Comprueba los datos e inténtalo de nuevo.';

  @override
  String get settingsHomeAddressUnavailable =>
      'Ahora no se puede buscar. Inténtalo de nuevo en un rato.';

  @override
  String get settingsHomeAddressOrType => 'O escríbela, basta la ciudad:';

  @override
  String get settingsHomeAddressStreet => 'Dirección (opcional)';

  @override
  String get settingsHomeAddressPostalCode => 'Código postal (opcional)';

  @override
  String get settingsHomeAddressCity => 'Ciudad';

  @override
  String get settingsHomeAddressCityRequired => 'Introduce la ciudad';

  @override
  String get settingsHomeAddressCountry => 'País';

  @override
  String get settingsHomeAddressCountryRequired => 'Introduce el país';

  @override
  String get settingsHomeAddressSearching => 'Buscando…';

  @override
  String get notificationsCategoryReminders => 'Visitas y vacunas';

  @override
  String get notificationsCategoryMedicines => 'Horarios de medicación';

  @override
  String get notificationsCategoryBirthdays => 'Cumpleaños';

  @override
  String get notificationsChannelRemindersName => 'Recordatorios';

  @override
  String get notificationsChannelRemindersDescription =>
      'Visitas, vacunas y otros recordatorios';

  @override
  String get notificationsChannelMedicinesName => 'Medicamentos';

  @override
  String get notificationsChannelBirthdaysDescription =>
      'Cumpleaños de las mascotas';

  @override
  String notificationsReminderTodayBody(String petName, String time) {
    return '$petName · hoy a las $time';
  }

  @override
  String notificationsReminderTodayAllDayBody(String petName) {
    return '$petName · hoy';
  }

  @override
  String notificationsReminderTomorrowTitle(String title) {
    return 'Mañana: $title';
  }

  @override
  String notificationsReminderTomorrowBody(String petName, String time) {
    return '$petName · a las $time';
  }

  @override
  String notificationsReminderPostponedBody(String petName) {
    return '$petName · me pediste que te lo recordara ahora';
  }

  @override
  String notificationsMedicineTitle(String petName) {
    return 'Medicamento para $petName';
  }

  @override
  String notificationsMedicineDayBody(String title, int day, int total) {
    return '$title · día $day de $total';
  }

  @override
  String notificationsMedicineDoseBody(String title, String time) {
    return '$title · dosis de las $time';
  }

  @override
  String noticesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avisos por ver',
      one: '1 aviso por ver',
    );
    return '$_temp0';
  }

  @override
  String notificationsBirthdayTitle(String petName) {
    return '¡Feliz cumpleaños, $petName!';
  }

  @override
  String notificationsBirthdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hoy cumple $count años.',
      one: 'Hoy cumple 1 año.',
    );
    return '$_temp0';
  }

  @override
  String get notificationsBirthdayUpcomingTitle => 'Cumpleaños próximo';

  @override
  String notificationsBirthdayUpcomingBody(String petName) {
    return 'En una semana es el cumpleaños de $petName: piensa en un regalo.';
  }

  @override
  String walksPageTitle(String petName) {
    return 'Paseo con $petName';
  }

  @override
  String get walksStatusInProgress => 'Paseo en curso';

  @override
  String get walksStatusPaused => 'Paseo en pausa';

  @override
  String get walksStatDistance => 'Distancia';

  @override
  String get walksStatDuration => 'Duración';

  @override
  String get walksStatPhotos => 'Fotos';

  @override
  String walksStatPauses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pausas',
      one: 'Pausa',
    );
    return '$_temp0';
  }

  @override
  String get walksActionPause => 'Pausa';

  @override
  String get walksActionResume => 'Reanudar';

  @override
  String get walksActionFinish => 'Finalizar';

  @override
  String get walksActionSaving => 'Guardando…';

  @override
  String get walksActionStarting => 'Iniciando…';

  @override
  String get walksActionStart => 'Iniciar paseo';

  @override
  String get walksWaitingForGps => 'Esperando una señal GPS precisa…';

  @override
  String get walksCameraTooltip => 'Foto o vídeo';

  @override
  String get walksCaptureTakePhoto => 'Hacer foto';

  @override
  String get walksCaptureRecordVideo => 'Grabar vídeo';

  @override
  String walksCaptureVideoLimit(int seconds) {
    return 'Hasta $seconds segundos';
  }

  @override
  String get walksErrorOtherPetActive =>
      'Ya hay un paseo con otra mascota en curso. Termínalo antes de iniciar otro.';

  @override
  String get walksErrorLocationUnavailable =>
      'No puedo detectar tu ubicación, necesaria para registrar el recorrido. Comprueba los permisos e inténtalo de nuevo.';

  @override
  String get walksPhotoPinSemantics => 'Foto tomada durante el paseo';

  @override
  String walksPhotoCaption(String date) {
    return 'Paseo del $date';
  }

  @override
  String get walksMapUnavailable => 'Ruta no disponible';

  @override
  String get walksNoMoveTitle => 'Paseo sin desplazamiento';

  @override
  String get walksNoMoveBody =>
      'No se registró desplazamiento, por lo que el paseo no se guardó.';

  @override
  String get walksNoMoveAck => 'Entendido';

  @override
  String get walksFavoritePromptTitle => '¿Guardar como favorito?';

  @override
  String walksFavoritePromptBody(String distance) {
    return '¿Añadir este paseo ($distance) a tus favoritos ⭐?';
  }

  @override
  String get walksFavoriteNoThanks => 'No, gracias';

  @override
  String get walksFavoriteSave => 'Guardar ⭐';

  @override
  String get walksFavoriteEvictTitle => 'Ya tienes 5 favoritos';

  @override
  String get walksFavoriteEvictBody =>
      'Elige qué favorito eliminar para guardar el paseo recién terminado.';

  @override
  String get walksSheetOpen => 'Abrir paseo';

  @override
  String get walksSheetFinish => 'Finalizar paseo';

  @override
  String walksConfirmFinishTitle(String petName) {
    return '¿Terminar el paseo con $petName?';
  }

  @override
  String get walksConfirmFinishBody =>
      'Se guardará el recorrido registrado hasta ahora.';

  @override
  String get walksSavingSnackbar => 'Guardando paseo…';

  @override
  String walksNotifTitleWithPet(String petName) {
    return 'Paseo con $petName';
  }

  @override
  String walksNotifTitleWithPetPaused(String petName) {
    return 'Paseo con $petName · en pausa';
  }

  @override
  String get walksNotifTitleNoPetPaused => 'Paseo en curso · en pausa';

  @override
  String walksNotifRunningText(String distance) {
    return '$distance recorridos';
  }

  @override
  String get walksNotifFallbackPausedText =>
      'El seguimiento está en pausa. Reanúdalo en la app cuando quieras.';

  @override
  String get walksNotifFallbackRunningText =>
      'Quokka está registrando el recorrido del paseo.';

  @override
  String get walksNotifChannelName => 'Seguimiento del paseo';

  @override
  String get walksSyncFailed =>
      'Sincronización fallida: cambio guardado solo en este teléfono';

  @override
  String get walksFavoriteSaveFailed =>
      'No pude guardar el favorito. Inténtalo de nuevo.';

  @override
  String get walksFavoriteRemoveFailed =>
      'No pude quitar el favorito. Inténtalo de nuevo.';

  @override
  String get walksDeleteFailed =>
      'No pude eliminar el paseo. Inténtalo de nuevo.';

  @override
  String get walksHighlightLongest => 'Más largo';

  @override
  String get walksHighlightMostDurable => 'Mayor duración';

  @override
  String get walksHighlightFavorite => 'Favorito';

  @override
  String walksDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String walksDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get walksBadgeLabelFirstWalk => 'Primer paseo 🐾';

  @override
  String walksBadgeLabelDistance(String km) {
    return '$km km recorridos 🏃';
  }

  @override
  String walksBadgeLabelWalkCount(String count) {
    return '$count paseos 🎖️';
  }

  @override
  String get walksBadgeLabel30Min => '30 minutos en un paseo ⏱️';

  @override
  String get walksBadgeLabel1Hour => 'Una hora en un paseo ⏱️';

  @override
  String get walksBadgeLabelStreak => '7 días seguidos 🔥';

  @override
  String get walksBadgeLabelDawn => 'Paseo al amanecer 🌅';

  @override
  String get walksBadgeLabelNight => 'Paseo nocturno 🌙';

  @override
  String get walksBadgeEarnedBarrier => 'Insignia desbloqueada';

  @override
  String walksBadgeEarnedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¡Nuevas insignias desbloqueadas!',
      one: '¡Nueva insignia desbloqueada!',
    );
    return '$_temp0';
  }

  @override
  String get walksBadgeEarnedAction => '¡Genial!';

  @override
  String get walksBadgeGalleryTitle => 'Insignias';

  @override
  String get walksBadgeNameFirstWalk => 'Primer paseo';

  @override
  String get walksBadgeDescFirstWalk =>
      'Completa tu primer paseo con esta mascota.';

  @override
  String walksBadgeNameKm(String km) {
    return '$km km';
  }

  @override
  String walksBadgeDescKm(String km) {
    return 'Recorre $km km en total.';
  }

  @override
  String get walksBadgeName30Min => '30 minutos';

  @override
  String get walksBadgeDesc30Min => 'Haz un paseo de al menos 30 minutos.';

  @override
  String get walksBadgeName1Hour => 'Una hora';

  @override
  String get walksBadgeDesc1Hour => 'Haz un paseo de al menos una hora.';

  @override
  String get walksBadgeNameStreak => '7 días seguidos';

  @override
  String get walksBadgeDescStreak =>
      'Sal a pasear durante 7 días consecutivos.';

  @override
  String get walksBadgeNameDawn => 'Paseo al amanecer';

  @override
  String get walksBadgeDescDawn =>
      'Haz un paseo entre las 5 y las 7 de la mañana.';

  @override
  String get walksBadgeNameNight => 'Paseo nocturno';

  @override
  String get walksBadgeDescNight =>
      'Haz un paseo después de las 21 o antes de las 5.';

  @override
  String walksBadgeNameWalkCount(String count) {
    return '$count paseos';
  }

  @override
  String walksBadgeDescWalkCount(String count) {
    return 'Completa $count paseos en total.';
  }

  @override
  String get settingsAccountProfile => 'Tu perfil';

  @override
  String get settingsAccountChangeEmail => 'Cambiar correo';

  @override
  String get settingsAccountChangePassword => 'Cambiar contraseña';

  @override
  String get settingsAccountSupport => 'Asistencia';

  @override
  String get settingsAccountDelete => 'Eliminar cuenta';

  @override
  String get settingsAccountDeleteSubtitle =>
      'Borra tu cuenta y todos tus datos';

  @override
  String get settingsAccountExport => 'Descargar mis datos';

  @override
  String get settingsAccountExportSubtitle => 'Todos tus datos en un archivo';

  @override
  String get accountExportTitle => 'Descargar mis datos';

  @override
  String get accountExportIntro =>
      'Recibe un archivo con todos los datos de tu cuenta: perfil, animales, historial clínico, chats, recordatorios, paseos, consentimientos y anuncios. Incluye enlaces a tus archivos (fotos, adjuntos), válidos durante 15 minutos.';

  @override
  String get accountExportSensitive =>
      'El archivo puede contener datos sensibles tuyos y de tus animales: guárdalo con cuidado y no lo compartas.';

  @override
  String get accountExportButton => 'Descargar mis datos';

  @override
  String get accountExportWorking => 'Preparando tus datos…';

  @override
  String get accountExportDone => 'Archivo guardado.';

  @override
  String get accountExportRateLimited =>
      'Has pedido tus datos hace poco: inténtalo de nuevo en unos minutos';

  @override
  String get accountExportFailed =>
      'No hemos podido preparar tus datos. Inténtalo de nuevo en un momento.';

  @override
  String get accountExportSaveFailed =>
      'No hemos podido guardar el archivo. Inténtalo de nuevo.';

  @override
  String get accountExportSaveDialogTitle => 'Guardar tus datos';

  @override
  String get accountExportEstimating => 'Calculando el tamaño…';

  @override
  String accountExportReadyFiles(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos por descargar',
      one: '$count archivo por descargar',
    );
    return '$_temp0, unos $size';
  }

  @override
  String accountExportReadyUnknownSize(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos por descargar',
      one: '$count archivo por descargar',
    );
    return '$_temp0 (tamaño desconocido)';
  }

  @override
  String get accountExportReadyOnlyData =>
      'No hay fotos ni adjuntos: solo los datos.';

  @override
  String get accountExportZipButton => 'Crear el zip legible';

  @override
  String get accountExportJsonButton => 'Solo los datos (JSON)';

  @override
  String get accountExportCancel => 'Cancelar';

  @override
  String accountExportProgress(int done, int total) {
    return 'Descargando archivos: $done de $total';
  }

  @override
  String get accountExportPackaging => 'Preparando el zip…';

  @override
  String get accountExportCancelled =>
      'Operación cancelada. No se guardó ningún archivo.';

  @override
  String get accountExportTooBig =>
      'Demasiados archivos para un zip en este dispositivo: descarga solo los datos (JSON).';

  @override
  String accountExportZipDoneMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos no se pudieron descargar',
      one: '1 archivo no se pudo descargar',
    );
    return 'Zip guardado. $_temp0: la lista está en la página leggimi.html.';
  }

  @override
  String get accountExportReadmeTitle => 'Tus datos en Quokka';

  @override
  String get accountExportReadmeIntro =>
      'Esta página resume los datos de tu cuenta. Los datos completos, en el formato original, están en el archivo dati.json; las fotos y los adjuntos están en las carpetas foto y allegati.';

  @override
  String accountExportReadmeGeneratedOn(String date) {
    return 'Creado el $date';
  }

  @override
  String get accountExportReadmeSectionAccount => 'Cuenta';

  @override
  String get accountExportReadmeSectionPets => 'Animales';

  @override
  String get accountExportReadmePetSheet => 'Ficha';

  @override
  String get accountExportReadmeClinicalRecord => 'Historial clínico';

  @override
  String get accountExportReadmeConditions => 'Afecciones';

  @override
  String get accountExportReadmeWeights => 'Pesajes';

  @override
  String get accountExportReadmeReminders => 'Recordatorios';

  @override
  String get accountExportReadmeWalks => 'Paseos';

  @override
  String get accountExportReadmeMedia => 'Fotos y vídeos';

  @override
  String get accountExportReadmeChat => 'Conversaciones del chat';

  @override
  String get accountExportReadmeAttachments => 'Adjuntos';

  @override
  String get accountExportReadmeMarketplace => 'Mercadillo de segunda mano';

  @override
  String get accountExportReadmeConsents => 'Consentimientos';

  @override
  String get accountExportReadmeSubscription => 'Suscripción';

  @override
  String get accountExportReadmeLocation => 'Ubicación';

  @override
  String get accountExportReadmeOther => 'Otros datos';

  @override
  String get accountExportReadmeMissing => 'Archivos no descargados';

  @override
  String get accountExportReadmeMissingIntro =>
      'Estos archivos no se pudieron descargar (el enlace había caducado o la red no respondía). Vuelve a exportar para obtenerlos.';

  @override
  String get accountExportReadmeEmpty => 'Sin datos.';

  @override
  String get accountExportReadmeRoleUser => 'Tú';

  @override
  String get accountExportReadmeRoleAssistant => 'Asistente';

  @override
  String get accountExportReadmeYes => 'Sí';

  @override
  String get accountExportReadmeNo => 'No';

  @override
  String accountExportReadmeRoutePoints(int count) {
    return '$count puntos del recorrido';
  }

  @override
  String get accountExportFieldName => 'Nombre';

  @override
  String get accountExportFieldEmail => 'Correo electrónico';

  @override
  String get accountExportFieldSurname => 'Apellidos';

  @override
  String get accountExportFieldPhone => 'Teléfono';

  @override
  String get accountExportFieldLocale => 'Idioma';

  @override
  String get accountExportFieldSpecies => 'Especie';

  @override
  String get accountExportFieldBreed => 'Raza';

  @override
  String get accountExportFieldSex => 'Sexo';

  @override
  String get accountExportFieldBirthDate => 'Fecha de nacimiento';

  @override
  String get accountExportFieldAgeYears => 'Edad (años)';

  @override
  String get accountExportFieldWeight => 'Peso';

  @override
  String get accountExportFieldMicrochip => 'Microchip';

  @override
  String get accountExportFieldNotes => 'Notas';

  @override
  String get accountExportFieldTitle => 'Título';

  @override
  String get accountExportFieldSubtitle => 'Detalle';

  @override
  String get accountExportFieldDescription => 'Descripción';

  @override
  String get accountExportFieldStatus => 'Estado';

  @override
  String get accountExportFieldCreatedAt => 'Creado el';

  @override
  String get accountExportFieldUpdatedAt => 'Actualizado el';

  @override
  String get accountExportFieldLastSignIn => 'Último acceso';

  @override
  String get accountExportFieldStartedOn => 'Inicio';

  @override
  String get accountExportFieldEndedOn => 'Fin';

  @override
  String get accountExportFieldTherapy => 'Tratamiento';

  @override
  String get accountExportFieldMeasuredAt => 'Fecha del pesaje';

  @override
  String get accountExportFieldWeightKg => 'Peso (kg)';

  @override
  String get accountExportFieldBodyCondition => 'Condición corporal';

  @override
  String get accountExportFieldDueDate => 'Vencimiento';

  @override
  String get accountExportFieldDistance => 'Distancia (m)';

  @override
  String get accountExportFieldDuration => 'Duración (segundos)';

  @override
  String get accountExportFieldSteps => 'Pasos estimados';

  @override
  String get accountExportFieldFavorite => 'Favorito';

  @override
  String get accountExportFieldPrice => 'Precio';

  @override
  String get accountExportFieldCity => 'Lugar';

  @override
  String get accountExportFieldCategory => 'Categoría';

  @override
  String get accountExportFieldCondition => 'Estado';

  @override
  String get accountExportFieldPlan => 'Plan';

  @override
  String get accountExportFieldTrialEnds => 'Fin de la prueba';

  @override
  String get accountExportFieldFileName => 'Nombre del archivo';

  @override
  String get accountExportFieldContentType => 'Tipo de archivo';

  @override
  String get accountExportFieldAnalysis => 'Análisis';

  @override
  String get accountExportFieldMode => 'Modo';

  @override
  String get accountExportFieldHomeLabel => 'Residencia';

  @override
  String get accountExportFieldCurrentLabel => 'Ubicación actual';

  @override
  String get accountExportFieldReason => 'Motivo';

  @override
  String get accountExportFieldPetName => 'Animal';

  @override
  String accountSupportSubject(String version) {
    return 'Asistencia Quokka (versión $version)';
  }

  @override
  String accountSupportBody(String version) {
    return 'Escribe aquí tu mensaje:\n\n\n\n—\nVersión de la app: $version';
  }

  @override
  String get accountProfileTitle => 'Tu perfil';

  @override
  String get accountProfileFirstName => 'Nombre';

  @override
  String get accountProfileLastName => 'Apellidos';

  @override
  String get accountProfilePhone => 'Teléfono (opcional)';

  @override
  String get accountProfileFirstNameRequired => 'Introduce tu nombre.';

  @override
  String get accountProfileLastNameRequired => 'Introduce tus apellidos.';

  @override
  String get accountProfilePhoneInvalid => 'Número de teléfono no válido.';

  @override
  String get accountProfilePhotoAdd => 'Añadir foto';

  @override
  String get accountProfilePhotoChange => 'Cambiar foto';

  @override
  String get accountProfilePhotoRemove => 'Quitar foto';

  @override
  String get accountProfilePhotoFailed =>
      'No pude subir la foto. Inténtalo de nuevo.';

  @override
  String get accountProfileSaved => 'Perfil guardado.';

  @override
  String get accountProfileEmailLabel => 'Correo electrónico';

  @override
  String get accountProfileEmailChange => 'Cambiar';

  @override
  String get accountEmailTitle => 'Cambiar correo';

  @override
  String get accountEmailCurrent => 'Correo actual';

  @override
  String get accountEmailNew => 'Nuevo correo';

  @override
  String get accountEmailSame => 'Es tu correo actual.';

  @override
  String get accountEmailSubmit => 'Cambiar correo';

  @override
  String accountEmailApplied(String email) {
    return 'Correo actualizado: a partir de ahora inicias sesión con $email.';
  }

  @override
  String accountEmailConfirmationSent(String email) {
    return 'Te hemos enviado un enlace de confirmación a la nueva dirección ($email). Ábrelo para completar el cambio: hasta entonces seguirás iniciando sesión con el correo actual.';
  }

  @override
  String get accountPasswordTitle => 'Cambiar contraseña';

  @override
  String get accountPasswordCurrent => 'Contraseña actual';

  @override
  String get accountPasswordCurrentRequired =>
      'Introduce la contraseña actual.';

  @override
  String get accountPasswordCurrentWrong =>
      'La contraseña actual no es correcta.';

  @override
  String get accountPasswordNew => 'Nueva contraseña';

  @override
  String get accountPasswordRepeat => 'Repite la nueva contraseña';

  @override
  String get accountPasswordSameAsOld =>
      'La nueva contraseña debe ser distinta de la actual.';

  @override
  String get accountPasswordSubmit => 'Cambiar contraseña';

  @override
  String get accountPasswordChanged => 'Contraseña cambiada.';

  @override
  String get accountDeleteTitle => 'Eliminar cuenta';

  @override
  String get accountDeleteWarningTitle => 'Esta acción es definitiva';

  @override
  String get accountDeleteWarningBody =>
      'Se borrarán para siempre: los perfiles de tus animales, los chats con el asistente, los recordatorios, los paseos, las fotos y los vídeos, los informes y los documentos subidos, las mediciones, los consentimientos, la ubicación guardada y los anuncios que has publicado en el mercadillo. No podremos recuperarlos.';

  @override
  String get accountDeletePasswordLabel =>
      'Escribe tu contraseña para confirmar';

  @override
  String get accountDeletePasswordRequired => 'Introduce tu contraseña.';

  @override
  String get accountDeleteUnderstood =>
      'Lo entiendo: mi cuenta y todos mis datos se borrarán para siempre.';

  @override
  String get accountDeleteSubmit => 'Eliminar mi cuenta definitivamente';

  @override
  String get accountDeleteFailed =>
      'No pude eliminar la cuenta. Inténtalo de nuevo en unos instantes; si el problema continúa, escribe a asistencia.';

  @override
  String get accountDeleteDone => 'Tu cuenta se ha eliminado.';

  @override
  String get accountDeleteReauth =>
      'Por seguridad hace falta una confirmación reciente: vuelve a escribir la contraseña e inténtalo de nuevo.';

  @override
  String get petsValueSexUnknownShort => 'No lo sé';

  @override
  String get petsValueActivitySedentary => 'Sedentario';

  @override
  String get petsValueActivityNormal => 'Normal';

  @override
  String get petsValueActivityActive => 'Activo';

  @override
  String get petsFormSterilized => 'Esterilizado / castrado';

  @override
  String get petsFormMicrochipLabel => 'N.º de microchip';

  @override
  String get petsFormMicrochipHint => '15 dígitos';

  @override
  String get petsFormMicrochipInvalid => 'El microchip tiene 15 dígitos.';

  @override
  String get petsFormCoatColorLabel => 'Color del pelaje';

  @override
  String get petsFormCoatColorHint => 'Ej. negro, marrón';

  @override
  String get petsFormColorLabel => 'Color';

  @override
  String get petsFormColorHint => 'Ej. verde, amarillo';

  @override
  String get petsFormBodyConditionLabel => 'Condición corporal';

  @override
  String get petsFormActivityLabel => 'Actividad';

  @override
  String get petsFormDogSizeLabelShort => 'Tamaño';

  @override
  String get petsWizardNext => 'Siguiente';

  @override
  String get petsWizardConfirm => 'Confirmar';

  @override
  String get petsWizardBack => 'Atrás';

  @override
  String petsWizardStepSemantics(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get petsWizardStep1Title => '¿Qué animal es?';

  @override
  String get petsWizardStep2Title => '¿Cómo se llama?';

  @override
  String get petsWizardStep3Title => 'Información general';

  @override
  String get petsWizardStep4Title => 'Información final';

  @override
  String get petsWizardPureBred => 'De raza';

  @override
  String get petsWizardMixedBreed => 'Mestizo';

  @override
  String get petsWizardDoneTitle => '¡Perfil creado!';

  @override
  String petsWizardDoneMessage(String name) {
    return 'Enhorabuena, $name se ha añadido a tus animales.';
  }

  @override
  String get petsWizardAddAnother => 'Añadir otro animal';

  @override
  String get petsWizardFinish => 'Finalizar';

  @override
  String get petsDataTitle => 'Datos del animal';

  @override
  String get petsDataSectionIdentity => 'Identificación';

  @override
  String get petsDataSectionPhysical => 'Características físicas';

  @override
  String get petsDataSectionDocuments => 'Documentos';

  @override
  String get petsDataNotProvided => 'No indicado';

  @override
  String get petsDataMicrochipMissing => 'Falta';

  @override
  String get petsDataMicrochipMissingDogHint =>
      'En los perros el microchip es obligatorio.';

  @override
  String get petsDataAddMicrochip => 'Añadir microchip';

  @override
  String get petsDataWeightLabel => 'Peso';

  @override
  String get petsDetailTabMonitoring => 'Seguimiento';

  @override
  String get monitoringBcsGuideTitle => 'Valora la condición corporal';

  @override
  String monitoringBcsGuideIntro(String petName) {
    return 'Elige la descripción que más se parezca a $petName.';
  }

  @override
  String get monitoringBcsStepTouch => 'Toca las costillas';

  @override
  String get monitoringBcsStepAbove => 'Mira desde arriba';

  @override
  String get monitoringBcsStepSide => 'Mira de lado';

  @override
  String get monitoringBcsViewAbove => 'Desde arriba';

  @override
  String get monitoringBcsViewSide => 'De lado';

  @override
  String get monitoringBcsRowTouch => 'Al tacto';

  @override
  String get monitoringBcsRowAbove => 'Desde arriba';

  @override
  String get monitoringBcsRowSide => 'De lado';

  @override
  String monitoringBcsGuideScale(String range, String max) {
    return 'En la escala de la fuente: $range de $max';
  }

  @override
  String monitoringBcsGuideChoose(String level) {
    return 'Elegir: $level';
  }

  @override
  String get monitoringBcsGuideClear => 'Quitar la valoración';

  @override
  String get monitoringBcsGuideDisclaimer =>
      'Es una indicación orientativa que no sustituye la consulta con el veterinario. Las ilustraciones son esquemáticas y originales de Quokka.';

  @override
  String monitoringBcsGuideSource(String source) {
    return 'Fuente: $source';
  }

  @override
  String get monitoringBcsGuideTipFurry =>
      'En perros y gatos de pelo largo o denso la vista engaña: toca siempre las costillas. Por ejemplo, un perro peludo puede parecer rellenito aunque debajo esté delgado, mientras que un cachorro o un perro muy musculoso puede parecer «demasiado en forma» y tener un peso correcto.';

  @override
  String get monitoringBcsGuideTipRabbit =>
      'En los conejos el pelo esconde los huesos: toca siempre el lomo, las costillas y la cadera; la vista sola no basta. Un pelaje denso puede hacer que un conejo normal parezca gordo, o que uno delgado parezca normal.';

  @override
  String get monitoringBcsGuideAdviceTitle => 'Consejos';

  @override
  String monitoringBcsGuideAdvice1(String petName) {
    return 'Pesa a $petName cada 2-4 semanas y anota el peso: los cambios lentos se notan más en los números que a simple vista.';
  }

  @override
  String get monitoringBcsGuideAdvice2 =>
      'Valora siempre de la misma manera: mismo lugar, animal de pie y tranquilo, los mismos tres pasos (tacto, vista desde arriba, vista de lado).';

  @override
  String get monitoringBcsGuideAdvice3 =>
      'Si tienes dudas, pregunta al veterinario: la condición corporal se aprende mejor con alguien que te enseñe cómo tocar.';

  @override
  String get monitoringBcsGuideCaveatRabbit =>
      'En los conejos esta escala es menos fiable: dos personas pueden dar puntuaciones distintas al mismo conejo. Si tienes dudas, pregunta al veterinario.';

  @override
  String get monitoringBcsSourceDog =>
      'criterios de la escala de 9 puntos del WSAVA Global Nutrition Committee para perros (Laflamme, 1997), resumidos con palabras nuestras y reducidos a 5 niveles por Quokka. No es material oficial de la WSAVA.';

  @override
  String get monitoringBcsSourceCat =>
      'criterios de la escala de 9 puntos del WSAVA Global Nutrition Committee para gatos (Laflamme, 1997; validada por Bjornvad y colaboradores, 2011), resumidos con palabras nuestras y reducidos a 5 niveles por Quokka. No es material oficial de la WSAVA.';

  @override
  String get monitoringBcsSourceRabbit =>
      'Rabbit Size-O-Meter de 5 niveles de la PFMA (Pet Food Manufacturers\' Association), resumido con palabras nuestras. La fiabilidad entre evaluadores es limitada (Halck y colaboradores, Veterinary Record, 2025).';

  @override
  String get monitoringBcsNotAssessed => 'Sin valorar';

  @override
  String get monitoringBcsAssess => 'Valora la condición corporal';

  @override
  String get monitoringBcsReassess => 'Vuelve a valorar la condición corporal';

  @override
  String get monitoringBcsGuideDog1Touch =>
      'Las costillas, la columna y los huesos de la pelvis se notan enseguida bajo la piel: casi no hay grasa y los músculos parecen reducidos. Un ejemplo: es como tocar los nudillos de una mano cerrada en puño, donde el hueso está justo bajo la piel y no hay nada en medio.';

  @override
  String get monitoringBcsGuideDog1Above =>
      'Cintura muy estrecha y hundida tras las costillas; los huesos de la cadera y del lomo sobresalen. Visto desde arriba, el cuerpo recuerda a un reloj de arena muy delgado.';

  @override
  String get monitoringBcsGuideDog1Side =>
      'Abdomen muy metido hacia dentro; el perfil sube con decisión hacia las patas traseras. Las costillas pueden verse incluso de lejos, sobre todo en perros de pelo corto.';

  @override
  String get monitoringBcsGuideDog2Touch =>
      'Las costillas se notan sin presionar, con muy poca grasa encima, y a veces se ven. Un ejemplo: al pasar la mano por el costado notas cada costilla como un escalón distinto, sin la capa blanda que tiene un perro en forma.';

  @override
  String get monitoringBcsGuideDog2Above =>
      'Cintura bien marcada tras las costillas; los huesos de la pelvis empiezan a notarse. Para encontrarla, mira al perro de pie desde arriba: el cuerpo se estrecha de forma evidente después de la última costilla.';

  @override
  String get monitoringBcsGuideDog2Side =>
      'Abdomen claramente metido hacia dentro. En cachorros en crecimiento y en perros muy atléticos esto puede ser normal: compáralo con lo que notas al tacto en las costillas.';

  @override
  String get monitoringBcsGuideDog3Touch =>
      'Las costillas se notan bien bajo una fina capa de grasa, sin necesidad de presionar. Un ejemplo: es como tocar el dorso de la mano abierta y estirada, donde notas los tendones bajo la piel pero no el hueso afilado.';

  @override
  String get monitoringBcsGuideDog3Above =>
      'Se ve una cintura tras las costillas. Para encontrarla, mira al perro de pie desde arriba: entre el tórax y la pelvis el cuerpo se estrecha ligeramente, sin sobresalir a los lados.';

  @override
  String get monitoringBcsGuideDog3Side =>
      'El vientre sube suavemente desde el pecho hacia las patas traseras. En perros de pelo largo o denso, la silueta se percibe mejor pasando las manos por el cuerpo que mirando.';

  @override
  String get monitoringBcsGuideDog4Touch =>
      'Las costillas se notan con algo de esfuerzo: la capa de grasa es más gruesa, sobre todo en el lomo cerca de la cola. Un ejemplo: es como tocar el dorso de la mano cuando los dedos están cerrados en un puño suave, con más carne sobre los huesos.';

  @override
  String get monitoringBcsGuideDog4Above =>
      'La cintura apenas se intuye o ya no se ve. Desde arriba el cuerpo parece casi rectangular, sin el estrechamiento tras las costillas.';

  @override
  String get monitoringBcsGuideDog4Side =>
      'El abdomen apenas se mete hacia dentro. Cuidado: no confundas el pelo denso con la grasa; toca siempre las costillas antes de decidir.';

  @override
  String get monitoringBcsGuideDog5Touch =>
      'Las costillas no se notan, o solo presionando fuerte, bajo una gruesa capa de grasa que se acumula en el lomo y en la base de la cola. Un ejemplo: es como buscar los huesos en la palma de la mano, donde bajo la piel solo hay una almohadilla blanda y gruesa.';

  @override
  String get monitoringBcsGuideDog5Above =>
      'Sin cintura: el cuerpo es ancho y redondeado, y la barriga puede parecer hinchada. Desde arriba el perro parece más ancho en los costados que en el tórax.';

  @override
  String get monitoringBcsGuideDog5Side =>
      'El abdomen no se mete hacia dentro: la barriga es redonda o cuelga hacia abajo. Un perro así se cansa pronto y le cuesta moverse: háblalo con el veterinario.';

  @override
  String get monitoringBcsGuideCat1Touch =>
      'Las costillas y las vértebras del lomo se notan sin ninguna capa de grasa; en los gatos de pelo corto las costillas se ven. Un ejemplo: es como tocar los nudillos de una mano cerrada en puño, con los huesos justo bajo la piel.';

  @override
  String get monitoringBcsGuideCat1Above =>
      'Cintura muy estrecha tras las costillas. Visto desde arriba, el cuerpo es delgado como un reloj de arena muy estrecho.';

  @override
  String get monitoringBcsGuideCat1Side =>
      'Abdomen muy metido hacia dentro, sin ninguna almohadilla de grasa bajo el vientre. También los músculos a los lados de la columna parecen reducidos.';

  @override
  String get monitoringBcsGuideCat2Touch =>
      'Las costillas se notan fácilmente con muy poca grasa y se aprecian las vértebras del lomo. Un ejemplo: al pasar la mano por el costado notas cada costilla por separado, sin el velo blando que tiene un gato en forma.';

  @override
  String get monitoringBcsGuideCat2Above =>
      'Cintura bien visible tras las costillas. Míralo desde arriba mientras está de pie: el cuerpo se estrecha de forma evidente después de la caja torácica.';

  @override
  String get monitoringBcsGuideCat2Side =>
      'Abdomen algo metido hacia dentro, con poca o ninguna almohadilla de grasa. En los gatos mayores la delgadez puede esconder un problema de salud: si es reciente, pregunta al veterinario.';

  @override
  String get monitoringBcsGuideCat3Touch =>
      'Las costillas se notan con un velo de grasa encima. Un ejemplo: es como tocar el dorso de la mano abierta y estirada, donde notas los tendones bajo la piel pero no el hueso afilado.';

  @override
  String get monitoringBcsGuideCat3Above =>
      'Cuerpo bien proporcionado, con una cintura visible tras las costillas. Desde arriba el gato tiene un ligero reloj de arena, sin sobresalir a los lados.';

  @override
  String get monitoringBcsGuideCat3Side =>
      'El perfil del vientre es suave, con una almohadilla de grasa apenas insinuada. En los gatos de pelo largo la silueta se percibe mejor con las manos que con los ojos.';

  @override
  String get monitoringBcsGuideCat4Touch =>
      'Las costillas son más difíciles de notar: hay que presionar un poco, porque hay más grasa. Un ejemplo: es como tocar el dorso de la mano cuando los dedos están cerrados en un puño suave, con más carne sobre los huesos.';

  @override
  String get monitoringBcsGuideCat4Above =>
      'La cintura se ve poco o no se ve. Desde arriba el cuerpo parece casi rectangular, sin el estrechamiento tras las costillas.';

  @override
  String get monitoringBcsGuideCat4Side =>
      'Barriga redondeada, con una almohadilla de grasa moderada bajo el vientre. Al caminar la almohadilla se balancea ligeramente: en los gatos en forma apenas se insinúa.';

  @override
  String get monitoringBcsGuideCat5Touch =>
      'Las costillas no se notan bajo una gruesa capa de grasa, que se acumula también en el lomo y, en los casos extremos, en la cara y las patas. Un ejemplo: es como buscar los huesos en la palma de la mano, donde solo hay una almohadilla blanda.';

  @override
  String get monitoringBcsGuideCat5Above =>
      'Sin cintura: el cuerpo es ancho. Desde arriba parece más ancho en los costados que en el tórax.';

  @override
  String get monitoringBcsGuideCat5Side =>
      'Barriga redonda o colgante, con una almohadilla de grasa evidente. El gato tiene dificultad para asearse el pelo del lomo y de la parte trasera: háblalo con el veterinario.';

  @override
  String get monitoringBcsGuideRabbit1Touch =>
      'La columna, las costillas y los huesos de la cadera sobresalen y son afilados bajo la piel: no hay grasa y los músculos están reducidos. Un ejemplo: es como tocar los nudillos de una mano cerrada en puño, con el hueso justo bajo la piel.';

  @override
  String get monitoringBcsGuideRabbit1Above =>
      'Lomo y costados hundidos, se notan los huesos de la cadera. Desde arriba el cuerpo parece estrecho y anguloso.';

  @override
  String get monitoringBcsGuideRabbit1Side =>
      'Los cuartos traseros (la grupa) están hundidos, se curvan hacia dentro. Un conejo tan delgado debe verlo pronto el veterinario.';

  @override
  String get monitoringBcsGuideRabbit2Touch =>
      'Las costillas, la columna y la cadera se notan fácilmente, con poca grasa encima. Un ejemplo: al pasar la mano por el lomo notas las vértebras como una fila de pequeños relieves bien distintos.';

  @override
  String get monitoringBcsGuideRabbit2Above =>
      'Costados delgados, con la columna poco cubierta. Desde arriba el cuerpo es más estrecho de lo que esperarías.';

  @override
  String get monitoringBcsGuideRabbit2Side =>
      'Los cuartos traseros son planos. En los conejos de pelo largo el pelo esconde la delgadez: toca siempre el lomo y la cadera.';

  @override
  String get monitoringBcsGuideRabbit3Touch =>
      'Las costillas y la columna se notan con facilidad pero tienen contornos suaves y redondeados, no afilados. Un ejemplo: es como tocar el dorso de la mano abierta y estirada, donde notas los huesos bajo una piel blanda.';

  @override
  String get monitoringBcsGuideRabbit3Above =>
      'Cuerpo bien proporcionado, sin abultamientos en los costados. Desde arriba la silueta es uniforme, del cuello a la cola.';

  @override
  String get monitoringBcsGuideRabbit3Side =>
      'Los cuartos traseros son planos y la barriga no sobresale. El lomo forma una curva regular y no parece ni hundido ni hinchado.';

  @override
  String get monitoringBcsGuideRabbit4Touch =>
      'Para notar las costillas, la columna y la cadera hay que presionar: hay capas de grasa. Un ejemplo: es como tocar el dorso de la mano cuando los dedos están cerrados en un puño suave, con más carne sobre los huesos.';

  @override
  String get monitoringBcsGuideRabbit4Above =>
      'Costados llenos y redondeados. Desde arriba el cuerpo parece más ancho de lo que esperarías.';

  @override
  String get monitoringBcsGuideRabbit4Side =>
      'Los cuartos traseros son redondeados. A menudo se nota también un ligero abultamiento bajo la barbilla (la papada), sobre todo en las hembras.';

  @override
  String get monitoringBcsGuideRabbit5Touch =>
      'La columna y la cadera apenas se notan y las costillas no se notan nada, bajo una gruesa capa de grasa. Un ejemplo: es como buscar los huesos en la palma de la mano, donde solo hay una almohadilla blanda.';

  @override
  String get monitoringBcsGuideRabbit5Above =>
      'Cuerpo ancho y lleno, con los cuartos traseros que sobresalen. Desde arriba la silueta es muy redondeada.';

  @override
  String get monitoringBcsGuideRabbit5Side =>
      'La barriga cuelga y forma una almohadilla de grasa bajo el vientre. Un conejo con tanto peso tiene dificultad para limpiarse y puede tener problemas de piel bajo la cola: pregunta al veterinario.';

  @override
  String get monitoringAddMeasurement => 'Nueva medición';

  @override
  String get monitoringCurrentWeight => 'Peso actual';

  @override
  String monitoringMeasuredOn(String date) {
    return 'Medido el $date';
  }

  @override
  String monitoringChangeSince(String change, String date) {
    return '$change desde el $date';
  }

  @override
  String get monitoringEmptyTitle => 'Aún no hay mediciones';

  @override
  String monitoringEmptyBody(String petName) {
    return 'Registra el primer peso de $petName.';
  }

  @override
  String get monitoringBcsTitle => 'Condición corporal';

  @override
  String monitoringBcsAsOf(String date) {
    return 'Desde la medición del $date';
  }

  @override
  String get monitoringBcsVeryThin => 'Muy delgado';

  @override
  String get monitoringBcsThin => 'Delgado';

  @override
  String get monitoringBcsNormal => 'Normal';

  @override
  String get monitoringBcsSlightlyOverweight => 'Ligero sobrepeso';

  @override
  String get monitoringBcsOverweight => 'Sobrepeso';

  @override
  String get monitoringChartTitleWeight => 'Evolución del peso';

  @override
  String get monitoringChartTitleGrowth => 'Curva de crecimiento';

  @override
  String monitoringChartGrowthHint(String petName) {
    return 'El peso de $petName según la edad, sin curvas de referencia: solo sus mediciones.';
  }

  @override
  String get monitoringChartSinglePoint =>
      'Hace falta otra medición para el gráfico.';

  @override
  String monitoringChartGrowthHintReference(String petName) {
    return 'El peso de $petName según la edad, comparado con el área de referencia.';
  }

  @override
  String get monitoringGrowthLegend =>
      'Área oscura: del percentil 25 al 75 (la mitad central). Área clara: del 3 al 97. Línea discontinua: mediana.';

  @override
  String monitoringGrowthSourcePuppy(String sizeLabel) {
    return 'Referencia: perros sanos con peso adulto $sizeLabel. Derivado de datos CC BY 4.0 de Salt C. et al., PLOS ONE 2017; no son las curvas oficiales de WALTHAM.';
  }

  @override
  String get monitoringGrowthSourceKitten =>
      'Referencia: gatitos domésticos de pelo corto no esterilizados (EE. UU.). Derivado de datos CC BY 3.0 de Salt C. et al., PLOS ONE 2022; no son las curvas oficiales de WALTHAM.';

  @override
  String monitoringGrowthDisclaimer(String petName) {
    return 'Es una referencia, no un diagnóstico: cada animal crece a su ritmo. Si el peso de $petName sale a menudo del área o cambia de repente, consúltalo con el veterinario.';
  }

  @override
  String monitoringGrowthExpectedAdult(String range) {
    return 'Peso adulto esperado: $range';
  }

  @override
  String get monitoringGrowthChange => 'Cambiar';

  @override
  String monitoringGrowthPromptBody(String petName) {
    return 'Elige el peso adulto de $petName para la comparación.';
  }

  @override
  String get monitoringGrowthPromptButton => 'Elige el peso adulto';

  @override
  String get monitoringGrowthNoReferenceHeavy =>
      'Para los perros de más de 40 kg no hay curvas de referencia fiables: las razas muy grandes crecen de formas muy distintas.';

  @override
  String monitoringGrowthSheetTitle(String petName) {
    return 'Peso adulto esperado de $petName';
  }

  @override
  String monitoringGrowthClassUnder(String max) {
    return 'Menos de $max';
  }

  @override
  String monitoringGrowthClassBetween(String min, String max) {
    return 'De $min a $max';
  }

  @override
  String monitoringGrowthClassOver(String min) {
    return 'Más de $min';
  }

  @override
  String get monitoringGrowthClassUnknown => 'No lo sé: sin área de referencia';

  @override
  String get monitoringAxisAgeMonths => 'Edad (meses)';

  @override
  String monitoringAxisWeight(String unit) {
    return 'Peso ($unit)';
  }

  @override
  String monitoringTooltipAge(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months meses',
      one: '1 mes',
    );
    return '$_temp0';
  }

  @override
  String get monitoringHistoryTitle => 'Historial';

  @override
  String get monitoringDeleteTitle => '¿Eliminar la medición?';

  @override
  String monitoringDeleteMessage(String date) {
    return 'El peso del $date se quitará del historial.';
  }

  @override
  String get monitoringSheetTitleNew => 'Nueva medición';

  @override
  String get monitoringSheetTitleEdit => 'Editar medición';

  @override
  String get monitoringFieldDate => 'Fecha';

  @override
  String get monitoringFieldWeightKg => 'Peso (kg)';

  @override
  String get monitoringFieldWeightLb => 'Peso (lb)';

  @override
  String get monitoringFieldWeightG => 'Peso (g)';

  @override
  String get monitoringFieldWeightOz => 'Peso (oz)';

  @override
  String get monitoringFieldWeightHintKg => 'Ej. 10,5';

  @override
  String get monitoringFieldWeightHintLb => 'Ej. 22,5';

  @override
  String get monitoringFieldNote => 'Nota (opcional)';

  @override
  String get monitoringErrorWeight =>
      'Introduce un peso válido, mayor que cero.';

  @override
  String monitoringErrorWeightMax(String weight) {
    return 'El peso máximo es $weight: revisa la cifra.';
  }

  @override
  String monitoringWeightJump(String weight, String last) {
    return 'Has escrito $weight; el último peso era $last. ¿Es correcto?';
  }

  @override
  String get monitoringErrorDateFuture =>
      'La fecha no puede estar en el futuro.';

  @override
  String monitoringErrorDateBirth(String petName) {
    return 'La fecha es anterior al nacimiento de $petName.';
  }

  @override
  String get monitoringSaveFailed =>
      'No pude guardar la medición: inténtalo de nuevo.';

  @override
  String get monitoringDeleteFailed =>
      'No pude eliminar la medición: inténtalo de nuevo.';

  @override
  String get monitoringActivityTitle => 'Actividad';

  @override
  String get monitoringActivityDistance => 'Distancia';

  @override
  String get monitoringActivityTime => 'Tiempo';

  @override
  String get monitoringActivityStatWalks => 'Paseos';

  @override
  String monitoringActivityEmpty(String petName) {
    return 'No hay paseos de $petName en los últimos 3 meses.';
  }

  @override
  String monitoringActivityWeekOf(String date) {
    return 'Semana del $date';
  }

  @override
  String monitoringActivityWalkCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paseos',
      one: '1 paseo',
    );
    return '$_temp0';
  }

  @override
  String get medCatVisit => 'Visitas';

  @override
  String get medCatExam => 'Pruebas';

  @override
  String get medCatVaccine => 'Vacunas';

  @override
  String get medCatTherapy => 'Tratamientos';

  @override
  String get medCatDocument => 'Documentos';

  @override
  String get medCatCondition => 'Patologías';

  @override
  String get medCatVisitOne => 'Visita';

  @override
  String get medCatExamOne => 'Prueba';

  @override
  String get medCatVaccineOne => 'Vacuna';

  @override
  String get medCatTherapyOne => 'Tratamiento';

  @override
  String get medCatDocumentOne => 'Documento';

  @override
  String medCatCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrados',
      one: '1 registrado',
    );
    return '$_temp0';
  }

  @override
  String get medSubCheckup => 'Visita de control';

  @override
  String get medSubSpecialist => 'Visita con especialista';

  @override
  String get medSubFirstVisit => 'Primera visita';

  @override
  String get medSubEmergency => 'Urgencia';

  @override
  String get medSubPostSurgery => 'Control posoperatorio';

  @override
  String get medSubBlood => 'Análisis de sangre';

  @override
  String get medSubUrine => 'Análisis de orina';

  @override
  String get medSubStool => 'Análisis de heces';

  @override
  String get medSubXray => 'Radiografía';

  @override
  String get medSubUltrasound => 'Ecografía';

  @override
  String get medSubAntiparasitic => 'Antiparasitario';

  @override
  String get medSubMedication => 'Medicamento';

  @override
  String get medSubOther => 'Otro';

  @override
  String get medAddTitle => '¿Qué quieres añadir?';

  @override
  String get medAddAction => 'Añadir';

  @override
  String get medCatConditionOne => 'Patología';

  @override
  String get medHistoryTitle => 'Historial';

  @override
  String get medHistoryEmpty => 'Ningún evento registrado';

  @override
  String get medHistoryPrevMonth => 'Mes anterior';

  @override
  String get medHistoryNextMonth => 'Mes siguiente';

  @override
  String medHistoryDayTitle(String date) {
    return 'Eventos del $date';
  }

  @override
  String get medHistoryDayEmpty => 'Ningún evento este día';

  @override
  String medHistoryDayA11y(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      one: '1 evento',
      zero: 'ningún evento',
    );
    return '$date: $_temp0';
  }

  @override
  String get medHistorySend => 'Enviar historial';

  @override
  String get medHistorySendAll => 'Todo el historial (PDF)';

  @override
  String petsConsentShort(String name) {
    return 'Con «Activar» el asistente podrá leer el historial clínico de $name: entradas con título, fecha, descripción y texto de los documentos, enfermedades en curso, notas y recordatorios (terapias incluidas). Lo que lee va a nuestros proveedores de inteligencia artificial, empresas estadounidenses que tratan los datos en Estados Unidos, fuera de la Unión Europea, después de que hayamos quitado los datos personales que reconocemos (no todos). Lo usamos solo para responderte y para el resumen destinado al veterinario. Puedes desactivarlo cuando quieras con un toque, aquí o en Ajustes: se aplica a las solicitudes posteriores.';
  }

  @override
  String get petsConsentProposalActivate => 'Activar';

  @override
  String get marketplaceRulesTitle => 'Reglas del mercadillo';

  @override
  String get marketplaceRulesAccept =>
      'He leído y acepto las reglas del mercadillo';

  @override
  String get noticeMarketplace =>
      'El mercadillo de segunda mano es solo para mayores de edad y pone en contacto a dos particulares: Quokka no es parte de la compraventa, no verifica anuncios ni personas y no responde de ellos. Las conversaciones son privadas: nuestro equipo solo las lee si una de las dos personas las denuncia.';

  @override
  String get noticeRules => 'Reglas';

  @override
  String get noticeUnderstood => 'Entendido';

  @override
  String get noticePolicy => 'Política de privacidad';

  @override
  String get noticeRecordDocument =>
      'El documento se queda en tu cuenta. El asistente solo lo lee si has activado la lectura del historial clínico de este animal.';

  @override
  String get noticeFirstWalk =>
      'El recorrido se queda en tu cuenta. Guardamos el trazado GPS solo de los últimos 3 paseos de cada animal, de los que marques como favoritos (como máximo 5) y del más largo; de los demás quedan la distancia, la duración y los pasos.';

  @override
  String get consentChoicesTitle => '¿Qué quieres activar?';

  @override
  String get consentChoicesSubtitle =>
      'Son decisiones tuyas: puedes cambiarlas cuando quieras en Ajustes → Permisos y consentimientos. Quokka funciona también sin ellas.';

  @override
  String get consentChoicesSave => 'Guardar mis elecciones';

  @override
  String get consentChoicesNotNow => 'Ahora no';

  @override
  String get medHistorySendAllDocs =>
      'Historial y todos los documentos (un solo PDF)';

  @override
  String medHistoryDocsSeparate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documentos no cabían en el PDF y se adjuntan',
      one: '1 documento no cabía en el PDF y se adjunta',
    );
    return '$_temp0 aparte.';
  }

  @override
  String get medHistorySendFiles => 'Archivos individuales';

  @override
  String get medHistoryPreparing => 'Preparando el PDF…';

  @override
  String get medHistoryExportFailed =>
      'No pude preparar el PDF. Inténtalo de nuevo.';

  @override
  String get medHistoryConditionsMissing =>
      'No pude leer las patologías: no aparecen en el PDF.';

  @override
  String get medHistoryAddPast => 'Añadir un evento pasado';

  @override
  String medHistoryAddOnDay(String date) {
    return 'Añadir un evento el $date';
  }

  @override
  String get medHistoryAddWhen => '¿Cuándo ocurrió?';

  @override
  String get medFieldTherapyEnd => 'Último día, si ha terminado (opcional)';

  @override
  String medTherapyUntil(String date) {
    return 'Hasta el $date';
  }

  @override
  String get medTherapyEndBefore => 'Es anterior al inicio';

  @override
  String get medPeriodTitle => '¿Qué periodo?';

  @override
  String get medPeriodAll => 'Todo el historial';

  @override
  String get medPeriodLastYear => 'Últimos 12 meses';

  @override
  String medPeriodThisYear(String year) {
    return 'Este año ($year)';
  }

  @override
  String get medPeriodPick => 'Elige las fechas';

  @override
  String get medPdfPeriod => 'Periodo';

  @override
  String medPdfPeriodFromTo(String from, String to) {
    return '$from – $to';
  }

  @override
  String get medPdfMadeWith => 'Preparado con Quokka';

  @override
  String get medPdfAbout =>
      'La app que te ayuda a entender a tu animal y a cuidarlo cada día: informes, vacunas, recordatorios y peso en un solo lugar.';

  @override
  String get medPdfScan => 'Escanea el código o entra en quokkapet.net';

  @override
  String get medPdfOwnerData =>
      'Los datos de este documento los introduce el propietario del animal: Quokka no los verifica.';

  @override
  String medPdfTitle(String petName) {
    return 'Historial clínico de $petName';
  }

  @override
  String get medPdfSpeciesBreed => 'Especie y raza';

  @override
  String get medPdfBirthDate => 'Fecha de nacimiento';

  @override
  String get medPdfExportDate => 'Fecha de exportación';

  @override
  String get medPdfColDate => 'Fecha';

  @override
  String get medPdfColCategory => 'Categoría';

  @override
  String get medPdfColTitle => 'Título';

  @override
  String get medPdfColNotes => 'Notas';

  @override
  String get medPdfNoDate => 'Sin fecha';

  @override
  String get medPdfEmpty => 'Ningún evento registrado.';

  @override
  String medPdfPage(int page, int pages) {
    return 'Página $page de $pages';
  }

  @override
  String get medPdfConditionOngoing => 'En curso';

  @override
  String get medPdfConditionResolved => 'Resuelta';

  @override
  String medPdfConditionResolvedOn(String date) {
    return 'Resuelta el $date';
  }

  @override
  String medPdfConditionTherapy(String therapy) {
    return 'Tratamiento: $therapy';
  }

  @override
  String get medNewVisit => 'Nueva visita';

  @override
  String get medNewExam => 'Nueva prueba';

  @override
  String get medNewVaccine => 'Nueva vacuna';

  @override
  String get medNewTherapy => 'Nuevo tratamiento';

  @override
  String get medNewDocument => 'Nuevo documento';

  @override
  String get medNewCondition => 'Nueva patología';

  @override
  String get medEmptyVisitTitle => 'Ninguna visita registrada';

  @override
  String medEmptyVisitBody(String petName) {
    return 'Añade las visitas de $petName.';
  }

  @override
  String get medEmptyExamTitle => 'Ninguna prueba registrada';

  @override
  String medEmptyExamBody(String petName) {
    return 'Sube las pruebas de $petName.';
  }

  @override
  String get medEmptyVaccineTitle => 'Ninguna vacuna registrada';

  @override
  String medEmptyVaccineBody(String petName) {
    return 'Añade las vacunas de $petName.';
  }

  @override
  String get medEmptyTherapyTitle => 'Ningún tratamiento registrado';

  @override
  String medEmptyTherapyBody(String petName) {
    return 'Anota los tratamientos de $petName.';
  }

  @override
  String get medEmptyDocumentTitle => 'Ningún documento subido';

  @override
  String medEmptyDocumentBody(String petName) {
    return 'Sube los documentos de $petName.';
  }

  @override
  String get medEmptyConditionTitle => 'Ninguna patología registrada';

  @override
  String medEmptyConditionBody(String petName) {
    return 'Anota las enfermedades de $petName.';
  }

  @override
  String get medFieldTitle => 'Título';

  @override
  String get medFieldCategory => 'Categoría';

  @override
  String get medFieldType => 'Tipo';

  @override
  String get medFieldTypeNone => 'No especificado';

  @override
  String get medFieldEventDate => 'Fecha';

  @override
  String get medFieldNotes => 'Notas';

  @override
  String get medFieldFile => 'Archivo adjunto';

  @override
  String get medAttachAdd => 'Añadir archivo';

  @override
  String get medAttachChange => 'Cambiar archivo';

  @override
  String get medEditDetailsTitle => 'Editar detalles';

  @override
  String get medDateInvalid => 'Fecha no válida (dd/mm/aaaa).';

  @override
  String get medDatePlaceholder => 'dd/mm/aaaa';

  @override
  String medSuggestHint(String category) {
    return 'Por el título parece: $category. ¿Quieres clasificarlo así?';
  }

  @override
  String get medSuggestApply => 'Sí, clasificar';

  @override
  String medSuggestPill(String category) {
    return 'Quizá: $category';
  }

  @override
  String medActionClassifyAs(String category) {
    return 'Clasificar como $category';
  }

  @override
  String get medActionEditDetails => 'Editar detalles';

  @override
  String get medCondName => 'Nombre de la patología';

  @override
  String get medCondNameRequired => 'Escribe el nombre de la patología.';

  @override
  String get medCondStarted => 'Fecha de inicio';

  @override
  String get medCondStatus => 'Estado';

  @override
  String get medCondOngoing => 'En curso';

  @override
  String get medCondResolved => 'Resuelta';

  @override
  String get medCondEnded => 'Fecha de fin';

  @override
  String get medCondEndBeforeStart =>
      'La fecha de fin es anterior a la de inicio.';

  @override
  String get medCondTherapy => 'Tratamiento';

  @override
  String get medCondTherapyHint => 'Medicamentos, dosis, duración…';

  @override
  String get medCondAttachment => 'Receta o documentos';

  @override
  String medCondSince(String date) {
    return 'Desde el $date';
  }

  @override
  String medCondPeriod(String start, String end) {
    return '$start – $end';
  }

  @override
  String get medCondSaveFailed =>
      'No pude guardar la patología. Inténtalo de nuevo.';

  @override
  String get medCondDeleteFailed =>
      'No pude eliminar la patología. Inténtalo de nuevo.';

  @override
  String get medCondDeleteTitle => '¿Eliminar esta patología?';

  @override
  String medCondDeleteBody(String name) {
    return '«$name» se eliminará.';
  }

  @override
  String get medCondLoadError =>
      'No puedo leer las patologías. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get medCondUploadFailed =>
      'No pude subir el archivo. Inténtalo de nuevo.';

  @override
  String get medCondOpenFile => 'Abrir adjunto';

  @override
  String get medicalRecordSourceFromReminder => 'Desde un recordatorio';

  @override
  String get reminderCatGrooming => 'Peluquería';

  @override
  String get reminderCatOther => 'Otro';

  @override
  String get remindersFormCategory => 'Categoría';

  @override
  String get remindersFormSubtype => 'En concreto';

  @override
  String get remindersDoneTitle => '¿Hecho?';

  @override
  String remindersDoneRecordHint(String pet) {
    return 'Regístralo en el historial de $pet.';
  }

  @override
  String get remindersDonePlainHint => '¿Lo marco como hecho?';

  @override
  String get remindersDoneFieldTitle => 'Título';

  @override
  String get remindersDoneFieldDate => 'Cuándo ocurrió';

  @override
  String get remindersDoneFieldNotes => 'Notas (opcionales)';

  @override
  String get remindersDoneConfirmRecord => 'Sí, registrar';

  @override
  String get remindersDoneConfirmPlain => 'Sí, hecho';

  @override
  String get remindersDonePostpone => 'Posponer';

  @override
  String get remindersDoneNotDone => 'No hecho';

  @override
  String remindersDoneRecorded(String pet) {
    return 'Registrado en el historial de $pet.';
  }

  @override
  String petsDetailCalendarHint(String pet) {
    return 'Lo que viene y todo lo que $pet ya ha hecho. Toca un evento hecho para añadir una nota.';
  }

  @override
  String get remindersNoteAdd => 'Añade una nota';

  @override
  String get remindersNoteDelete => 'Borrar la nota';

  @override
  String get remindersNoteSaved => 'Nota guardada.';

  @override
  String get remindersNoteDeleted => 'Nota borrada. El evento se queda.';

  @override
  String get remindersNoteSaveFailed =>
      'No he podido guardar la nota. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get remindersNoteAlsoInHistory =>
      'Es la misma nota del Historial y de su PDF.';

  @override
  String get remindersOpenReminder => 'Abrir el recordatorio';

  @override
  String get remindersOpenInHistory => 'Abrir desde el Historial';

  @override
  String get accountExportReadmeDoneEvents => 'Eventos hechos';

  @override
  String get remindersDoneMarked => 'Marcado como hecho.';

  @override
  String get remindersDoneDismissed => 'Marcado como no hecho.';

  @override
  String get remindersPostponeTitle => '¿Cuándo quieres que te lo recuerde?';

  @override
  String get remindersPostponeOneHour => 'Dentro de 1 hora';

  @override
  String get remindersPostponeEvening => 'Esta tarde';

  @override
  String get remindersPostponeTomorrow => 'Mañana por la mañana';

  @override
  String get remindersPostponePick => 'Elige día y hora';

  @override
  String get remindersPostponeNoAlerts =>
      'Aquí los avisos están desactivados: no sonará nada, pero te lo volveré a preguntar en la app.';

  @override
  String remindersPostponedTo(String when) {
    return 'Te lo recordaré: $when.';
  }

  @override
  String get remindersCourseEnd => 'Terminar el tratamiento';

  @override
  String remindersCourseEndBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Después de hoy quedan $days días: ya no sonarán.',
      one: 'Después de hoy queda 1 día: ya no sonará.',
      zero: 'Las dosis de hoy que quedan ya no sonarán.',
    );
    return '$_temp0';
  }

  @override
  String get remindersCourseEnded => 'Tratamiento terminado.';

  @override
  String get remindersDoneTooltip => 'Marcar como hecho';

  @override
  String get remindersPreviousMonth => 'Mes anterior';

  @override
  String get remindersNextMonth => 'Mes siguiente';

  @override
  String remindersDayActivities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordatorios',
      one: '1 recordatorio',
    );
    return '$_temp0';
  }

  @override
  String get remindersNotifOffBanner =>
      'Las notificaciones están desactivadas: los recordatorios no sonarán';

  @override
  String get remindersNotifOffAction => 'Activar';

  @override
  String get authPhoneLabel => 'Número de teléfono (opcional)';

  @override
  String get authPhoneHelp =>
      'Opcional. Se queda en tu perfil y puedes cambiarlo o quitarlo cuando quieras.';

  @override
  String get phonePickerTitle => 'Elige el prefijo';

  @override
  String phonePickerSemantics(String country, String dial) {
    return 'Prefijo telefónico: $country (+$dial)';
  }

  @override
  String get permNotNow => 'Ahora no';

  @override
  String get permContinue => 'Continuar';

  @override
  String get permLocationTitle => '¿Usar tu ubicación?';

  @override
  String get permLocationWhy =>
      'Quokka usa la ubicación del teléfono para registrar los paseos en el mapa y mostrarte servicios y eventos cerca de ti. Solo la usa mientras la app está abierta o durante un paseo.';

  @override
  String get permLocationRefuse =>
      'Si la rechazas, no pasa nada: puedes elegir tu zona a mano en Ajustes, pero el paseo no se registrará en el mapa.';

  @override
  String get permNotificationsTitle => '¿Quieres recibir los avisos?';

  @override
  String get permNotificationsWhy =>
      'Para avisarte cuando venza un recordatorio, Quokka necesita permiso para enviar notificaciones.';

  @override
  String get permNotificationsRefuse =>
      'Si lo rechazas, los recordatorios se guardan pero no sonarán. Puedes cambiar de idea en cualquier momento desde Ajustes.';

  @override
  String get permExactAlarmsTitle => '¿Quieres los avisos a la hora exacta?';

  @override
  String get permExactAlarmsWhy =>
      'Para que los recordatorios suenen exactamente a la hora que elijas, Quokka necesita un permiso: actívalo en la pantalla del teléfono que se abre ahora.';

  @override
  String get permExactAlarmsRefuse =>
      'Si lo rechazas, los recordatorios llegarán igualmente, pero pueden retrasarse hasta una hora. Puedes cambiar de idea en cualquier momento desde los ajustes del teléfono.';

  @override
  String get permWalkNotificationsTitle =>
      'Mira el paseo en las notificaciones';

  @override
  String get permWalkNotificationsWhy =>
      'Durante el paseo, Quokka muestra una notificación fija con el tiempo y la distancia: desde ahí puedes pausarlo o terminarlo incluso con el teléfono en el bolsillo.';

  @override
  String get permWalkNotificationsRefuse =>
      'Si lo rechazas, el paseo se registra igualmente, pero no verás la notificación.';

  @override
  String get permMicrophoneTitle => '¿Usar el micrófono?';

  @override
  String get permMicrophoneWhy =>
      'El micrófono sirve para dictar los mensajes del chat: hablas y el reconocimiento de voz de tu teléfono los convierte en texto. A Quokka solo llega el texto, nunca el audio. El reconocimiento de voz lo hace el sistema del teléfono (Google o Apple), que puede usar sus propios servidores según sus propias normas.';

  @override
  String get permMicrophoneRefuse =>
      'Si lo rechazas, siempre puedes escribir los mensajes con el teclado.';

  @override
  String get permCameraTitle => 'Hacer una foto o un vídeo';

  @override
  String get permCameraWhy =>
      'Se abre la cámara del teléfono para hacer la foto. Quokka no necesita ningún permiso especial: la foto o el vídeo se añaden a la galería de tu mascota y, si quieres, se copian en el álbum Quokka del teléfono.';

  @override
  String get permCameraRefuse =>
      'Si eliges «Ahora no», no pasa nada: también puedes añadir fotos desde la galería.';

  @override
  String get permGalleryTitle => 'Elegir fotos y vídeos';

  @override
  String get permGalleryWhy =>
      'Se abre la galería del teléfono: Quokka solo ve las fotos y los vídeos que elijas, no toda la galería.';

  @override
  String get permGalleryRefuse =>
      'Si eliges «Ahora no», no se añade nada; puedes volver a intentarlo cuando quieras.';

  @override
  String get settingsConsentDiagnostics => 'Enviar informes de errores';

  @override
  String get marketplaceMessagesTitle => 'Mensajes del mercadillo';

  @override
  String marketplaceMessagesOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mensajes: $count sin leer',
      one: 'Mensajes: 1 sin leer',
      zero: 'Mensajes',
    );
    return '$_temp0';
  }

  @override
  String get marketplaceMessagesWriteToSeller => 'Escribir al vendedor';

  @override
  String get marketplaceMessagesEmpty => 'Ninguna conversación.';

  @override
  String get marketplaceMessagesLoadFailed =>
      'No se pueden cargar los mensajes. Inténtalo de nuevo en un momento.';

  @override
  String get marketplaceMessagesRoleBuyer => 'Con el vendedor';

  @override
  String get marketplaceMessagesRoleSeller => 'Con un comprador';

  @override
  String get marketplaceMessagesClosedTag => 'Cerrada';

  @override
  String get marketplaceMessagesSafetyNotice =>
      'Quokka pone en contacto a dos particulares y no es parte de la compraventa: el acuerdo, el pago y la entrega solo conciernen a ti y a la otra persona. No revisamos anuncios, objetos ni personas, y no respondemos de ellos. Si intercambias datos de contacto, lo haces bajo tu responsabilidad: no pagues por adelantado a quien no conoces. Si la conversación se denuncia, el equipo de Quokka puede leerla.';

  @override
  String get marketplaceMessagesCaution =>
      'No envíes códigos de verificación, contraseñas ni datos de pago. Quokka no es parte del acuerdo y no protege los pagos.';

  @override
  String get marketplaceMessagesHint => 'Escribe un mensaje';

  @override
  String get marketplaceMessagesSend => 'Enviar';

  @override
  String get marketplaceMessagesSendFailed =>
      'Mensaje no enviado. Inténtalo de nuevo.';

  @override
  String marketplaceMessagesDailyLimit(int limit) {
    return 'Has alcanzado el límite de $limit conversaciones nuevas al día. Inténtalo de nuevo mañana.';
  }

  @override
  String get marketplaceMessagesClosed =>
      'Esta conversación está cerrada: puedes volver a leerla, pero ya no se pueden enviar mensajes.';

  @override
  String get marketplaceMessagesBlockedByMe =>
      'Has bloqueado a esta persona. Desbloquéala para volver a escribir.';

  @override
  String get marketplaceMessagesUnavailable =>
      'No es posible escribir por este anuncio.';

  @override
  String get marketplaceMessagesPlanRequired =>
      'Para escribir necesitas un plan activo. Aun así puedes leer los mensajes, bloquear y denunciar.';

  @override
  String get marketplaceMessagesMoreActions => 'Más acciones';

  @override
  String get marketplaceMessagesBlock => 'Bloquear usuario';

  @override
  String get marketplaceMessagesUnblock => 'Desbloquear usuario';

  @override
  String get marketplaceMessagesBlockTitle => '¿Bloquear a esta persona?';

  @override
  String get marketplaceMessagesBlockBody =>
      'Ya no podrá escribirte por ningún anuncio y tú no podrás escribirle. No recibirá ningún aviso.';

  @override
  String get marketplaceMessagesBlockConfirm => 'Bloquear';

  @override
  String get marketplaceMessagesBlocked => 'Usuario bloqueado.';

  @override
  String get marketplaceMessagesUnblocked => 'Usuario desbloqueado.';

  @override
  String get marketplaceMessagesReport => 'Denunciar conversación';

  @override
  String get marketplaceMessagesReportPrivacy =>
      'Nuestro equipo leerá esta conversación para valorar la denuncia.';

  @override
  String get marketplaceMessagesReasonHarassment => 'Acoso';

  @override
  String get marketplaceMessagesActionFailed =>
      'La operación no se ha podido completar. Inténtalo de nuevo.';

  @override
  String marketplaceRestrictedNotice(String date, String reason) {
    return 'El equipo de moderación ha suspendido tu acceso al mercadillo desde el $date. Motivo: $reason. Puedes seguir viendo los anuncios y leer tus mensajes, pero no puedes publicar ni modificar anuncios ni enviar mensajes.';
  }

  @override
  String get marketplaceRestrictedConversation =>
      'El equipo de moderación ha suspendido tu acceso al mercadillo: puedes leer esta conversación, pero no escribir.';

  @override
  String get marketplaceRestrictionReasonSpam => 'spam';

  @override
  String get marketplaceRestrictionReasonScam => 'intento de estafa';

  @override
  String get marketplaceRestrictionReasonHarassment => 'acoso';

  @override
  String get marketplaceRestrictionReasonProhibitedItems =>
      'artículos no permitidos';

  @override
  String get marketplaceRestrictionReasonOther =>
      'incumplimiento de las normas del mercadillo';

  @override
  String get localEventsExoticChip => 'Declaran tratar animales exóticos';

  @override
  String get localEventsExoticAllGroups => 'Todos los grupos';

  @override
  String get localEventsExoticDisclaimer =>
      'Competencia declarada por el centro o por la fuente indicada, no verificada por Quokka.';

  @override
  String localEventsExoticNone(String radius) {
    return 'Ningún centro en un radio de $radius declara esta competencia. Aún hay pocos datos: amplía el radio o comunícanos un centro desde su ficha.';
  }

  @override
  String get exoticGroupReptileAmphibian => 'Reptiles y anfibios';

  @override
  String get exoticGroupBird => 'Aves';

  @override
  String get exoticGroupSmallMammal => 'Pequeños mamíferos';

  @override
  String get exoticGroupFish => 'Peces';

  @override
  String get exoticGroupOther => 'Otros';

  @override
  String get exoticGroupGeneral => 'animales exóticos (grupos no indicados)';

  @override
  String get exoticGroupSmallMammalHint => 'Conejo, roedores, hurón';

  @override
  String placesCompetenceTreats(String groups) {
    return 'Atiende: $groups';
  }

  @override
  String placesCompetenceSourceOsm(String date) {
    return 'Declarado en OpenStreetMap, leído el $date';
  }

  @override
  String placesCompetenceSourceName(String date) {
    return 'Declarado en el nombre del centro, leído el $date';
  }

  @override
  String placesCompetenceSourceClaim(String date) {
    return 'Declarado en la página del centro, comprobado el $date';
  }

  @override
  String get placesCompetenceSourcePage => 'Página del centro';

  @override
  String get placesCompetenceClaimAction =>
      '¿Atiende animales exóticos? Avísanos';

  @override
  String get placesCompetenceClaimTitle => '¿Qué animales exóticos atiende?';

  @override
  String get placesCompetenceClaimEvidence => '¿Dónde lo has leído?';

  @override
  String get placesCompetenceEvidenceWebsite => 'En la web del centro';

  @override
  String get placesCompetenceEvidenceSign => 'En el letrero';

  @override
  String get placesCompetenceEvidenceOther => 'En otro sitio';

  @override
  String get placesCompetenceClaimNote =>
      'Lo mostramos después de comprobar su página.';

  @override
  String get placesCompetenceClaimSend => 'Enviar';

  @override
  String get placesCompetenceClaimSent =>
      'Gracias: lo comprobaremos antes de mostrarlo.';

  @override
  String get placesBackendNamePerson =>
      'Escribe el nombre del centro, no el de una persona.';

  @override
  String get placesBackendClaimVetOnly =>
      'Esto solo se puede indicar para un centro veterinario.';

  @override
  String get placesBackendClaimGroups =>
      'Elige al menos uno de los grupos de animales propuestos.';

  @override
  String get placesBackendPlaceNotFound => 'Centro no encontrado.';

  @override
  String get marketplacePublishDisclaimer =>
      'Publicas un anuncio como particular. Quokka pone en contacto a las personas, pero no es parte de la compraventa: el acuerdo, el pago y la entrega conciernen solo a ti y a quien compra, y Quokka no responde de ellos. La app revisa el texto del anuncio con un control automático, que puede equivocarse, y el equipo puede ver el anuncio después de publicarlo; no verificamos que el anuncio y el objeto sean exactos: describe el estado del objeto y sus defectos de forma honesta y completa. No se pueden vender ni regalar animales, comida, piensos, snacks, suplementos, fármacos o medicamentos (tampoco veterinarios) ni productos con principios activos. No escribas teléfonos ni correos electrónicos en el texto: te escribirán a través de los mensajes de la app.';

  @override
  String get marketplaceDetailPrivateSeller =>
      'Anuncio de un particular (según declara quien vende): no se aplican las garantías previstas para las compras a profesionales.';

  @override
  String get marketplaceInfoTitle => 'Cómo funciona el mercadillo';

  @override
  String get marketplaceInfoWhat =>
      'El mercadillo es solo para particulares: personas que venden o regalan objetos usados para animales sin que sea una actividad comercial, empresarial o profesional. Lo declaras en cada anuncio. Quokka pone en contacto a quien publica y a quien busca: no vende, no compra y no es parte de ningún acuerdo.';

  @override
  String get marketplaceInfoDeal =>
      'El acuerdo, el precio, el pago, la entrega y las garantías se deciden solo entre las dos partes. Quokka no gestiona pagos ni envíos y no responde del resultado de una compraventa (objeto distinto del anuncio, defectos, falta de entrega o de pago), salvo lo que la ley no permite excluir.';

  @override
  String get marketplaceInfoChecks =>
      'No comprobamos la exactitud de los anuncios ni la identidad o fiabilidad de las personas. Pide fotos e información, mira el objeto antes de pagar y comprueba que sea seguro para tu animal: correas, jaulas, lámparas y transportines usados pueden tener defectos ocultos.';

  @override
  String get marketplaceInfoPrivateSale =>
      'Entre particulares no se aplican las garantías y protecciones previstas para las compras a un profesional (como la garantía legal de conformidad y el desistimiento de los contratos a distancia, donde tu país los prevea): se aplican las normas generales sobre la compraventa.';

  @override
  String get marketplaceInfoContacts =>
      'Si decides intercambiar teléfono, correo electrónico u otros datos de contacto en los mensajes, lo haces bajo tu responsabilidad: comparte solo lo necesario y solo con quien te parezca de fiar. No pagues por adelantado a quien no conoces.';

  @override
  String get marketplaceInfoReports =>
      'Los anuncios y los mensajes los escriben los usuarios, que son responsables de ellos. Si un anuncio o una conversación te parece incorrecto, denúncialo: nuestro equipo valora la denuncia y puede retirar el anuncio, cerrar la conversación o dejar a una persona fuera del mercadillo.';

  @override
  String get marketplaceInfoForbidden =>
      'No se venden animales, comida, piensos, snacks, suplementos ni fármacos o medicamentos, tampoco veterinarios. La app revisa el texto de los anuncios: bloquea los medicamentos, pide confirmación para la comida, los suplementos y los productos que podrían tener principios activos, y hace que el equipo los revise después de publicarlos, pero puede equivocarse y no reconocerlo todo: si ves alguno, denúncialo.';

  @override
  String get marketplaceInfoPrivacy =>
      'Las conversaciones son privadas. El equipo de Quokka lee una conversación solo si una de las dos personas la denuncia, para valorar la denuncia.';

  @override
  String get marketplaceInfoTerms =>
      'Más detalles en los Términos del servicio, sección Mercadillo.';

  @override
  String marketplaceRestrictedAppeal(String place) {
    return 'Si crees que es un error, escríbenos desde $place.';
  }

  @override
  String get ageStepTitle => 'Fecha de nacimiento';

  @override
  String get ageStepBody =>
      'La necesitamos para aplicar las normas de edad. La fecha no se muestra a nadie.';

  @override
  String get ageStepCorrectionNote =>
      'Una vez guardada, no se puede cambiar desde aquí: para corregirla, escríbenos desde Ajustes → Contáctanos.';

  @override
  String get ageStepLater => 'Más tarde';

  @override
  String get ageReasonSignIn =>
      'Para usar todas las funciones de Quokka necesitamos tu fecha de nacimiento.';

  @override
  String get ageReasonMarketplace =>
      'Para entrar en el mercadillo de segunda mano necesitamos tu fecha de nacimiento.';

  @override
  String get ageReasonPlan =>
      'Antes de elegir un plan necesitamos tu fecha de nacimiento.';

  @override
  String get ageSaveFailed => 'No pude guardar la fecha. Inténtalo de nuevo.';

  @override
  String get ageClosedTitle => 'Quokka es para personas de 14 años o más';

  @override
  String get ageUnderageBody =>
      'No hemos creado ninguna cuenta ni hemos guardado ningún dato. Vuelve cuando cumplas 14 años.';

  @override
  String get ageClosedBody =>
      'Indicaste una edad inferior a 14 años, así que no puedes usar Quokka y el acceso está cerrado. Puedes eliminar la cuenta y todos sus datos con el botón de abajo, o escribirnos y los borramos nosotros. Si escribiste la fecha por error, escríbenos: podemos corregirla.';

  @override
  String get ageClosedContact => 'Escribir a soporte';

  @override
  String get ageClosedMailSubject => 'Corrección de la fecha de nacimiento';

  @override
  String get ageMarketplaceTitle =>
      'El mercadillo de segunda mano es para personas de 18 años o más';

  @override
  String get ageMarketplaceBody =>
      'Todo lo demás de Quokka está a tu disposición. El mercadillo se abrirá solo cuando cumplas 18 años.';

  @override
  String get ageGuardianTitle => 'Autorización de un progenitor';

  @override
  String get ageGuardianBody =>
      'Eres menor de 18 años: para suscribirte a un plan necesitas la autorización de un progenitor o de quien ejerza la patria potestad. Continúa solo si la tienes.';

  @override
  String get ageGuardianConfirm => 'Tengo la autorización';

  @override
  String get marketplaceListingGone => 'Este anuncio ya no está disponible.';

  @override
  String get marketplaceContentFoodTitle => '¿Comida o suplementos?';

  @override
  String get marketplaceContentFoodBody =>
      'Tu anuncio parece mencionar comida, piensos, snacks o suplementos, que no se admiten en el mercadillo. Si se trata de un accesorio (por ejemplo, un comedero o un dispensador), puedes confirmarlo y el anuncio se publicará enseguida. El equipo puede revisarlo después y retirarlo si no cumple las normas. Si vendes comida o suplementos, no lo publiques. Una confirmación falsa puede llevar a la retirada del anuncio y a que te dejemos fuera del mercadillo.';

  @override
  String get marketplaceContentFoodConfirm =>
      'Confirmo que este anuncio no vende ni regala comida, piensos, snacks ni suplementos.';

  @override
  String get marketplaceContentActiveTitle => '¿Principios activos?';

  @override
  String get marketplaceContentActiveBody =>
      'Tu anuncio menciona un producto (por ejemplo, «antipulgas» o «champú») que podría contener principios activos, y los productos con principios activos no se admiten en el mercadillo. Un peine antipulgas o un champú no medicado están bien: puedes confirmarlo y el anuncio se publicará enseguida. El equipo puede revisarlo después y retirarlo si no cumple las normas. Si el producto contiene principios activos (antiparasitarios, champús medicados), no lo publiques. Una confirmación falsa puede llevar a la retirada del anuncio y a que te dejemos fuera del mercadillo.';

  @override
  String get marketplaceContentActiveConfirm =>
      'Confirmo que este anuncio no vende ni regala medicamentos ni productos con principios activos.';

  @override
  String marketplaceContentFoundWords(String words) {
    return 'Palabras encontradas en el texto: $words';
  }

  @override
  String get marketplaceContentPublish => 'Publicar';

  @override
  String get marketplaceContentEdit => 'Modificar el anuncio';

  @override
  String marketplaceRemovedNotice(String date, String reason) {
    return 'Anuncio retirado por el equipo el $date. Motivo: $reason. La decisión la ha tomado una persona del equipo.';
  }

  @override
  String marketplaceRemovedDetection(String words) {
    return 'El control automático del texto había encontrado estas palabras: $words.';
  }

  @override
  String marketplaceRemovedAppeal(String place) {
    return 'Si crees que es un error, escríbenos desde $place; también puedes acudir a los tribunales (detalles en los Términos, §8).';
  }

  @override
  String get marketplaceRemovedReasonFood => 'comida o piensos';

  @override
  String get marketplaceRemovedReasonSupplement => 'suplementos';

  @override
  String get marketplaceRemovedReasonMedicine =>
      'medicamentos o productos con principios activos';

  @override
  String get marketplaceRemovedReasonOther =>
      'otro incumplimiento de las normas del mercadillo';

  @override
  String get marketplaceContentAutomatic =>
      'El control es automático y puede equivocarse.';

  @override
  String get marketplaceStatusHiddenPending => 'Oculto a la espera de revisión';

  @override
  String marketplaceHiddenAutoNotice(String date) {
    return 'Anuncio oculto el $date: varias personas lo han denunciado y la app lo oculta automáticamente, a la espera de la revisión del equipo. Lo revisamos lo antes posible. La decisión es automática y puede equivocarse.';
  }

  @override
  String marketplaceHiddenAnimalNotice(String date) {
    return 'Anuncio oculto el $date: el texto parece ofrecer un animal, y en el mercadillo no se pueden vender, regalar ni intercambiar animales, en ningún país. La decisión es automática y puede equivocarse.';
  }

  @override
  String get marketplaceRemovedReasonSpam => 'spam';

  @override
  String get marketplaceRemovedReasonScam => 'sospecha de estafa';

  @override
  String get marketplaceRemovedReasonProhibitedItem => 'artículo no permitido';

  @override
  String get marketplaceRemovedReasonInappropriate => 'contenido inapropiado';

  @override
  String get marketplaceRemovedReasonSellsAnimals => 'venta de animales';

  @override
  String get marketplaceMyListings => 'Mis anuncios';

  @override
  String get marketplaceMyListingsEmpty => 'No tienes anuncios.';

  @override
  String get marketplaceStatusPublished => 'Publicado';

  @override
  String get marketplaceStatusHidden => 'No visible para los demás';

  @override
  String get marketplaceStatusRemovedByTeam => 'Retirado por el equipo';

  @override
  String get marketplacePrivateSellerDeclaration =>
      'Declaro que vendo como particular, no en el ámbito de una actividad comercial, empresarial o profesional.';

  @override
  String get marketplacePrivateSellerRequired =>
      'Para publicar debes confirmar que vendes como particular: el mercadillo no es para actividades comerciales, empresariales o profesionales.';

  @override
  String get marketplaceInfoPrivateOnly =>
      'Si vendes como actividad comercial, empresarial o profesional, no puedes usar el mercadillo: Quokka puede retirar los anuncios y suspender el acceso.';

  @override
  String get authHubRecoverAccount => 'Recuperar cuenta';

  @override
  String get authRecoverTitle => 'Recupera tu cuenta';

  @override
  String get authRecoverSubtitle =>
      '¿Eliminaste la cuenta hace poco? Puedes reabrirla.';

  @override
  String get authRecoverSteps =>
      'Inicia sesión y cancela la eliminación, si el periodo de espera no ha terminado.';

  @override
  String get authRecoverLogin => 'Iniciar sesión con el mismo correo';

  @override
  String get authRecoverReset => 'Restablecer la contraseña';

  @override
  String get authRecoverExpired =>
      'Si el periodo ha terminado, la cuenta y sus datos se han borrado: puedes crear una cuenta nueva con el mismo correo.';

  @override
  String accountDeletePeriodNote(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '$days día',
    );
    return 'La cuenta se desactivará de inmediato. Durante $_temp0 puedes cambiar de opinión: inicia sesión con el mismo correo (restablece la contraseña si hace falta) y cancela la eliminación. Después del $date borraremos la cuenta y tus datos, sin posibilidad de recuperarlos. Queda un código, sin tu nombre ni tu correo, que prueba la eliminación.';
  }

  @override
  String accountDeleteScheduledDone(String date) {
    return 'Cuenta desactivada. Puedes cancelar la eliminación hasta el $date.';
  }

  @override
  String get accountRestoreTitle => 'Tu cuenta está en proceso de eliminación';

  @override
  String accountRestoreBody(String date) {
    return 'Pediste eliminarla: el $date la borraremos junto con todos sus datos, sin posibilidad de recuperarlos. Si has cambiado de opinión, puedes cancelarlo ahora.';
  }

  @override
  String get accountRestoreCancel => 'Cancelar la eliminación';

  @override
  String get accountRestoreDone =>
      'Cuenta reabierta. ¡Te damos de nuevo la bienvenida!';

  @override
  String get accountRestoreReauth =>
      'Por seguridad hace falta un inicio de sesión reciente: cierra sesión e inicia sesión de nuevo, y luego cancela la eliminación. Si no recuerdas la contraseña, usa «Recuperar cuenta».';

  @override
  String get accountRestoreFailed =>
      'No he podido cancelar la eliminación. Inténtalo de nuevo.';

  @override
  String get accountDeleteNowLink =>
      'Eliminar ahora, sin posibilidad de recuperación';

  @override
  String get accountRestoreDeleteNow => 'Eliminar ahora';

  @override
  String get accountRestoreDeleteNowBody =>
      'Borramos la cuenta y tus datos ahora mismo, sin posibilidad de recuperarlos. Queda un código, sin tu nombre ni tu correo, que prueba la eliminación. Después podrás registrarte de nuevo con el mismo correo.';

  @override
  String get authRegisterEmailInUseRecoverHint =>
      'Si la eliminaste hace poco y el periodo de espera no ha terminado, usa «Recuperar cuenta»: puedes cancelar la eliminación o eliminarla ahora para empezar de nuevo.';

  @override
  String get consentGateTitle => 'Antes de continuar';

  @override
  String get consentGateBody =>
      'Para usar Quokka necesitas aceptar los Términos del servicio y la Política de privacidad en su versión actual. Puedes leerlos antes de aceptar.';

  @override
  String get consentGateContinue => 'Aceptar y continuar';

  @override
  String get consentGateFailed =>
      'No hemos podido registrar tu aceptación. Inténtalo de nuevo en un momento.';

  @override
  String get aroundWorldTitle => '¿Te vas de viaje?';

  @override
  String get aroundWorldToHint => 'Busca o elige de la lista';

  @override
  String aroundWorldPickHint(String missing) {
    return 'Aquí abajo verás las indicaciones principales y las webs oficiales. Todavía falta: $missing.';
  }

  @override
  String get aroundWorldMissingWho => 'quién va contigo';

  @override
  String get aroundWorldMissingFrom => 'desde dónde sales';

  @override
  String get aroundWorldMissingTo => 'a dónde vas';

  @override
  String aroundWorldThereTitle(String country) {
    return 'Para llegar: $country';
  }

  @override
  String aroundWorldBackTitle(String country) {
    return 'Para volver: $country';
  }

  @override
  String get aroundWorldSitesTitle => 'Webs oficiales que debes consultar';

  @override
  String aroundWorldSiteChecked(String date) {
    return 'Página abierta por nosotros el $date';
  }

  @override
  String get aroundWorldSiteEu => 'Unión Europea';

  @override
  String get aroundWorldSiteEuName => 'Comisión Europea';

  @override
  String get aroundWorldSiteLeaving => 'para salir de Gran Bretaña';

  @override
  String get aroundWorldSiteNorthernIreland =>
      'para Irlanda del Norte, que tiene normas propias';

  @override
  String aroundWorldSiteRecentChange(String date) {
    return 'Las normas de este país cambiaron el $date: puede que la página aún no lo diga. Pide confirmación a la autoridad.';
  }

  @override
  String aroundWorldSiteNone(String country) {
    return '$country: aún no tenemos un sitio oficial comprobado. Por ahora, pregunta en las oficinas de arriba.';
  }

  @override
  String aroundWorldRulesSource(String date) {
    return 'Reglamentos de la Unión Europea y GOV.UK (Open Government Licence v3.0), leídos el $date y resumidos con nuestras palabras.';
  }

  @override
  String get aroundWorldRulesTooOld =>
      'Hace demasiado tiempo que no revisamos estas indicaciones y por ahora no las mostramos. Las normas oficiales están aquí:';

  @override
  String get aroundWorldPointNationalRules =>
      'Entre estos dos países se aplican sus normas nacionales, no las generales de la Unión Europea: pregunta a los dos.';

  @override
  String get aroundWorldPointChip =>
      'Microchip: debe ponerse antes de la vacuna antirrábica, porque la vacuna solo cuenta si el chip ya estaba (norma de la Unión Europea).';

  @override
  String get aroundWorldPointRabies =>
      'Vacuna antirrábica vigente. Según las normas de la Unión Europea, el animal debe tener al menos 12 semanas al vacunarse y la vacuna vale tras al menos 21 días desde la vacunación primaria. Si se ha saltado un refuerzo, pregunta al veterinario cómo retomarlo.';

  @override
  String get aroundWorldPointPassport =>
      'Pasaporte europeo para animales de compañía, expedido por un veterinario autorizado (norma UE). Los pasaportes antiguos siguen siendo válidos en algunos casos: pregunta al veterinario. Norma UE: si no puedes viajar con el animal, una persona autorizada puede llevarlo si tú viajas en los 5 días anteriores o posteriores, con una declaración escrita adjunta al pasaporte.';

  @override
  String get aroundWorldPointCertificate =>
      'Certificado sanitario para entrar en la Unión Europea: lo rellena un veterinario oficial o autorizado y luego lo refrenda la autoridad competente. También hace falta tu declaración escrita de que el viaje no es comercial. Norma de la Unión Europea: el certificado vale 10 días desde su emisión hasta el control a la entrada (más en barco). La página de la Comisión Europea indica las excepciones.';

  @override
  String get aroundWorldPointEntry =>
      'Al llegar a la Unión Europea desde un país de fuera, debes pasar por un punto de entrada de viajeros y presentarte a la autoridad presente para los controles de documentos e identidad. Algunos países, indicados por la Comisión Europea, están exentos: comprueba el tuyo.';

  @override
  String aroundWorldPointAntibodyNeeded(String country) {
    return 'Prueba de anticuerpos contra la rabia: llegando desde este país ($country) hace falta. Norma de la Unión Europea: toma de muestra por el veterinario al menos 30 días después de la vacuna y al menos 90 días antes del certificado sanitario, en un laboratorio autorizado, con un resultado de al menos 0,5 UI/ml. Pide al veterinario que lo planifique.';
  }

  @override
  String aroundWorldPointAntibodyListed(String country) {
    return 'Prueba de anticuerpos contra la rabia: $country figura en la lista de la Comisión Europea de países desde los que normalmente no se exige la prueba. La lista cambia: compruébala antes de salir. Si pasas también por otros países, pregunta si hace falta la prueba.';
  }

  @override
  String aroundWorldPointAntibodyUnclear(String country) {
    return 'Prueba de anticuerpos contra la rabia: para $country, pregunta a la autoridad veterinaria si es necesaria.';
  }

  @override
  String get aroundWorldPointTapeworm =>
      'Perro: donde se exige (por ejemplo Finlandia, Irlanda y Malta) el veterinario lo trata contra la tenia (Echinococcus) y lo anota en el documento de viaje: según la Comisión Europea, de 24 a 120 horas antes de la entrada. Comprueba tu país en el sitio oficial.';

  @override
  String get aroundWorldPointPuppies =>
      'Cachorros demasiado pequeños para la vacuna (se pone a partir de las 12 semanas): entre países de la Unión Europea solo algunos permiten el desplazamiento, con condiciones. Para entrar en la Unión desde un país de fuera, la Comisión Europea no indica esta excepción. Pregunta antes de salir.';

  @override
  String get aroundWorldPointManyAnimals =>
      'Norma UE: en un viaje no comercial, como máximo 5 animales por vehículo; más solo para concursos, exposiciones, eventos deportivos o adiestramiento, con prueba de inscripción y animales de más de 6 meses (todas las condiciones a la vez). Si no, se aplican las normas de los movimientos comerciales.';

  @override
  String aroundWorldPointCountryDecides(String country) {
    return 'Las normas las fija el país de llegada ($country): puede pedir un certificado, un permiso de entrada, análisis o cuarentena. Pregúntalo cuanto antes: algunos pasos llevan meses y cuántos depende del país. Arriba encontrarás a quién preguntar.';
  }

  @override
  String get aroundWorldPointGbScope =>
      'Estas indicaciones valen para Inglaterra, Escocia y Gales. Irlanda del Norte tiene normas propias: consulta su web aquí abajo.';

  @override
  String get aroundWorldPointGbRoute =>
      'Ruta autorizada para animales: comprueba que tu barco, tren o vuelo lo sea.';

  @override
  String get aroundWorldPointGbDocument =>
      'Documento de viaje expedido por el veterinario: pregúntale cuál necesitas para tu viaje. También hace falta una declaración, firmada por ti, de que no vendes ni cedes al animal.';

  @override
  String get aroundWorldPointGbBannedDogs =>
      'Algunas razas o tipos de perro están prohibidos en Gran Bretaña: pregunta a la autoridad británica, antes de salir, si tu perro puede entrar.';

  @override
  String get aroundWorldPointReturnSame =>
      'Igual que a la ida: microchip, vacuna contra la rabia aún en vigor y pasaporte.';

  @override
  String get aroundWorldPointReturnPassport =>
      'Pasaporte europeo, con la vacuna antirrábica puesta antes de salir de la Unión Europea y aún vigente al volver: si el refuerzo caduca durante el viaje, ponlo antes de salir.';

  @override
  String aroundWorldPointReturnAntibodyNeeded(String country) {
    return 'Prueba de anticuerpos contra la rabia: para volver desde este país ($country) hace falta. Norma de la Unión Europea: si la prueba se hace y se anota en el pasaporte antes de salir de la Unión, al volver no se esperan los 90 días. Toma al menos 30 días después de la vacuna, laboratorio autorizado, resultado de al menos 0,5 UI/ml. Si no, el certificado sanitario solo puede emitirse al menos 90 días después de la toma.';
  }

  @override
  String aroundWorldPointReturnCountryDecides(String country) {
    return 'Las normas las decide el país al que vuelves ($country): compruébalas antes de salir, no a la hora de volver.';
  }

  @override
  String get aroundWorldPointOtherSpecies =>
      'Conejos, roedores, aves, reptiles, anfibios, peces: las normas son distintas y a menudo las decide cada país. Pregunta a la autoridad veterinaria del país de llegada y, para la vuelta, a la del país del que sales.';

  @override
  String get aroundWorldPointProtectedSpecies =>
      'Especies protegidas, como muchos loros y tortugas: para cruzar una frontera pueden hacer falta permisos, aunque sea solo por vacaciones.';

  @override
  String get aroundWorldShortNotice =>
      'Una guía para orientarte, no una lista completa: las normas cambian. Confirma todo con las autoridades.';

  @override
  String get aroundWorldShortNationalRules =>
      'Pregunta las normas a los dos países';

  @override
  String get aroundWorldShortChip => 'Microchip, antes de la vacuna';

  @override
  String get aroundWorldShortRabies => 'Vacuna contra la rabia en vigor';

  @override
  String get aroundWorldShortPassport => 'Pasaporte europeo del animal';

  @override
  String get aroundWorldShortCertificate =>
      'Certificado sanitario para entrar en la UE';

  @override
  String get aroundWorldShortEntry => 'Punto de entrada de viajeros';

  @override
  String get aroundWorldShortAntibodyNeeded =>
      'Prueba de anticuerpos de la rabia';

  @override
  String get aroundWorldShortAntibodyListed =>
      'Prueba de anticuerpos: vuelve a mirar la lista';

  @override
  String get aroundWorldShortAntibodyUnclear =>
      'Prueba de anticuerpos: pregunta si hace falta';

  @override
  String get aroundWorldShortTapeworm =>
      'Perro: tratamiento contra la tenia, solo donde se exige';

  @override
  String get aroundWorldShortPuppies => 'Cachorros: pregunta si pueden entrar';

  @override
  String get aroundWorldShortManyAnimals =>
      'Muchos animales: comprueba el número máximo';

  @override
  String aroundWorldShortCountryDecides(String country) {
    return 'Pregunta las normas de entrada: autoridad veterinaria de $country';
  }

  @override
  String get aroundWorldShortGbScope => 'Para Inglaterra, Escocia y Gales';

  @override
  String get aroundWorldShortGbRoute => 'Ruta aprobada para animales';

  @override
  String get aroundWorldShortGbDocument => 'Documento de viaje y declaración';

  @override
  String get aroundWorldShortGbBannedDogs =>
      'Razas prohibidas: comprueba la lista';

  @override
  String get aroundWorldShortReturnSame => 'Los mismos documentos que a la ida';

  @override
  String get aroundWorldShortReturnPassport =>
      'Pasaporte para la vuelta: vacuna (y prueba, si hace falta) hechas antes de salir';

  @override
  String get aroundWorldShortReturnAntibodyNeeded =>
      'Prueba de anticuerpos para la vuelta, antes de salir';

  @override
  String aroundWorldShortReturnCountryDecides(String country) {
    return 'Pregunta las normas para volver: autoridad veterinaria de $country';
  }

  @override
  String get aroundWorldShortOtherSpecies =>
      'Otras especies: pregunta las normas';

  @override
  String get aroundWorldShortProtectedSpecies =>
      'Especies protegidas: pregunta si hacen falta permisos';

  @override
  String get aroundWorldShortFormCertificate =>
      'Certificado oficial: pregunta cuál hace falta';

  @override
  String get aroundWorldShortFormAntibody =>
      'Prueba de anticuerpos para entrar: pregunta si hace falta';

  @override
  String get aroundWorldShortFormPermit =>
      'Permiso de entrada: pregunta cómo obtenerlo';

  @override
  String get aroundWorldShortFormQuarantine =>
      'Cuarentena: pregunta si está prevista';

  @override
  String get aroundWorldShortFormParasites =>
      'Tratamiento contra los parásitos: pregunta cuál';

  @override
  String get aroundWorldShortFormOtherVaccines =>
      'Otras vacunas: pregunta cuáles';

  @override
  String get aroundWorldShortFormOtherTests =>
      'Pruebas de otras enfermedades: pregunta cuáles';

  @override
  String get aroundWorldShortFormExam =>
      'Visita al veterinario poco antes de salir';

  @override
  String get aroundWorldShortFormBreeds =>
      'Razas no admitidas: pregunta cuáles';

  @override
  String get aroundWorldShortVetVisit => 'Habla del viaje con el veterinario';

  @override
  String get aroundWorldShortTransport =>
      'Pregunta las normas a la compañía y al alojamiento';

  @override
  String get aroundWorldShortLastCheck => 'Vuelve a mirar las webs oficiales';

  @override
  String aroundWorldPointFormCertificate(String country) {
    return '$country: podría hacer falta un certificado firmado por un veterinario oficial (no confirmado). El modelo lo fija $country: pídelo a la autoridad veterinaria.';
  }

  @override
  String aroundWorldPointFormAntibody(String country) {
    return '$country: podría hacer falta la prueba de anticuerpos contra la rabia (no confirmado). Pregunta a la autoridad veterinaria si lo necesitas y con qué antelación hacerlo.';
  }

  @override
  String aroundWorldPointFormPermit(String country) {
    return '$country: podría hacer falta un permiso de entrada (no confirmado). Pregunta cómo conseguirlo y con qué antelación. Si hace falta y no lo tienes, el animal puede ser detenido en la frontera.';
  }

  @override
  String aroundWorldPointFormQuarantine(String country) {
    return '$country: podría haber una cuarentena (no confirmado). Pregunta si afecta a tu animal, cuánto dura y cómo se reserva.';
  }

  @override
  String aroundWorldPointFormParasites(String country) {
    return '$country: podría hacer falta un tratamiento antiparasitario, anotado en el certificado (no confirmado). Pregunta qué tratamiento y cuánto antes de la salida.';
  }

  @override
  String aroundWorldPointFormOtherVaccines(String country) {
    return '$country: podrían hacer falta otras vacunas además de la antirrábica (no confirmado). Pregunta cuáles al veterinario y a la autoridad veterinaria.';
  }

  @override
  String aroundWorldPointFormOtherTests(String country) {
    return '$country: podrían hacer falta análisis de otras enfermedades (no confirmado). Pregunta cuáles y con qué antelación hay que hacerlos.';
  }

  @override
  String aroundWorldPointFormExam(String country) {
    return '$country: podría hacer falta una revisión del veterinario poco antes de la salida (no confirmado). Pregunta cuántos días antes.';
  }

  @override
  String aroundWorldPointFormBreeds(String country) {
    return '$country: algunas razas o cruces podrían no estar admitidos (no confirmado). Pregunta si tu animal puede entrar.';
  }

  @override
  String get aroundWorldFormsSource =>
      'Para muchos países fuera de la Unión Europea leemos el certificado que el gobierno de Eslovenia (gov.si) usa para quien sale de allí, y solo decimos de qué trata, con nuestras palabras: sirve para saber qué preguntar.';

  @override
  String aroundWorldSiteForm(String country) {
    return 'Ejemplo público de certificado para $country (de otro país de la UE)';
  }

  @override
  String aroundWorldSiteRead(String date) {
    return 'Leído por nosotros el $date';
  }

  @override
  String aroundWorldSiteFormYear(String country, String year) {
    return 'Ejemplo público de certificado de $year para $country (de otro país de la UE)';
  }

  @override
  String get travelTripsTitle => 'Tus viajes';

  @override
  String get travelTripNew => 'Nuevo viaje';

  @override
  String travelTripsShowAll(int count) {
    return 'Mostrar todos ($count)';
  }

  @override
  String get travelTripsShowLess => 'Mostrar menos';

  @override
  String get travelTripsFull =>
      'Ya tienes muchos viajes guardados: elimina uno para guardar otro.';

  @override
  String get travelTripSave => 'Crear la lista del viaje';

  @override
  String get travelTripOpen => 'Abrir la lista de este viaje';

  @override
  String get travelTripSaveAnother => 'Nueva lista para el mismo viaje';

  @override
  String travelTripProgress(int done, int total) {
    return '$done de $total hechas';
  }

  @override
  String get travelTripPartLeaving => 'En los últimos días';

  @override
  String get travelTripPartBack => 'Para volver';

  @override
  String get travelTripPartOwn => 'Tus líneas';

  @override
  String get travelTripAddRow => 'Añadir una línea';

  @override
  String get travelTripAddRowHint => 'Por ejemplo: transportín, cuenco';

  @override
  String get travelTripRowLabel => 'Texto de la línea';

  @override
  String get travelTripEditRow => 'Editar la línea';

  @override
  String get travelTripRowDeleted => 'Línea eliminada';

  @override
  String get travelTripUndo => 'Deshacer';

  @override
  String get travelTripMenu => 'Opciones del viaje';

  @override
  String get travelTripRename => 'Poner nombre al viaje';

  @override
  String get travelTripNameLabel => 'Nombre del viaje';

  @override
  String get travelTripChangeWho => 'Cambiar quién viaja';

  @override
  String get travelTripDelete => 'Eliminar el viaje';

  @override
  String get travelTripDeleteTitle => '¿Eliminar el viaje?';

  @override
  String get travelTripDeleteBody =>
      'También se borra su lista, con las líneas que has añadido. No se puede recuperar.';

  @override
  String get travelTripNewRow => 'Línea nueva';

  @override
  String travelTripRowsReopened(String names) {
    return 'Las líneas sobre $names están otra vez por hacer.';
  }

  @override
  String get travelTripRulesChanged =>
      'Las indicaciones han cambiado desde la última vez: mira las líneas nuevas.';

  @override
  String get travelTripOnlyHere =>
      'Los viajes guardados y sus listas se quedan solo en este dispositivo: no llegan a Quokka y se borran cuando cierras sesión.';

  @override
  String get aroundWorldSpeciesOther => 'Otro animal';

  @override
  String get aroundWorldNotice =>
      'Información general sobre las normas para viajar con tu mascota. Las normas cambian y cada país decide por sí mismo: antes de salir, consulta siempre con las autoridades veterinarias del país de partida y del de llegada y con la empresa de transporte. Quokka no garantiza que la información esté completa o actualizada y no anima a trasladar ni a importar animales: valora el viaje con tu veterinario, pensando ante todo en el bienestar de tu mascota.';

  @override
  String get aroundWorldFromLabel => 'Desde dónde sales';

  @override
  String get aroundWorldToLabel => 'A dónde vas';

  @override
  String get aroundWorldWhoLabel => 'A quién llevas contigo';

  @override
  String get aroundWorldCountryHint => 'Busca un país';

  @override
  String get aroundWorldCountryNone =>
      'No se ha encontrado ningún país. Escribe el país, no la ciudad, o solo las primeras letras.';

  @override
  String get aroundWorldSpeciesDog => 'Perro';

  @override
  String get aroundWorldSpeciesCat => 'Gato';

  @override
  String get aroundWorldSpeciesFerret => 'Hurón';

  @override
  String get aroundWorldSameCountry =>
      'Has elegido el mismo país de salida y de llegada: elige otro destino.';

  @override
  String aroundWorldResultHeader(String species, String from, String to) {
    return '$species: de $from a $to';
  }

  @override
  String aroundWorldOldCard(String date) {
    return 'Esta ficha se verificó el $date y puede haber cambiado. Consulta la fuente oficial antes de decidir nada.';
  }

  @override
  String get aroundWorldHiddenCard =>
      'Esta ficha no está actualizada y por ahora no la mostramos. Las normas oficiales están aquí:';

  @override
  String get aroundWorldOpenOfficial => 'Abrir la fuente oficial';

  @override
  String get aroundWorldNotATrip =>
      'Esta sección trata de los animales de compañía que viajan con su propietario, sin fines comerciales. Si el animal no viaja contigo, si se traslada para ser vendido, adoptado o entregado a otra persona, o si viajan muchos animales juntos, se aplican normas distintas y más estrictas: dirígete al servicio veterinario oficial de tu país (en Italia, el de la ASL) o a la autoridad veterinaria del país de destino. Aquí no podemos darte indicaciones.';

  @override
  String get aroundWorldTransport =>
      'Las normas de las empresas de transporte (aviones, barcos, trenes, autobuses) y de los alojamientos son distintas de las oficiales y cambian a menudo: no las incluimos. Pregunta siempre a la empresa antes de reservar. Quokka no es una agencia de viajes y no vende ni organiza viajes.';

  @override
  String get aroundWorldLocalCustoms =>
      'Costumbres y usos locales: aquí no los cubrimos. Sobre cómo se debe llevar a los animales (correa, bozal, razas prohibidas, locales públicos) solo indicamos las normas con fuente oficial; para lo demás, infórmate con las autoridades o los establecimientos del lugar.';

  @override
  String get aroundWorldTimes =>
      'Estos pasos tienen plazos precisos y algunos requieren semanas o meses: acuérdalos con tu veterinario con mucha antelación y comprueba las fechas con la autoridad del país de llegada.';

  @override
  String get aroundWorldFinal =>
      'Las normas oficiales prevalecen sobre este resumen. Antes de salir, consulta con el servicio veterinario oficial de tu país (en Italia, el de la ASL), con la autoridad veterinaria del país de destino y con la empresa de transporte.';

  @override
  String get aroundWorldInfoTitle => 'Qué hace y qué no hace esta página';

  @override
  String get aroundWorldInfoBody =>
      'Resume las normas oficiales para viajar con perros, gatos y hurones, con la fuente y la fecha de verificación. No es asesoramiento veterinario ni jurídico, no sustituye al servicio veterinario oficial ni a las autoridades del país de destino y no garantiza estar completo ni actualizado. No indica medicamentos ni dosis y no cubre costumbres locales sin fuente oficial, empresas de transporte, venta, adopción ni muchos animales juntos. No animamos a trasladar ni a importar animales.';

  @override
  String get aroundWorldReportError => 'Informar de un error';

  @override
  String aroundWorldMailSubject(String code) {
    return 'Error en una ficha de viaje ($code)';
  }

  @override
  String aroundWorldCheckedOn(String date) {
    return 'Verificado el $date';
  }

  @override
  String get aroundWorldOwnAdvice => 'Consejo de Quokka (no de la fuente)';

  @override
  String get aroundWorldBlockDocuments => 'Documentos';

  @override
  String get aroundWorldBlockMicrochip => 'Microchip';

  @override
  String get aroundWorldBlockCompulsoryVaccines => 'Vacunas obligatorias';

  @override
  String get aroundWorldBlockAntibodyTest => 'Prueba de anticuerpos';

  @override
  String get aroundWorldBlockRecommendedVaccines => 'Vacunas recomendadas';

  @override
  String get aroundWorldBlockDiseases => 'Enfermedades presentes';

  @override
  String get aroundWorldBlockMedicinesProtection =>
      'Medicamentos y protecciones';

  @override
  String get aroundWorldBlockLocalRules => 'Normas y conducta en el lugar';

  @override
  String get aroundWorldBlockReturn => 'Regreso';

  @override
  String get aroundWorldBlockSpreading => 'Para no propagar enfermedades';

  @override
  String get aroundWorldBlockVet => 'En el veterinario';

  @override
  String get aroundWorldBlockLimits => 'Qué no cubre esta ficha';

  @override
  String storeBillingSubscribeMonthly(String price) {
    return 'Mensual · $price';
  }

  @override
  String storeBillingSubscribeYearly(String price) {
    return 'Anual · $price';
  }

  @override
  String get storeBillingRestore => 'Restaurar compras';

  @override
  String get storeBillingManage => 'Gestionar la suscripción en la tienda';

  @override
  String get storeBillingPending =>
      'Pago pendiente de confirmación de la tienda.';

  @override
  String get storeBillingVerifying => 'Verificando la compra…';

  @override
  String get storeBillingVerified => 'Suscripción activa.';

  @override
  String get storeBillingFailed =>
      'No se pudo verificar la compra. Inténtalo más tarde: no se te cobrará dos veces.';

  @override
  String get storeBillingOwnedByOther =>
      'Esta compra está vinculada a otra cuenta de Quokka.';

  @override
  String get storeBillingUnavailable =>
      'Las compras en la tienda no están disponibles en este dispositivo.';

  @override
  String storeBillingCanceledUntil(String date) {
    return 'Renovación desactivada: activa hasta el $date';
  }

  @override
  String get storeBillingExpired => 'Suscripción caducada';

  @override
  String get storeBillingRefunded => 'Suscripción reembolsada o revocada';

  @override
  String get storeBillingPaymentIssue =>
      'Problema de pago: actualiza el método de pago en la tienda';

  @override
  String storeBillingTrialDaysLeft(String days) {
    return 'Prueba gratuita: quedan $days días';
  }

  @override
  String get storeBillingPricesFromStore =>
      'Los precios, la moneda y los impuestos son los que indica la tienda para tu país. La suscripción se renueva automáticamente hasta que la canceles en la tienda.';

  @override
  String storeBillingYearlySaving(int percent) {
    return 'Ahorras un $percent% frente al mensual';
  }

  @override
  String renewMonthly(String price, String date) {
    return '$price al mes (impuestos según la tienda de tu país). El plan se renueva automáticamente cada mes, el $date, hasta que lo canceles.';
  }

  @override
  String renewYearly(String price, String date) {
    return '$price al año (impuestos según la tienda de tu país). El plan se renueva automáticamente cada año, el $date, hasta que lo canceles.';
  }

  @override
  String renewCancelLine(String store) {
    return 'Puedes cancelar cuando quieras en Ajustes → Suscripción y pagos o en la tienda, y usas el plan hasta el final del periodo ya pagado. El pago y la renovación los gestiona $store.';
  }

  @override
  String get subscribeButton => 'Suscribirse y pagar';

  @override
  String get cancelButton => 'Cancelar la suscripción';

  @override
  String get cancelButtonNote =>
      'Se abre la página de la tienda donde cancelas. Usas el plan hasta el final del periodo ya pagado.';

  @override
  String get emergencyNoticeShort =>
      'Quokka no gestiona urgencias: ante una emergencia, acude de inmediato a un veterinario, a los servicios de emergencia o a una línea de ayuda de tu país. No esperes la respuesta de la aplicación.';

  @override
  String get firstChatTitle => 'Antes de tu primer chat';

  @override
  String get firstChatBody =>
      'Te responde una inteligencia artificial y puede equivocarse. Tus preguntas, limpiadas de los datos personales que reconocemos, van a Anthropic, nuestro proveedor de IA, con servidores en Estados Unidos: los detalles están en la política de privacidad. Quokka no gestiona urgencias: ante una emergencia, acude de inmediato a un veterinario, a los servicios de emergencia o a una línea de ayuda de tu país. No esperes la respuesta de la aplicación.';

  @override
  String get firstChatAccept => 'Acepto y empiezo el chat';

  @override
  String get firstChatPrivacyLink => 'Leer la política de privacidad';

  @override
  String get emergencyNoticeCheckbox =>
      'He entendido que Quokka no gestiona urgencias y no lo uso en caso de emergencia.';

  @override
  String get emergencyNoticeFullLink =>
      'Lee el texto completo en los Términos del servicio';

  @override
  String get emergencyNoticeDecline => 'No acepto';

  @override
  String get emergencyNoticeDeclineTitle =>
      'Sin esta confirmación no puedes usar el chat. El resto de la aplicación sigue disponible.';

  @override
  String get chatFixedLine => 'Responde una IA y puede cometer errores.';

  @override
  String get chatFixedLineMore => 'Más información';

  @override
  String get chatLinkWord => 'enlace';

  @override
  String get chatExportNotice =>
      'Responde una IA y puede equivocarse. No sustituye al veterinario ni gestiona urgencias: ante la duda, llámalo. No escribas datos sobre tu salud.';

  @override
  String get authRegisterCheckEmailTitle => 'Revisa tu correo';

  @override
  String authRegisterCheckEmailMessage(String email) {
    return 'Te hemos enviado un enlace de confirmación a $email. Ábrelo para activar la cuenta y luego inicia sesión. Si no lo encuentras, mira también en spam.';
  }

  @override
  String get authResendButton => 'Enviar el correo de nuevo';

  @override
  String authResendWait(String seconds) {
    return 'Podrás pedirlo de nuevo en $seconds s';
  }

  @override
  String get authResendSent =>
      'Correo enviado de nuevo. Revisa tu bandeja de entrada y el spam.';

  @override
  String get authErrorEmailUndeliverable =>
      'No podemos entregar el correo a esta dirección. Comprueba que esté bien escrita o usa otra.';

  @override
  String get authErrorLinkOtherDevice =>
      'Este enlace debe abrirse en el mismo dispositivo desde el que lo pediste. Si estabas confirmando tu dirección, ya está confirmada: inicia sesión con tu correo y tu contraseña. Si estabas restableciendo la contraseña, pide un enlace nuevo desde este dispositivo.';

  @override
  String get consentTextChanged =>
      'El texto cambió mientras lo leías. Vuelve a leerlo y acepta de nuevo.';

  @override
  String get consentUpdateApp =>
      'Para aceptar necesitas la versión más reciente de la aplicación: actualízala desde la tienda.';

  @override
  String get consentGateOtherOptions => 'Otras opciones';

  @override
  String petsCreateRefusedLimitFull(int limit) {
    return 'No se ha creado el perfil: tu plan permite $limit animales y ya están todos. Puedes mover a Recuerdos un animal que ya no está contigo o eliminar uno, y así se libera una plaza.';
  }

  @override
  String petsCreateRefusedLimitUpgrade(int limit, String plan) {
    return 'No se ha creado el perfil: tu plan permite $limit animales y ya están todos. Puedes liberar una plaza (Recuerdos o eliminar un animal) o pasar al plan $plan en Ajustes → Suscripción y pagos.';
  }

  @override
  String get aroundWorldAskHomeVetItaly =>
      'El servicio veterinario de tu ASL: los documentos para salir y lo que necesita tu animal.';

  @override
  String aroundWorldAskHomeVet(String country) {
    return 'La autoridad veterinaria de $country, de donde sales: los documentos para salir.';
  }

  @override
  String aroundWorldAskDestination(String country) {
    return 'La autoridad veterinaria de $country: decide qué hace falta para entrar.';
  }

  @override
  String aroundWorldAskEmbassy(String country) {
    return 'La embajada o el consulado de $country en tu país: pueden indicarte la oficina adecuada.';
  }

  @override
  String aroundWorldWhoCount(int chosen, int total) {
    return '$chosen de $total elegidos';
  }

  @override
  String get travelTripForAll => 'Para todos, una sola vez';

  @override
  String get travelTripPartFirst => 'Ahora: pregunta y decide';

  @override
  String get travelTripPartPrepare =>
      'Meses o semanas antes: microchip, vacuna, análisis';

  @override
  String get aroundWorldWhenVetVisit =>
      'El primer paso, en cuanto decidas viajar';

  @override
  String get aroundWorldWhenRabies =>
      'A partir de las 12 semanas de edad; vale tras al menos 21 días (norma UE)';

  @override
  String get aroundWorldWhenAntibody =>
      'Al menos 4 meses de la vacuna al certificado: toma tras 30 días, luego 90 días (norma UE)';

  @override
  String get aroundWorldWhenReturnAntibody =>
      'Antes de salir de la UE: toma al menos 30 días después de la vacuna (norma UE)';

  @override
  String get aroundWorldWhenCertificate =>
      'Como máximo 10 días antes del control a la entrada (norma UE)';

  @override
  String get aroundWorldWhenTapeworm =>
      'De 24 a 120 horas antes de la entrada, donde se exige (norma UE)';

  @override
  String get aroundWorldWhenPuppies =>
      'La vacuna se pone a partir de las 12 semanas de edad (norma UE)';

  @override
  String get aroundWorldWhenTransport => 'Antes de reservar';

  @override
  String get aroundWorldWhenAsk =>
      'Pregúntalo cuanto antes: los plazos los fija el país';

  @override
  String get aroundWorldAskTitle => 'A quién preguntar';

  @override
  String get petAvatarTitle => 'Avatar';

  @override
  String petAvatarIntro(String name) {
    return 'Dibuja a $name eligiendo formas y colores: se moverá aquí y podrá ocupar el lugar de la foto. Se guarda con su perfil.';
  }

  @override
  String get petAvatarCreate => 'Crear avatar';

  @override
  String get petAvatarEdit => 'Editar avatar';

  @override
  String petAvatarOf(String name) {
    return 'Avatar de $name';
  }

  @override
  String get petAvatarShow => 'Mostrarlo en lugar de la foto';

  @override
  String get petAvatarShowHint => 'La foto sigue guardada.';

  @override
  String get petAvatarRemove => 'Eliminar avatar';

  @override
  String petAvatarRemoveTitle(String name) {
    return '¿Eliminar el avatar de $name?';
  }

  @override
  String get petAvatarNotSaved =>
      'El cambio del avatar no se ha guardado. Inténtalo de nuevo.';

  @override
  String get petAvatarOther =>
      'El avatar guardado no se puede mostrar con este perfil. Si guardas uno nuevo, lo sustituye.';

  @override
  String get petAvatarPlay => 'Iniciar la animación';

  @override
  String get petAvatarPause => 'Detener la animación';

  @override
  String get petAvatarUndo => 'Deshacer el último cambio';

  @override
  String get petAvatarRedo => 'Rehacer el cambio';

  @override
  String get petAvatarRandom => 'Probar una combinación al azar';

  @override
  String get petAvatarModels => 'Empieza con un ejemplo';

  @override
  String petAvatarModel(int number) {
    return 'Ejemplo $number';
  }

  @override
  String get petAvatarTabBody => 'Cuerpo';

  @override
  String get petAvatarTabFace => 'Cara';

  @override
  String get petAvatarTabCoat => 'Pelaje';

  @override
  String get petAvatarTabMarks => 'Manchas';

  @override
  String get petAvatarBuildLabel => 'Forma del cuerpo';

  @override
  String get petAvatarFurLabel => 'Pelo';

  @override
  String get petAvatarProportionsLabel => 'Proporciones';

  @override
  String get petAvatarProportionHeight => 'Altura';

  @override
  String get petAvatarProportionWidth => 'Anchura';

  @override
  String get petAvatarProportionHead => 'Cabeza';

  @override
  String get petAvatarTailLabel => 'Forma de la cola';

  @override
  String get petAvatarHeadLabel => 'Forma de la cara';

  @override
  String get petAvatarSideLabel => 'Lado del animal';

  @override
  String get petAvatarSideHint =>
      'Su derecha está a la izquierda de la pantalla.';

  @override
  String get petAvatarEarLabel => 'Oreja';

  @override
  String get petAvatarNotch => 'Muesca en el borde';

  @override
  String get petAvatarEarColor => 'Color de la oreja';

  @override
  String get petAvatarIrisLabel => 'Color del ojo';

  @override
  String get petAvatarBothSides => 'Copiar al otro lado';

  @override
  String get petAvatarBaseColor => 'Color principal';

  @override
  String get petAvatarMarkColor => 'Color de manchas, pecho y lista';

  @override
  String get petAvatarChestLabel => 'Pecho';

  @override
  String get petAvatarBlazeLabel => 'Lista en la cara';

  @override
  String get petAvatarTailColor => 'Color de la cola';

  @override
  String get petAvatarTipLabel => 'Punta de la cola';

  @override
  String get petAvatarMarksHint =>
      'Toca una mancha para añadirla y muévela con los controles.';

  @override
  String get petAvatarMarkPlaceX => 'Horizontal';

  @override
  String get petAvatarMarkPlaceY => 'Vertical';

  @override
  String get petAvatarMarkPlaceScale => 'Tamaño';

  @override
  String get petAvatarMarkRemove => 'Quitar la mancha';

  @override
  String get petAvatarLongFurNote =>
      'Esta forma necesita pelo largo: ahora es largo.';

  @override
  String get petAvatarShortFurNote =>
      'Con el pelo corto ya no hay mechones, melena ni gorguera.';

  @override
  String get petAvatarBodyAthletic => 'Atlético';

  @override
  String get petAvatarBodyLow => 'Bajo';

  @override
  String get petAvatarBodyPowerful => 'Macizo';

  @override
  String get petAvatarBodySlender => 'Esbelto';

  @override
  String get petAvatarBodyCompact => 'Compacto';

  @override
  String get petAvatarBodyStocky => 'Robusto';

  @override
  String get petAvatarBodyDwarf => 'Enano';

  @override
  String get petAvatarBodyLop => 'Belier';

  @override
  String get petAvatarBodyLion => 'Cabeza de león';

  @override
  String get petAvatarHeadTapered => 'Alargada';

  @override
  String get petAvatarHeadBroad => 'Ancha';

  @override
  String get petAvatarHeadShepherd => 'En cuña';

  @override
  String get petAvatarHeadWedge => 'Afilada';

  @override
  String get petAvatarHeadRound => 'Redonda';

  @override
  String get petAvatarHeadTufted => 'Con mechones';

  @override
  String get petAvatarHeadButton => 'Corta';

  @override
  String get petAvatarHeadFull => 'Llena';

  @override
  String get petAvatarHeadMane => 'Con melena';

  @override
  String get petAvatarHeadPouch => 'Mofletes llenos';

  @override
  String get petAvatarHeadFine => 'Fina';

  @override
  String get petAvatarEarDrop => 'Caída';

  @override
  String get petAvatarEarUpright => 'Erguida';

  @override
  String get petAvatarEarFolded => 'Doblada';

  @override
  String get petAvatarEarHigh => 'Alta';

  @override
  String get petAvatarEarRound => 'Redondeada';

  @override
  String get petAvatarEarShort => 'Corta';

  @override
  String get petAvatarEarSpoon => 'Corta';

  @override
  String get petAvatarEarLance => 'Larga';

  @override
  String get petAvatarEarPendant => 'Caída';

  @override
  String get petAvatarEarCup => 'En copa';

  @override
  String get petAvatarEarPetal => 'Plegada';

  @override
  String get petAvatarEarDisc => 'Redonda';

  @override
  String get petAvatarTailSaber => 'En sable';

  @override
  String get petAvatarTailCurl => 'Enroscada';

  @override
  String get petAvatarTailFeather => 'Con flecos';

  @override
  String get petAvatarTailSlim => 'Fina';

  @override
  String get petAvatarTailCurved => 'Curva';

  @override
  String get petAvatarTailPlume => 'De pluma';

  @override
  String get petAvatarDetailShort => 'Corto';

  @override
  String get petAvatarDetailLong => 'Largo';

  @override
  String get petAvatarDetailNone => 'Sin';

  @override
  String get petAvatarDetailSlim => 'Fino';

  @override
  String get petAvatarDetailRuff => 'Gorguera';

  @override
  String get petAvatarDetailThin => 'Fina';

  @override
  String get petAvatarDetailWide => 'Ancha';

  @override
  String get petAvatarDetailSolid => 'Lisa';

  @override
  String get petAvatarDetailContrast => 'De contraste';

  @override
  String get petAvatarMarkEyePatch => 'Ojo';

  @override
  String get petAvatarMarkHalfMuzzle => 'Mejilla';

  @override
  String get petAvatarMarkFlankOval => 'Flanco';

  @override
  String get petAvatarMarkSock => 'Pata';

  @override
  String get petAvatarSideRight => 'Derecha';

  @override
  String get petAvatarSideLeft => 'Izquierda';

  @override
  String petAvatarMarkOnSide(String mark, String side) {
    return '$mark: $side';
  }

  @override
  String get petAvatarColorAuto => 'Automático';

  @override
  String get petAvatarColorInk => 'Petróleo';

  @override
  String get petAvatarColorPaper => 'Blanco';

  @override
  String get petAvatarColorBlack => 'Negro';

  @override
  String get petAvatarColorAsh => 'Ceniza';

  @override
  String get petAvatarColorTaupe => 'Taupe';

  @override
  String get petAvatarColorCocoa => 'Cacao';

  @override
  String get petAvatarColorChestnut => 'Castaño';

  @override
  String get petAvatarColorTawny => 'Leonado';

  @override
  String get petAvatarColorHoney => 'Miel';

  @override
  String get petAvatarColorCream => 'Crema';

  @override
  String get petAvatarColorSage => 'Verde claro';

  @override
  String get petAvatarColorDeepSage => 'Verde oscuro';

  @override
  String get dosesToMark => 'Por marcar';

  @override
  String dosesGivenAt(String time) {
    return 'Dada a las $time';
  }

  @override
  String dosesGivenOn(String when) {
    return 'Dada: $when';
  }

  @override
  String get dosesNotGiven => 'No dada';

  @override
  String get dosesUnknown => 'No me acuerdo';

  @override
  String dosesMovedTo(String time) {
    return 'Movida a las $time';
  }

  @override
  String get dosesYesGiven => 'Sí, dada';

  @override
  String get dosesWhenGiven => '¿Cuándo la diste?';

  @override
  String dosesAtTime(String time) {
    return 'A las $time';
  }

  @override
  String dosesNowAt(String time) {
    return 'Ahora, a las $time';
  }

  @override
  String get dosesOtherTime => 'Otra hora';

  @override
  String get dosesRemindLater => 'Recuérdamelo más tarde';

  @override
  String dosesOpensAt(String time) {
    return 'Podrás marcarla a partir de las $time.';
  }

  @override
  String dosesOpensOn(String day, String time) {
    return 'Podrás marcarla a partir del $day, a las $time.';
  }

  @override
  String get dosesMoveOne => 'Mover solo esta dosis';

  @override
  String get dosesMoveHint =>
      'El cambio solo vale en este teléfono. Las demás dosis mantienen su hora.';

  @override
  String dosesMoveRange(String from, String to) {
    return 'Elige una hora entre las $from y las $to.';
  }

  @override
  String get dosesOpenCourse => 'Abrir el tratamiento';

  @override
  String get dosesChangeTime => 'Cambiar la hora';

  @override
  String dosesAlreadyGiven(String time) {
    return 'Ya marcada a las $time desde otro teléfono.';
  }

  @override
  String dosesPast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosis por marcar',
      one: '1 dosis por marcar',
    );
    return 'Días anteriores: $_temp0';
  }

  @override
  String dosesYesterdayAt(String time) {
    return 'Ayer $time';
  }

  @override
  String get dosesAllUnknown => 'Marcar todas «No me acuerdo»';

  @override
  String get dosesEarlierTitle => 'Días anteriores';

  @override
  String dosesTodayCount(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'dadas',
      one: 'dada',
    );
    return 'Hoy: $done de $total $_temp0';
  }

  @override
  String get dosesTimeAhead => 'Esa hora aún no ha llegado.';

  @override
  String get homeTodayAllMarked => 'Hoy: todo marcado';

  @override
  String homeTodayToMark(int count) {
    return '$count por marcar';
  }

  @override
  String homeTodayNextAt(String time) {
    return 'próxima a las $time';
  }
}
