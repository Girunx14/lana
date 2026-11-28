# lana

App personal de finanzas para controlar gastos y salir de deudas. Un solo usuario,
en celular (Android e iOS), con ingresos variables (mensuales, quincenales o irregulares).

## Estructura

| Carpeta       | Qué hay                                                          |
|---------------|------------------------------------------------------------------|
| `app/`        | Flutter, solo móvil (Android e iOS). Offline-first con drift/SQLite. |
| `api/`        | Bun + Hono + Drizzle + PostgreSQL. **Fase 2, por ahora vacía.**   |
| `docs/`       | Arquitectura, decisiones y pendientes.                            |
| `EJECUTOR.md` | Reglas permanentes para el agente ejecutor.                       |

## Comandos (desde `app/`)

```sh
flutter pub get
flutter analyze
flutter test
flutter run              # con un dispositivo Android o iOS conectado
```

## Documentación

- [docs/arquitectura.md](docs/arquitectura.md): decisiones fijas y modelo.
- [docs/pendientes.md](docs/pendientes.md): cosas que se resuelven antes de publicar.
