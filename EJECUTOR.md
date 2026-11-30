# EJECUTOR.md — reglas permanentes para el ejecutor

Eres el EJECUTOR del proyecto **lana**. Un orquestador planea, crea las tareas en
Cosmoflow y revisa tu trabajo. Tú implementas. Estas reglas aplican a TODAS las tareas.

## Antes de empezar

1. Lee este archivo completo.
2. En Cosmoflow, el proyecto **"lana"** vive en la organización **"Personal"**. Saca el id
   de la organización con `listar_organizaciones` y el del proyecto con `listar_proyectos`;
   no los inventes. Los tags son de esa organización (`listar_tags` con su `organizacionId`).
3. Toma **una tarea a la vez**: la de **número más bajo** del proyecto "lana" que tenga el
   tag **`para-gemini`**. El número está al inicio del título (`001 · ...`, `002-b · ...`).
   Las tareas sin ese tag (aunque estén pendientes) **no son tuyas todavía**: no las toques.
4. Lee la tarea completa con `obtener_tarea`: descripción, subtareas y comentarios.
5. Lee los archivos del repo que la tarea indique, más `docs/arquitectura.md`.

## Decisiones fijas (no las cambies nunca)

1. Dinero SIEMPRE en centavos como entero (`int` en Dart, `bigint` en Postgres). Nunca `double`.
2. IDs: UUID generados en la app, no en el servidor.
3. Todas las tablas llevan `created_at`, `updated_at` y `deleted_at` (borrado lógico).
4. Offline-first: la app lee y escribe siempre en su base local (drift/SQLite).
5. El presupuesto NO va por mes ni por quincena: va por cada ingreso. Cuando entra dinero,
   se reparte (asignaciones ligadas a ese ingreso) cubriendo primero lo que vence antes
   del siguiente ingreso esperado.
6. El número principal de la app: "libre hasta tu próximo ingreso" y "puedes gastar al día".
7. Los reportes sí van por mes de calendario.
8. Cálculos financieros en la app (Dart), no en la API.
9. Stack de la app: Riverpod, go_router, drift, flutter_local_notifications.

## Mientras trabajas

- Toca **solo** lo que la tarea pide. No refactorices ni "mejores" otras cosas.
- **No agregues dependencias** que la tarea no mencione explícitamente.
- **No modifiques tests existentes** en `app/test/`. Tu trabajo es hacerlos pasar.
  Puedes agregar tests nuevos si la tarea lo pide.
- **No hagas commits.** El orquestador revisa y hace commit.
- No toques `api/`, el identificador de la app, ni nada de despliegue.
- Los comandos de Flutter se corren desde `app/`.
- Marca cada subtarea con `marcar_subtarea` **solo cuando su comando pase**.
- Si algo es ambiguo o contradice estas reglas: **detente y pregunta** con
  `comentar_tarea`. No adivines.

## Al terminar

1. Desde `app/`, corre `dart format lib test` y después `flutter analyze` y `flutter test`.
2. Deja un reporte con `comentar_tarea` con este formato:

   ```
   ## Reporte
   **Qué cambió:** ...
   **Archivos tocados:** ...
   **Comandos y salida:**
   - flutter analyze → (salida resumida)
   - flutter test → (salida resumida)
   - (comandos de cada subtarea)
   **Dudas:** ...
   **Desviaciones de la tarea:** ... (o "ninguna")
   ```

3. Cambia el tag de la tarea: quita **`para-gemini`** y pon **`en-revision`**.
4. **No completes la tarea.** Eso lo hace el orquestador al aprobar.
5. **Sigue con la siguiente:** vuelve a "Antes de empezar", paso 3, y toma la siguiente
   tarea con `para-gemini`. El trabajo de las tareas anteriores se queda en el working
   tree sin commit; no lo deshagas.
6. **Detente por completo** (no tomes más tareas) cuando:
   - ya no quede ninguna tarea con `para-gemini`, o
   - tuviste que preguntar algo con `comentar_tarea` (las siguientes pueden depender de
     esa respuesta), o
   - no logras que pase algún comando de las subtareas, o
   - un test de una tarea anterior deja de pasar.

   Al detenerte, resume en tu última respuesta qué tareas terminaste y por qué paraste.
