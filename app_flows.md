# Mapa de Flujos, Pantallas y Entregas (`club-management-app`)

Documento de referencia del frontend: **qué pantallas existen, cómo se navega, qué ve cada rol, y en qué orden se entrega**. De acá salen los PRs (§8).

No define píxeles. Define estructura, flujos, estados y alcance por entrega.

> **Estado al 2026-11-16.** La superficie del **administrador es el camino crítico**: se construye completa antes de la del socio. Entregadas E1 a E11: con E9d (turnos fijos y bloquear sobre reservas, PR #25 a #27) la etapa 2 queda completa en `develop`; falta pasarla a `main`. La paleta de §7 está confirmada en código (`AppColors`).
>
> **El contrato de la API no se documenta acá**: vive en [backend_api.md](backend_api.md), verificado contra `develop`. Este archivo manda en pantallas, flujos y entregas; ese otro manda en endpoints, shapes, errores y reglas del servidor.

---

## 1. Principios de diseño

| Principio | Implicancia concreta |
| :--- | :--- |
| **Pocos pasos** | Máximo 3 toques desde el Inicio hasta confirmar cualquier flujo principal, salvo flujos especiales que realmente lo necesiten, con el motivo escrito en su sección (registrar un pago: 4, §4.2). |
| **Íconos con etiqueta, según superficie** | **Socio**: nunca un ícono solo (uso esporádico, rango de edad amplio). **Admin**: se permite ícono-only en filas densas, con `Semantics(label:)`, `tooltip` y área táctil de 48×48. |
| **Estado siempre explícito** | Nadie debe preguntarse "¿se guardó o no?". Confirmación textual, no solo cambio de color. |
| **El color nunca solo** | Todo estado va acompañado de texto o ícono. Daltonismo y pantallas al sol en el predio. Los pares texto/fondo cumplen **WCAG AA** (§7). |
| **Respetar la escala del sistema** | El layout tolera el `textScaleFactor` del usuario sin recortar ni desbordar. Criterio verificable, no intención: ver el "Terminado cuando" de E1. |
| **Tolerancia al error** | Toda acción irreversible (baja de socio, registrar pago, cancelar reserva) pide confirmación. |
| **Sin jerga técnica** | "Turno fijo", no "recurring slot". "Cuota al día", no "payment status: OK". |

---

## 2. Roles y superficies

| Rol | `UserRole` | Alcance |
| :--- | :--- | :--- |
| **Socio** | `member` | Consume el club: reserva, paga, consulta. |
| **Administrador** | `admin` | Opera el club: socios, pagos, reservas y canchas. **Superficie de las primeras entregas.** |
| **Super administrador** | `superAdmin` | Todo lo del admin **+ ABM de administradores**. |

**Dos shells de navegación, no tres.** Socio y admin tienen árboles separados elegidos por rol en el `redirect` del router, para evitar pantallas llenas de `if (isAdmin)`.

El **superAdmin comparte el shell del admin**: su único delta es la gestión de administradores. Un tercer shell duplicaría la barra entera por una sola pantalla extra. La diferencia se resuelve con un único punto de control — un getter `canManageAdmins` sobre el rol — que habilita el acceso en el Perfil. Una sola condición, en un solo lugar.

**El admin que reserva para sí mismo** no tiene modo especial: usa el flujo de reserva del admin y selecciona su propia cuenta de socio. La reserva es indistinguible de cualquier otra. Consecuencia a respetar: el paso de selección de socio está **siempre**, sin preseleccionar ni atajar casos.

---

## 3. Inventario de pantallas

### 3.1 Autenticación (fuera de los shells)

| Pantalla | Ruta | Estado |
| :--- | :--- | :--- |
| Splash / Bootstrap | `/` | ✅ Implementada — resuelve sesión persistida y redirige (§3.1.1) |
| Login | `/login` | ✅ Implementada |
| Primer ingreso | — | **No existe** (decisión del 2026-12-01): la cuenta del socio la crea un admin, que le da la contraseña inicial en persona (§4.2.1), y el primer ingreso **no obliga a cambiarla**. El login no tiene el link "Es mi primera vez aquí": el socio entra con su DNI y esa contraseña como cualquiera |
| Recuperar contraseña | `/login/forgot` | ✅ Implementada — **pantalla informativa**, no formulario (§3.1.2) |

#### 3.1.1 Splash — no es una pantalla instantánea

Es la primera pantalla que ve cualquier usuario y resuelve una sesión persistida contra el storage y, si hace falta, contra la red. Le aplican los mismos estados de §5 que a cualquier pantalla con datos remotos, sin excepción por ser el arranque:

| Caso | Tratamiento |
| :--- | :--- |
| Resolución rápida (< ~300 ms) | Logo estático. No se muestra spinner: parpadearía. |
| Resolución lenta | El logo suma un indicador de progreso, sin cambiar de pantalla. |
| **Timeout** (~5 s sin respuesta) | Se corta la espera y cae al login. Una sesión que no se pudo validar no bloquea el arranque. |
| **Error de red** | Si hay sesión persistida válida en storage, se entra igual y el 401 lo resuelve el interceptor. Si no, login con "No pudimos verificar tu sesión" + "Reintentar". |
| Sin sesión | Login directo, sin flash intermedio. |

La regla de fondo: **el Splash nunca es una pantalla sin salida**. Cualquier rama termina en el login o en el shell, nunca en un logo indefinido.

#### 3.1.2 Recuperar contraseña — no es self-service

El backend no expone ni va a exponer recuperación por email: **el reset de contraseña es una acción manual de un ADMIN o SUPER_ADMIN**, decisión de arquitectura ya tomada del lado de la API. La pantalla no puede ser un formulario de email porque no hay endpoint del otro lado.

Se construye entonces como pantalla informativa (E11, parte del Bloque 1): separa por quién la lee, porque la pantalla está antes del login y la ve cualquiera, en dos líneas: *"Si sos administrador, pedile al administrador principal una contraseña nueva."* (E8) y *"Si sos socio, consultá en la administración del club."* (desde E12a, la administración le restablece la contraseña desde la ficha del socio, §4.2.1), y *Volver al ingreso*. Se acortó en la revisión de textos del 2026-10-31: tenía cuatro párrafos, incluido un aviso para el administrador principal que casi nadie lee. El canal de contacto queda pendiente: la API no expone datos de contacto del club ([backend_api.md](backend_api.md) §10). Sin campo de email, sin botón "Enviar" — un formulario que no manda nada a ningún lado es peor que no tener la pantalla.

**Textos de ayuda** (revisión de textos, 2026-10-31): cada pantalla dice lo justo. Se sacaron las explicaciones que repetían lo que la pantalla ya muestra (la sugerencia de meses, de dónde sale el importe, "tocá un pago para…", las notas de cuota individual del grupo) y se acortaron las que evitan errores. Quedan enteros los avisos de errores y de acciones irreversibles. Antes de sumar un texto de ayuda, preguntarse si la pantalla sin él se entiende igual.

### 3.2 Shell del Administrador

Bottom navigation navy, 3 items con ícono **y** etiqueta. Badge `RoleBadge` ("ADMINISTRADOR" / "SUPER ADMIN") en el header de las **tres pantallas raíz** de los tabs. Las pantallas push muestran solo la flecha de volver y el título: con el badge, un título de dos palabras ya no entraba ("Registrar p…").

| Tab | Ruta | Contenido |
| :--- | :--- | :--- |
| **Inicio** | `/admin` | Resumen General + Accesos Rápidos (§3.2.1) |
| **Socios** | `/admin/members` | Dos pestañas: **Socios** (buscador y chips Todos / En mora / Inactivos) y **Grupos familiares** (`?view=groups`) (§3.2.2) |
| **Reservas** | `/admin/reservations` | Agenda del día por cancha, con reservas y bloqueos. **Solo si el club tiene `courtsEnabled`** (E9c) |
| **Perfil** | `/admin/profile` | Datos, cambiar contraseña, logout, acceso a Canchas si el club tiene `courtsEnabled` y a Administradores si `canManageAdmins` |

**Reservas entra como tercer tab en E9c**, entre Socios y Perfil, **y solo en los clubes con `courtsEnabled`**: en un club sin canchas sería el tab muerto que este párrafo descarta. El shell lee el flag de `/api/clubs/me` al arrancar; mientras no llega, y si falla, la barra queda con los tres tabs de siempre. Se agregó cuando la agenda existió. Un tab que no hace nada, tocado varias veces por semana durante varios sprints, se lee como app rota, no como app simple: el costo de que la barra cambie de forma una vez es menor que el de sostener un tab muerto. Hasta entonces la agenda no tiene presencia en ninguna superficie: el `UpcomingSlotsCard` de §3.2.1 se diseñó y quedó **sin construir**, porque un card que no puede mostrar ni un turno real es un hueco anunciado, no una pista útil. Entra con la agenda.

Rutas push, fuera de los tabs:

| Pantalla | Ruta | Rol | Entrega |
| :--- | :--- | :--- | :--- |
| Alta / edición de socio | `/admin/members/new`, `/admin/members/:memberId/edit` | admin | E5 |
| Grupo familiar | `/admin/family-groups/:familyGroupId` | admin | E6.5 |
| Armar grupo familiar (elegir familiar) | `/admin/members/:memberId/family-group/new` | admin | E6.5 |
| Sumar integrante | `/admin/family-groups/:familyGroupId/add` | admin | E6.5 |
| Reportes y métricas | `/admin/reports` | admin | Revisión 2026-10-31 |
| Reporte de cuotas cobradas (PDF) | `/admin/reports/receipts` | admin | E10 |
| Gestión de canchas | `/admin/courts` (+ `/new`, `/:courtId/edit`) | admin | E9a |
| Bloqueos de una cancha | `/admin/courts/:courtId/blocks` (+ `/new`, `/new/review`) | admin | E9b, revisión en E9d |
| Turnos fijos | `/admin/reservations/recurring` (+ `/new`, `/new/confirm`, `/detail`) | admin | E9d |
| Gestión de administradores | `/admin/admins` (+ `/new`, `/:adminId/edit`) | **superAdmin** | E8 |

**El listado de socios es un tab, no una pantalla aparte.** El diseño original lo tenía como ruta push en `/admin/members`, con un tab Pagos separado para las cuotas. Son la misma tarea: el admin abre la lista de socios *para cobrar*, y partirla en dos superficies obligaba a saltar entre ellas para resolver un solo trámite. Una pantalla menos, un tab que ahora hace algo, y el estado del listado lo preserva el `StatefulShellRoute` en lugar de reconstruirse en cada push.

**El tab se llama Socios, no Pagos** (revisión en el celular, 2026-10-31): lo que se ve es el padrón, y los pagos se registran desde *Registrar pago* o desde la ficha de un socio. La ruta pasó de `/admin/payments` a `/admin/members`; *Elegir socio* y el reporte conservan `/admin/payments/new` y `/admin/payments/report` porque sí son pantallas de pagos.

**Canchas sigue sin ser tab.** Es una tarea de sesión (entrás, resolvés, volvés); la barra inferior queda para lo que el admin mira varias veces por día. La gestión se abre desde el Perfil, y solo si el club tiene `courtsEnabled` (E9a).

#### 3.2.1 Inicio del Administrador

**Resumen General**

| Bloque | Contenido | Visual | Al tocar |
| :--- | :--- | :--- | :--- |
| `ActiveMembersCard` | "TOTAL DE SOCIOS" + contador de activos | Card navy sólida, texto blanco | → tab **Socios** con el chip **Todos** |
| `OverdueMembersCard` | "SOCIOS EN MORA" + contador | Card azul claro, contador en rojo | → tab **Socios** con el chip **En mora** |
| `ReportsAccessCard` | "REPORTES Y MÉTRICAS" + chevron | Card blanca con borde, ícono de barras | → Reportes y métricas (§4.7). Va fuera del bloque de contadores, así sigue a mano aunque el resumen no cargue |
| `PendingReservationsCard` (E12d, solo con `courtsEnabled`) | "SOLICITUDES DE RESERVA" + "2 solicitudes pendientes" y *Revisar*. **Sin solicitudes, o mientras carga, no se dibuja**: no ocupa lugar cuando no hay nada que resolver | Card azul claro, igual que la de próximos turnos. Va **arriba** de ella, porque es lo único de la pantalla que espera una respuesta | → solicitudes (`/admin/reservations/requests`) |
| `UpcomingReservationsCard` (E9d, solo con `courtsEnabled`) | "PRÓXIMOS TURNOS" + los 3 próximos de hoy que no terminaron: socio o actividad, cancha y horario. Sin ninguno, "No hay más turnos hoy." | Card azul claro, horario en azul a la derecha. **Va al final, debajo de los accesos rápidos**: arriba empujaba *Nuevo socio* y *Registrar pago* fuera de la pantalla en un celular chico | → agenda |

**Accesos Rápidos** — dos cards lado a lado, cada una una **acción**, no un destino que ya está en otro lado: *Nuevo socio* (navy) → alta de socio (`/admin/members/new`), *Registrar pago* (verde) → elegir socio → registro de pago (§4.2). Hasta E6 estuvo dibujada en gris.

**Sin card de socios marcados para cobrar.** Se diseñó sobre la canasta "A cobrar" de §3.2.2 y se descartó con ella en E6, antes de construirse.

Las dos cards de la primera versión salieron: *Gestión de Socios* abría exactamente lo mismo que el card "Socios activos" (tres caminos al mismo listado en una pantalla), y *Gestión de Canchas* abría un "próximamente" — el mismo tab muerto que §3.2 decidió evitar, en forma de card. Canchas vuelve al Inicio con la agenda (E9).

**Cada card lleva a lo que su título dice.** Un card que anuncia "SOCIOS EN MORA" con un número y abre el listado completo sin filtrar rompe la expectativa de manipulación directa en la primera pantalla que ve el admin, y le enseña a no confiar en que tocar algo específico devuelva algo específico. No es una mejora posterior: el filtro de mora ya se construye para los chips de §3.2.2, así que el costo es pasar un parámetro de ruta.

El filtro viaja como query param (`/admin/members?filter=overdue`), no como estado global ni como estado interno del listado: así el listado es enlazable y, sobre todo, cada card vuelve a imponer *su* filtro. Si el chip activo viviera solo en el Cubit, un admin que cambió de chip a mano y después tocara "Total de socios" se encontraría con el filtro anterior, porque la URL del branch no habría cambiado y no habría nada que avisara al listado.

Los contadores de los chips (§3.2.2) salen del mismo listado que ya está en memoria, así que cambiar de chip no vuelve a pegarle a la API. **"Total de socios" y "Todos (n)" dan siempre el mismo número**: los dos cuentan solo socios activos, porque un socio dado de baja ya no es socio del club. Los inactivos tienen su propio chip.

#### 3.2.2 Socios — listado y cobranza

1. **Header**: "Socios" + `RoleBadge`, y debajo dos pestañas: **Socios** (lo que sigue) y **Grupos familiares** (§4.2.2). Se pasa de una a otra tocando la pestaña o **deslizando** la pantalla; deslizar sobre la fila de chips mueve los chips, no la pestaña.
2. **Buscador**: placeholder "Buscar socio por nombre o DNI...". Lo resuelve el cliente sobre el padrón ya cargado, porque la API no expone búsqueda; ignora mayúsculas y acentos, así que "alvarez" encuentra a "Álvarez".
3. **Filtros**: tres chips con contador — "Todos (n)", "En mora (n)" e "Inactivos (n)". Seleccionado en navy sólido. En un teléfono angosto el tercero puede quedar a medio ver: la fila se desliza de costado y el borde se difumina para anunciarlo.
4. **Listado**: `ListView.builder` de `MemberListTile`, ordenado por apellido. Cada fila: nombre, badge solo si hay algo que mirar (**En mora** o **Inactivo**) y acción **lápiz** → edición. **Tocar el resto de la fila abre las ficha del socio** (§4.2.1); el lápiz sigue siendo un target propio de 48×48.
5. **FAB azul, abajo derecha**: crear socio. Es el único FAB de la pantalla.

**Qué filtra cada chip**:

| Chip | Contenido |
| :--- | :--- |
| **Todos** | Socios activos |
| **En mora** | Socios activos con la cuota vencida (`daysOverdue > 0`) |
| **Inactivos** | Socios dados de baja |

Como "Todos" ya no trae a los dados de baja, una búsqueda sin resultados que sí coincide con socios inactivos ofrece *Ver en Inactivos (n)*: buscar a alguien para reactivarlo no tiene que terminar en "no encontramos nada".

**Sin chip "A cobrar".** E4 lo construyó como una canasta de socios marcados a mano con un ícono de documento en cada fila, para alimentar el reporte. Se quitó en E6, cuando el reporte se redefinió como un PDF de los pagos registrados en un período (§4.6): ese reporte no sale de una selección de socios, así que la canasta, la marca de cada fila y el botón "Generar reporte" del pie quedaron sin uso. La fila queda con dos destinos: sus cuotas y su edición.

**El badge de la fila marca solo lo que pide atención.** Un "Activo" verde en casi todas las filas no dice nada y recarga la pantalla (revisión en el celular, 2026-10-31):

| Estado | Badge | Color |
| :--- | :--- | :--- |
| Activo y al día | — | — |
| Activo y en mora | "En mora" | `dangerSurface` / `dangerText` |
| Inactivo | "Inactivo" | `disabledSurface` / `textSecondary` |

Los dos ejes de estado siguen siendo independientes en el dominio (§9): `activo/inactivo` dice si sigue siendo socio, `al día/en mora` dice si la cuota está paga. Un inactivo no muestra mora porque su cuota no cuenta. El listado no se ordena por días de mora ni los muestra: para eso está el chip "En mora" (decisión del 22/10/2026).

**Cuatro vacíos distintos, no uno** (§5): padrón sin socios, "ningún socio está en mora", "ningún socio está dado de baja" y búsqueda sin resultados con acción "Limpiar búsqueda".

**Acciones todavía no disponibles**: se dibujan en gris y, al tocarlas, explican en qué entrega se habilitan, en lugar de ocultarse. Así la pantalla tiene su forma definitiva y las filas no cambian de layout en cada entrega. Así se hizo con el FAB de alta y el lápiz hasta E5.

#### 3.2.3 Perfil del administrador

Tres bloques, de arriba abajo:

| Bloque | Contenido |
| :--- | :--- |
| **Tu cuenta** | El rol ("Administrador" / "Administrador principal") y, si la cuenta está vinculada a un socio, su nombre. Si no, "Esta cuenta no está vinculada a un socio." No hay más datos: la API no expone la cuenta logueada ([backend_api.md](backend_api.md) §10) |
| **Club** | Nombre del club y **cuota mensual de referencia** (`monthlyFeeAmount`), o "Sin cargar". El ADMIN y el SUPER_ADMIN la editan desde un lápiz que abre una hoja con el mismo campo de importe que Registrar pago; vacío la borra |
| **Sesión y seguridad** | *Administradores* (solo `canManageAdmins`), *Cerrar sesión* y debajo el link *Cambiar contraseña*, centrado y del mismo ancho, sin ícono: una acción que se usa poco no compite con lo importante (revisión en el celular, 2026-10-31) |

**Cambiar contraseña** pide solo la nueva (de 8 caracteres a 72 bytes —las letras con tilde y la ñ cuentan como dos—, con mostrar/ocultar): decisión de producto, tiene que ser simple. Al guardarla, la API revoca todas las sesiones de la cuenta, así que la app lo avisa antes ("Al cambiarla se cierran tus sesiones abiertas…") y después muestra "Contraseña cambiada. Ingresá de nuevo con la contraseña nueva." y cierra la sesión. Funciona igual para el ADMIN, el SUPER_ADMIN y, desde E12e, el socio (§3.3): el link es el mismo widget, `ChangeOwnPasswordLink`.

Si el club no carga, el bloque Club muestra el aviso con *Reintentar* y el resto del Perfil sigue usable: cerrar sesión nunca depende de la red.

### 3.3 Shell del Socio

Cuatro tabs con ícono y etiqueta (decisión del 2026-12-01). Desde E12c existe el shell con *Inicio*, *Cuotas* y *Perfil* funcionando. Desde E12e, *Reservas* muestra *Mis reservas* y deja pedir y cancelar un turno ([backend_api.md](backend_api.md) §5):

| Tab | Ruta | Pantallas |
| :--- | :--- | :--- |
| Inicio | `/home` | Estado de cuota (toca y lleva a *Cuotas*) · próximo turno confirmado (toca y lleva a *Reservas*) y *Pedir turno* (E12e) |
| Reservas | `/reservations` (+ `/new`, `/new/confirm`) | Mis reservas · pedir turno: cancha → horario → confirmar · cancelar (E12e) |
| Cuotas | `/payments` | Estado de cuota + historial · detalle de pago (E12c) |
| Perfil | `/profile` | Cerrar sesión (E12c) y debajo *Cambiar contraseña* (E12e), igual que en el Perfil del admin (§3.2.3); la card de la cuenta dice que, si se la olvida, pida una nueva en la administración. Arriba, el nombre y el DNI del socio en la card de la cuenta, y debajo su **grupo familiar** con los demás integrantes, o "No estás en un grupo familiar. Lo arma la administración del club." (`GET /api/me`, PR #40 de la API). Si no carga, lo dice con *Reintentar*, y cerrar sesión y cambiar la contraseña siguen a mano |

---

## 4. Flujos críticos

Ordenados por entrega: primero los del admin.

### 4.1 Gestión de socios — listado, alta y edición

```
Inicio ──[Total de socios ⇒ chip Todos ]──►
       ──[Socios en mora ⇒ chip En mora]──►  tab Socios
       ──[Nuevo socio]──────┐                   │
                            │        ┌──────────┼───────────────┐
                            │        ▼          ▼               ▼
                            │    [FAB + ]   [lápiz fila]  [buscar / chips]
                            │        │          │
                            └──► Alta de socio  Edición de socio
                                     └────┬─────┘
                                          ▼
                                 Confirmar ──► Listado actualizado
```

- La búsqueda y el filtrado hoy los resuelve el cliente sobre el padrón completo, porque la API devuelve la lista entera sin paginar ni filtrar. Sirve con los ~245 socios del club; cuando el backend exponga paginación, el listado pasa a "cargando más" al pie y el mapeo no cambia.
- El DNI duplicado lo valida el backend y se muestra en el campo, no en un snackbar genérico (E5).
- **Nombre y apellido no se repiten en el club** (2026-11-15), tenga o no DNI el socio: como el DNI puede faltar, el nombre es lo único que todos tienen para identificarse. Lo valida el backend. Si el envío iba sin DNI, el aviso va debajo del apellido: "Ya hay un socio con este nombre y apellido en el club". En la edición también va ahí si el DNI no cambió, porque la API no compara al socio consigo mismo; y si lo que no cambió es el nombre y apellido (sin mirar mayúsculas), va debajo del DNI: "Ya hay un socio con este DNI en el club". En el resto de los casos (un alta con DNI, o una edición que cambió los dos) la API no deja saber cuál de los dos chocó, así que el aviso va debajo del DNI y nombra los dos: "Ya hay un socio con este DNI o con este nombre y apellido". Se borra al tocar nombre, apellido o DNI, aunque el campo que lo muestra no se haya tocado. Dos personas que de verdad se llaman igual se cargan distinguiéndolas en el nombre (segundo nombre, "(h)").
- **El DNI se escribe, pero casi no se muestra** (revisión en el celular, 2026-10-31): no es un dato que el admin quiera leer a cada rato. Se ve en los formularios, en la fila de un administrador sin socio vinculado (es lo único que lo identifica) y, en los buscadores para elegir un socio (registrar pago, armar grupo, vincular admin), **solo cuando hay otro socio con el mismo nombre y apellido**. La búsqueda por DNI sigue funcionando aunque no se vea.
- **El DNI del socio es opcional** (2026-11-15): algunos socios no quieren darlo al asociarse. El formulario lo pide como "DNI (opcional)", vacío se guarda sin DNI y, si se escribe, valen las mismas reglas de siempre. Se completa más adelante desde *Editar socio*, a más tardar cuando el socio pida una cuenta para la app. Donde se mostraría el DNI de un socio que no lo tiene, dice "Sin DNI". **El DNI de un administrador sigue siendo obligatorio**: es con lo que ingresa.
- **El DNI acepta de 6 a 8 dígitos**, en el login y en las altas: 7 u 8 es lo normal (los de extranjeros también tienen 8) y 6 cubre las LE/LC más viejas. La API acepta hasta 20, así que la regla es del cliente.
- Al volver de un alta exitosa el listado refresca y hace scroll al socio creado.
- El listado se recarga solo cuando el padrón cambia (alta, edición, baja o reactivación), venga el cambio de donde venga: un alta hecha desde el Inicio ya aparece al abrir Socios, sin pull-to-refresh. La recarga conserva búsqueda y chip.
- Abandonar un formulario con cambios pide confirmación, también con el gesto de deslizar desde el borde en iOS. Sin cambios, el gesto vuelve directo. La búsqueda y el filtro sobreviven a la ida y vuelta.

### 4.2 Registrar un pago

```
Inicio ──[Registrar pago]──► Elegir socio ──┐
Socios ──[fila]──► Ficha del socio ─────────┼──► Registrar pago ──► Confirmar ──► Ficha del socio
                        ▲  [Registrar pago] ┘                                    (meses nuevos marcados)
                        └── [historial] ──► Detalle del pago ──► Anular
```

**Cuatro toques desde el Inicio** para el caso común — un socio que paga el mes siguiente al último, en efectivo y a la cuota del club: *Registrar pago* → socio → *Revisar y confirmar* → *Confirmar*. El tope de tres no alcanza sin sacrificar la confirmación, que en un pago no se negocia.

**Elegir socio** (`/admin/payments/new`): buscador con foco al entrar y solo socios activos, en dos grupos: **en mora** primero, de más días a menos, y **al día** de la A a la Z. Quien viene a pagar suele ser el que debe. Elegir un socio abre el registro; **al confirmar se vuelve a Elegir socio**, con el buscador limpio y **sin teclado**: el foco se suelta al abrir el registro, así al volver no se restaura, y el teclado se abre recién si el admin toca el buscador, y el aviso "Pago registrado … · Ana Álvarez" con la acción *Ver socio* (revisión en el celular, 2026-10-31). Así se cargan varios pagos seguidos sin ir y volver al Inicio. Un pago empezado desde la ficha del socio vuelve a la ficha, como antes. El medio de pago no se recuerda entre un pago y otro: arranca siempre en Efectivo.

**Registrar pago** (`/admin/members/:memberId/payments/new`, con `?family=true` para arrancar pagando por todo el grupo), de arriba abajo:

- **Encabezado** con el socio y su situación (al día, días de mora, o sin pagos).
- **Meses**: grilla de 12 meses (4 × 3) con selector de año. Cada mes está *libre*, *Elegido* o *Pagado*; los pagados no se pueden tocar. Arranca con **un mes sugerido** — el que sigue al último pago, o el del alta si nunca pagó — y un texto que dice por qué. Se pueden sumar meses futuros sin límite y meses viejos sueltos que hayan quedado sin pagar. Desde el [PR #43](https://github.com/lazzariniingenieria/club-management-api/pull/43) de la API, la mora cuenta los meses salteados ([backend_api.md](backend_api.md) §7), así que con un hueco la sugerencia no es el mes más viejo que el socio debe: ese mes aparece libre en la grilla y se elige a mano. **Todavía no se decidió** si conviene sugerir el primer mes adeudado.
- **Importe por mes**, precargado con la cuota de referencia del club cuando existe; si el club no la tiene cargada, el campo arranca vacío y lo dice. Acepta lo mismo que la API: hasta 8 enteros y 2 decimales, con coma decimal (`15.000,50`). Solo la coma abre los decimales: un punto tipeado a mano se ignora, porque los puntos de miles los pone el campo y en es-AR el punto se lee como miles — tipear `15.000` tiene que dar quince mil, no quince pesos. Debajo, el **total** (importe × meses) se actualiza mientras se elige, porque la API registra el importe por mes ([backend_api.md](backend_api.md) §6).
- **Medio de pago**: Efectivo (por defecto), Transferencia u Otro.
- **Grupo familiar**: el interruptor *Pagar por todo el grupo*, solo si el socio tiene otro integrante activo (ver abajo).
- **¿Quién pagó?**: el socio (por defecto), o un integrante de su grupo familiar. Está con el interruptor prendido o apagado, porque un familiar puede pagar solo la cuota de otro. Si el socio no tiene grupo, la sección no aparece.
- **Barra inferior** con el resumen y *Revisar y confirmar*, que se habilita con al menos un mes y un importe.

**Los meses se resumen** cuando son muchos: hasta tres se listan ("Octubre, noviembre y diciembre de 2026"); más de tres se muestran como rango ("6 meses, de octubre 2026 a marzo 2027") o, si no son seguidos, como "entre" uno y otro.

**Pagar por todo el grupo** registra en un paso la cuota de cada integrante. La cuota sigue siendo individual (§4.2.2): son pagos separados, uno por socio, con los mismos meses, el mismo importe por mes y el mismo medio.

- Al prenderlo, la app lee el historial de cada integrante activo, en paralelo, y los lista: el socio de la pantalla fijo arriba y los demás **tildados por defecto**, para destildar a quien paga aparte. Los dados de baja no aparecen, y una nota los nombra.
- Cada fila dice qué se le cobra. **Un mes que un integrante ya tiene pago se le saltea**; si no le queda ninguno, la fila dice "Ya tiene pagos esos meses: no se le cobra". El total cuenta cuotas: importe × los meses que debe cada socio elegido.
- Mientras se leen los historiales no se puede revisar. Si la lectura falla, la sección muestra el aviso con *Reintentar*.
- *¿Quién pagó?* vale para todas las cuotas: si pagó el socio de la pantalla, figura como el socio en la suya y como familiar en las demás.
- La confirmación es la misma hoja que para un socio, con una fila por integrante (o que se le saltea). Al terminar se vuelve a las ficha del socio con "Pago registrado para 3 socios del grupo · $45.000".
- **Todo o nada**: la app manda un solo `POST /api/payments/batch` con una entrada por socio a cobrar ([backend_api.md](backend_api.md) §6). Si el servidor lo rechaza no se registra a nadie, así que no hay pagos a medias ni cobro fijo: el formulario sigue editable y el comprobante suma el importe del formulario por cada cuota registrada.
- Antes de enviar se relee el historial de cada integrante y se cobra solo lo que falta: un mes que ya figura pago no se manda. Un integrante dado de baja mientras se cargaba el formulario queda fuera del cobro y el aviso de éxito de las cuotas lo nombra; si el que se dio de baja es el socio de la pantalla, no se cobra a nadie. El padrón recibe un solo aviso al terminar.

**Confirmación** en una hoja inferior, **igual para un socio que para el grupo** (revisión en el celular, 2026-10-31; antes era una tabla de etiqueta y valor que alineaba a la derecha textos de varias líneas y armaba el caso del grupo distinto):

1. Arriba y centrado, lo que se confirma: el **total** grande y debajo "2 cuotas · Efectivo".
2. Una lista con **una fila por socio**: nombre y meses debajo; si son varios, el subtotal de cada uno a la derecha (con uno solo repetiría el total). Quien ya tiene pagos esos meses figura con "No se cobra · Ya tiene pagos esos meses".
3. *Importe por mes* y *Pagó*.
4. Las dos acciones, *Confirmar pago de $X* y *Volver a editar*. Sin aviso de que un pago no se edita: la hoja ya es la confirmación, y el texto la recargaba.

**Después de confirmar desde la ficha** se vuelve a la ficha del socio con un snackbar ("Pago registrado …") y los meses recién pagos marcados como *NUEVO* en el historial. Socios, sus contadores de mora y el Inicio se actualizan solos.

**Lo que puede salir mal, sin perder lo cargado**:

| Caso | Qué ve el admin |
| :--- | :--- |
| Sin conexión al confirmar | Aviso arriba del formulario; todo lo elegido queda como estaba. El pedido no salió, así que el pago seguro no se registró |
| El servidor no respondió a tiempo | El pago pudo haberse registrado, así que la app relee el historial: si todos los meses figuran, termina como registrado. Si no figuran (o no se puede leer el historial) **no afirma que no se registró** — el servidor puede seguir commiteando —, dice que no sabe y el reintento revisa el historial antes de enviar: si los encuentra, termina como registrado. Si figuran solo algunos, se quitan de la selección y el resto queda igual de en duda. Ese reintento solo se toma como "el pago de antes" si el formulario no cambió: con otro importe, medio o pagador, los meses encontrados se tratan como cobrados por otro |
| Uno de los meses ya figura pago (otro admin lo cobró mientras tanto) | Aviso con los meses en cuestión; se quitan de la selección y la grilla los muestra como *Pagado* |
| El familiar elegido ya no está en el grupo | El `400` no dice por qué rechazó el pago, así que la app relee el grupo: si el familiar ya no está, aviso y quién pagó vuelve al socio; si sigue (o no se pudo releer), queda elegido y se muestra el error como cualquier otro |
| Otro admin cobró alguno de esos meses mientras tanto (`409`) | No se registra a nadie: el pedido es todo o nada. La app relee el historial de cada integrante, actualiza lo que se le cobra a cada uno y avisa; el formulario sigue editable. Si ya no queda nada por cobrar, lo dice (fila de abajo) |
| Un integrante salió del grupo mientras se cargaba el formulario (`400`) | El pedido entero se rechaza y no se registra a nadie. La app relee el grupo una sola vez: saca de la lista a quien ya no está (o se dio de baja), lo nombra en el aviso («María ya no figura entre los integrantes activos del grupo, así que no se le cobró») y deja el formulario para revisar y registrar de nuevo. Si el `400` no se explica por un cambio del grupo, se muestra el error como cualquier otro |
| Un integrante se dio de baja antes de enviar | La relectura previa del historial lo detecta: queda fuera del cobro, el resto se registra y el aviso de éxito de las cuotas lo nombra |
| Quien figuraba como pagador salió del grupo | El `400` rechaza el pedido entero. La app relee el grupo y quién pagó vuelve al socio; el aviso lo dice y el admin revisa y registra de nuevo |
| En el pago del grupo, el servidor no respondió a tiempo | Igual que en el pago individual, pero la app relee el historial de **todos** los integrantes: si cada uno muestra todos sus meses, termina como registrado con el comprobante completo y sin aviso de error; si no, dice que no sabe si entró y *Reintentar* revisa antes de enviar. Como el pedido es uno solo, nunca quedan algunos registrados y otros no |
| Otro admin ya cobró esos meses a todos los elegidos | Aviso; la lista se actualiza y no queda nada para cobrar. Si el pedido anterior de esta pantalla pudo haber entrado (timeout), termina como registrado en lugar de avisar |
| El socio ya no existe | Pantalla de "No encontramos a este socio" con *Volver a Socios* |
| El socio fue dado de baja mientras tanto | Pantalla de "Este socio está dado de baja" con *Volver*. En el pago del grupo, la baja se detecta al releer el historial antes de enviar, así que no se le cobra a nadie del grupo |
| Otro error del servidor | Aviso con el mensaje; el formulario sigue editable |

**Reintentar siempre vuelve a la confirmación**: entre el error y el reintento el admin pudo haber cambiado el importe o los meses, y un pago no se manda sin ver el resumen que se va a registrar.

**Un mes ya pago no se puede volver a cobrar.** La API lo rechaza con `409`, también cuando dos pedidos llegan a la vez ([backend_api.md](backend_api.md) §6). La app igual relee el historial justo antes de enviar, para frenar el caso común sin un viaje de más; y si el `409` llega igual (otro admin cobró en el mismo segundo, o el primer envío de un timeout terminó de guardarse después de esa relectura), relee el historial y lo trata como *meses ya pagos*: si era el propio envío sin confirmar, termina como registrado; si no, quita esos meses y avisa.

**Un socio inactivo no puede pagar.** No aparece al elegir socio, y en sus cuotas el botón se reemplaza por una nota que explica por qué y un acceso a *Editar socio* para reactivarlo. La API no lo impide, así que la app lo controla en tres lugares: al abrir el registro, al releer el historial antes de enviar, y en las cuotas, que se recargan cuando el socio cambia (una baja o una reactivación hecha desde *Editar socio* se ve al volver) y cuando un pago pudo haber cambiado (un registro que no respondió a tiempo pero entró se ve al volver atrás).

#### 4.2.1 Ficha del socio y anulación

`/admin/members/:memberId/payments` — se llega desde la fila de Socios o después de registrar. El título de la pantalla es **"Socio"**, no "Cuotas" (revisión en el celular, 2026-10-31): es la ficha completa — datos, situación de la cuota, grupo familiar e historial —, no solo los pagos.

- **Encabezado** del socio y **card de situación**: al día, *n* días de mora o inactivo, con el último mes pago (o "Todavía no tiene pagos", con la fecha de alta, para quien recién se sumó).
- **Historial**, del mes más nuevo al más viejo: mes, importe, medio, fecha de carga y quién pagó cuando no fue el socio. Vacío con mensaje propio si nunca pagó.
- **Pie fijo** con *Registrar pago* (*Registrar primer pago* si no tiene ninguno).
- Estados de §5: skeleton, sin conexión y error del servidor con *Reintentar*, y socio inexistente.

**Card "Cuenta para la app"** (E12a), debajo de la del grupo familiar y **solo si el club tiene `memberAppEnabled`**. Carga aparte de la ficha: si falla, la ficha sigue usable. Deslizar para refrescar la recarga junto con la ficha.

| Caso | Qué muestra |
| :--- | :--- |
| Cargando | Skeleton chico con la forma de la card |
| No se pudo leer | "No pudimos cargar la cuenta", con el motivo (sin conexión o error del servidor) y *Reintentar* |
| Sin cuenta, socio con DNI | "Todavía no tiene cuenta" + *Crear cuenta*: la misma hoja de contraseña que *Restablecer contraseña* de los admins (§4.3), con el aviso "Dale esta contraseña al socio en persona. Ingresa con su DNI y esta contraseña." Al guardar, "Cuenta creada" y la card muestra la cuenta |
| Sin cuenta, socio sin DNI | "Para crear la cuenta, cargale el DNI al socio." Sin botón: el DNI se carga con el lápiz del encabezado |
| Sin cuenta, socio dado de baja | La card no se muestra |
| Con cuenta de socio | "Ingresa con el DNI 30.111.222" — el DNI **de la cuenta**, que la API mantiene igual al del socio — + *Restablecer contraseña*, con el aviso de que se cierran sus sesiones abiertas y que se la dé en persona. Al guardar, "Contraseña restablecida" |
| Con cuenta de socio, socio dado de baja | "Cuenta suspendida" / "No puede ingresar mientras el socio esté dado de baja." sin acciones: la API desactiva la cuenta con la baja y la reactiva con el socio |
| Con cuenta de socio, visto por el superAdmin (E12b) | Además, *Hacer administrador* si el socio está activo. Confirma con "¿Hacer administrador a María Álvarez?" y "Va a ingresar con el mismo DNI y contraseña."; al terminar, "María Álvarez ya es administrador" y la card pasa a la fila de abajo. Mientras guarda, los botones de la card se deshabilitan. Un servidor que no responde a tiempo se relee: si la cuenta ya es de administrador, cuenta como hecho |
| El socio es administrador | "Ingresa con su cuenta de administrador." sin acciones: esa contraseña se restablece desde Administradores |
| Club sin `memberAppEnabled` | La card no se muestra |

Si al crear la cuenta ya hay una con ese DNI, o el socio ya tiene una (otro admin la creó mientras tanto), la hoja dice "Ya hay una cuenta con el DNI de este socio en el club." y la card se recarga al cerrarla. Si el alta se rechaza por otro motivo (el socio se dio de baja, se le borró el DNI o el club apagó la app del socio) o la cuenta ya no está al restablecer, la hoja muestra el aviso genérico de guardado y la card también se recarga al cerrarla. Los errores se distinguen por status code, nunca por el texto ([backend_api.md](backend_api.md) §5). Un servidor que no responde a tiempo al crear se avisa como falta de conexión: si el alta había entrado, el reintento da el aviso de cuenta existente y, al cerrar, la card la muestra.

En el formulario del socio, borrarle el DNI a un socio con cuenta da `400`: el campo DNI dice "Tiene cuenta para la app: el DNI no se puede borrar". El `409` de DNI en la edición puede venir también de una cuenta de admin, así que el aviso dice "Ya hay otro socio o una cuenta del club con este DNI".

**Anular un pago**: tocar una fila del historial abre el **detalle** (los mismos datos y la fecha de carga; quién lo cargó queda pendiente de backend, [backend_api.md](backend_api.md) §10) con la acción *Anular pago*, que pide confirmación en una segunda hoja:

- Dice el efecto: *"Ese mes vuelve a figurar impago y la mora se recalcula."*
- **Motivo opcional**, hasta 150 caracteres.
- Cualquier admin puede anular, no solo quien registró el pago.
- Se anula **un mes por vez**: un pago de tres meses son tres filas.
- Si otro admin ya lo había anulado, se avisa y el historial se refresca.

**Los pagos anulados siguen en el historial**, tachados, con la marca *ANULADO*, la fecha y el motivo. Desaparecer sin rastro haría creer que nunca se cobró. Un pago anulado no se puede tocar ni des-anular.

### 4.2.2 Grupos familiares

```
Ficha del socio ──[card Grupo familiar]
     │
     ├─ sin grupo ──[Armar grupo familiar]──► Elegir familiar ──┬─ familiar sin grupo ──► Confirmar (grupo nuevo + nombre) ──┐
     │                                                          └─ familiar con grupo ──► Confirmar (sumarse a su grupo)   ──┴► Cuotas (card con el grupo)
     │
     └─ con grupo ──► Grupo familiar ──┬─[lápiz]──────────► Nombre del grupo
                                       ├─[Sumar integrante]─► Sumar al grupo ──(ya está en otro grupo)──► Pasar de grupo
                                       ├─[quitar en la fila]─► Quitar integrante
                                       ├─[fila]─────────────► Cuotas de ese integrante
                                       └─[Eliminar grupo]───► Confirmar y volver
```

**Para qué existe el grupo**: para que un integrante pueda figurar como quien pagó la cuota de otro (*¿Quién pagó?* en Registrar pago, §4.2), y para registrar en un paso la cuota de todo el grupo (*Pagar por todo el grupo*, §4.2). **La cuota sigue siendo individual**: no hay abono familiar ni importe compartido, y la pantalla lo repite donde se arma o se mira un grupo, porque es la duda natural.

**Se entra desde las ficha del socio o desde la pestaña Grupos familiares del tab Socios.** La primera versión no tenía listado: un grupo se busca casi siempre a partir de una persona, y la API no borraba los grupos vacíos. Con `DELETE /api/family-groups/{id}` el listado se puede mantener limpio, y la revisión en el celular (2026-10-31) pidió poder entrar a un grupo para pagar por todos o editarlo sin pasar por un socio.

**Pestaña Grupos familiares** (`/admin/members?view=groups`): buscador por nombre del grupo o de un integrante y una fila por grupo con el nombre (o "Grupo familiar"), los integrantes y el badge **En mora** si algún integrante activo debe. Se ordena por el primer integrante; los grupos sin integrantes van al final con "Sin integrantes", para poder entrar y eliminarlos. Tocar la fila abre el grupo. El botón **+ Armar grupo** (`/admin/family-groups/new`) pregunta primero "¿Para qué socio es el grupo?" entre los activos sin grupo y sigue con el mismo *Elegir familiar* y la misma confirmación que desde las cuotas; al terminar vuelve al listado con el aviso. Es un paso más que desde la ficha del socio, a cambio de no tener que buscar antes al socio. La pestaña viaja en la URL igual que el chip, así una card del Inicio siempre abre la pestaña Socios.

**Registrar pago del grupo**, en el pie de la pantalla del grupo cuando tiene dos o más integrantes activos: abre Registrar pago con *Pagar por todo el grupo* ya activado (`?family=true`), anclado en el integrante con más días de mora, así los meses sugeridos cubren al que más debe y "¿Quién pagó?" arranca en él. Al volver, la pantalla del grupo muestra el mismo snackbar que las cuotas y se recarga. *Sumar integrante* pasa a ser el botón secundario.

**Card "Grupo familiar"** en las ficha del socio, entre la situación de la cuota y el historial:

| Caso | Qué muestra |
| :--- | :--- |
| Sin grupo | "Sin grupo familiar" + "Armalo si un familiar le paga la cuota." + botón secundario *Armar grupo familiar* |
| Con grupo | Nombre del grupo, los otros integrantes ("Con Laura Gómez y Tomás Gómez"; con tres, los tres nombres; con más de tres, "Con Laura Gómez, Tomás Gómez y 2 más") y un chevron. Toda la card abre el grupo |
| No se pudo leer el nombre | Igual que *con grupo*, con "Grupo familiar" como nombre. No es un error: el nombre es una comodidad y los integrantes ya están en el padrón cargado |
| Socio inactivo | Igual. Se puede armar o editar su grupo; la nota de inactivo de §4.2 sigue en el pie |

**Armar un grupo — tres toques desde las cuotas**: *Armar grupo familiar* → familiar → *Armar grupo*. No es un flujo principal desde el Inicio (se hace una vez por familia), así que el tope de §1 no aplica.

- **Elegir familiar**: buscador con foco al entrar, **solo socios activos**, sin el propio socio. Dos grupos: **mismo apellido** primero (es el caso más común) y **otros socios** de la A a la Z. Si un socio ya está en un grupo, la fila lo dice con un chip ("En Familia Torres"). Búsqueda sin resultados: "No encontramos socios activos con «…»" + *Limpiar búsqueda*.
- **Familiar sin grupo → grupo nuevo**. Hoja de confirmación con los dos integrantes, el campo **Nombre del grupo (opcional)** precargado con "Familia" y el apellido del socio, editable y borrable, y la nota de la cuota individual. *Armar grupo* crea el grupo y suma a los dos. Al terminar se vuelve a las cuotas con la card actualizada y un snackbar "Grupo familiar armado con Sofía Acosta".
- **Familiar con grupo → sumarse a ese grupo**. Hoja con el grupo, quiénes están hoy y quién se suma, y *Sumar al grupo*. No hay campo de nombre, porque el grupo ya existe. Al terminar se vuelve a las cuotas con un snackbar ("Lucía Álvarez se sumó a Familia Álvarez").

**Grupo familiar** (`/admin/family-groups/:familyGroupId`), de arriba abajo:

- **Encabezado** con el nombre (o "Grupo familiar" si no tiene), la cantidad de integrantes y un lápiz que abre *Nombre del grupo*.
- **Integrantes**, ordenados por apellido y nombre: nombre, el mismo badge que el listado (**En mora** / **Inactivo**, nada si está al día) y, a la derecha, *Quitar* (ícono con `tooltip` y `Semantics`, 48×48). Tocar el resto de la fila abre la ficha de ese integrante. Un integrante dado de baja **sigue en el grupo** hasta que alguien lo quite.
- **Eliminar grupo**, como acción de texto al pie de la lista, con un diálogo de confirmación: los integrantes siguen siendo socios, sus pagos no cambian y cada uno paga su propia cuota ([backend_api.md](backend_api.md) §5, `DELETE /api/family-groups/{id}`). Al terminar vuelve a la pantalla anterior con «Grupo eliminado». Un grupo que ya no existe (otro admin lo eliminó) se toma como eliminado. Mientras se borra, el botón queda deshabilitado con un indicador de carga, así un segundo toque no abre otra confirmación.
- **Pie fijo** con *Sumar integrante*.

**Sumar integrante** reutiliza la pantalla de elegir familiar ("¿A quién sumás a Familia Gómez?"), sin los integrantes actuales. Elegir a alguien sin grupo lo suma directo, sin confirmación: es reversible con un toque. Elegir a alguien que ya está en otro grupo pide confirmación, porque lo saca de ese grupo: *"¿Pasar a Valeria Gómez a Familia Gómez? Hoy está en Familia Torres y va a dejar ese grupo. Sus pagos no cambian."*

**Quitar** y **Eliminar** usan el diálogo estándar de bajas reversibles (§4.3), no el patrón de escribir el nombre:

- Quitar: *"¿Quitar a Tomás Gómez del grupo? Sigue siendo socio y sus pagos no cambian."*
- Eliminar: *"¿Eliminar Familia Gómez? Los integrantes siguen siendo socios y sus pagos no cambian."*

**Casos límite**:

| Caso | Tratamiento |
| :--- | :--- |
| Grupo con un solo integrante | Se permite (la API lo permite). La nota cambia a "Este grupo tiene un solo integrante. Sumá a un familiar para que puedan pagarse la cuota entre ellos." |
| Grupo sin integrantes | Vacío con mensaje ("Este grupo no tiene integrantes") y el pie *Sumar integrante* |
| Grupo inexistente (`404`) | "No encontramos este grupo" + *Volver*. Pasa con un id inválido o con un grupo que eliminó otro admin |
| Se quita al socio desde el que se entró | Se queda en el grupo, que ya no lo lista. Al volver, su card dice "Sin grupo familiar" |
| Pagos viejos hechos por un ex integrante | No cambian: el historial sigue mostrando "Pagó Laura Gómez (familiar)", porque el nombre sale del padrón y no del grupo |
| La lista estaba desactualizada (`409`) | Alguno de los dos socios ya está en un grupo: lo armó otra persona mientras tanto. No se creó nada. La hoja lo explica, sin *Reintentar*, y la lista de familiares se recarga sola; si el familiar ya tiene grupo, se ofrece sumarse a él. Mientras guarda, la hoja no se cierra (ni *Cancelar*, ni atrás, ni tocar afuera) |
| El servidor no respondió a tiempo al **crear** el grupo | El grupo y sus integrantes se crean en un solo pedido: o se creó con los dos o no se creó. La app lo comprueba releyendo a los dos socios: si comparten grupo, termina como armado; si no, la hoja dice «No sabemos si el grupo se creó» y *Reintentar* vuelve a comprobar antes de crear otro, así nunca queda un grupo vacío ni duplicado |
| Sin conexión / error del servidor al guardar | Aviso arriba de la hoja. Lo cargado (nombre incluido) queda igual. *Reintentar* |
| El servidor no respondió a tiempo | Asignar y quitar son idempotentes: se relee el socio (al sumar, `GET /api/members/{id}`) o el grupo (al quitar) y, si el cambio ya figura, se da por hecho. Si no figura, se reintenta sin preguntar dos veces. Un timeout también avisa al padrón, porque el cambio pudo haber entrado |

Estados de §5 en *Grupo familiar*: skeleton con la forma del encabezado, la nota y tres filas; sin conexión y error del servidor con *Reintentar*; vacío; inexistente. En *Elegir familiar*, el mismo skeleton de la pantalla de elegir socio (§4.2).

**Cualquier admin o super admin** arma, edita y desarma grupos: no es una acción de SUPER_ADMIN.

**Pantalla ancha (notebook)**: *Grupo familiar* se abre como panel de detalle a la derecha de las ficha del socio, y *Elegir familiar* como diálogo centrado de hasta 560 dp. Las hojas inferiores pasan a diálogos. Nada cambia de contenido.

### 4.3 ABM de administradores (solo superAdmin)

`Perfil → Administradores → [+ | lápiz | baja | reactivar] → Confirmar`

- **La baja es lógica y reversible**, nunca un borrado.
- **Un admin vinculado a un socio no se queda sin cuenta al darlo de baja** (E12b, [backend_api.md](backend_api.md) §5): deja de ser administrador y sigue usando la app como socio, con la misma contraseña. El diálogo lo dice corto — *"¿Dar de baja a Juan Álvarez como administrador?"* y *"Dejará de ser administrador y podrá seguir usando la app como socio."* —, el snackbar dice *"Juan Álvarez sigue como socio"*, y sale del listado: ya no es un admin inactivo, es un socio. Se lo vuelve a hacer admin desde su ficha (§4.2.1). Lo que sigue en esta sección vale para los admins sin socio vinculado.
- **La baja corta la sesión en el momento** ([backend_api.md](backend_api.md) §5): el admin dado de baja no puede volver a ingresar, y si tiene la app abierta su próximo pedido da `401`, el refresh también, y la app lo lleva al ingreso. Lo mismo con el reset de contraseña. El copy lo dice así.
- Por eso la confirmación es un diálogo estándar con copy claro — *"¿Dar de baja a Juan Pérez? Vas a poder reactivarlo cuando quieras."* — y **no** el patrón de escribir el nombre. Ese patrón se reserva para acciones genuinamente irreversibles; gastarlo en algo que se deshace con un tap es fricción sin contrapartida, y lo deja desgastado para el día que exista una acción que sí lo amerite.
- Un admin sin socio vinculado dado de baja sigue en el listado, marcado como inactivo, con la acción de reactivar en su fila. Desaparecer de la lista al desactivar hace creer que se borró. El vinculado a un socio es la excepción de arriba: el snackbar dice adónde fue.
- Una baja que no recibe respuesta a tiempo se relee: si el admin ya figura inactivo, o el vinculado ya no figura, cuenta como hecha.
- **No hace falta lógica defensiva contra la auto-baja del superAdmin**: el listado de la API nunca devuelve esa cuenta, así que no existe la fila que se podría tocar por error.

**Listado** (`/admin/admins`): activos primero y después los dados de baja. Dentro de cada bloque, los vinculados a un socio por apellido y nombre (sin acentos) y al final los sin vincular por DNI numérico: el orden sigue lo que se ve en la fila. Cada fila muestra el nombre del socio vinculado o, si no tiene, "DNI 30.222.333"; el email (o "Sin email") y, solo si está dado de baja, el badge Inactivo. Tocar la fila abre la edición; las filas dadas de baja suman *Reactivar*. FAB extendido *Nuevo administrador*. Estados de §5: skeleton, vacío con mensaje y error con *Reintentar*.

**Alta y edición** (`/admin/admins/new`, `/admin/admins/:adminId/edit`), con etiquetas visibles en cada campo:

| Campo | Regla |
| :--- | :--- |
| DNI | Requerido, solo números, de 6 a 8; se agrupa con puntos y viaja sin ellos |
| Email (opcional) | Formato y hasta 150 |
| Contraseña inicial | Solo en el alta, de 8 caracteres a 72 bytes (las letras con tilde y la ñ cuentan como dos, [backend_api.md](backend_api.md) §5), con mostrar/ocultar. La define el SUPER_ADMIN: la API no genera ninguna |
| Socio vinculado (opcional) | Campo que abre una hoja con buscador y lista perezosa sobre los socios activos (más el vinculado, si está inactivo) y "Sin vincular". Los socios ya vinculados a otra cuenta se ven deshabilitados con "Ya tiene una cuenta de administrador", para no terminar en un `409` evitable |

**La edición manda siempre `memberId`** (o `null` si se eligió "Sin vincular"): un `PATCH` sin el campo desvincula al admin de su socio ([backend_api.md](backend_api.md) §9). El `409` puede ser DNI repetido o socio ya vinculado a otra cuenta y la API no los distingue sin leer el `message`, así que el formulario avisa arriba "Ese DNI o ese socio ya los usa otra cuenta del club" y conserva lo cargado. Si el formulario tiene un socio vinculado, el `409` también puede ser que el socio ya tenga cuenta para la app (PR #33 de la API), y el aviso dice "Ese DNI o ese socio ya los usa otra cuenta del club. Si el socio ya tiene cuenta para la app, hacelo administrador desde su ficha."

En la edición, debajo del botón de guardar: **Restablecer contraseña** (hoja con la contraseña nueva y el aviso de que, si tiene la app abierta, la sesión se le cierra en el momento; como la de *Cambiar contraseña* del Perfil, no se cierra tocando afuera ni deslizando, y mientras guarda tampoco con *Cancelar* ni atrás) y **Dar de baja / Reactivar** con el diálogo estándar. Restablecer es lo que hace posible la pantalla de Recuperar contraseña (§3.1.2).

### 4.4 Reservar una cancha (admin)

`Reservas → Nueva → Seleccionar socio → Cancha → Horario → Confirmar → Éxito`

- El paso de selección de socio está siempre, también cuando el admin reserva para sí mismo (§2).
- La fecha arranca en **hoy**. Las franjas ocupadas se muestran **deshabilitadas con motivo** ("Ocupado", "Mantenimiento", "Turno fijo"), no ocultas: ocultarlas hace creer que la app está rota.
- La confirmación es una pantalla, no un diálogo.

### 4.5 Bloquear una cancha (admin)

`Reservas → Bloquear → Rango + motivo → Confirmar → Agenda actualizada`

Si el bloqueo pisa reservas existentes, la confirmación **debe listar las reservas afectadas** y decir qué pasa con ellas. Es el flujo con mayor potencial de daño de la app.

Construido en E9d: al tocar *Bloquear*, la app pide qué reservas pisa. **Si no pisa ninguna, bloquea directo**, como antes. Si pisa alguna, abre **Revisá el bloqueo** (pantalla, no hoja: la lista puede ser larga): cancha, rango y motivo; el aviso en rojo "Se cancelan 3 reservas. Quitar el bloqueo después no las devuelve."; cada reserva con su fecha, horario y socio o actividad; y el botón *Bloquear y cancelar 3 reservas*. Si mientras tanto se sumó una reserva, el servidor rechaza el bloqueo y la pantalla se actualiza sola con la lista nueva y el aviso "Mientras revisabas cambiaron las reservas de ese horario". Volver atrás deja el formulario como estaba.

### 4.6 Reporte de pagos

`Inicio → Reportes y métricas → Generar PDF de cuotas cobradas → meses en la grilla → Generar PDF → hoja con Compartir / Ver o imprimir`

La pantalla se titula **"Cuotas cobradas"**: "Reporte de cuotas cobradas" no entraba con la flecha de volver.

**El PDF lo genera el backend** (`GET /api/payments/receipts`, [backend_api.md](backend_api.md) §6): son las **tabletas** que hoy el admin arma a mano en Excel para imprimir y recortar, una por grupo familiar y mes cubierto (o por socio si no tiene grupo), con cada socio que pagó ese mes, su importe y el total; cada tableta sale dos veces lado a lado, con líneas de corte. La app elige el período, baja el PDF y lo comparte o imprime.

- **Entrada**: el botón *Generar PDF de cuotas cobradas* de Reportes y métricas (§4.7), en `/admin/reports/receipts`. Hasta la revisión del 2026-10-31 era un ícono en la barra de Socios, difícil de encontrar; ahí ya no está.
- **Período por fecha de cobro**, en **la misma grilla de meses de Registrar pago y con el mismo gesto**: se marca y desmarca mes a mes, arrancando con el mes actual. El primer toque en otro mes **reemplaza** ese mes inicial (así pedir el mes que terminó es un solo toque y no queda un rango con el mes en curso). Como el backend pide **un período continuo** (`paidFrom`–`paidTo`), los meses elegidos van siempre seguidos: se suma un mes vecino y se saca uno de las puntas; tocar un mes lejano empieza una selección nueva con ese mes, y un mes del medio no se puede sacar, así nunca queda un hueco. Sin ningún mes, *Generar PDF* se deshabilita. Los meses que todavía no empezaron no se pueden elegir, y la grilla va hasta tres años atrás. La app traduce el período a días (`paidFrom` = día 1 del primer mes, `paidTo` = último día del último mes). Se eligen meses y no días sueltos porque así rinde el club, y porque el selector de fechas de Flutter sale en inglés mientras la app no tenga la localización en español.
- **Pie fijo** dentro del área segura, como el de Registrar pago: el período elegido ("Agosto a octubre de 2026") y *Generar PDF*. Ahí mismo aparecen "Generando el PDF…", el aviso de que no hubo cobros o el error; la grilla no se mueve.
- **Al terminar, una hoja desde abajo** con "Tabletas listas", el período, *Compartir PDF* y *Ver o imprimir*. Reemplaza al bloque que aparecía al final de la lista y obligaba a bajar.
- **Estados**: generando (botón con progreso y "Generando el PDF…"; la grilla queda bloqueada hasta que responda, y una respuesta de un período que ya no está elegido se descarta), listo ("Tabletas listas", el período, *Compartir PDF* y *Ver o imprimir*), **sin cobros** (el `204`: "No hubo cobros en ese período, así que no hay tabletas para imprimir"), error sin conexión o del servidor, y **el servidor tardó demasiado** (el PDF tiene 60 s de espera, no los 15 s generales; si igual no alcanza, "Probá con menos meses o de nuevo en un rato" en lugar de "sin conexión"). Si el dispositivo no puede abrir o compartir el PDF, un snackbar lo dice.
- El archivo se llama por sus meses, no por las fechas ISO que usa el backend en el `Content-Disposition`: `cuotas-cobradas-octubre-2026.pdf`, `cuotas-cobradas-agosto-a-octubre-2026.pdf` o `cuotas-cobradas-noviembre-2025-a-febrero-2026.pdf`. Es lo que dice el PDF por dentro ("MES DE OCTUBRE 2026"), que no imprime fechas con números.

### 4.7 Reportes y métricas

`/admin/reports`, desde la tarjeta **Reportes y métricas** del Resumen general del Inicio, debajo de los contadores (revisión en el celular, 2026-10-31). No es tab: se mira una vez por mes, no varias veces por día.

- **Mes** con flechas, arrancando en el actual; no pasa del mes en curso.
- **Cuatro indicadores**: *Cobrado* y *Cuotas cobradas* del mes, por fecha de cobro como el PDF, cada uno con su cambio contra el mes anterior (flecha y texto, nunca color solo; sin comparación si el mes anterior no tuvo cobros); *Socios nuevos* del mes, por fecha de alta; y *En mora hoy*, que no depende del mes elegido y lo dice en la etiqueta.
- **Cobrado por mes**: barras de **los últimos seis meses, siempre terminando en el mes en curso** (antes la ventana seguía al mes elegido y solo se corría hacia atrás), de una sola serie. La del mes elegido va en navy con su importe arriba; las demás en azul, sin números. Tocar una barra elige ese mes; un mes más viejo se elige con las flechas y entonces ninguna barra queda resaltada. Cada barra se anuncia con mes e importe.
- **Generar PDF de cuotas cobradas** abre §4.6. Detrás de `FEE_RECEIPTS_ENABLED`, igual que antes: sin el endpoint en producción, la pantalla muestra solo las métricas.
- **Lo que no se muestra**: socios dados de baja por mes. La API no guarda la fecha de baja ([backend_api.md](backend_api.md) §10), y `updatedAt` cambia con cualquier edición. Decisión del autor: una métrica que no se puede calcular bien no se muestra.
- **Datos**: se calculan en la app con `GET /api/payments` (todos los pagos vigentes, sin paginar) y el padrón con la mora. Alcanza para el tamaño del club; cuando los pagos acumulados pesen, la salida es un endpoint de resumen en el backend.
- Estados de §5: skeleton, error con *Reintentar* (sin conexión o del servidor) y "pull to refresh". Se recalcula sola cuando cambia un pago o el padrón.

---

## 5. Estados por pantalla

Toda pantalla con datos remotos maneja estos casos. No se agregan "después".

| Estado | Tratamiento |
| :--- | :--- |
| **Loading** | Skeleton con la forma del contenido real. Spinner solo dentro de un botón, en acciones puntuales. |
| **Empty** | Mensaje + acción sugerida. Nunca una lista vacía muda. |
| **Error** | Mensaje en lenguaje del usuario + "Reintentar". Distinguir sin conexión de error del servidor. |
| **Success** | Confirmación textual + refresco del estado afectado. |
| **Sin conexión** | Mensaje propio. La conectividad dentro del predio es un caso real. |
| **Cargando más** | En listados paginados: indicador al pie, sin tapar lo ya cargado. |

**Tres vacíos distintos en el listado de socios**, error clásico tratarlos igual: padrón sin socios, ningún socio en mora (que es una buena noticia, no un error) y búsqueda sin resultados → "Limpiar búsqueda".

**Consecuencia técnica**: un `AsyncStateBuilder` compartido en `shared/widgets/` que reciba el estado del Cubit y los builders de cada caso, para no reimplementar el árbol de estados por pantalla.

---

## 6. Router y guards

Estructura de [app_router.dart](lib/core/router/app_router.dart), construida en E2 salvo el shell del socio:

```
GoRouter
├── /                              → SplashScreen (resuelve sesión)
├── /login                          (+ /forgot ← E11)
├── StatefulShellRoute (admin + superAdmin)
│   ├── branch: /admin              → Inicio
│   ├── branch: /admin/members       → Socios  ?filter=all|overdue|inactive · ?view=groups
│   ├── branch: /admin/reservations  → Agenda (solo con courtsEnabled)  ← E9c
│   └── branch: /admin/profile       → Perfil
├── rutas push del admin
│   ├── /admin/members/new, /admin/members/:memberId/edit  ← se suman en E5
│   ├── /admin/payments/new                            ← elegir socio (E6)
│   ├── /admin/members/:memberId/payments  (+ /new)    ← cuotas y registro (E6)
│   ├── /admin/members/:memberId/family-group/new      ← armar grupo (E6.5)
│   ├── /admin/family-groups/:familyGroupId  (+ /add)  ← grupo y sumar integrante (E6.5)


Una ruta con un `:familyGroupId` que no es un número vuelve a Socios, igual que con `:memberId`.
│   ├── /admin/reports                               ← reportes y métricas
│   │   └── receipts                                 ← PDF de cuotas cobradas (E10)
│   ├── /admin/courts   (+ /new, /:courtId/edit)       ← gestión de canchas (E9a)
│   ├── /admin/courts/:courtId/blocks  (+ /new, /new/review)  ← bloqueos de la cancha (E9b; revisión E9d)
│   ├── /admin/reservations/new  (+ /confirm)        ← nueva reserva (E9c)
│   ├── /admin/reservations/requests                 ← solicitudes de reserva de los socios (E12d)
│   ├── /admin/reservations/recurring  (+ /new, /new/confirm, /detail)  ← turnos fijos (E9d)
│   └── /admin/admins   (+ /new, /:adminId/edit)      ← solo superAdmin
└── StatefulShellRoute (socio)      ← E12c
    ├── branch: /home
    ├── branch: /reservations
    ├── branch: /payments
    └── branch: /profile
```

`StatefulShellRoute.indexedStack`: preserva el estado de cada tab, que es lo que el admin espera al volver de Socios a un listado a medio filtrar. `initialLocation` es `/`; el destino post-login del admin es `/admin`.

**Atrás del sistema** (botón o gesto de Android): en una pantalla apilada vuelve a la anterior, igual que la flecha del AppBar; en un tab que no es Inicio vuelve a Inicio; en Inicio sale de la app, sin "tocá de nuevo para salir". El shell no lo resuelve solo: sin el `PopScope` del `AdminShell`, el navegador raíz tiene una sola página y atrás cerraba la app desde cualquier tab.

**Guards** en el `redirect`:

1. Sin sesión + ruta protegida → `/login`.
2. Con sesión + ruta de auth → shell según rol.
3. `member` fuera de su shell (incluido `/admin/*`) → `/home`. El admin y el superAdmin fuera de `/admin/*` (incluido el shell del socio) → `/admin`.
4. `member` intentando `/admin/*` → fuera de la superficie admin.
5. `admin` intentando `/admin/admins` → fuera; solo `superAdmin`.
6. Sesión expirada (401 no recuperable del interceptor) → `/login` con mensaje de sesión vencida.

Las rutas con `:memberId` que no es un número vuelven a Socios en lugar de abrir una pantalla rota.

Esto requiere un `AuthBloc` de sesión, separado del `LoginCubit` de formulario que ya existe. Ambos existen desde E2; los seis guards se testean por rol.

---

## 7. Dirección visual

Paleta derivada de las capturas, confirmada en `AppColors`.

| Token | Hex | Uso |
| :--- | :--- | :--- |
| `brandNavy` | `#0C2340` | Bottom nav, cards destacadas, chip activo, texto primario |
| `brandGreen` | `#12784A` | Card "Gestión de Canchas" |
| `accentBlue` | `#2563EB` | FAB de crear socio, horarios, enlaces |
| `infoSurface` | `#DDE7F7` | Fondo de cards informativas (mora, próximos turnos) |
| `successSurface` / `successText` | `#C8EFD9` / `#0F6B41` | `RoleBadge`, estado "Al día" de las cuotas |
| `dangerSurface` / `dangerText` | `#FADBDB` / `#B3261E` | Contador de mora, errores de campo |
| `background` / `surface` | `#F4F6F9` / `#FFFFFF` | Fondo de pantalla / cards y campos |
| `textSecondary` | `#5B6472` | Placeholders y labels |

#### Contraste verificado — WCAG AA

§1 fija pantallas al sol en el predio y rango etario amplio como restricciones reales, así que los pares se miden antes de fijarse como tokens, no después. Mínimo exigido: **4.5:1** para texto normal.

| Par | Ratio | AA |
| :--- | :--- | :--- |
| `dangerText` sobre `dangerSurface` | 5.05 | ✅ |
| `successText` sobre `successSurface` | 5.25 | ✅ |
| `textSecondary` sobre `background` | 5.53 | ✅ |
| `textSecondary` sobre `surface` | 5.98 | ✅ |
| `brandNavy` sobre `background` | 14.58 | ✅ |
| `brandNavy` sobre `infoSurface` | 12.67 | ✅ |
| `accentBlue` sobre `surface` | 5.17 | ✅ |
| blanco sobre `brandNavy` | 15.79 | ✅ |
| blanco sobre `brandGreen` | 5.51 | ✅ |

Dos valores se corrigieron a partir de esta medición, antes de que quedaran fijados: `dangerText` era `#D32F2F` (**3.85** sobre `dangerSurface`, por debajo del mínimo) y `textSecondary` era `#6B7280` (**4.47** sobre `background`, apenas corto). Ambos son ajustes de luminosidad sobre el mismo tono, así que la lectura visual frente a las capturas no cambia.

**Separar la rampa de marca de la semántica aunque hoy compartan tono.** El verde de la card "Gestión de Canchas" es `brandGreen`; el del badge "Activo" es `successText`. Si mañana el estado del socio cambia de color, no se arrastra la card. Igual con `accentBlue` (acción) frente a `infoSurface` (información). Es lo que se degrada solo si no se explicita ahora.

**Tipografía**: Inter (ya está vía `google_fonts`), cuerpo en 16sp.

**Modo oscuro fuera de alcance.** Las capturas son un diseño *light*. Un `darkTheme` inventado sobre una identidad ajena es deuda, no feature.

---

## 8. Entregas

Vertical slices: cada PR entrega una feature de punta a punta (`domain` → `data` → `presentation`) con sus estados y sus tests. Antes de cerrar cada una: `flutter analyze` sin warnings y suite verde.

La columna **Falta backend** dice si la entrega necesita algo que la API todavía no expone; qué le falta exactamente a cada una está en [backend_api.md](backend_api.md) §10.

| # | Entrega | Falta backend | Estado |
| :--- | :--- | :--- | :--- |
| **E1** | **Migración de paleta y theming de lo ya construido** | — | ✅ Entregada |
| **E2** | **Base de conexión + shell del admin** | — (contra fakes) | ✅ Entregada |
| E3 | Inicio del Administrador | — | ✅ Entregada |
| E4 | Pagos: padrón de socios, búsqueda, chips y selección para el reporte | — | ✅ Entregada |
| E5 | Alta y edición de socio | No bloquea | ✅ Entregada — sin el scroll al socio recién creado (§4.1) |
| E6 | Registrar un pago, cuotas del socio y anulación, sobre el listado de E4 | No bloquea | ✅ Entregada |
| E6.5 | Grupos familiares: armar, ver, sumar, quitar, renombrar, eliminar y pagar por todo el grupo | No bloquea: usa los PR #22 y #23 de la API, ya en `develop` y todavía no en `main` | ✅ Entregada (PR #14) |
| E7 | Perfil del admin + cambiar contraseña + logout + cuota de referencia | No bloquea: usa el PR #23 de la API, ya en `develop` y todavía no en `main` | ✅ Entregada (PR #14) |
| E8 | ABM de administradores (superAdmin) | No bloquea | ✅ Entregada (PR #14) |
| E9a | Gestión de canchas: listar, crear, editar, dar de baja y reactivar | No bloquea: usa el PR #25 de la API, ya en `develop` y todavía no en `main` | ✅ Entregada (PR #22) |
| E9b | Bloqueos de cancha: listar, bloquear y quitar | No bloquea: usa el PR #26 de la API, ya en `develop` y todavía no en `main` | ✅ Entregada (PR #23) |
| E9c | Agenda del día y reservas puntuales: reservar y cancelar | No bloquea: usa el PR #27 de la API, ya en `develop` y todavía no en `main` | ✅ Entregada (PR #24) |
| E9d | Turnos fijos y bloqueo con reservas afectadas | No bloquea: usa los PR #28 y #29 de la API, ya en `develop` y todavía no en `main` | ✅ Entregada (PR #25 a #27) |
| E10 | Reporte de cuotas cobradas en PDF (lo genera el backend) | No bloquea: el endpoint está en `develop` y todavía no en `main` | ✅ Entregada (PR #14) — detrás de `FEE_RECEIPTS_ENABLED` hasta que el endpoint llegue a `main` |
| E11 | Recuperar contraseña (informativa) | No bloquea | ✅ Entregada (PR #14). No hay pantalla de primer ingreso (§3.1) |
| E12a | Cuenta del socio para la app: el admin la crea y le restablece la contraseña desde la ficha del socio | No bloquea: usa el PR #33 de la API, ya en `develop` y todavía no en `main` | ✅ Entregada (PR #29) |
| E12b | Admin ↔ socio: la baja de un admin vinculado lo deja como socio, y el superAdmin hace administrador a un socio | No bloquea: usa el PR #35 de la API, ya en `develop` y todavía no en `main` | ✅ Entregada (PR #30) |
| E12c | Superficie del socio: shell de cuatro tabs, estado de cuota e historial propios | Usa los PR #34 y #38 de la API, ya en `develop` y todavía no en `main` | ✅ Entregada (PR #31) |
| E12d | Solicitudes de reserva de los socios: el admin las aprueba o las rechaza | No bloquea: usa el PR #37 de la API, ya en `develop` y todavía no en `main` | ✅ Entregada (PR #32) |
| E12e | Reservas propias y cambio de contraseña del socio | No bloquea: usa el PR #37 de la API, ya en `develop` y todavía no en `main` | 🚧 En revisión: el próximo turno en el *Inicio*. Entregados: *Mis reservas* (PR #33), el cambio de contraseña (PR #34), *pedir turno* (PR #37) y cancelar una reserva (PR #38) |

### E1 — Migración de paleta y theming

Primera entrega: llevar lo que ya existe a la identidad de las capturas. **Sin cambios funcionales y sin tocar backend.**

- Reemplazar [app_colors.dart](lib/core/theme/app_colors.dart) — hoy Tailwind sky/slate — por los tokens de §7.
- Activar `useMaterial3: true` en [app_theme.dart](lib/core/theme/app_theme.dart); hoy corre con defaults de Material 2.
- Extraer `AppSpacing` y `AppRadius`: el valor `12` está repetido en cinco lugares del theme.
- Crear `app_text_styles.dart` con la escala tipográfica; hoy los estilos están inline en el `ThemeData`.
- Quitar los colores dark que no se usan, en lugar de dejar el `darkTheme` a medio cablear.
- Aplicar la paleta a lo existente: `login_screen`, `login_form`, `login_header`, `app_button`, `app_text_form_field`.
- Ruta `/dev/gallery`, solo en debug, con cada componente en cada estado. Reemplaza a Figma como catálogo y no se desincroniza porque *es* el código.

**Terminado cuando**:
- El login se ve con la paleta nueva y `/dev/gallery` muestra el catálogo completo.
- Todos los pares texto/fondo de §7 dan **≥ 4.5:1**, medidos, no estimados.
- La galería y el login se ven **a 130% y a 200% de escala de sistema sin overflow ni texto recortado** — verificado a mano en el emulador, no asumido. Es un criterio de aceptación, no un principio: sin número y sin pantalla concreta, es lo primero que se cae ante presión de tiempo.
- `flutter analyze` limpio y los tests existentes en verde.

### E2 — Base de conexión + shell del admin

Dejar la conexión al backend **armada y lista**, sin depender de que la API esté disponible.

- `--dart-define=API_BASE_URL` con el **remoto por defecto**: hoy [api_client.dart](lib/core/network/api_client.dart) tiene `localhost` hardcodeado como default, contra lo que fija el `CLAUDE.md`.
- Centralizar endpoints en `core/constants/api_constants.dart` en lugar de strings dispersos por los data sources.
- Sumar `superAdmin` al enum `UserRole` de [user.dart](lib/features/auth/domain/entities/user.dart) y al mapeo del `UserModel`.
- Interceptor de refresco de token en el `ApiClient`, detrás del contrato acordado. Quedó escrito y testeado contra un mock antes de que el endpoint existiera.
- **Fake data sources por flavor**: cada repositorio con implementación remota y una fake seleccionada por `--dart-define`. Es lo que permite construir E3–E8 sin backend, y lo que el `CLAUDE.md` ya pide ("UI development con datos mockeados"). Los fakes viven junto a la implementación remota, detrás de la misma interfaz de `domain`.
- `AuthBloc` de sesión + Splash con los estados de §3.1.1 + guards de §6.
- Shell del admin con los 3 tabs de §3.2.

**Terminado cuando**: se puede navegar el shell completo del admin contra fakes, cambiar a remoto solo con un `--dart-define`, un build de release con fakes **falla al arrancar** en lugar de entregar cuentas de prueba, y los guards se testean por rol (`member`, `admin`, `superAdmin`).

### E3 — Inicio del Administrador

Primera pantalla de la app que lee datos reales del club.

- **Sin endpoint de resumen**: los dos contadores se arman con `GET /api/members` y `GET /api/payments/delinquency`, las dos llamadas en paralelo y un solo estado de carga. Un endpoint de resumen sigue siendo una mejora posible, no un bloqueo.
- `ActiveMembersCard` y `OverdueMembersCard`, ambas navegan a `/admin/members` sin pre-filtro. *(E4 las repuntó al tab Pagos, cada una con su chip — §3.2.1.)*
- Accesos rápidos a *Gestión de socios* y *Gestión de canchas*.
- **"Próximos turnos" queda fuera**: la API todavía no tiene canchas ni reservas. Se suma en E9, con la agenda.
- Estados de §5 resueltos en la pantalla: skeleton con la forma de las cards, error con "Reintentar" que no tapa los accesos rápidos, y pull-to-refresh para volver a pedir el resumen.

**Terminado cuando**: el Inicio muestra ambos contadores contra la API real, un fallo de red se explica y se puede reintentar sin salir de la pantalla, y los accesos rápidos abren las pantallas de socios y canchas.

### E4 — Pagos: padrón de socios y selección de cobranza

El listado de socios deja de ser una pantalla aparte y pasa a ser **el contenido del tab Pagos** (§3.2.2). Con eso desaparece `/admin/members` como ruta push y el tab deja de ser un placeholder.

- Tres chips con contador en lugar de cuatro: **Todos**, **En mora** y **A cobrar**. Los dos primeros se derivan de la API; el tercero es la canasta manual que reemplaza al FAB verde de las capturas.
- El filtro viaja por query param, así que las tres entradas del Inicio (card de activos, card de mora, acceso rápido a socios) llegan cada una con su chip puesto.
- **Sin endpoint nuevo**: el padrón se arma con `GET /api/members` y `GET /api/payments/delinquency` en paralelo, las mismas dos llamadas que ya usa el Inicio. Búsqueda, filtrado y orden se resuelven en el cliente porque la API no los expone.
- Fake data source con 40 socios (34 activos, 6 inactivos, 5 en mora), chico a propósito para poder recorrerlo de punta a punta mientras se desarrolla. **El fake del Inicio deriva sus contadores de ese mismo padrón**, así que los dos números del mismo concepto no pueden contradecirse ni aunque alguien toque el generador; un test lo fija.
- Alta, edición y generación del reporte quedan **dibujadas y deshabilitadas**, con aviso de en qué entrega se habilitan.
- *(E6 quitó el chip "A cobrar", la marca de cada fila y el botón de reporte — §3.2.2.)*

**Terminado cuando**: las tres entradas del Inicio abren Pagos con el chip correcto, la búsqueda ignora acentos, la selección de "A cobrar" sobrevive a cambiar de chip y a un refresh, los cuatro vacíos se explican, y la pantalla renderiza sin overflow a 130% y 200% de escala de texto.

### E5 — Alta y edición de socio

Las dos primeras pantallas de escritura de la app. El contrato está en [backend_api.md](backend_api.md) §5; lo que define esta entrega es el comportamiento del formulario, que es donde se juega la usabilidad.

**Validación**: híbrida, no una sola estrategia.
- **Al perder el foco** se valida el campo que se abandona, solo si el usuario ya escribió algo. Validar mientras se tipea marca en rojo un DNI a medio escribir; validar recién al enviar obliga a recorrer el formulario de nuevo.
- **Al enviar** se validan todos los campos, se hace foco y scroll al primero con error.
- El mensaje va **debajo del campo**, en `dangerText`, y el campo queda con borde de error. Nunca en un snackbar: se va solo y no dice a qué campo corresponde.
- Un campo con error se limpia en cuanto pasa a ser válido, sin esperar al submit.

**Teclado y formato**: `TextInputType.number` para DNI, `TextInputType.phone` para teléfono, `emailAddress` para email, capitalización de palabras en nombre y apellido. Un admin cargando socios de a diez no debería cambiar de teclado a mano.

**Formato mientras se escribe**: el DNI se agrupa con puntos (`30.111.222`) y el teléfono lleva un guion después de la característica (`3498-462578`, `342-4123456`, `11-55667788`), solo para leerlos mejor. La característica se detecta con las reglas del plan de numeración que publica `libphonenumber`, porque su largo (2, 3 o 4 dígitos) no se deduce de los primeros dígitos solos: el guion aparece recién cuando la característica queda definida. Los dos campos aceptan únicamente dígitos y **viajan a la API sin separadores**: el DNI tiene que coincidir con el de la base para que la búsqueda y el `409` de duplicado funcionen, y el teléfono se guarda con el mismo criterio.

**Errores del servidor**: el 409 de DNI duplicado se mapea al campo `dni` **por el status code**, nunca por el texto del mensaje, porque la API no expone un código de error estable ([backend_api.md](backend_api.md) §4). Desde el 2026-11-15 chocan dos cosas, el DNI y el nombre y apellido: sin DNI en el envío solo puede ser el nombre, en la edición lo que no cambió descarta a uno de los dos, y si no el aviso nombra los dos (§4.1). El resto de los campos conserva lo cargado.

**Terminado cuando**: alta y edición funcionan contra fakes y contra la API, el DNI duplicado se muestra en el campo, abandonar con cambios pide confirmación, y hay tests de widget de la validación y unitarios del mapeo DTO ↔ dominio.

### E6 — Registrar un pago, cuotas del socio y anulación

La primera escritura que mueve plata. Las pantallas y sus decisiones están en §4.2; el contrato, en [backend_api.md](backend_api.md) §6.

- **Feature `payments`** con sus tres capas. El dominio modela el mes como `BillingMonth` (año + mes), no como `DateTime`: la API habla de "primer día del mes" y comparar fechas con hora trae errores de zona horaria en los bordes.
- **Las cuotas del socio se arman con cuatro llamadas**: padrón, mora, historial con anulados y cuota del club. Si la cuota del club falla, la pantalla sigue y el importe arranca vacío: es una comodidad, no un dato necesario.
- **Control de mes ya pago y de socio activo en el cliente** (`RegisterPaymentUseCase`): antes de enviar relee el socio y su historial — solo esas dos llamadas, no el ledger completo. El socio inactivo solo lo controla la app (la API no lo rechaza); el mes ya pago lo rechaza también la API, y su `409` se traduce a los meses que el historial muestra pagos.
- **Un timeout no es una falta de conexión** (`ResponseTimeoutFailure`, subtipo de `NetworkFailure`): sin respuesta, la escritura pudo haber llegado, así que el registro y la anulación lo resuelven releyendo el historial en lugar de afirmar que no se guardó.
- **El padrón se recarga cuando cambia un pago**, igual que cuando cambia un socio, así que Pagos y sus contadores de mora no quedan viejos después de cobrar o anular.
- **Fake de pagos** coherente con el de socios: cada socio arranca con seis meses de historial que cierran con sus días de mora, valida duplicados, mes ya pago, familiar fuera de grupo, socio inexistente y doble anulación, y al cobrar o anular le recalcula la mora al socio en el fake del padrón.
- Se quitan el chip "A cobrar", la marca de cada fila y el botón de reporte del pie (§3.2.2).
- El `404` de la API pasa a tener su propia falla (`NotFoundFailure`) en lugar de caer como error genérico del servidor.

**Terminado cuando**: se puede cobrar desde el Inicio en cuatro toques y desde la fila del socio, anular un pago desde su historial, los cinco casos de error de §4.2 conservan lo cargado, un mes ya pago no se cobra dos veces, Pagos refleja la mora nueva al volver, y hay tests de dominio, del mapeo DTO ↔ dominio, de los dos Cubits y del flujo completo en pantalla.

### E7 — Perfil del administrador y cuota de referencia

Las pantallas están en §3.2.3.

- **Feature `club`**: `GET` y `PATCH /api/clubs/me`. La cuota viaja en pesos y se modela en centavos, igual que los pagos, con la misma conversión (`core/network/money_json.dart`). Es el único lector de `/clubs/me`: las cuotas del socio toman la cuota de referencia de `ClubRepository` en `LoadMemberLedgerUseCase`, y si esa lectura falla el importe arranca vacío.
- **Cambio de contraseña propio** sobre `PATCH /api/auth/me/password` (`ChangeOwnPasswordUseCase`), para ADMIN y SUPER_ADMIN, sin pedir la actual. El socio lo usa desde E12e, a través de `MemberProfileCubit`. `PATCH /api/admins/{id}/password` queda solo para el reset de otro admin (E8). `UserRole.canEditClubFee` habilita la cuota para los dos roles del admin, en un solo lugar, como `canManageAdmins`. El cambio de contraseña lo tenía `canChangeOwnPassword`; desde E12e vale para todos los roles y el permiso ya no existe (§3.3).
- El socio vinculado se lee con `GET /api/members/{id}` por `memberId`, sin bajar el padrón ni la mora del club. Si esa lectura falla, *Tu cuenta* lo omite y el resto del Perfil sigue usable.

**Terminado cuando**: el ADMIN y el SUPER_ADMIN cambian su contraseña y vuelven al login; los dos editan y borran la cuota y la ve precargada al registrar un pago; un fallo del club no impide cerrar sesión; hay tests del mapeo de la cuota, de las reglas de contraseña y del Perfil por rol.

### E8 — ABM de administradores (superAdmin)

Las decisiones están en §4.3; el contrato, en [backend_api.md](backend_api.md) §5.

- **Feature `admins`** con sus tres capas. El dominio normaliza `active` (booleano) contra el `MemberStatus` del socio solo en la vista, para reutilizar el mismo badge.
- La lista cruza `GET /api/admins` con el padrón para mostrar el nombre del socio vinculado.
- `AdminModel.bodyFromDraft` incluye `memberId` siempre; un test lo fija.
- Fake con un admin suelto, uno vinculado a un socio y uno dado de baja; da `409` a DNI o socio repetidos.

**Terminado cuando**: el SUPER_ADMIN crea, edita (sin perder el vínculo), da de baja, reactiva y restablece la contraseña de un admin; un ADMIN no llega a la ruta; el `409` se muestra sin perder el formulario; hay tests del mapeo, del fake y del flujo de alta.

### E9a — Gestión de canchas

El primer paso de E9, el único que no necesita la agenda. El contrato está en [backend_api.md](backend_api.md) §5 (PR #25 de la API).

- **Feature `courts`** con sus tres capas: listar, crear, editar, dar de baja y reactivar. Mismo patrón que E8 (listado, formulario, `409` sin perder lo cargado, baja con confirmación).
- **Se entra desde el Perfil**, en la sección *Club*, debajo de la cuota de referencia, y **solo si `courtsEnabled` es `true`**. Es configuración del club, como la cuota, y se toca pocas veces: no gana un lugar en el Inicio ni en la barra (§3.2). El Perfil ya lee `/api/clubs/me`, así que mostrarlo no suma ningún pedido. Con la agenda (resto de E9), Reservas entra como tab y se revisa si canchas suma un acceso ahí.
- **Los horarios se eligen de una lista, de media hora en media hora**, más `23:59` para cerrar. Es más simple que el selector de hora de Material, que sin localización configurada sale en inglés y con AM/PM. Una cancha cargada con otro horario (`08:15`) lo conserva en la lista. "Cierra" muestra el error en el momento si no es posterior a "Abre", y la app nunca manda ese pedido.
- **El listado pone las activas primero**, cada grupo por nombre. Las inactivas dicen *Inactiva* y tienen *Reactivar* en la fila, como los admins.
- `ClockTime` (hora y minuto) es del dominio y no depende de Flutter; se mueve a `shared` cuando lo usen las reservas.
- **Crear una cancha no es idempotente, así que un timeout no se trata como falta de conexión** (ver *Un timeout no es una falta de conexión*, más arriba): `SaveCourtUseCase` relee las canchas y, si ya figura una con ese nombre, el formulario termina como *Cancha creada*. Si todavía no figura, pide reintentar; y si ese reintento del mismo nombre da `409`, es la cancha del primer envío y también termina como creada. Un `409` sin timeout previo sigue siendo un nombre repetido. El repositorio avisa al listado también con un timeout o un `409`, porque en los dos casos lo que está en pantalla puede estar viejo. Editar, dar de baja y reactivar son idempotentes y no cambian.
- Fake con dos canchas activas y una dada de baja. Da `409` a un nombre repetido sin distinguir mayúsculas, como la API.

**Terminado cuando**: con `courtsEnabled`, el admin llega a *Canchas* desde el Perfil y crea, edita, da de baja y reactiva una cancha; sin el flag, el acceso no aparece; un nombre repetido se explica sin perder el formulario; un horario que cierra antes de abrir no se puede guardar; hay tests del mapeo, de las reglas, del orden, del fake y del flujo.

### E9b — Bloqueos de cancha

Lo puntual que saca una cancha de uso: mantenimiento o un evento, aunque dure varios días. Lo recurrente (clases, turnos fijos) va en otra entrega. El contrato está en [backend_api.md](backend_api.md) §5 (PR #26 de la API).

- **Se entra desde la cancha**: *Canchas → la cancha → Bloqueos*. Es la lista de los bloqueos **de hoy en adelante**, por inicio, con el motivo (o *Sin motivo*) y *Quitar* en cada fila.
- **Bloquear** abre un formulario con *Desde el día*, *Desde la hora*, *Hasta el día*, *Hasta la hora* y *Motivo (opcional)*. **Arranca con el día de hoy completo, del horario de apertura al de cierre de la cancha**, así el caso más común (bloquear hoy) es un solo toque. Las horas usan la misma lista de media hora que la cancha; "Hasta la hora" muestra el error en el momento si no termina después de empezar.
- **El día se elige con el selector de Material, que ahora está en castellano** (`flutter_localizations` con `es_AR`). Sin eso salía en inglés ("November", "S M T W"). De paso quedan en castellano el menú de copiar y pegar y el "Atrás" del botón de volver.
- **Quitar pide confirmación** y no tiene "deshacer": un bloqueo quitado por error se vuelve a cargar. Si otro admin ya lo había quitado, la app lo toma como quitado y recarga, en lugar de mostrar un error. Si el servidor no responde a tiempo, relee la lista: si el bloqueo ya no figura, lo da por quitado sin mostrar un error, igual que al quitar a un integrante de un grupo familiar. Mientras el servidor contesta, *Quitar* muestra que está trabajando y no se puede volver a tocar; para un lector de pantalla, cada *Quitar* dice de qué bloqueo es ("Quitar el bloqueo: Sáb 15/08/2026, de 09:00 a 12:00").
- **Un timeout al bloquear no se trata como falta de conexión** (ver *Un timeout no es una falta de conexión*): la API acepta bloqueos que se solapan, así que reintentar a ciegas deja dos iguales. `CreateCourtBlockUseCase` relee los bloqueos de la cancha desde el día de inicio y, si ya figura uno con el mismo inicio, fin y motivo, termina como *Cancha bloqueada*. Si no figura, el formulario avisa "No sabemos si el bloqueo se guardó. Revisá la lista antes de volver a bloquear." en lugar del mensaje de conexión. El repositorio avisa a la lista también con un timeout, para que se relea.
- Las fechas se muestran como `lun 03/08/2026`: un bloqueo de un solo día es una línea ("Sáb 15/08/2026, de 09:00 a 12:00"); uno de varios días, dos ("Desde el…", "Hasta el…").
- Fake con un bloqueo de mañana en la *Cancha de Pádel 1*, relativo al reloj, así siempre se ve en la lista.

**Bloquear sobre reservas** (flujo §4.5, construido en E9d). **Decidido el 2026-11-10 (comentario en club-management-api#26): el bloqueo pisa la reserva.** Al confirmar, las reservas listadas se cancelan en la misma operación, y solo esas; quitar el bloqueo después no las devuelve, y la confirmación lo dice. El contrato está en [backend_api.md](backend_api.md) §5.

**Terminado cuando**: el admin bloquea una cancha un día completo en un toque, o un rango de varios días con motivo; ve los bloqueos de hoy en adelante y quita uno con confirmación; un bloqueo que termina antes de empezar no se puede guardar; hay tests del mapeo, de las reglas, del fake, del formato y del flujo.

### E9c — Agenda y reservas puntuales

El flujo §4.4 sobre `/api/reservations` (PR #27 de la API). Los turnos fijos y el bloqueo con reservas afectadas van en entregas aparte.

- **Tab Reservas** (solo con `courtsEnabled`): la agenda de un día, con *‹ día anterior*, el día (tocándolo se elige otro) y *día siguiente ›*. Por cada cancha activa: sus bloqueos del día ("Bloqueada 08:00 a 12:00 · motivo"), sus reservas ("19:00 a 20:00" y el socio) con *Cancelar*, o *Libre todo el día*.
- **Nueva reserva** arranca en el día que se está mirando: *Día*, *Socio* (hoja con búsqueda por nombre o DNI, solo activos), *Cancha*, *Duración* (**propuesta**: 1 hora, 1 hora y media o 2 horas) y *Horario*: un chip por cada inicio, cada 30 minutos, dentro del horario de la cancha. **Los ocupados se ven deshabilitados con el motivo** ("09:00 · Ocupado", "08:00 · Bloqueada", "07:30 · Ya pasó"), no se ocultan.
- **La confirmación es una pantalla** (*Revisá la reserva*) con el resumen. Si el socio está en mora, lo avisa y deja reservar igual, como dice el documento V6. Si el horario se ocupó entre medio (`409`), lo explica y no deja confirmar: hay que volver y elegir otro. Al volver, el formulario ya se recargó: el horario aparece como ocupado y deja de estar elegido. **Un timeout o un `409` no se dan por fallo sin releer**: si la reserva de ese socio, cancha y horario ya figura en el día, cuenta como confirmada (un reintento después de un timeout que sí entró da `409` contra la propia reserva).
- **Cancelar** pide confirmación con *Volver* y *Cancelar reserva* (el diálogo compartido suma un texto opcional para el botón de salir, porque "Cancelar" y "Cancelar reserva" juntos confunden). Si otro admin ya la había cancelado, cuenta como cancelada.
- La disponibilidad (`SlotRules`) se calcula en el dominio con las reservas y los bloqueos del día; la API vuelve a validar todo. La agenda se recarga sola con cualquier cambio de reservas o de bloqueos, y **reutiliza el padrón entre recargas**: lo vuelve a pedir solo al deslizar para refrescar o cuando cambia el padrón.
- Fake con una reserva de mañana en la *Cancha de Tenis 1*, relativa al reloj, así se ve junto al bloqueo de la *Cancha de Pádel 1*.

- **Dar de baja una cancha cancela sus reservas desde ahora** (decisión de producto). No suma texto a ninguna pantalla: el aviso va solo en el diálogo de confirmación que ya existía, con una frase fija ("Se cancelan las reservas que tenga desde ahora y se dan de baja sus turnos fijos. No se va a poder reservar hasta que la reactives"; la mención de los turnos fijos se sumó en E9d). No se muestra cuántas son. La agenda se recarga sola cuando cambia una cancha.

El card "Próximos turnos" del Inicio (§3.2.1) y bloquear sobre reservas existentes (§4.5), que quedaban pendientes acá, se entregaron con E9d (PR #25 y #27).

**Terminado cuando**: con `courtsEnabled` aparece el tab y sin el flag no; el admin ve la agenda de cualquier día, reserva para un socio en cuatro toques más la confirmación, ve el aviso de mora, no puede elegir un horario ocupado, bloqueado o pasado, y cancela una reserva con confirmación; hay tests de la disponibilidad, del armado de la agenda, del mapeo y del flujo.

### E9d — Turnos fijos y bloqueo sobre reservas

Lo que quedaba de E9. Usa los turnos fijos (PR #28 de la API) y la vista previa del bloqueo con la cancelación de lo que pisa (PR #29), los dos en `develop` desde el 2026-11-16 ([backend_api.md](backend_api.md) §5). El modelo es el del documento técnico V6 §04: un turno fijo es de un socio **o** de una actividad del club sin socio (clases, escuela), vale como mucho un año, y al crearlo se generan todas sus fechas como reservas en la misma operación; si una sola choca, no se crea ninguna.

**Decidido el 2026-11-13:**

- **En la agenda**, una fecha de turno fijo dice "Marcos Gómez · Turno fijo" y una de actividad "Clases de tenis · Actividad". El botón es *Saltear* en lugar de *Cancelar*, y el diálogo aclara que se cancela solo esa fecha y las demás semanas siguen igual.
- **En Nueva reserva**, un horario ocupado por un turno fijo dice "18:00 · Turno fijo", y uno de actividad, "17:00 · Actividad".
- **Dar de baja a un socio** lo avisa en el diálogo: se cancelan sus reservas desde ahora y sus turnos fijos, y reactivarlo no los recupera.
- **Lista de turnos fijos**: se abre con *Turnos fijos* en la barra de la agenda. Chips *Vigentes* (por defecto), *Vencidos* y *Dados de baja*, agrupada por día de la semana. Tocar uno abre su detalle con *Renovar* y *Dar de baja*.
- **Nuevo turno fijo**: *De un socio* o *Actividad del club* (con descripción), cancha, día de la semana, duración y horario. Los horarios son chips dentro del horario de la cancha, **sin marcar ocupados**: saberlo pediría la agenda de cada semana. Si alguna fecha choca, la API la rechaza y la confirmación lista cuáles. **Vigencia**: *Desde* arranca hoy; *Hasta* con atajos 3 meses · 6 meses (preelegido) · 1 año, o una fecha exacta.
- **La confirmación es una pantalla** (*Revisá el turno fijo*): quién, cancha, "todos los martes, 18:00 a 19:00", la vigencia y cuántas fechas se reservan, el aviso de mora y, si la API rechaza, las fechas que chocan.
- **Renovar** propone *Desde* el día siguiente al vencimiento (u hoy si ya venció) y los mismos atajos para *Hasta*.

**Cómo quedó construido:**

- La lista carga una sola vez todos los turnos (`GET /api/recurring-slots` sin `state`) junto con las canchas y el padrón, y los chips filtran en el cliente. Un turno vigente que vence en 30 días o menos lo avisa en rojo ("Vence en 12 días"); uno vencido dice "Venció el …".
- El detalle muestra quién, cancha, cuándo, vigencia y estado, con *Renovar* y *Dar de baja*. Uno dado de baja no ofrece acciones: se crea otro.
- **Un timeout no se da por fallo sin releer**, como en las reservas: al crear o renovar, si el turno ya figura en la lista, cuenta como hecho. Dar de baja uno que otro admin ya había dado de baja (`409`) cuenta como hecho.
- Un `409` sin `details` (dos altas a la vez) muestra "Alguna fecha ya está ocupada" sin lista.
- Crear, renovar o dar de baja recarga la agenda, Nueva reserva y "Próximos turnos": los cambios de turnos fijos llegan como cambios de reservas.

- **Saltear una fecha** (un feriado) es cancelar esa reserva, como cualquier otra.
- **No se edita**: para cambiar día, horario o cancha se da de baja y se crea otro.
- **Renovar**: una acción sobre un turno vencido o por vencer crea uno igual con nueva vigencia; si una fecha nueva choca, avisa como al crear.
- **Dar de baja un turno fijo** cancela sus fechas desde hoy; las pasadas quedan.
- **Dar de baja un socio** cancela en la misma operación todas sus reservas desde ahora, sueltas y de turnos fijos, y la confirmación lo avisa.
- **Un bloqueo gana también sobre turnos fijos y actividades**: cancela solo las fechas que pisa, el turno sigue las demás semanas, y la confirmación las lista junto con las reservas sueltas (§4.5).
- **Socio en mora**: avisa y deja crear el turno fijo, igual que una reserva suelta. **Renovar no avisa** (decisión del 2026-11-21): la hoja no tiene la mora del socio, y la respuesta de la API la trae recién después de renovar.
- **Duración**: 1 hora, 1 hora y media o 2 horas, las mismas que la reserva suelta.
- **"Próximos turnos" del Inicio** (§3.2.1): las reservas confirmadas de hoy que todavía no terminaron, de todas las canchas y de cualquier origen, las primeras y *Ver agenda*. Sale de `GET /api/reservations?date=` del día, sin endpoint nuevo.

### E10 — Reporte de cuotas cobradas en PDF

Las decisiones están en §4.6. **`GET /api/payments/receipts` está en `develop` (test) desde el PR #22 de la API, pero todavía no en `main` (producción)**, donde una ruta sin handler probablemente vuelve `500` por el `@ExceptionHandler(Exception.class)` genérico. Por eso el reporte va detrás de un flag de compilación: con data sources remotos **se habilita con `--dart-define=FEE_RECEIPTS_ENABLED=true`**, que hoy solo vale contra test; apagado, Pagos no muestra el ícono y `/admin/payments/report` redirige a Pagos. Con los fakes está siempre habilitado. Cuando el endpoint llegue a producción, el flag se saca en un PR aparte.

- **Feature `reports`**: el dominio solo modela el período y el documento (bytes y nombre). El repositorio baja el PDF con `responseType: bytes`, lee el nombre del `Content-Disposition` y traduce el `204` a "sin cobros".
- Compartir e imprimir con `printing`, detrás de una interfaz para probar el flujo sin el plugin. El fake devuelve un PDF mínimo de prueba.

**Terminado cuando**: desde Pagos se baja el PDF de un mes y de un rango, se comparte y se imprime; un período sin cobros muestra el vacío y no un error; hay tests del período, del data source (query, nombre de archivo, `204`, `400`) y del flujo.

### E6.5 — Grupos familiares

El último requisito de la Etapa 1 de V6 sin pantalla. Las decisiones están en §4.2.2; el contrato, en [backend_api.md](backend_api.md) §5. Se numera E6.5 para no renumerar E7 a E12, que ya se citan en el código (`TODO(E11)`).

- **Feature `family_groups`** con sus tres capas. El dominio expone `FamilyGroup` (`id`, `name` nullable) y un `displayName` que cae en "Grupo familiar" cuando no hay nombre.
- **Endpoints**: `POST /api/family-groups`, `GET /api/family-groups/{id}`, `PATCH /api/family-groups/{id}`, `PATCH /api/members/{id}/family-group` con `{ "familyGroupId": … }` (requerido; si el socio ya estaba en otro grupo, lo mueve) y `DELETE /api/members/{id}/family-group` (idempotente: sin grupo devuelve `200` igual). Se suman a `api_constants.dart`.
- **Elegir familiar** lee el padrón y `GET /api/family-groups` en paralelo: el listado de grupos solo pone nombre a los chips ("En Familia Torres"), nunca se muestra como lista.
- **Integrantes = padrón filtrado por `familyGroupId`**. La API no los devuelve, así que *Grupo familiar* hace dos llamadas en paralelo (grupo y padrón) y las cuotas reutilizan el padrón que el ledger ya trae, más una sola llamada por el nombre.
- **`PATCH` del grupo es reemplazo completo**: renombrar manda `name` siempre, y un campo vacío (o solo con espacios) se manda como `null`.
- **Armar un grupo** = un solo `POST /api/family-groups` con `memberIds`, en una transacción del servidor. `409` si alguno ya tiene grupo (la lista estaba desactualizada) y `404` si alguno no es del club. No hay progreso parcial que recordar: *Reintentar* manda el mismo pedido, tras comprobar que el anterior no entró.
- **Toda asignación, quita, armado o eliminación avisa al padrón** (el mismo aviso de cambio que usan el alta y la baja), así Pagos, las cuotas y *¿Quién pagó?* quedan al día sin pull-to-refresh. Armar y eliminar un grupo lo avisan una sola vez, con `MemberRepository.notifyRosterChanged` (al eliminar, también si el grupo ya no existía), porque cambian el grupo de varios socios a la vez: cada aviso recarga el padrón y la mora en todas las pantallas que escuchan.
- **Fake de grupos** coherente con el padrón fake (que ya trae `familyGroupId`): crea el grupo con sus integrantes, renombra, elimina y deja a los integrantes sin grupo; da `409` si alguno ya tiene grupo y `404` a un socio o grupo inexistente.
- `MemberListTile` suma una variante de acción a la derecha (editar, como hoy, o quitar), sin cambiar la fila de Pagos.
- **Pagar por todo el grupo** en Registrar pago (§4.2): `LoadFamilyPaymentStatusUseCase` lee el historial de cada integrante activo para mostrar qué se le cobra, y `RegisterFamilyPaymentUseCase` lo relee antes de enviar, saltea lo ya pago y manda un solo pedido con `PaymentRepository.recordPayments` (`POST /api/payments/batch`), que avisa una sola vez al terminar. Su resultado es uno de cuatro: registrado, nada para cobrar, en duda (timeout que no se pudo confirmar) o rechazado.

**Terminado cuando**: desde las cuotas de un socio sin grupo se arma un grupo en tres toques; desde Registrar pago se cobra a todo el grupo en un paso, salteando los meses que cada uno ya tiene pagos, y un pedido rechazado no registra a nadie y se reintenta sin cobrar dos veces; un socio se suma al grupo de un familiar y otro pasa de un grupo a otro con confirmación; se renombra, se quita un integrante y se elimina el grupo; el grupo armado aparece en *¿Quién pagó?* al registrar un pago; armar un grupo es una sola operación y una lista desactualizada se explica y se recarga; los estados de §5 se ven a 130 % y 200 % sin overflow; hay tests de dominio, del mapeo DTO ↔ dominio, de los Cubits y del flujo de armar en pantalla.

### E12a — Cuenta del socio para la app (admin)

Primer paso de la etapa 3: sin cuenta no hay superficie del socio. **Reemplaza al registro con DNI y matching automático del documento V7**: la cuenta la crea un admin para un socio ya cargado y le da la contraseña en persona (§3.1). Las pantallas están en §4.2.1; el contrato, en [backend_api.md](backend_api.md) §5 (PR #33 de la API). Un `MEMBER` que ingresa sigue viendo "en preparación" (§6): la superficie del socio va en las entregas que siguen.

- **Feature `member_accounts`** con sus tres capas. `MemberAccount` lleva el DNI y el rol **de la cuenta** (`member` o `admin`); solo una cuenta de socio se puede restablecer desde acá.
- **`Club.memberAppEnabled`**, leído de `/api/clubs/me` (ausente = `false`). La card tiene su propio Cubit, que lee el club y después la cuenta: un fallo de cualquiera de los dos queda en la card.
- **La hoja de contraseña nueva** (`NewPasswordSheet`) recibe opcionalmente cómo explicar cada falla, para el `409` del alta. Los admins siguen igual.
- **Fake** con una cuenta de socio (María Álvarez), el socio vinculado a un admin del fake de admins con su cuenta de administrador, y el resto sin cuenta. Aplica las mismas reglas que la API: `400` sin el flag, socio dado de baja o sin DNI; `409` si el socio ya tiene cuenta o el DNI ya lo usa otra cuenta; `404` si no es del club o no tiene cuenta de socio al restablecer. El fake del club arranca con el flag prendido.

- **La cuenta sigue al socio** (la API la desactiva con la baja y le copia el DNI al editarlo): la card muestra "Cuenta suspendida" sin acciones, el formulario del socio explica el `400` de borrar el DNI, y el fake toma de la ficha el DNI y el estado de la cuenta.

**Pendiente**: la superficie del socio (E12c en adelante). El primer ingreso **no obliga a cambiar la contraseña** (decisión del 2026-12-01, §3.1).

**Terminado cuando**: con `memberAppEnabled`, el admin crea la cuenta de un socio activo con DNI desde su ficha y le restablece la contraseña; sin DNI la card lo pide, sin botón; un socio administrador muestra su cuenta sin acciones; sin el flag, o con el socio dado de baja y sin cuenta, la card no aparece; con el socio dado de baja y con cuenta, la card la muestra suspendida; borrarle el DNI a un socio con cuenta se explica en el campo; un fallo de la cuenta no tapa la ficha y se reintenta desde la card; un `409` se explica y la card se recarga; hay tests del mapeo, del fake, del repositorio, de los casos de uso, del Cubit y del flujo en la ficha.

### E12b — Admin ↔ socio

Sigue a E12a y consume el PR #35 de la API. Un admin vinculado a un socio es la misma cuenta que la del socio: la baja le saca el rol, no la cuenta, y la promoción se lo devuelve.

- **Baja del admin vinculado** (§4.3): diálogo y snackbar propios, y sale del listado. Se decide por `memberId`, no por el `role` de la respuesta.
- ***Hacer administrador*** en la card de la ficha del socio (§4.2.1), solo para el superAdmin y con el socio activo. `POST /api/admins/promote` y la card se relee.
- **Un timeout no se da por fallo sin releer**, en la baja (lista de admins) y en la promoción (cuenta del socio), como en las reservas.
- **Fakes**: el de admins y el de cuentas de socio comparten un store en memoria de cuentas (`FakeUserAccountStore`), como `user_account` en la API.

- **El `409` con un socio vinculado** puede ser que el socio ya tenga cuenta de socio (§4.3): el aviso del formulario suma que se lo haga administrador desde su ficha.
- **Los fakes siguen las reglas del merge**: la cuenta de socio sigue al socio (DNI, baja y reactivación), no se vincula un socio a un admin dado de baja (`400`) ni se promueve la cuenta de un socio dado de baja (`400`), y la baja de un admin vinculado a un socio dado de baja deja la cuenta inactiva.

**Terminado cuando**: la baja de un admin vinculado usa su diálogo, dice que sigue como socio y lo saca del listado, y su ficha muestra la cuenta de socio; la de un admin sin socio sigue igual; el superAdmin hace administrador a un socio activo con cuenta desde su ficha, y un admin no ve la acción; un timeout que entró cuenta como hecho; hay tests del fake, del data source, del repositorio, de los casos de uso, del Cubit y de los dos flujos.

### E12c — Superficie del socio: shell y cuotas propias

Primera entrega que ve el socio. Consume `GET /api/me/payments` (PR #34 de la API, [backend_api.md](backend_api.md) §6). Reemplaza la pantalla de "en preparación".

- **Shell del socio** (§3.3) con cuatro tabs y el mismo comportamiento de atrás que el del admin. El estado de cuota se carga una vez para *Inicio* y *Cuotas*, se refresca deslizando en cualquiera de las dos, y **se vuelve a leer al volver a la app desde segundo plano** (el socio que pagó en la administración no tiene que saber deslizar para verlo).
- **Estado de cuota en meses**, no en días (decisión del 2026-12-01): "Cuota al día" / "Pagaste hasta noviembre 2026", o "Tenés 2 cuotas sin pagar" con los meses y "Para pagar, acercate a la administración del club." Los meses adeudados los manda la API (`unpaidPeriods`, [backend_api.md](backend_api.md) §6), calculados con el reloj del club: la app no los calcula ni usa la fecha del celular. No hay pago en línea: pagar es ver qué debe y cómo pagarlo.
- **Historial** con `ListView` perezoso: mes, fecha de pago, medio e importe. Cada fila abre una hoja de detalle sin acciones. La API no trae quién pagó ni los anulados.
- **Reservas** en "Próximamente" y **Perfil** con *Cerrar sesión* y cómo pedir otra contraseña.
- **Estados** de §5: skeleton, sin conexión y error del servidor con *Reintentar*, e historial vacío.
- **Login** sin "Es mi primera vez aquí" (§3.1). El socio del fake (DNI `33333333`) es María Álvarez (socia 2), y sus cuotas salen del fake de pagos.

**Terminado cuando**: un socio que ingresa cae en *Inicio* con su estado de cuota y no puede entrar a `/admin/*`, y un admin no puede entrar al shell del socio; *Cuotas* muestra el estado y el historial, y cada pago abre su detalle; los estados de carga, error y vacío se ven y se reintentan; hay tests del parseo (incluidos los meses adeudados), del Cubit, de los guards y del flujo, incluidos volver a la app y cerrar sesión.

### E12d — Solicitudes de reserva (admin)

Las reservas que pide un socio nacen **pendientes** y las resuelve un administrador ([backend_api.md](backend_api.md) §5, PR #37 de la API). Esta entrega es el lado del admin: sin ella, lo que el socio pida queda sin respuesta. Consume `GET /api/reservations/pending` y `PATCH /api/reservations/{id}/approve` y `/reject`.

- **Card en el Inicio** (§3.2.1), solo con `courtsEnabled` y solo si hay solicitudes: cuántas esperan y *Revisar*. Si no se pudieron cargar las solicitudes, muestra el error con *Reintentar*; si lo que falló fue el club, no aparece, como *Próximos turnos*: no se sabe si el club tiene canchas.
- **Pantalla *Solicitudes de reserva*** (`/admin/reservations/requests`, fuera del shell como *Nueva reserva*): una tarjeta por solicitud, la más próxima primero, con quién la pidió, la cancha, el día y el horario. Si el socio está en mora, lo avisa con la misma etiqueta del resto de la app ("12 días de mora"), calculada con el padrón; **no impide aprobar**, como pasa al reservar para un socio (§4.4). Si no carga el club, la pantalla muestra el error con *Reintentar*, no el estado vacío.
- **Una solicitud cuyo horario ya empezó** (la API trae las de hoy aunque su hora haya pasado) dice "El horario ya pasó" y solo tiene *Rechazar*: aprobarla da `400`, y rechazarla le da una respuesta al socio. Se calcula con la hora en que cargó la lista.
- **Aprobar** no pide confirmación: es lo esperado y se deshace cancelando la reserva. Avisa "Reserva aprobada". Un `409` (el horario se ocupó o la solicitud ya se resolvió) avisa "Ese horario ya no está libre o la solicitud ya se resolvió." y la lista se recarga. Un `400` (por ejemplo, el horario empezó con la pantalla abierta) avisa "Esta solicitud ya no se puede aprobar. Rechazala para que el socio tenga respuesta." y la lista se recarga para mostrarla vencida.
- **Rechazar** sí pide confirmación ("¿Rechazar la solicitud de María Álvarez?"), con *Volver* y *Rechazar solicitud*: el socio la ve rechazada y no se puede revertir. Avisa "Solicitud rechazada". Si otro admin ya la había resuelto (`409`), avisa "Esta solicitud ya se resolvió." sin marcarlo como error.
- Mientras una solicitud se resuelve, sus dos botones quedan deshabilitados. Las tarjetas se recargan solas con cualquier cambio de reservas, así que una solicitud que otro admin ya resolvió desaparece sin pedirlo.
- **La agenda no cambia**: solo muestra las confirmadas, y una pendiente no ocupa la cancha. Recién aprobada aparece ahí.
- Fake con dos solicitudes para dentro de tres días (una de un socio en mora), así se ve sin servidor. A una solicitud ya resuelta le responde `409`, como la API.

**Terminado cuando**: un admin ve en el Inicio cuántas solicitudes esperan, las abre, aprueba una y la ve en la agenda, rechaza otra con confirmación, y ve el estado vacío al resolver la última; una solicitud que ya empezó solo se puede rechazar; un `409` se explica con su propio texto; un club sin canchas no ve nada de esto; hay tests del caso de uso, del Cubit, de la card, del origen de datos (ruta y método) y del flujo.

El orden E4 → E5 → E6 → E10 es intencional: listado antes de escrituras, y el reporte al final porque lista los pagos que E6 registra y depende de un filtro que el backend todavía no tiene.

### E12e — Reservas propias del socio

Se entrega en PRs chicos, cada uno usable solo. Consume `/api/me/reservations` (PR #37 de la API, [backend_api.md](backend_api.md) §5).

**Mis reservas** (primer PR, solo lectura):

- El tab *Reservas* deja de decir "Próximamente" y lista las reservas del socio **desde hoy**, de cualquier estado, por fecha y hora: cancha, día y horario, y un estado: *Pendiente*, *Confirmada*, *Rechazada* o *Cancelada*. Las fechas de un turno fijo dicen *Turno fijo*.
- **Una pendiente cuya hora ya pasó dice *Sin respuesta***: la API no la vence sola, y "pendiente" para un turno que ya pasó confunde. Lo calcula la app con la hora en que cargó la lista.
- Si el club no tiene `courtsEnabled` (leído de `GET /api/clubs/me`), el tab lo dice en una línea y no pide las reservas. El tab sigue estando: la barra del socio tiene cuatro tabs fijos (§3.3).
- Sin reservas: "Todavía no tenés reservas. Tocá «Pedir turno» para elegir cancha y horario."
- Skeleton, sin conexión y error del servidor con *Reintentar*, y deslizar para refrescar.
- Fake con tres reservas relativas al reloj (confirmada mañana en la *Cancha de Tenis 1*, rechazada y pendiente), independiente del fake de la agenda del admin.

**Terminado cuando**: el socio abre *Reservas* y ve las suyas desde hoy con su estado, y una pendiente que ya pasó dice *Sin respuesta*; un club sin canchas lo dice sin pedirlas; sin reservas, sin conexión y con error del servidor muestran su estado, los dos últimos con *Reintentar*; hay tests del mapeo, del origen de datos, del Cubit, de la tarjeta, de los cuatro estados de la pantalla y del tab en la superficie del socio.

**Pedir turno** (decidido el 2026-12-28):

- *Mis reservas* suma el botón *Pedir turno*, también con la lista vacía, pero no en un club sin canchas. Abre `/reservations/new`, fuera del shell.
- **Una sola pantalla**, con los mismos campos que la del admin (§4.4) sin elegir socio: día, cancha, duración (1 hora, 1 hora y media o 2 horas) y horario, en punto o y media. El día arranca en hoy y llega hasta **30 días adelante**: es un límite de la app, la API no tiene ninguno.
- Los horarios que no se pueden pedir se ven deshabilitados con el motivo: *Ya pasó*, *Ocupado* (la API no dice por quién ni por qué) y ***Ya lo pediste***, si el socio ya tiene pendiente ese mismo turno (misma cancha, día, inicio y duración).
- **Revisá tu pedido** (`/reservations/new/confirm`) es una pantalla con el resumen y el aviso "La administración tiene que confirmarlo. Hasta entonces, el turno no está reservado.". Al enviarlo vuelve a *Mis reservas* con "Pedido enviado", y el turno figura *Pendiente*.
- **No avisa la mora**: el socio ya la ve en *Inicio* y *Cuotas*, y no le impide pedir. El admin la ve al aprobar (E12d).
- Si el horario se ocupó entre medio (`409`) o ya no se acepta (`400`, `404`), lo explica y no deja reenviar: hay que volver, y el formulario ya se recargó.
- **No se duplica un pedido**: antes de enviar, la app lee las reservas propias, y si ese turno ya figura cuenta como enviado. Si no las puede leer, no envía. Ante un timeout las relee; si el turno no figura, dice que no sabe si llegó.
- **No hay notificaciones**: el socio se entera de la respuesta al abrir *Mis reservas*.

**Terminado cuando**: el socio pide un turno desde *Mis reservas* y lo ve *Pendiente*; no puede elegir un horario pasado, ocupado o que ya pidió; un `409` se explica y no se puede reenviar; un reintento después de un timeout no duplica el pedido; hay tests de los horarios, del caso de uso, del origen de datos, de los Cubits, de los guards y del flujo.

**Cancelar una reserva**:

- Las reservas *Pendientes* y *Confirmadas* que todavía no empezaron tienen *Cancelar* en su tarjeta. Las rechazadas, las canceladas y las que ya empezaron, no.
- **Una fecha de un turno fijo no se cancela desde la app** (la API da `400`): la tarjeta dice "Para cancelar esta fecha, avisá en la administración.".
- Pide confirmación, con *Volver* y *Cancelar reserva*, o *Cancelar pedido* si todavía está pendiente. El turno queda en la lista como *Cancelada*, y se puede volver a pedir.
- No hay un mínimo de anticipación: se puede cancelar hasta que empieza, como en la API.
- Si ya estaba cancelada, o un timeout sí había entrado, cuenta como cancelada. Si no, un `409` dice "Este turno ya estaba rechazado o cancelado."; si el turno ya empezó, también lo explica. En los dos casos la lista se recarga.

**Terminado cuando**: el socio cancela una reserva y un pedido con confirmación y los ve *Cancelada*; no puede cancelar un turno fijo ni uno que ya empezó; hay tests del caso de uso, del origen de datos, del Cubit, de la tarjeta y del flujo.

**Próximo turno en el Inicio**:

- Debajo de *Tu cuota*, *Tu próximo turno* muestra **el próximo turno confirmado** que todavía no empezó, también si es de un turno fijo: día, horario y cancha. Al tocarlo abre *Reservas*. Un pedido pendiente no aparece: todavía no está reservado.
- Sin ninguno, "No tenés turnos próximos.". En los dos casos, *Pedir turno* debajo.
- En un club sin canchas la sección no aparece.
- **Las reservas se cargan una vez para *Inicio* y *Reservas***, igual que las cuotas, y se vuelven a leer al volver a la app desde segundo plano: así el socio ve la respuesta de la administración sin deslizar.
- Si falla solo una de las dos secciones, el error va en su lugar y la otra sigue a la vista. Si fallan las dos, hay un único aviso y *Reintentar* carga todo.

**Terminado cuando**: el socio ve en el *Inicio* su próximo turno confirmado y llega desde ahí a *Reservas* y a *Pedir turno*; un turno cancelado deja de figurar sin recargar; un club sin canchas no ve la sección; una sección que falla no tapa a la otra; hay tests del estado y del flujo.

---

## 9. Necesidades del backend

**El contrato vigente vive en [backend_api.md](backend_api.md)**, y el inventario de lo que falta — con la entrega que bloquea cada cosa — en su §10. Esta sección no los repite. Deja solo las **decisiones de producto** que la app sostiene mientras la API no las soporte, que es lo que no se puede leer del lado del backend:

| Decisión ya tomada | Cómo se sostiene hoy |
| :--- | :--- |
| El filtrado y la búsqueda los resuelve el backend | Los resuelve el cliente sobre el padrón completo (§3.2.2). Con ~245 socios son dos llamadas y unos kilobytes; cuando exista en la API, el mapeo no cambia |
| El listado de socios es paginado, con página de 20 | Sin paginar. Al existir, el listado suma "cargando más" al pie |
| `activo/inactivo` y `al día/en mora` son dos ejes independientes, y los dos filtrables | La API los expone en dos endpoints que la app cruza por `memberId`. El filtro combinado (activo + en mora) sigue sin existir, y el Inicio entra pre-filtrado por mora |
| El umbral de "en mora" lo define el backend, no el cliente | La app toma `daysOverdue > 0` y no inventa días de gracia |
| El alta de socio crea solo `member`, nunca `user_account` | Ya es así |
| Un error de formulario se muestra en su campo | Se usa el status code donde alcanza (E5) y un mensaje genérico donde no (E8), hasta que el envelope traiga un `code` estable |
| Un mes ya pago no se cobra dos veces | Ya es así: la API lo rechaza con `409`, con un índice único que cubre los pedidos simultáneos |

**Lo único que no se puede averiguar leyendo el repo del backend**: las URLs de los dos entornos de Railway, que son variables del dashboard. Hay que pedirlas.
