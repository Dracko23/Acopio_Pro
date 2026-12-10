# Prompt Listo para Antigravity — Daniel Cazon (`@danicazon12`)

Copia y pega el siguiente bloque dentro de **Antigravity** en tu copia local de `Acopio_Pro`:

```markdown
Actúa como desarrollador Flutter BLoC / UDF Senior del equipo PPG — Power One (LactoRuta Tarija).

Ejecuta exactamente este flujo limpio sin tocar módulos de otros compañeros:
1. Actualiza la rama `develop` y crea mi rama personal:
   - `git fetch origin`
   - `git switch develop && git pull origin develop`
   - `git switch -c feat/daniel-cazon-v1`
2. Integra ÚNICAMENTE los archivos de mi paquete `etapas/v1_paquetes_integrantes/03_daniel_cazon/mobile_app/` dentro de `mobile_app/` (gestión de estado reactivo UDF: `lib/presentation/bloc/acopio/**`, `lib/core/di/acopio_bloc_module.dart` y `test/presentation/bloc/acopio_bloc_test.dart`), sin modificar archivos de otros compañeros ni dejar `etapas/` dentro de mi rama.
3. Verifica que todo compile y pase pruebas en `mobile_app/`:
   - `flutter pub get`
   - `flutter analyze` (debe mostrar `No issues found!`)
   - `flutter test` (100 % en verde)
4. Revisa `git status`, haz commit con mi cuenta (`@danicazon12`) y mensaje:
   `feat(bloc): integra AcopioBloc (UDF, estados Equatable y filtros) con pruebas`
5. Sube mi rama (`git push -u origin feat/daniel-cazon-v1`) y abre un Pull Request hacia `develop` asignando como revisor a `@Dracko23`.
```
