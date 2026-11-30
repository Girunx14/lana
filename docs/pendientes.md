# Pendientes

Cosas que NO se tocan todavía, pero que hay que resolver antes de publicar.

## Antes de publicar

- [ ] **Identificador definitivo de la app.** Hoy es temporal: `com.lanatemp.lana`
      (Android `applicationId` / iOS bundle id). Cambiarlo antes de subir a tiendas.
- [ ] **Dominio.**
- [ ] **Despliegue** (Dokploy).
- [ ] **iOS:** probar en un iPhone. Las notificaciones requieren configurar
      `AppDelegate` según el README de `flutter_local_notifications` (no se ha probado).

## Mejoras conocidas de la fase 1

- [ ] Un vencimiento anterior que no se pagó no se vuelve a pedir en el reparto.
- [ ] Lo que sobra del libre de un ingreso no se arrastra al siguiente.
- [ ] Editar gastos (hoy solo se pueden borrar) y elegir otra fecha en el gasto rápido.
- [ ] Los recordatorios solo se reprograman al abrir la app o al cambiar datos; si no la
      abres en más de 7 días se acaban los recordatorios diarios.

## Fase 2

- [ ] API en `api/` (Bun + Hono + Drizzle + PostgreSQL).
- [ ] Auth.
- [ ] Sincronización (aprovecha `created_at` / `updated_at` / `deleted_at`).
