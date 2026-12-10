# Prompt Listo para Antigravity — Estip Josué López Farfán (`@JosueLopez21`)

Copia y pega el siguiente bloque dentro de **Antigravity** en tu copia local de `Acopio_Pro`:

```markdown
Actúa como desarrollador Flutter & SQLite Senior del equipo PPG — Power One (LactoRuta Tarija).

Ejecuta exactamente este flujo limpio sin tocar módulos de otros compañeros:
1. Actualiza la rama `develop` y crea mi rama personal:
   - `git fetch origin`
   - `git switch develop && git pull origin develop`
   - `git switch -c feat/josue-lopez-v1`
2. Integra ÚNICAMENTE los archivos de mi paquete `etapas/v1_paquetes_integrantes/02_estip_josue_lopez_farfan/mobile_app/` dentro de `mobile_app/` (capa de persistencia SQLite/Drift: `lib/data/**`, `lib/core/di/data_module.dart` y `test/crud_local_test.dart`), sin modificar archivos de otros compañeros ni dejar `etapas/` dentro de mi rama.
3. Verifica que todo compile y pase pruebas en `mobile_app/`:
   - `flutter pub get`
   - `flutter analyze` (debe mostrar `No issues found!`)
   - `flutter test` (100 % en verde)
4. Revisa `git status`, haz commit con mi cuenta (`@JosueLopez21`) y mensaje:
   `feat(data): integra persistencia SQLite/Drift, CRUD local y pruebas de reinicio`
5. Sube mi rama (`git push -u origin feat/josue-lopez-v1`) y abre un Pull Request hacia `develop` asignando como revisor a `@Dracko23`.
```
