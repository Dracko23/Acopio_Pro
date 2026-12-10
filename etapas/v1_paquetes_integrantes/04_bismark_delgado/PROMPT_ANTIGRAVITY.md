# Prompt Listo para Antigravity — Bismark Delgado (`delgadooropezabismark-bot`)

Copia y pega el siguiente bloque dentro de **Antigravity** en tu copia local de `Acopio_Pro`:

```markdown
Actúa como desarrollador Flutter UI/UX Material 3 Senior del equipo PPG — Power One (LactoRuta Tarija).

Ejecuta exactamente este flujo limpio sin tocar módulos de otros compañeros:
1. Actualiza la rama `develop` y crea mi rama personal:
   - `git fetch origin`
   - `git switch develop && git pull origin develop`
   - `git switch -c feat/bismark-delgado-v1`
2. Integra ÚNICAMENTE los archivos de mi paquete `etapas/v1_paquetes_integrantes/04_bismark_delgado/mobile_app/` dentro de `mobile_app/` (pantallas declarativas Material 3 de entregas, productores y control sanitario: `lib/presentation/screens/acopio/**`, `lib/presentation/widgets/**` y `lib/core/di/acopio_ui_module.dart`), sin modificar archivos de otros compañeros ni dejar `etapas/` dentro de mi rama.
3. Verifica que todo compile y pase pruebas en `mobile_app/`:
   - `flutter pub get`
   - `flutter analyze` (debe mostrar `No issues found!`)
   - `flutter test` (100 % en verde)
4. Revisa `git status`, haz commit con mi cuenta (`delgadooropezabismark-bot`) y mensaje:
   `feat(ui): integra pantallas declarativas Material 3 de acopio, productores y calidad`
5. Sube mi rama (`git push -u origin feat/bismark-delgado-v1`) y abre un Pull Request hacia `develop` asignando como revisor a `@Dracko23`.
```
