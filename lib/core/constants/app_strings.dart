class AppStrings {
  AppStrings._();

  static const String loginWelcomeTitle = 'Bienvenido de nuevo';
  static const String loginWelcomeSubtitle =
      'Accede a tus reservas y gestión de socios';

  static const String loginDniHint = 'DNI';
  static const String loginPasswordHint = 'Contraseña';

  static const String loginDniRequired = 'Ingresá tu DNI';
  static const String loginPasswordRequired = 'La contraseña es requerida';

  static const String loginInvalidCredentials =
      'DNI o contraseña incorrectos. Verificá los datos e intentá de nuevo.';
  static const String loginInvalidData = 'Revisá los datos ingresados.';
  static const String networkErrorMessage =
      'No pudimos conectarnos. Revisá tu conexión e intentá de nuevo.';
  static const String serverErrorMessage =
      'Tuvimos un problema. Intentá de nuevo en unos minutos.';
  static const String loginNetworkError = networkErrorMessage;
  static const String loginServerError = serverErrorMessage;

  static const String loginSubmitButton = 'Ingresar';
  static const String loginForgotPassword = '¿Olvidaste tu contraseña?';
  static const String forgotPasswordTitle = '¿Olvidaste tu contraseña?';
  static const String forgotPasswordAskAdmin =
      'Si sos administrador, pedile al administrador principal una contraseña nueva.';
  static const String forgotPasswordMember =
      'Si sos socio, consultá en la administración del club.';
  static const String forgotPasswordBack = 'Volver al ingreso';
  static const String loginSessionExpiredTitle = 'Tu sesión venció';
  static const String loginSessionExpiredMessage =
      'Por seguridad cerramos la sesión. Ingresá de nuevo para continuar.';
  static const String loginSessionUnverifiedTitle =
      'No pudimos verificar tu sesión';
  static const String loginSessionUnverifiedMessage =
      'Revisá tu conexión e ingresá de nuevo.';

  static const String passwordShowAction = 'Mostrar contraseña';
  static const String passwordHideAction = 'Ocultar contraseña';

  static const String splashLoading = 'Preparando tu sesión…';

  static const String roleBadgeAdmin = 'ADMINISTRADOR';
  static const String roleBadgeSuperAdmin = 'SUPER ADMIN';

  static const String adminTabHome = 'Inicio';
  static const String adminTabMembers = 'Socios';
  static const String adminTabProfile = 'Perfil';

  static const String comingSoonBadge = 'Próximamente';

  static const String adminHomeTitle = 'Inicio';
  static const String adminHomeSummaryTitle = 'Resumen general';
  static const String adminHomeTotalMembers = 'Total de socios';
  static const String adminHomeOverdueMembers = 'Socios en mora';
  static const String adminHomeSummaryErrorTitle =
      'No pudimos cargar el resumen del club';
  static const String adminHomeQuickAccessTitle = 'Accesos rápidos';
  static const String upcomingReservationsTitle = 'Próximos turnos';
  static const String upcomingReservationsSeeAgenda = 'Ver agenda';
  static const String upcomingReservationsOpenAgenda =
      'Próximos turnos de hoy. Ver agenda';
  static const String upcomingReservationsNoneLeft = 'No hay más turnos hoy.';
  static const String upcomingReservationsErrorTitle =
      'No pudimos cargar los turnos de hoy';
  static const String reservationRequestsTitle = 'Solicitudes de reserva';
  static const String reservationRequestsOpen =
      'Solicitudes de reserva pendientes. Revisar';
  static const String reservationRequestsReview = 'Revisar';
  static const String reservationRequestsErrorTitle =
      'No pudimos cargar las solicitudes de reserva';
  static const String reservationRequestsEmptyTitle = 'No hay solicitudes';
  static const String reservationRequestsEmptyHint =
      'Cuando un socio pida una cancha, la vas a ver acá para aprobarla o rechazarla.';
  static const String reservationApprove = 'Aprobar';
  static const String reservationApproved = 'Reserva aprobada';
  static const String reservationReject = 'Rechazar';
  static const String reservationRejectConfirm = 'Rechazar solicitud';
  static const String reservationRejected = 'Solicitud rechazada';
  static const String reservationRequestStarted = 'El horario ya pasó';
  static const String reservationRequestSlotUnavailable =
      'Ese horario ya no está libre o la solicitud ya se resolvió.';
  static const String reservationRequestNotApprovable =
      'Esta solicitud ya no se puede aprobar. Rechazala para que el socio tenga respuesta.';
  static const String reservationRequestAlreadyResolved =
      'Esta solicitud ya se resolvió.';

  static String reservationRequestsCount(int count) =>
      count == 1 ? '1 solicitud pendiente' : '$count solicitudes pendientes';

  static String reservationRejectTitle(String name) =>
      '¿Rechazar la solicitud de $name?';

  static String reservationRejectMessage(String court, String when) =>
      '$court, $when. El socio ve la solicitud rechazada.';

  static String reservationApproveSemantics(String hours, String holder) =>
      'Aprobar $hours, $holder';

  static String reservationRejectSemantics(String hours, String holder) =>
      'Rechazar $hours, $holder';

  static const String adminHomeNewMemberAccess = 'Nuevo socio';
  static const String adminHomeRegisterPaymentAccess = 'Registrar pago';

  static const String adminMembersTitle = 'Socios';
  static const String adminMembersSearchHint =
      'Buscar socio por nombre o DNI...';
  static const String adminMembersFilterAll = 'Todos';
  static const String adminMembersFilterOverdue = 'En mora';
  static const String adminMembersFilterInactive = 'Inactivos';
  static const String adminMembersErrorTitle =
      'No pudimos cargar el listado de socios';
  static const String adminMembersEmptyRoster =
      'Todavía no hay socios cargados en el club.';
  static const String adminMembersEmptyOverdue =
      'Ningún socio está en mora. Todas las cuotas están al día.';
  static const String adminMembersEmptyInactive =
      'Ningún socio está dado de baja.';
  static const String adminMembersEmptySearch =
      'Ningún socio coincide con la búsqueda.';
  static const String adminMembersClearSearch = 'Limpiar búsqueda';
  static const String adminMembersSearchInactive = 'Ver en Inactivos';
  static const String adminMembersTabMembers = 'Socios';
  static const String adminMembersTabFamilyGroups = 'Grupos familiares';
  static const String familyGroupsSearchHint = 'Buscar grupo o integrante...';
  static const String familyGroupsErrorTitle =
      'No pudimos cargar los grupos familiares';
  static const String familyGroupsEmpty = 'Todavía no hay grupos familiares.';
  static const String familyGroupsBuildAction = 'Armar grupo';
  static const String familyGroupStartQuestion = '¿Para qué socio es el grupo?';
  static const String familyGroupStartNoCandidates =
      'Todos los socios activos ya están en un grupo.';
  static const String familyGroupsEmptySearch =
      'Ningún grupo coincide con la búsqueda.';
  static const String familyGroupsNoMembers = 'Sin integrantes';
  static const String adminMembersCreateMember = 'Crear socio';

  static const String memberStatusInactive = 'Inactivo';
  static const String memberStatusOverdue = 'En mora';
  static const String memberEditAction = 'Editar socio';
  static const String memberOpenLedgerHint = 'Ver socio';

  static const String memberFormCreateTitle = 'Nuevo socio';
  static const String memberFormEditTitle = 'Editar socio';
  static const String memberFormFirstName = 'Nombre';
  static const String memberFormLastName = 'Apellido';
  static const String memberFormDni = 'DNI (opcional)';
  static const String memberFormPhone = 'Teléfono (opcional)';
  static const String memberFormEmail = 'Email (opcional)';
  static const String memberFormRequiredField = 'Este dato es obligatorio';
  static const String memberFormTooLong = 'Es demasiado largo';
  static const String memberFormDniOnlyDigits = 'El DNI solo lleva números';
  static const String dniInvalidLength = 'El DNI tiene entre 6 y 8 números';
  static const String memberFormMalformedEmail =
      'Revisá el email: le falta el @ o el dominio';
  static const String memberFormDniTaken =
      'Ya hay otro socio o una cuenta del club con este DNI';
  static const String memberFormDniRequiredByAccount =
      'Tiene cuenta para la app: el DNI no se puede borrar';
  static const String memberFormNameTaken =
      'Ya hay un socio con este nombre y apellido en el club';
  static const String memberFormDniOrNameTaken =
      'Ya hay un socio con este DNI o con este nombre y apellido';
  static const String memberFormSaveCreation = 'Crear socio';
  static const String memberFormSaveEdition = 'Guardar cambios';
  static const String memberFormCreated = 'Socio creado';
  static const String memberFormUpdated = 'Cambios guardados';
  static const String memberFormDiscardTitle = '¿Descartar los cambios?';
  static const String memberFormDiscardMessage =
      'Lo que cargaste en el formulario no se va a guardar.';
  static const String memberFormDiscardAction = 'Descartar';
  static const String memberFormKeepEditingAction = 'Seguir editando';

  static const String memberDeactivateAction = 'Dar de baja';
  static const String memberReactivateAction = 'Reactivar socio';
  static const String memberDeactivated = 'Socio dado de baja';
  static const String memberReactivated = 'Socio reactivado';
  static const String memberDeactivateConfirmMessage =
      'Deja de contar como socio activo y su cuota deja de figurar. Se cancelan sus reservas desde ahora y sus turnos fijos. Podés reactivarlo cuando quieras, pero eso no las recupera.';
  static const String memberReactivateConfirmMessage =
      'Vuelve a contar como socio activo y su cuota vuelve a figurar.';

  static String memberDeactivateConfirmTitle(String fullName) =>
      '¿Dar de baja a $fullName?';

  static String memberReactivateConfirmTitle(String fullName) =>
      '¿Reactivar a $fullName?';

  static const List<String> monthNames = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];
  static const List<String> monthAbbreviations = [
    'Ene',
    'Feb',
    'Mar',
    'Abr',
    'May',
    'Jun',
    'Jul',
    'Ago',
    'Sep',
    'Oct',
    'Nov',
    'Dic',
  ];

  static const String paymentMethodCash = 'Efectivo';
  static const String paymentMethodTransfer = 'Transferencia';
  static const String paymentMethodOther = 'Otro';

  static const String memberUpToDateBadge = 'Al día';

  static String memberDni(String dni) => 'DNI $dni';

  static const String memberWithoutDni = 'Sin DNI';

  static String daysOverdueBadge(int days) =>
      days == 1 ? '1 día de mora' : '$days días de mora';

  static const String paymentPickerTitle = 'Registrar pago';
  static const String paymentPickerQuestion =
      '¿A qué socio le registrás el pago?';
  static const String paymentPickerSearchHint = 'Buscar por nombre o DNI';
  static const String paymentViewMember = 'Ver socio';

  static String paymentRegisteredFor(String announcement, String member) =>
      '$announcement · $member';
  static const String paymentPickerNoMembers =
      'Todavía no hay socios activos en el club.';

  static String paymentPickerOverdueSection(int count) =>
      'EN MORA · $count';

  static String paymentPickerUpToDateSection(int count) => 'AL DÍA · $count';

  static const String ledgerTitle = 'Socio';
  static const String ledgerUpToDate = 'Cuota al día';
  static const String ledgerInactive = 'Socio inactivo';
  static const String ledgerNeverPaid = 'Todavía no tiene pagos';
  static const String ledgerHistoryTitle = 'Historial de pagos';
  static const String ledgerEmptyTitle = 'Sin pagos registrados';
  static const String ledgerRegisterAction = 'Registrar pago';
  static const String ledgerRegisterFirstAction = 'Registrar primer pago';
  static const String ledgerInactiveHint =
      'Para registrarle pagos, primero reactivalo desde «Editar socio».';
  static const String ledgerOfflineTitle = 'Sin conexión';
  static const String ledgerOfflineMessage =
      'No pudimos cargar las cuotas de este socio. Revisá la conexión y probá de nuevo.';
  static const String ledgerServerErrorTitle = 'No pudimos cargar las cuotas';
  static const String ledgerServerErrorMessage =
      'El sistema del club tuvo un problema. No es tu conexión: probá de nuevo en unos minutos.';
  static const String ledgerMissingTitle = 'No encontramos a este socio';
  static const String ledgerMissingMessage =
      'Ya no figura en el padrón del club. No se registró ningún pago. Volvé al listado para ver los datos actualizados.';
  static const String ledgerMissingAction = 'Volver a Socios';
  static const String familyGroupMemberMissingMessage =
      'Ya no figura en el padrón del club. Volvé para ver los datos actualizados.';
  static const String ledgerNewTag = 'NUEVO';

  static String ledgerLastPaid(String month) => 'Último mes pago: $month';

  static String ledgerOverdueSince(String month) => 'Desde el 1° de $month';


  static String ledgerRegisterMonthAction(String month) =>
      'Registrar cuota de $month';

  static const String paymentPaidByUnknownRelative =
      'otro integrante del grupo familiar';
  static const String paymentVoidedTag = 'ANULADO';
  static const String paymentVoidNoReason = 'Sin motivo';

  static String paymentMethodAndDay(String method, String day) =>
      '$method · cargado el $day';

  static String paymentPaidBy(String payer) => 'Pagó $payer';

  static String paymentPayerMember(String name) => '$name (socio)';

  static String paymentPayerRelative(String name) => '$name (familiar)';

  static String paymentVoidedOn(String day) => 'Anulado el $day';

  static String paymentVoidReason(String reason) => 'Motivo: $reason';

  static String paymentRowSemantics(String month, String amount) =>
      'Pago de $month, $amount. Ver detalle';

  static const String paymentDetailAmount = 'Importe';
  static const String paymentDetailMethod = 'Medio';
  static const String paymentDetailPayer = 'Pagó';
  static const String paymentDetailRecordedOn = 'Cargado el';
  static const String paymentDetailVoidAction = 'Anular este pago';
  static const String closeAction = 'Cerrar';

  static String paymentDetailTitle(String month) => 'Pago de $month';

  static const String voidPaymentEffect =
      'Ese mes vuelve a figurar impago y la mora se recalcula.';
  static const String voidPaymentReasonLabel = 'Motivo (opcional)';
  static const String voidPaymentReasonHint =
      'Ej.: se cargó en el socio equivocado';
  static const String voidPaymentConfirmAction = 'Anular pago';
  static const String voidPaymentAlreadyVoided =
      'Otro administrador ya había anulado este pago. Actualizamos el historial.';

  static String voidPaymentTitle(String month) => '¿Anular el pago de $month?';

  static String voidPaymentDone(String month) =>
      'Pago de $month anulado. La mora se recalculó.';

  static const String registerPaymentTitle = 'Registrar pago';
  static const String registerPaymentMonthsTitle = '¿Qué meses paga?';
  static const String registerPaymentPreviousYear = 'Año anterior';
  static const String registerPaymentNextYear = 'Año siguiente';
  static const String registerPaymentMonthPaid = 'Pagado';
  static const String registerPaymentMonthChosen = 'Elegido';
  static const String registerPaymentAmountLabel = 'Importe por mes';
  static const String registerPaymentAmountWithoutFee =
      'El club no tiene cuota cargada: escribí el importe.';
  static const String registerPaymentTotalLabel = 'Total';
  static const String registerPaymentMethodTitle = 'Medio de pago';
  static const String registerPaymentPayerTitle = '¿Quién pagó?';
  static const String registerPaymentPayerPick = 'Elegí quién está pagando.';
  static const String registerPaymentPayerRequired =
      'Falta elegir quién pagó.';
  static const String registerPaymentPayerSelf = 'El socio';
  static const String registerPaymentPayerRelative = 'Grupo familiar';
  static const String registerPaymentNoMonths = 'Ningún mes elegido';
  static const String registerPaymentIncomplete =
      'Falta elegir al menos un mes y el importe.';
  static const String registerPaymentReviewAction = 'Revisar y confirmar';
  static const String registerPaymentOfflineTitle = 'Sin conexión.';
  static const String registerPaymentOfflineMessage =
      'El pago no se registró. Tus datos siguen cargados: cuando vuelva la señal, tocá «Reintentar».';
  static const String registerPaymentUnconfirmedTitle =
      'No sabemos si el pago se registró.';
  static const String registerPaymentUnconfirmedMessage =
      'El servidor no respondió. Al reintentar revisamos el historial, así no se carga dos veces.';
  static const String registerPaymentInactiveTitle =
      'Este socio está dado de baja';
  static const String registerPaymentPayerLeftGroup =
      'La persona elegida ya no está en el grupo familiar del socio, así que no puede figurar como quien pagó. Actualizamos la lista: elegí de nuevo.';
  static const String confirmPaymentTitle = 'Confirmá el pago';
  static const String confirmPaymentAmount = 'Importe por mes';
  static const String confirmPaymentPayer = 'Pagó';
  static const String confirmPaymentSkipped = 'No se cobra';
  static const String confirmPaymentSkippedReason = 'Ya tiene pagos esos meses';
  static const String confirmPaymentBackAction = 'Volver a editar';
  static const String registerPaymentFamilyTitle = 'Grupo familiar';
  static const String registerPaymentFamilyToggle = 'Pagar por todo el grupo';
  static const String registerPaymentFamilyLoadFailed =
      'No pudimos revisar los pagos del grupo, y sin eso no sabemos qué meses le faltan a cada uno.';
  static const String registerPaymentFamilyNothingToCharge =
      'Ya tiene pagos esos meses: no se le cobra';
  static const String registerPaymentFamilyNothingLeft =
      'Ningún socio elegido tiene meses para cobrar.';
  static const String familyPaymentAlreadyPaid =
      'Esos meses ya figuran pagos para todos los socios elegidos. Actualizamos la lista: no queda nada para cobrar.';
  static const String familyPaymentMonthsCollected =
      'Otro administrador cobró alguno de esos meses mientras tanto, así que no se registró ningún pago. Actualizamos lo que se le cobra a cada uno: revisalo y volvé a registrar.';
  static const String familyPaymentPayerLeft =
      'Quien figuraba como pagador ya no está en el grupo: quién pagó vuelve al socio.';
  static const String familyPaymentReviewAndRetry =
      'No se registró ningún pago. Revisá lo que se le cobra a cada uno y volvé a registrar.';

  static String monthCount(int count) => count == 1 ? '1 mes' : '$count meses';




  static String registerPaymentAmountTimesMonths(
    String months,
    String amount,
  ) =>
      '$months × $amount';

  static String registerPaymentReviewWithTotal(String total) =>
      'Revisar y confirmar · $total';

  static String registerPaymentMonthsAlreadyPaid(String months) =>
      '$months ya figura pago: otro administrador lo cargó mientras completabas el formulario. Lo quitamos de la selección y actualizamos el total. Revisá antes de confirmar.';

  static String confirmPaymentSummary(String fees, String method) =>
      '$fees · $method';

  static String confirmPaymentAction(String total) =>
      'Confirmar pago de $total';

  static String paymentRegistered(String months, String total) =>
      'Pago registrado: $months · $total';

  static String feeCount(int count) => count == 1 ? '1 cuota' : '$count cuotas';

  static String memberCount(int count) =>
      count == 1 ? '1 socio' : '$count socios';

  static String registerPaymentFamilyCharges(String months) =>
      'Se le cobra: $months';

  static String registerPaymentFamilyInactiveLeftOut(String names) =>
      'No se incluyen los integrantes dados de baja: $names.';

  static String registerPaymentFamilySummary(String months, String members) =>
      '$months · $members';

  static String familyPaymentRegistered(String members, String total) =>
      'Pago registrado para $members del grupo · $total';

  static String familyPaymentRelativesLeft(String names, int count) => count == 1
      ? '$names ya no figura entre los integrantes activos del grupo, así que no se le cobró.'
      : '$names ya no figuran entre los integrantes activos del grupo, así que no se les cobró.';

  static String monthsInYear(String months, int year) => '$months de $year';

  static String listed(String head, String last) => '$head y $last';

  static String monthsListed(String head, String last) => listed(head, last);

  static String monthsRange(int count, String from, String to) =>
      '$count meses, de $from a $to';

  static String monthsSpread(int count, String from, String to) =>
      '$count meses, entre $from y $to';

  static const String familyGroupSectionLabel = 'Grupo familiar';
  static const String familyGroupNone = 'Sin grupo familiar';
  static const String familyGroupNoneHint =
      'Armalo si un familiar le paga la cuota.';
  static const String familyGroupBuildAction = 'Armar grupo familiar';
  static const String familyGroupFallbackName = 'Grupo familiar';
  static const String familyGroupOpenHint = 'Ver grupo';

  static String familyGroupWithOne(String name) => 'Con $name';

  static String familyGroupWithTwo(String first, String second) =>
      'Con $first y $second';

  static String familyGroupWithThree(
    String first,
    String second,
    String third,
  ) =>
      'Con $first, $second y $third';

  static String familyGroupWithMore(String first, String second, int more) =>
      'Con $first, $second y $more más';

  static String familyGroupMemberCount(int count) =>
      count == 1 ? '1 integrante' : '$count integrantes';

  static String familyGroupDefaultName(String lastName) => 'Familia $lastName';

  static const String familyGroupPickerBuildTitle = 'Armar grupo familiar';
  static const String familyGroupPickerAddTitle = 'Sumar al grupo';
  static const String familyGroupPickerOthers = 'OTROS SOCIOS';
  static const String familyGroupPickerEmptyHint =
      'Los socios dados de baja no aparecen.';
  static const String familyGroupPickerNoCandidates =
      'No hay otros socios activos para sumar.';
  static const String familyGroupPickerErrorTitle =
      'No pudimos cargar los socios';

  static String familyGroupPickerBuildPrompt(String memberName) =>
      '¿Con quién arma el grupo $memberName?';

  static String familyGroupPickerAddPrompt(String groupName) =>
      '¿A quién sumás a $groupName?';

  static String familyGroupPickerSameSurname(int count) =>
      'MISMO APELLIDO · $count';

  static String familyGroupMembershipChip(String groupName) => 'En $groupName';

  static String familyGroupPickerEmpty(String query) =>
      'No encontramos socios activos con «$query»';

  static const String familyGroupConfirmBuildTitle = 'Armar el grupo familiar';
  static const String familyGroupRowMembers = 'Integrantes';
  static const String familyGroupRowGroup = 'Grupo';
  static const String familyGroupRowCurrentMembers = 'Integrantes hoy';
  static const String familyGroupRowJoining = 'Se suma';
  static const String familyGroupNameLabel = 'Nombre del grupo (opcional)';
  static const String familyGroupBuildConfirm = 'Armar grupo';
  static const String familyGroupJoinConfirm = 'Sumar al grupo';
  static const String familyGroupOfflineTitle = 'Sin conexión.';
  static const String familyGroupBuildOffline =
      'No se armó el grupo. Revisá la conexión y probá de nuevo: lo que cargaste queda igual.';
  static const String familyGroupServerTitle = 'No pudimos guardar el cambio.';
  static const String familyGroupServerMessage =
      'El sistema del club tuvo un problema. Probá de nuevo en unos minutos.';
  static const String familyGroupUnconfirmedTitle =
      'No sabemos si el grupo se creó.';
  static const String familyGroupUnconfirmedMessage =
      'El sistema del club no respondió a tiempo. Si reintentás y el grupo ya se había armado, lo detectamos y no se crea otro.';
  static const String familyGroupStaleTitle = 'La lista estaba desactualizada.';
  static const String familyGroupStaleMessage =
      'Alguno de los dos socios ya está en un grupo: lo armó otra persona mientras tanto. No se creó nada. Actualizamos la lista: volvé a elegir.';

  static String familyGroupConfirmJoinTitle(String member, String group) =>
      '¿Sumar a $member a $group?';

  static String familyGroupBuilt(String relative) =>
      'Grupo familiar armado con $relative';

  static String familyGroupJoined(String member, String group) =>
      '$member se sumó a $group';

  static const String familyGroupScreenTitle = 'Grupo familiar';
  static const String familyGroupEditNameAction = 'Editar nombre del grupo';
  static const String familyGroupEmptyTitle = 'Este grupo no tiene integrantes';
  static const String familyGroupEmptyHint = 'Sumá a los socios de la familia.';
  static const String familyGroupAddAction = 'Sumar integrante';
  static const String familyGroupPayAction = 'Registrar pago del grupo';
  static const String familyGroupRemoveTooltip = 'Quitar del grupo';
  static const String familyGroupDeleteAction = 'Eliminar grupo';
  static const String familyGroupDeleteConfirm = 'Eliminar';
  static const String familyGroupDeleteMessage =
      'Los integrantes siguen siendo socios y sus pagos no cambian.';
  static const String familyGroupDeleted = 'Grupo eliminado';

  static String familyGroupDeleteTitle(String group) =>
      '¿Eliminar $group?';
  static const String familyGroupLoadOfflineMessage =
      'No pudimos cargar el grupo familiar. Revisá la conexión y probá de nuevo.';
  static const String familyGroupLoadServerTitle = 'No pudimos cargar el grupo';
  static const String familyGroupMissingTitle = 'No encontramos este grupo';
  static const String familyGroupMissingMessage =
      'Puede que lo hayan eliminado. Volvé para ver los datos actualizados.';
  static const String familyGroupOfflineAction =
      'Sin conexión. No se guardó el cambio: revisá la conexión y probá de nuevo.';

  static String familyGroupMembersSection(int count) => 'INTEGRANTES · $count';

  static String familyGroupRemoveSemantics(String member) =>
      'Quitar a $member del grupo';

  static String familyGroupMemberAdded(String member) =>
      '$member se sumó al grupo';

  static String familyGroupMemberRemoved(String member) =>
      '$member ya no está en el grupo';

  static const String familyGroupNameSheetTitle = 'Nombre del grupo';
  static const String familyGroupNameSheetLabel = 'Nombre (opcional)';
  static const String familyGroupNameSheetHelp =
      'Si lo dejás vacío, se muestra como «Grupo familiar».';
  static const String familyGroupNameSave = 'Guardar';
  static const String familyGroupNameSaved = 'Nombre del grupo actualizado';

  static const String familyGroupMoveConfirm = 'Pasar de grupo';
  static const String familyGroupRemoveMessage =
      'Sigue siendo socio y sus pagos no cambian.';
  static const String familyGroupRemoveConfirm = 'Quitar';

  static String familyGroupMoveTitle(String member, String group) =>
      '¿Pasar a $member a $group?';

  static String familyGroupMoveMessage(String currentGroup) =>
      'Hoy está en $currentGroup y va a dejar ese grupo. Sus pagos no cambian.';

  static String familyGroupRemoveTitle(String member) =>
      '¿Quitar a $member del grupo?';

  static const String reportTitle = 'Cuotas cobradas';
  static const String reportMonthChosen = 'Elegido';
  static const String reportScopeNote =
      'Arma las tabletas con los pagos realizados en el período.';
  static const String reportGenerate = 'Generar PDF';
  static const String reportGenerating = 'Generando el PDF…';
  static const String reportReadyTitle = 'Tabletas listas';
  static const String reportShare = 'Compartir PDF';
  static const String reportPreview = 'Ver o imprimir';
  static const String reportEmpty =
      'No hubo cobros en ese período, así que no hay tabletas para imprimir.';
  static const String reportOfflineTitle = 'Sin conexión.';
  static const String reportOffline =
      'No pudimos generar el PDF. Revisá la conexión y probá de nuevo.';
  static const String reportTimeoutTitle = 'El PDF tardó demasiado.';
  static const String reportTimeout =
      'El servidor tardó demasiado en armar el PDF. Probá con menos meses o de nuevo en un rato.';
  static const String reportServerTitle = 'No pudimos generar el PDF.';
  static const String reportServer =
      'El sistema del club tuvo un problema. Probá de nuevo en unos minutos.';
  static const String reportExportFailed =
      'No pudimos abrir el PDF en este dispositivo. Probá de nuevo.';

  static String reportPeriodRange(String from, String to) => '$from a $to';

  static const String metricsTitle = 'Reportes y métricas';
  static const String metricsErrorTitle = 'No pudimos cargar las métricas';
  static const String metricsPreviousMonth = 'Mes anterior';
  static const String metricsNextMonth = 'Mes siguiente';
  static const String metricsCollected = 'Cobrado';
  static const String metricsFees = 'Cuotas cobradas';
  static const String metricsNewMembers = 'Socios nuevos';
  static const String metricsOverdueToday = 'En mora hoy';
  static const String metricsChartTitle = 'Cobrado por mes';
  static const String metricsGeneratePdf = 'Generar PDF de cuotas cobradas';

  static String metricsPercentChange(int percent) => '$percent %';

  static String metricsVersus(String change, String month) =>
      '$change vs. $month';

  static String metricsSameAs(String month) => 'Igual que $month';

  static String metricsBarSemantics(String month, String amount) =>
      'Cobrado en $month: $amount';

  static const String adminCourtsTitle = 'Canchas';
  static const String courtsNew = 'Nueva cancha';
  static const String courtsEmptyTitle = 'Todavía no hay canchas';
  static const String courtsEmptyHint =
      'Cargá las canchas del club con su horario. Después se van a poder reservar.';
  static const String courtsErrorTitle = 'No pudimos cargar las canchas';
  static const String courtStatusInactive = 'Inactiva';
  static const String courtReactivateShort = 'Reactivar';
  static const String courtFormCreateTitle = 'Nueva cancha';
  static const String courtFormEditTitle = 'Editar cancha';
  static const String courtFormName = 'Nombre';
  static const String courtFormType = 'Deporte (opcional)';
  static const String courtFormTypeHelp =
      'Por ejemplo: Pádel, Tenis, Fútbol 5';
  static const String courtFormOpeningTime = 'Abre';
  static const String courtFormClosingTime = 'Cierra';
  static const String courtFormClosesBeforeOpening =
      'Tiene que cerrar después de abrir';
  static const String courtFormCreate = 'Crear cancha';
  static const String courtFormSave = 'Guardar cambios';
  static const String courtFormCreated = 'Cancha creada';
  static const String courtFormUpdated = 'Cambios guardados';
  static const String courtFormConflict =
      'Ya hay una cancha con ese nombre. Elegí otro.';
  static const String courtDeactivate = 'Dar de baja';
  static const String courtReactivate = 'Reactivar cancha';
  static const String courtDeactivateMessage =
      'Se cancelan las reservas que tenga desde ahora y se dan de baja sus turnos fijos. No se va a poder reservar hasta que la reactives.';
  static const String courtReactivateMessage =
      'Vuelve a estar disponible para reservar.';
  static const String courtDeactivated = 'Cancha dada de baja';
  static const String courtReactivated = 'Cancha reactivada';

  static String courtDeactivateTitle(String name) => '¿Dar de baja «$name»?';

  static String courtReactivateTitle(String name) => '¿Reactivar «$name»?';
  static String courtHours(String opening, String closing) =>
      'De $opening a $closing';

  static String courtDetails(String type, String hours) => '$type · $hours';

  static const String courtBlocksAction = 'Bloqueos';
  static const String courtBlocksTitle = 'Bloqueos';
  static const String courtBlocksNew = 'Bloquear';
  static const String courtBlocksEmptyTitle = 'Esta cancha no tiene bloqueos';
  static const String courtBlocksEmptyHint =
      'Bloqueala por mantenimiento o por un evento, aunque dure varios días.';
  static const String courtBlocksErrorTitle = 'No pudimos cargar los bloqueos';
  static const String courtBlockNoReason = 'Sin motivo';
  static const String courtBlockRemove = 'Quitar';
  static const String courtBlockRemoveTitle = '¿Quitar este bloqueo?';
  static const String courtBlockRemoveMessage =
      'La cancha vuelve a estar disponible en ese horario.';
  static const String courtBlockRemoved = 'Bloqueo quitado';
  static const String courtBlockRemoving = 'Quitando el bloqueo';
  static const String courtBlockFormTitle = 'Bloquear cancha';
  static const String courtBlockFormFromDay = 'Desde el día';
  static const String courtBlockFormFromTime = 'Desde la hora';
  static const String courtBlockFormToDay = 'Hasta el día';
  static const String courtBlockFormToTime = 'Hasta la hora';
  static const String courtBlockFormReason = 'Motivo (opcional)';
  static const String courtBlockFormReasonHelp =
      'Por ejemplo: Mantenimiento, Torneo';
  static const String courtBlockFormEndsBeforeStart =
      'Tiene que terminar después de empezar';
  static const String courtBlockFormSave = 'Bloquear';
  static const String courtBlockCreated = 'Cancha bloqueada';
  static const String courtBlockUnconfirmed =
      'No sabemos si el bloqueo se guardó. Revisá la lista antes de volver a bloquear.';
  static const String courtBlockDayPickerHelp = 'Elegí el día';
  static const String courtBlockReviewTitle = 'Revisá el bloqueo';
  static const String courtBlockReviewNone =
      'Ya no se cancela ninguna reserva.';
  static const String courtBlockReviewChanged =
      'Mientras revisabas cambiaron las reservas de ese horario. Revisá la lista de nuevo.';

  static String courtBlockReviewReason(String reason) => 'Motivo: $reason';

  static String courtBlockReviewWarning(int count) => count == 1
      ? 'Se cancela 1 reserva. Quitar el bloqueo después no la devuelve.'
      : 'Se cancelan $count reservas. Quitar el bloqueo después no las devuelve.';

  static String courtBlockReviewConfirm(int count) => switch (count) {
        0 => 'Bloquear',
        1 => 'Bloquear y cancelar 1 reserva',
        _ => 'Bloquear y cancelar $count reservas',
      };

  static String courtBlockRemoveSemantics(String range) =>
      'Quitar el bloqueo: $range';

  static String courtBlockSameDay(String day, String from, String to) =>
      '$day, de $from a $to';

  static String courtBlockFrom(String day, String time) =>
      'Desde el $day, $time';

  static String courtBlockUntil(String day, String time) =>
      'Hasta el $day, $time';

  static const String adminTabReservations = 'Reservas';
  static const String agendaTitle = 'Reservas';
  static const String agendaToday = 'Hoy';
  static const String agendaPreviousDay = 'Día anterior';
  static const String agendaNextDay = 'Día siguiente';
  static const String agendaPickDay = 'Elegir día';
  static const String agendaNew = 'Nueva reserva';
  static const String agendaErrorTitle = 'No pudimos cargar las reservas';
  static const String agendaNoCourtsTitle = 'No hay canchas activas';
  static const String agendaNoCourtsHint =
      'Cargá las canchas desde Perfil → Canchas.';
  static const String agendaFreeDay = 'Libre todo el día';
  static const String reservationActivity = 'Actividad del club';
  static const String reservationCancel = 'Cancelar';
  static const String reservationCancelConfirm = 'Cancelar reserva';
  static const String reservationCancelled = 'Reserva cancelada';
  static const String reservationFormTitle = 'Nueva reserva';
  static const String reservationFormMember = 'Socio';
  static const String reservationFormMemberUnset = 'Elegí el socio';
  static const String reservationFormMemberSearch = 'Buscar por nombre o DNI';
  static const String reservationFormCourt = 'Cancha';
  static const String reservationFormDay = 'Día';
  static const String reservationFormDuration = 'Duración';
  static const String reservationFormStart = 'Horario';
  static const String reservationFormNoSlots =
      'Ese día no quedan horarios con esa duración en esta cancha.';
  static const String reservationFormContinue = 'Continuar';
  static const String slotPast = 'Ya pasó';
  static const String slotReserved = 'Ocupado';
  static const String slotBlocked = 'Bloqueada';
  static const String slotRecurring = 'Turno fijo';
  static const String slotActivity = 'Actividad';
  static const String slotRequested = 'Ya lo pediste';
  static const String reservationSkip = 'Saltear';
  static const String reservationSkipConfirm = 'Saltear fecha';
  static const String reservationSkipped = 'Fecha salteada';
  static const String reservationConfirmTitle = 'Revisá la reserva';
  static const String reservationConfirmAction = 'Confirmar reserva';
  static const String reservationConfirmed = 'Reserva confirmada';
  static const String reservationSlotTaken =
      'Ese horario se ocupó recién. Volvé y elegí otro.';

  static String agendaBlocked(String hours, String reason) =>
      'Bloqueada $hours · $reason';

  static String reservationHours(String from, String to) => '$from a $to';

  static String reservationCancelTitle(String name) =>
      '¿Cancelar la reserva de $name?';

  static String reservationCancelMessage(String court, String when) =>
      '$court, $when. El horario queda libre.';

  static String reservationSkipTitle(String holder) =>
      '¿Saltear esta fecha de $holder?';

  static String reservationSkipMessage(String court, String when) =>
      '$court, $when. Se cancela solo esta fecha: las demás semanas siguen igual.';

  static String reservationSkipSemantics(String hours, String holder) =>
      'Saltear $hours, $holder';

  static String reservationCancelSemantics(String hours, String holder) =>
      'Cancelar $hours, $holder';

  static String reservationRecurringHolder(String name) => '$name · Turno fijo';

  static String reservationActivityHolder(String description) =>
      '$description · Actividad';

  static String reservationFormMemberEmpty(String query) =>
      'No encontramos socios activos con «$query»';

  static String reservationDuration(int minutes) => switch (minutes) {
        60 => '1 hora',
        90 => '1 hora y media',
        120 => '2 horas',
        _ => '$minutes minutos',
      };

  static String slotUnavailable(String time, String reason) =>
      '$time · $reason';

  static String reservationOverdueWarning(String name, int days) =>
      '$name tiene ${daysOverdueBadge(days)}. Podés reservar igual.';

  static const List<String> weekdayNames = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];

  static const List<String> weekdayPlurals = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábados',
    'domingos',
  ];

  static const String recurringSlotStateCurrent = 'Vigente';
  static const String recurringSlotStateExpired = 'Vencido';
  static const String recurringSlotStateInactive = 'Dado de baja';
  static const String recurringSlotsAction = 'Turnos fijos';
  static const String recurringSlotsTitle = 'Turnos fijos';
  static const String recurringSlotsNew = 'Nuevo turno fijo';
  static const String recurringSlotsCurrent = 'Vigentes';
  static const String recurringSlotsExpired = 'Vencidos';
  static const String recurringSlotsInactive = 'Dados de baja';
  static const String recurringSlotsErrorTitle =
      'No pudimos cargar los turnos fijos';
  static const String recurringSlotsEmptyCurrent =
      'No hay turnos fijos vigentes';
  static const String recurringSlotsEmptyCurrentHint =
      'Un turno fijo reserva la misma cancha, el mismo día y horario todas las semanas.';
  static const String recurringSlotsEmptyExpired = 'No hay turnos vencidos';
  static const String recurringSlotsEmptyInactive =
      'No hay turnos dados de baja';
  static const String recurringSlotFormTitle = 'Nuevo turno fijo';
  static const String recurringSlotFormForMember = 'De un socio';
  static const String recurringSlotFormForActivity = 'Actividad del club';
  static const String recurringSlotFormDescription = 'Actividad';
  static const String recurringSlotFormDescriptionHelp =
      'Por ejemplo: Clases de tenis';
  static const String recurringSlotFormWeekday = 'Día de la semana';
  static const String recurringSlotFormWeekdayUnset = 'Elegí el día';
  static const String recurringSlotFormFrom = 'Desde';
  static const String recurringSlotFormUntil = 'Hasta';
  static const String recurringSlotFormOtherDate = 'Otra fecha';
  static const String recurringSlotFormNoDates =
      'En ese período no queda ningún día para reservar. Cambiá las fechas.';
  static const String recurringSlotConfirmTitle = 'Revisá el turno fijo';
  static const String recurringSlotConfirmAction = 'Crear turno fijo';
  static const String recurringSlotCreated = 'Turno fijo creado';
  static const String recurringSlotWhen = 'Cuándo';
  static const String recurringSlotValidity = 'Vigencia';
  static const String recurringSlotDates = 'Fechas';
  static const String recurringSlotState = 'Estado';
  static const String recurringSlotClashTitle =
      'Estas fechas ya están ocupadas';
  static const String recurringSlotClashHint =
      'Volvé y elegí otro horario u otra vigencia. No se reservó nada.';
  static const String recurringSlotClashUnknownDates =
      'Alguna fecha ya está ocupada. Volvé y elegí otro horario u otra vigencia.';
  static const String clashReserved = 'Reservada';
  static const String clashBlocked = 'Bloqueada';
  static const String clashTaken = 'Ocupada';
  static const String recurringSlotDetailTitle = 'Turno fijo';
  static const String recurringSlotRenew = 'Renovar';
  static const String recurringSlotRenewTitle = 'Renovar turno fijo';
  static const String recurringSlotRenewed = 'Turno fijo renovado';
  static const String recurringSlotDeactivate = 'Dar de baja';
  static const String recurringSlotDeactivateMessage =
      'Se cancelan sus fechas desde ahora. Las que ya pasaron quedan, y no se puede deshacer.';
  static const String recurringSlotDeactivated = 'Turno fijo dado de baja';
  static const String recurringSlotUnconfirmed =
      'No sabemos si se guardó. Revisá la lista antes de volver a intentar.';
  static const String recurringSlotInactiveHint =
      'Este turno está dado de baja. Para volver a tenerlo, creá uno nuevo.';

  static String recurringSlotEveryWeek(String weekday, String hours) =>
      'Todos los $weekday, $hours';

  static String recurringSlotRange(String from, String until) =>
      'Del $from al $until';

  static String recurringSlotUntil(String until) => 'hasta el $until';

  static String recurringSlotRowTitle(String hours, String court) =>
      '$hours · $court';

  static String recurringSlotRowSubtitle(String holder, String until) =>
      '$holder · $until';

  static String recurringSlotDateCount(
    int count, {
    required String singular,
    required String plural,
  }) =>
      count == 1 ? '1 $singular' : '$count $plural';

  static String recurringSlotDatesSummary(String count, String range) =>
      '$count, ${range[0].toLowerCase()}${range.substring(1)}';

  static String recurringSlotReservedDates(int count) =>
      count == 1 ? 'Se reserva 1 fecha' : 'Se reservan $count fechas';

  static String recurringSlotExpiresIn(int days) => switch (days) {
        0 => 'Vence hoy',
        1 => 'Vence mañana',
        _ => 'Vence en $days días',
      };

  static String recurringSlotExpiredOn(String day) => 'Venció el $day';

  static String recurringSlotOverdueWarning(String name, int days) =>
      '$name tiene ${daysOverdueBadge(days)}. Podés crear el turno igual.';

  static String recurringSlotDeactivateTitle(String holder) =>
      '¿Dar de baja el turno fijo de $holder?';

  static String validityPreset(int months) =>
      months == 12 ? '1 año' : '$months meses';

  static String clashLine(String day, String reason) => '$day · $reason';

  static String reservationDayAndHours(String day, String hours) =>
      '$day · $hours';

  static const List<String> weekdayAbbreviations = [
    'lun',
    'mar',
    'mié',
    'jue',
    'vie',
    'sáb',
    'dom',
  ];

  static const String adminAdminsTitle = 'Administradores';
  static const String adminsNew = 'Nuevo administrador';
  static const String adminsEmptyTitle = 'Todavía no hay administradores';
  static const String adminsEmptyHint =
      'Sumá a quienes cobran las cuotas: cada uno entra con su DNI y la contraseña que le asignes.';
  static const String adminsErrorTitle =
      'No pudimos cargar los administradores';
  static const String adminRowNoEmail = 'Sin email';
  static const String adminReactivateShort = 'Reactivar';
  static const String adminFormCreateTitle = 'Nuevo administrador';
  static const String adminFormEditTitle = 'Editar administrador';
  static const String adminFormDni = 'DNI';
  static const String adminFormEmail = 'Email (opcional)';
  static const String adminFormPassword = 'Contraseña inicial';
  static const String adminFormPasswordHelp =
      'Al menos 8 caracteres. Pasásela por un canal seguro.';
  static const String adminFormMember = 'Socio vinculado (opcional)';
  static const String adminFormNoMember = 'Sin vincular';
  static const String adminFormMemberPickerTitle = 'Elegí el socio vinculado';
  static const String adminFormMemberTaken = 'Ya tiene una cuenta de administrador';

  static String adminFormMemberEmpty(String query) =>
      'No encontramos socios activos con «$query»';
  static const String adminFormCreate = 'Crear administrador';
  static const String adminFormSave = 'Guardar cambios';
  static const String adminFormCreated = 'Administrador creado';
  static const String adminFormUpdated = 'Cambios guardados';
  static const String adminFormConflict =
      'Ese DNI o ese socio ya los usa otra cuenta del club. Revisá los datos.';
  static const String adminFormConflictWithMember =
      'Ese DNI o ese socio ya los usa otra cuenta del club. Si el socio ya '
      'tiene cuenta para la app, hacelo administrador desde su ficha.';
  static const String adminResetPassword = 'Restablecer contraseña';
  static const String adminResetPasswordNotice =
      'Si tiene la app abierta, la sesión se le cierra en el momento. Pasale la contraseña nueva por un canal seguro.';
  static const String adminResetPasswordDone = 'Contraseña restablecida';
  static const String adminDeactivate = 'Dar de baja';
  static const String adminReactivate = 'Reactivar administrador';
  static const String adminDeactivateMessage =
      'No va a poder ingresar y, si tiene la app abierta, se le cierra la sesión.';
  static const String adminUnsavedChangesLost =
      'Los cambios sin guardar del formulario se descartan.';
  static const String adminReactivateMessage =
      'Va a poder volver a ingresar con su DNI y su contraseña.';
  static const String adminDeactivated = 'Administrador dado de baja';
  static const String adminReactivated = 'Administrador reactivado';

  static String adminDeactivateTitle(String name) => '¿Dar de baja a $name?';

  static const String adminDeactivateLinkedMessage =
      'Dejará de ser administrador y podrá seguir usando la app como socio.';

  static String adminDeactivateLinkedTitle(String name) =>
      '¿Dar de baja a $name como administrador?';

  static String adminKeptAsMember(String name) => '$name sigue como socio';

  static String adminReactivateTitle(String name) => '¿Reactivar a $name?';

  static const String adminProfileTitle = 'Perfil';
  static const String adminProfilePending =
      'Los datos de la cuenta y el cambio de contraseña se habilitan en una próxima entrega.';
  static const String adminProfileManageAdmins = 'Administradores';
  static const String profileAccountSection = 'Tu cuenta';
  static const String profileRoleAdmin = 'Administrador';
  static const String profileRoleSuperAdmin = 'Administrador principal';
  static const String profileNotLinked =
      'Esta cuenta no está vinculada a un socio.';
  static const String profileClubSection = 'Club';
  static const String profileMonthlyFeeLabel = 'Cuota mensual de referencia';
  static const String profileMonthlyFeeUnset = 'Sin cargar';
  static const String profileEditMonthlyFee = 'Editar cuota mensual';
  static const String profileClubOffline =
      'Sin conexión: no pudimos cargar los datos del club.';
  static const String profileClubFailed =
      'No pudimos cargar los datos del club.';
  static const String profileSecuritySection = 'Sesión y seguridad';
  static const String profileChangePassword = 'Cambiar contraseña';

  static String profileLinkedMember(String name) => 'Socio: $name';

  static const String passwordSheetTitle = 'Cambiar contraseña';
  static const String passwordNewLabel = 'Contraseña nueva';
  static const String passwordHelp =
      'Al menos 8 caracteres.';
  static const String passwordBlank =
      'La contraseña no puede ser solo espacios.';
  static const String passwordTooShort =
      'Tiene que tener al menos 8 caracteres';
  static const String passwordTooLong =
      'Es demasiado larga: puede tener hasta 72 caracteres, y las letras con tilde y la ñ cuentan como dos';
  static const String passwordChangeNotice =
      'Al cambiarla se cierran tus sesiones abiertas y vas a ingresar de nuevo con la nueva.';
  static const String passwordChangeAction = 'Cambiar contraseña';
  static const String passwordChangedTitle = 'Contraseña cambiada';
  static const String passwordChangedMessage =
      'Ingresá de nuevo con la contraseña nueva.';
  static const String passwordChangedAction = 'Ir al ingreso';

  static const String feeSheetTitle = 'Cuota mensual de referencia';
  static const String feeSheetLabel = 'Cuota mensual';
  static const String feeSaved = 'Cuota de referencia actualizada';
  static const String saveAction = 'Guardar';
  static const String saveFailedOffline =
      'Sin conexión. No se guardó el cambio: revisá la conexión y probá de nuevo.';
  static const String saveFailedServer =
      'No pudimos guardar el cambio. El sistema del club tuvo un problema: probá de nuevo en unos minutos.';

  static const String memberAccountSectionLabel = 'Cuenta para la app';
  static const String memberAccountLoading = 'Cargando la cuenta para la app';
  static const String memberAccountLoadFailed = 'No pudimos cargar la cuenta';
  static const String memberAccountLoadOffline =
      'Sin conexión: revisá la conexión y probá de nuevo.';
  static const String memberAccountLoadServer =
      'El sistema del club tuvo un problema.';
  static const String memberAccountNone = 'Todavía no tiene cuenta';
  static const String memberAccountNeedsDni =
      'Para crear la cuenta, cargale el DNI al socio.';
  static const String memberAccountCreateAction = 'Crear cuenta';
  static const String memberAccountCreateTitle = 'Crear cuenta para la app';
  static const String memberAccountCreateNotice =
      'Dale esta contraseña al socio en persona. Ingresa con su DNI y esta contraseña.';
  static const String memberAccountCreated = 'Cuenta creada';
  static const String memberAccountConflict =
      'Ya hay una cuenta con el DNI de este socio en el club.';
  static const String memberAccountAdmin =
      'Ingresa con su cuenta de administrador.';
  static const String memberAccountSuspended = 'Cuenta suspendida';
  static const String memberAccountSuspendedDetail =
      'No puede ingresar mientras el socio esté dado de baja.';
  static const String memberAccountResetAction = 'Restablecer contraseña';
  static const String memberAccountResetNotice =
      'Se cierran sus sesiones abiertas. Dale la contraseña nueva en persona.';
  static const String memberAccountResetDone = 'Contraseña restablecida';

  static const String memberAccountPromoteAction = 'Hacer administrador';
  static const String memberAccountPromoteMessage =
      'Va a ingresar con el mismo DNI y contraseña.';

  static String memberAccountPromoteTitle(String name) =>
      '¿Hacer administrador a $name?';

  static String memberAccountPromoted(String name) =>
      '$name ya es administrador';

  static String memberAccountSignsInWith(String dni) =>
      'Ingresa con el DNI $dni';

  static const String memberTabHome = 'Inicio';
  static const String memberTabPayments = 'Cuotas';
  static const String memberTabReservations = 'Reservas';
  static const String memberTabProfile = 'Perfil';
  static const String memberHomeTitle = 'Inicio';
  static const String memberHomeFeeSection = 'Tu cuota';
  static const String memberHomeReservationSection = 'Tu próximo turno';
  static const String memberHomeNoReservation = 'No tenés turnos próximos.';
  static const String memberPaymentsTitle = 'Mis cuotas';
  static const String memberReservationsTitle = 'Mis reservas';
  static const String ownReservationsEmpty =
      'Todavía no tenés reservas. Tocá «Pedir turno» para elegir cancha y horario.';
  static const String ownRequestAction = 'Pedir turno';
  static const String ownRequestFormTitle = 'Pedir turno';
  static const String ownRequestErrorTitle = 'No pudimos cargar los horarios';
  static const String ownRequestNoCourts =
      'Por ahora no hay canchas para reservar.';
  static const String ownRequestReviewTitle = 'Revisá tu pedido';
  static const String ownRequestNeedsApproval =
      'La administración tiene que confirmarlo. Hasta entonces, el turno no está reservado.';
  static const String ownRequestSend = 'Enviar pedido';
  static const String ownRequestSent = 'Pedido enviado';
  static const String ownRequestNotAccepted =
      'Ese horario ya no se puede pedir. Volvé y elegí otro.';
  static const String ownRequestUnconfirmed =
      'No sabemos si tu pedido llegó. Tocá «Enviar pedido» otra vez: no se va a duplicar.';
  static const String ownReservationsWithoutCourts =
      'Tu club no ofrece reservas de canchas desde la app.';
  static const String ownReservationPending = 'Pendiente';
  static const String ownReservationConfirmed = 'Confirmada';
  static const String ownReservationRejected = 'Rechazada';
  static const String ownReservationCancelled = 'Cancelada';
  static const String ownReservationUnanswered = 'Sin respuesta';
  static const String ownReservationRecurring = 'Turno fijo';
  static const String ownReservationRecurringCancelHint =
      'Para cancelar esta fecha, avisá en la administración.';
  static const String ownReservationCancelTitle = '¿Cancelar tu reserva?';
  static const String ownRequestCancelTitle = '¿Cancelar tu pedido?';
  static const String ownRequestCancelConfirm = 'Cancelar pedido';
  static const String ownRequestCancelled = 'Pedido cancelado';
  static const String ownReservationAlreadyResolved =
      'Este turno ya estaba rechazado o cancelado.';
  static const String ownReservationNotCancellable =
      'Este turno ya no se puede cancelar desde la app. Avisá en la administración.';

  static String ownReservationCancelMessage(String court, String when) =>
      '$court, $when. No se puede deshacer.';

  static const String ownReservationsOfflineTitle = 'Sin conexión';
  static const String ownReservationsOfflineMessage =
      'No pudimos cargar tus reservas. Revisá la conexión y probá de nuevo.';
  static const String ownReservationsServerErrorTitle =
      'No pudimos cargar tus reservas';
  static const String ownReservationsServerErrorMessage =
      'El sistema del club tuvo un problema. No es tu conexión: probá de nuevo en unos minutos.';
  static const String memberProfileTitle = 'Perfil';
  static const String memberProfileSignsIn =
      'Ingresás con tu DNI y tu contraseña.';
  static const String memberProfilePasswordHelp =
      'Si te la olvidás, pedí una nueva en la administración del club.';
  static const String memberProfileFamilyGroupSection = 'Grupo familiar';
  static const String memberProfileUnnamedFamilyGroup = 'Tu grupo familiar';
  static const String memberProfileNoFamilyGroup =
      'No estás en un grupo familiar. Lo arma la administración del club.';
  static const String memberProfileAloneInFamilyGroup =
      'Por ahora sos el único integrante.';
  static const String memberProfileErrorTitle = 'No pudimos cargar tus datos';

  static String memberProfileDni(String dni) => 'DNI $dni';

  static const String ownFeeUpToDate = 'Cuota al día';
  static const String ownFeeNoPaymentsYet = 'Todavía no tenés pagos registrados';
  static const String ownFeeHowToPay =
      'Para pagar, acercate a la administración del club.';
  static String ownFeePaidThrough(String month) => 'Pagaste hasta $month';
  static String ownFeeUnpaidCount(int months) => months == 1
      ? 'Tenés 1 cuota sin pagar'
      : 'Tenés $months cuotas sin pagar';
  static String ownPaymentPaidOn(String day, String method) =>
      'Pagado el $day · $method';
  static const String ownPaymentDetailPaidOn = 'Fecha de pago';
  static const String ownPaymentsEmpty =
      'Todavía no tenés pagos registrados.';
  static const String ownPaymentsOfflineTitle = 'Sin conexión';
  static const String ownPaymentsOfflineMessage =
      'No pudimos cargar tus cuotas. Revisá la conexión y probá de nuevo.';
  static const String ownPaymentsServerErrorTitle =
      'No pudimos cargar tus cuotas';
  static const String ownPaymentsServerErrorMessage =
      'El sistema del club tuvo un problema. No es tu conexión: probá de nuevo en unos minutos.';

  static const String logoutAction = 'Cerrar sesión';
  static const String logoutConfirmTitle = '¿Cerrar sesión?';
  static const String logoutConfirmMessage =
      'Vas a volver a la pantalla de ingreso.';
  static const String cancelAction = 'Cancelar';
  static const String retryAction = 'Reintentar';
  static const String backAction = 'Volver';

  static String withCount(String label, int count) => '$label ($count)';
}
