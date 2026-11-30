# Arquitectura de lana

## Decisiones fijas

Estas decisiones no se cambian sin aprobación explícita del dueño del proyecto.

1. **Dinero siempre en centavos como entero.** `int` en Dart, `bigint` en Postgres.
   Nunca `double` para montos. `$1,234.56` se guarda como `123456`.
2. **IDs: UUID generados en la app**, no en el servidor.
3. **Todas las tablas llevan `created_at`, `updated_at` y `deleted_at`** (borrado lógico).
   Nada se borra físicamente; se marca `deleted_at`. Esto prepara la sincronización.
4. **Offline-first:** la app lee y escribe siempre en su base local (drift/SQLite).
5. **El presupuesto va por cada ingreso**, no por mes ni por quincena. Cuando entra
   dinero se reparte en asignaciones ligadas a ese ingreso, cubriendo primero lo que
   vence antes del siguiente ingreso esperado.
6. **Número principal de la app:** "libre hasta tu próximo ingreso" y
   "puedes gastar al día".
7. **Los reportes sí van por mes de calendario.**
8. **Los cálculos financieros viven en la app (Dart)**, no en la API.
9. **Stack de la app:** Riverpod, go_router, drift, flutter_local_notifications.
   Cualquier otra dependencia requiere aprobación.

## Decisiones aprobadas (2026-11-28)

- **Solo móvil:** Android e iOS. Sin escritorio ni web.
- **Dependencias aprobadas además del stack:** `drift_flutter`, `drift_dev`, `build_runner`,
  `uuid`, `intl`, `timezone`.
- **Quincena:** el ingreso quincenal cae el **día 15 y el último día del mes**
  (no cada 14 días).
- **Tarjeta de crédito:** es una cuenta ligada a una deuda; gastar con la tarjeta
  aumenta el saldo de esa deuda.
- **Libre hasta tu próximo ingreso** = lo asignado a "gasto libre" del último ingreso
  recibido − lo gastado desde ese ingreso (sin contar pagos de compromisos ya asignados).
- **Puedes gastar al día** = libre ÷ días que faltan para el próximo ingreso,
  **contando hoy**.
- **Ingreso irregular sin próxima fecha:** se usa un horizonte de **15 días**.

## Decisiones aprobadas (2026-11-30)

- **Horizonte irregular:** los 15 días se cuentan **desde la fecha en que llegó el ingreso**.
- **Ingreso esperado que no llega:** si la fecha del próximo ingreso (o el fin del
  horizonte) ya es hoy o ya pasó y no hay ingreso nuevo, el libre se reparte entre
  **15 días contando hoy**, y la app indica que está esperando el ingreso.
- **Todo gasto cuenta contra el libre, sin importar la cuenta** (efectivo, débito o
  tarjeta de crédito). Pagar con tarjeta no "protege" el libre.
- **Los pagos de compromisos no cuentan contra el libre** (incluido el pago de la
  tarjeta): ya tienen su asignación; contarlos descontaría dos veces la misma compra.
- **Libre negativo se muestra tal cual** (ej. -$350.00): es lo que te excediste y
  normalmente se fue a deuda. En ese caso "puedes gastar al día" es $0.
- **"Puedes gastar al día" se redondea hacia abajo** al centavo.
- **El exceso se paga con el siguiente ingreso:** al subir el saldo de la tarjeta, el
  reparto del siguiente ingreso cubre primero ese pago y deja menos libre (tarea 004).
- **Aviso, no bloqueo:** al registrar un gasto con tarjeta con libre ≤ 0, la app avisa
  que se va a deuda (pantallas, más adelante).

### Reparto de un ingreso

- **Obligatorio:** todo compromiso que vence **el mismo día o antes** del siguiente ingreso
  esperado (incluidos los ya vencidos).
- **Orden:** por fecha de vencimiento; misma fecha, en el orden en que se registraron.
- **Paso 1, mínimos obligatorios:** gasto fijo y deuda → lo que falta del pago;
  tarjeta → su pago mínimo (o el saldo, si es menor).
- **Paso 2, tarjetas completas:** con lo que sobra, se completa el **saldo total** de cada
  tarjeta obligatoria. Lo que no alcance arriba del mínimo no es faltante: sigue como deuda.
- **Sin cubrir:** si un mínimo obligatorio no alcanza, la diferencia queda como faltante y
  la app avisa. El libre queda en $0.
- **Paso 3, proporcional:** los compromisos que vencen **después** del siguiente ingreso
  reciben `ceil(pendiente ÷ n)`, donde `n` = este ingreso + los ingresos esperados que caen
  **antes** del vencimiento. Ej.: renta del día 1 con quincena → la mitad en cada quincena.
  Se limita a lo que quede; nunca es faltante. Para tarjetas usa el saldo total.
- **Lo ya apartado** por ingresos anteriores se descuenta del pendiente.
- **Lo que sobra es gasto libre.** Asignaciones + libre = monto del ingreso, siempre.
- Ingreso irregular: los "ingresos esperados" se suponen cada 15 días.

### Datos

- **Varias fuentes de ingreso.** "Tu próximo ingreso" es la fecha más cercana entre
  todas, posterior al último ingreso recibido. Una fuente irregular solo cuenta si tiene
  `proxima_fecha`. Si ninguna da fecha, se usa el horizonte de 15 días.
- **Saldos de cuentas:** efectivo y débito llevan saldo:
  `saldo inicial + ingresos − gastos + transferencias que entran − las que salen`.
  Los retiros de cajero son transferencias.
- **Tarjeta:** es una cuenta de tipo `tarjeta` más una deuda ligada (`deudas.cuenta_id`).
  Su saldo vive en la deuda: `saldo inicial + compras con esa cuenta − pagos`.
- **Pagar un compromiso** es un gasto con `gasto_fijo_id` o `deuda_id`; eso lo marca como
  pago de compromiso. Pagar la tarjeta desde el débito es un gasto del débito con el
  `deuda_id` de la tarjeta: baja el saldo del débito y el de la deuda.
- **Categoría opcional:** sin categoría, el gasto se guarda en "Otros". Categorías
  iniciales: Comida, Súper, Transporte, Servicios, Salud, Entretenimiento, Ropa, Otros.
- **Tasa de interés en puntos base** (`int`): 45.5 % anual = `4550`.
- **El libre es del último ingreso:** lo que sobró de libre en el ingreso anterior no se
  arrastra (se queda como saldo en la cuenta).
- **Ocurrencia de un compromiso:** al recibir un ingreso, cada gasto fijo o deuda aporta
  su siguiente vencimiento desde ese día, incluido. Cuenta como pagado lo que se pagó
  después del vencimiento anterior. Lo apartado se identifica por compromiso y fecha de
  vencimiento. Un vencimiento anterior que no se pagó no se vuelve a pedir (pendiente
  para una fase posterior).

### Pantallas

- **Navegación:** barra inferior con 4 secciones: Inicio, Movimientos, Compromisos y
  Cuentas. El gasto rápido abre en pantalla completa desde el botón `+` de Inicio.
- **Inicio:** "Libre hasta tu próximo ingreso" (en rojo y con "Te pasaste $X" si es
  negativo), "Puedes gastar al día", los días que faltan y "Esperando tu ingreso" cuando
  aplica.
- **Gasto rápido:** monto, cuenta (la primera por defecto), categoría opcional, fecha
  (hoy por defecto) y nota. Si pagas con tarjeta y el libre es ≤ 0, avisa sin bloquear.
- **Primer uso:** un asistente de 3 pasos (cuentas y tarjetas → fuentes de ingreso →
  gastos fijos y deudas) que termina registrando el ingreso más reciente.
- **Registrar ingreso:** muestra el reparto propuesto y permite **editar los montos**
  antes de guardar. Lo que se quita o agrega se ajusta en el libre.
- **Recordatorios:** 3 días antes, 1 día antes y el mismo día de cada vencimiento, más un
  recordatorio diario en la noche para registrar los gastos.
- **Pruebas:** `databaseProvider` y `relojProvider` se sobrescriben en los tests (base en
  memoria y fecha fija). `test/features/lana_de_prueba.dart` levanta la app completa.
- **Movimientos:** gastos, ingresos y transferencias juntos, del más reciente al más
  viejo; se pueden borrar (borrar un ingreso borra también su reparto). Las
  transferencias son solo entre efectivo y débito.
- **Pagar un compromiso** se hace desde Compromisos con el botón "Pagar": registra un
  gasto con su `gastoFijoId`/`deudaId` desde una cuenta de efectivo o débito. Pagar la
  tarjeta es eso mismo (no una transferencia).
- **Una tarjeta se da de alta y se borra en Cuentas** (cuenta + deuda juntas); los
  préstamos y gastos fijos, en Compromisos.

- **Registrar ingreso:** botón en la barra de Inicio (tooltip "Registrar ingreso").
  Primero monto, cuenta (sin tarjetas), fuente opcional y nota; luego el reparto
  propuesto con un campo editable por compromiso pendiente y el libre recalculado. No
  deja guardar si los montos superan el ingreso o alguno es inválido.
- **Fuentes de ingreso** se administran desde Cuentas (tooltip "Fuentes de ingreso").
  En las irregulares se captura "en cuántos días" llega el próximo.
- **Bienvenida:** si no hay ninguna cuenta, Inicio muestra "Bienvenido a lana" y el botón
  "Empezar" abre el asistente (`/bienvenida`), que reutiliza las pantallas de alta.
- **Recordatorios:** avisos a las 9:00 (3 días antes, 1 día antes y el día del
  vencimiento; el día de un ingreso esperado) y a las 21:00 diario para los próximos
  7 días. Máximo 60 pendientes (iOS permite 64). Alarmas inexactas (no requieren el
  permiso de alarmas exactas). Se reprograman todos al abrir la app y cada vez que
  cambian compromisos o fuentes. `Notificador` se sustituye por uno falso en los tests.
  Un ingreso esperado no avisa si ya registraste un ingreso ese día o después (tarea 014).
- **Fecha del gasto** (tarea 015): chips "Hoy", "Ayer" y "Otra fecha" (calendario hasta
  hoy). Un día distinto de hoy se guarda con la hora actual.
- **Editar gastos** (tarea 015): tocar un gasto en Movimientos abre la misma pantalla del
  gasto rápido como "Editar gasto" (`/gasto/:id`), con todo precargado. Si no tocas la
  fecha se queda la original. Ingresos y transferencias no se editan (se borran y se
  vuelven a capturar).
- **Idioma:** la app usa `flutter_localizations` con `es_MX` (calendarios y textos de
  Material en español).

### Convenciones de UI (obligatorias)

- **`refrescarDatos(ref)`** (en `core/providers.dart`) después de guardar o borrar
  cualquier cosa. Cada provider nuevo que lea la base se agrega ahí.
- **Cada `FloatingActionButton` lleva su propio `heroTag`** (`'fab-inicio'`,
  `'fab-cuentas'`…). La barra inferior mantiene vivas las 4 secciones y dos FAB con la
  etiqueta por defecto truenan al abrir otra pantalla.
- **Un diálogo con `TextField` es su propio `StatefulWidget`** dueño de su
  `TextEditingController` (lo libera en `dispose`) y regresa el resultado con
  `Navigator.pop(valor)`. No crees el controlador fuera del diálogo y lo liberes al
  cerrarlo: la animación de salida todavía lo usa.
- Montos con `parsearPesos`/`formatearCentavos`; fechas cortas `d/M`; días de pago con
  validación 1 a 31.

## Fases

- **Fase 1 (actual):** solo app local, sin backend.
- **Fase 2:** API (Bun + Hono + Drizzle + PostgreSQL), auth y sincronización.
- **Fase 3:** plan de deudas (avalancha vs bola de nieve), reportes, importar CSV.

## Capas de la app (`app/lib/`)

```
lib/
  domain/     → lógica pura en Dart: dinero, fechas, reparto, cálculos.
                Sin Flutter, sin drift. 100% cubierta por tests unitarios.
  data/       → drift: tablas, DAOs, repositorios.
  features/   → pantallas por funcionalidad (widgets + providers de Riverpod).
  core/       → router (go_router), tema, utilidades compartidas.
```

Regla: `domain/` no importa nada de `data/` ni de `features/`. La lógica de dinero y
fechas se escribe ahí como funciones puras para poder probarla sin base de datos.

## Conceptos del dominio

- **Cuenta:** efectivo, débito o tarjeta de crédito.
- **Categoría:** clasificación de gastos.
- **Gasto (movimiento):** monto, cuenta, categoría, fecha, nota opcional.
- **Deuda:** saldo, tasa anual, pago mínimo, día de corte, día límite de pago.
- **Gasto fijo:** monto y día de pago (renta, internet, etc.).
- **Ingreso programado:** monto estimado, frecuencia (mensual / quincenal / irregular),
  próxima fecha esperada.
- **Ingreso recibido:** dinero que de verdad entró; se reparte en asignaciones.
- **Asignación:** parte de un ingreso recibido destinada a un compromiso
  (gasto fijo, pago de deuda) o a gasto libre.

### Cálculos principales

- **Libre hasta tu próximo ingreso** = dinero disponible − compromisos que vencen antes
  de la próxima fecha de ingreso esperada.
- **Puedes gastar al día** = libre ÷ días que faltan para el próximo ingreso.
- Las fórmulas exactas y sus casos borde se definen en los tests de `app/test/domain/`.

## Fechas

- Se guardan sin zona horaria como fecha local del usuario.
- Días de pago mayores al último día del mes (ej. día 31 en febrero) se recorren al
  último día del mes.
