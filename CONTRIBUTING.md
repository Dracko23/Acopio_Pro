# Guía de Contribución — LactoRuta Tarija

Gracias por colaborar con **LactoRuta Tarija** (Equipo `PPG — Power One`, UPDS Sede Tarija).

## Flujo de ramas

- **`main`:** rama oficial estable de entregas revisadas. **Nunca hagas push directo a `main`.**
- **`develop`:** rama de integración del equipo. **Nunca trabajes directamente sobre `develop`.**
- **Ramas personales / de funcionalidad:** crea tu rama desde `develop` actualizado (`feat/<tema>`, `fix/<tema>`, `docs/<tema>`, `test/<tema>`) y abre un **Pull Request hacia `develop`**.

## Convención de commits (Conventional Commits)

```text
feat(mobile): descripción breve
fix(navigation): descripción breve
test(qa): descripción breve
docs(readme): descripción breve
ci(github): descripción breve
chore(release): descripción breve
```

## Checklist antes de abrir un Pull Request

1. Actualiza tu rama base: `git switch develop && git pull --ff-only origin develop`.
2. Ejecuta en `mobile_app/`:
   - `flutter analyze` (0 incidencias)
   - `flutter test --timeout 30s -r compact`
3. Si tocaste `backend_net/`, ejecuta `dotnet build backend_net/LactoRuta.SyncApi -c Release`.
4. Revisa `git diff --check` y `git status` para asegurarte de **no** incluir secretos, `key.properties`, `*.jks`, `*.keystore`, `.env`, bases `.sqlite`, archivos `build/`, `bin/`, `obj/` ni datos privados.
5. Usa la plantilla de Pull Request y solicita revisión a `@Dracko23`.

## Estándares técnicos

- Mantén la separación de capas de Clean Architecture (`presentation → domain ← data`).
- No introduzcas dependencias de IA de pago obligatorias.
- No inventes métricas, entrevistas, capturas ni evidencias físicas.
- Para cambios de esquema SQLite, usa migraciones incrementales no destructivas y valida sobre **copias temporales** (`LAB_RESPALDO=... flutter test tool/migracion_copia_test.dart`).
