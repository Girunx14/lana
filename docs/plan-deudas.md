# Plan: salir de deudas

Objetivo: con lo que ganas, lana decide **cuánto pagarle a cada deuda** sin descuidar
ninguna, ataca primero la que más te cuesta y te muestra **cuándo sales de deudas** y
cuánto te ahorras. Este plan se ajusta en el camino; cada bloque se revisa antes de
seguir.

## Decisiones (2026-11-30)

- **Estrategia por defecto: avalancha.** El dinero extra va a la deuda con la tasa más
  alta. También existe *bola de nieve* (saldo más chico primero), que se puede elegir.
- **Prioridad manual.** Cada deuda puede llevar una prioridad (1 = la primera). Las que
  tienen prioridad van antes, en ese orden; las demás siguen la estrategia.
  - Empates en avalancha: saldo más chico primero. En bola de nieve: tasa más alta primero.
    Si siguen empatadas, el orden de captura.
- **Nunca se descuida una deuda.** Cada mes, primero se cubre el mínimo de todas (en el
  orden de prioridad) y solo lo que sobra es pago extra.
- **Efecto bola de nieve.** El pago mensual para deudas es fijo; cuando una deuda se
  liquida, lo que se le pagaba pasa a la siguiente.
- **Intereses:** mensuales, `saldo × tasa anual / 12`, en centavos redondeando a la
  mitad hacia arriba. El pago mínimo se toma fijo (simplificación de la fase 1).
- **Comparación:** el plan se compara contra "pagar solo mínimos" (meses e intereses).
- **Dinero para vivir:** el usuario define cuánto necesita para vivir por ingreso. El
  reparto queda así:
  1. Lo obligatorio, como hoy: gastos fijos y mínimos que vencen antes del siguiente ingreso.
  2. Para vivir: es el libre del periodo.
  3. Fondo de emergencia, hasta su meta.
  4. Todo lo demás es pago extra a la deuda número 1 del plan.
- **Fondo de emergencia:** una meta en pesos (0 = sin fondo) y la cuenta donde se guarda.
  Mientras no se llegue a la meta, el sobrante va primero al fondo.
- **Deudas:** nombre, saldo, tasa anual, pago mínimo, **día de corte**, **día de pago** y
  prioridad. Las tarjetas también capturan su tasa.
- **Notificaciones:** se suman al día de pago (3 días antes, 1 día antes y el mismo día) un
  aviso el día de corte de cada tarjeta y un aviso cuando liquidas una deuda.
- **Después (no en este bloque):** meses sin intereses (MSI), pago mínimo variable de
  tarjetas y sugerir el monto para vivir a partir de tus gastos.

### Reparto con plan (2026-12-03)

- **El plan se activa con "para vivir" mayor a 0.** Mientras sea 0, el reparto es el de
  siempre (tarjetas completas incluidas).
- **De las tarjetas solo es obligatorio el mínimo.** El resto del saldo compite por el
  pago extra como cualquier deuda.
- **Orden:** mínimos y gastos fijos que vencen antes del siguiente ingreso → la parte
  proporcional de lo que vence después → vivir → fondo → extra a la deuda número 1.
- **Si la deuda número 1 se cubre, el extra sigue con la siguiente.** Lo que sobre después
  de todas las deudas es libre.
- **El fondo se mide con el saldo de su cuenta.** Conviene que sea una cuenta solo para
  eso; el dinero lo mueves tú con una transferencia.
- **"Pagar" sugiere lo apartado** (mínimo más extra) en las deudas.

### Mi plan (2026-12-03)

- **El pago mensual para deudas lo calcula la app:** ingresos estimados del mes − gastos
  fijos − lo de vivir de cada ingreso. Nunca es negativo.
- **Ingresos por mes:** quincenal 2; mensual e irregular 1 (en los irregulares, el monto
  estimado se toma como lo del mes). De un ingreso menor a "para vivir" se vive con lo que
  llega.
- **Si a una fuente le falta el monto estimado,** Mi plan lo pide ahí mismo.
- **El mes 1 del plan es el mes actual.**
- **La fecha de salida no descuenta el fondo de emergencia;** mientras falte, Mi plan avisa
  que primero se junta.
- **Editar una deuda:** el saldo que escribes es lo que debes hoy; la app ajusta el saldo
  inicial para que cuadre con las compras y pagos ya registrados.

### Avisos de deudas (2026-12-04)

- **Corte:** aviso a las 9:00 del siguiente día de corte de cada tarjeta, tenga saldo o no.
  Los préstamos no avisan.
- **Liquidar:** al pagar desde Compromisos y dejar la deuda en 0, la app te felicita con un
  diálogo. No es una notificación del sistema: en ese momento ya estás en la app y, al
  reprogramar los recordatorios, se borraría.
- Pagar completa una tarjeta también cuenta como liquidarla.

## Bloques

| Tarea | Qué entrega |
|---|---|
| **016 · Dominio: plan de deudas** | `lib/domain/plan_deudas.dart`. Ordena las deudas según estrategia y prioridad, simula mes a mes con intereses y bola de nieve y compara contra solo mínimos. Es Dart puro con tests. |
| **017 · Datos: prioridad y ajustes** | Migración a la versión 2 del esquema: `deudas.prioridad` y una tabla `ajustes` (estrategia, para vivir, meta y cuenta del fondo). El repositorio arma el plan con las deudas reales. |
| **018 · Reparto con plan** | El reparto de un ingreso aparta lo de vivir y el fondo, y manda el resto como pago extra a la deuda prioritaria. Ajusta los tests del reparto actual. |
| **019 · Pantallas de deudas y plan** | Alta y edición de deuda (nombre, saldo, tasa, mínimo, corte, pago, prioridad). Pantalla "Mi plan": orden, pago de este mes por deuda, fecha estimada de salida, intereses y ahorro contra mínimos. Ajustes: estrategia, para vivir y fondo. En Inicio, "Libre de deudas en ‹mes año›". |
| **020 · Avisos de deudas** | Aviso el día de corte de cada tarjeta y aviso al liquidar una deuda. |

Las tareas 014 y 015, que ya están cargadas, siguen igual y van antes.
