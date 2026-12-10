# Prompt Listo para Antigravity — Vladimir Sanchez Alcoba (`@vladimir865`)

Copia y pega el siguiente bloque dentro de **Antigravity** en tu copia local de `Acopio_Pro`:

```markdown
Actúa como Co-Líder Técnico Flutter Senior del equipo PPG — Power One (LactoRuta Tarija).

Ejecuta exactamente este flujo limpio sin tocar módulos de otros compañeros:
1. Actualiza la rama `develop` y crea mi rama personal:
   - `git fetch origin`
   - `git switch develop && git pull origin develop`
   - `git switch -c feat/vladimir-sanchez-v1`
2. Integra ÚNICAMENTE los archivos de mi paquete `etapas/v1_paquetes_integrantes/05_vladimir_sanchez_alcoba/mobile_app/` dentro de `mobile_app/` (módulo Active Recall *Verificación Operativa de Calidad*: `lib/presentation/bloc/active_recall/**`, `lib/presentation/screens/active_recall/**`, `lib/core/di/active_recall_module.dart`, `test/presentation/active_recall_bloc_test.dart` y `test/widget/app_ui_test.dart`), sin modificar archivos de otros compañeros ni dejar `etapas/` dentro de mi rama.
3. Verifica que todo compile y pase pruebas en `mobile_app/`:
   - `flutter pub get`
   - `flutter analyze` (debe mostrar `No issues found!`)
   - `flutter test` (100 % en verde)
4. Revisa `git status`, haz commit con mi cuenta (`@vladimir865`) y mensaje:
   `feat(recall): integra módulo Active Recall Verificación Operativa de Calidad y pruebas`
5. Sube mi rama (`git push -u origin feat/vladimir-sanchez-v1`) y abre un Pull Request hacia `develop` asignando como revisor a `@Dracko23`.
```
