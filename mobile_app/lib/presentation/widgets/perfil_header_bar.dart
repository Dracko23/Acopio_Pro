import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/perfil_usuario.dart';
import '../bloc/ganaderia/gestion_ganadera_bloc.dart';

/// Cabecera compacta permanente que permite cambiar al instante entre los
/// 4 perfiles productivos de Tarija y gestionar el Modo DEMO / Modo Real
/// sin perder ningún registro almacenado en SQLite.
class PerfilHeaderBar extends StatelessWidget {
  const PerfilHeaderBar({
    super.key,
    required this.perfilActivo,
    required this.modoOperacion,
    required this.onPerfilSeleccionado,
  });

  final PerfilUsuario perfilActivo;
  final ModoOperacion modoOperacion;
  final ValueChanged<PerfilUsuario> onPerfilSeleccionado;

  IconData _iconoPerfil(PerfilUsuario p) => switch (p) {
        PerfilUsuario.productor => Icons.agriculture_outlined,
        PerfilUsuario.acopiador => Icons.local_shipping_outlined,
        PerfilUsuario.plantaQueseria => Icons.storefront_outlined,
        PerfilUsuario.aprende => Icons.menu_book_outlined,
        PerfilUsuario.ecosistemaRural => Icons.groups_outlined,
      };

  void _abrirSelectorPerfil(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '¿Con qué rol vas a trabajar ahora?',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: LactoColors.textoPrincipal,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Puedes cambiar de perfil cuando quieras sin perder tus datos guardados en el celular.',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12.5,
                  color: LactoColors.grisNeutro,
                ),
              ),
              const SizedBox(height: 12),
              for (final p in PerfilUsuario.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: p == perfilActivo
                        ? LactoColors.azulTintaSuave
                        : LactoColors.superficie,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      key: Key('perfil_option_${p.codigo}'),
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        onPerfilSeleccionado(p);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: p == perfilActivo
                                ? LactoColors.azulTinta
                                : LactoColors.borde,
                            width: p == perfilActivo ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: p == perfilActivo
                                    ? LactoColors.azulTinta
                                    : LactoColors.neutroSuave,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                _iconoPerfil(p),
                                size: 20,
                                color: p == perfilActivo
                                    ? Colors.white
                                    : LactoColors.azulTinta,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.tituloCompleto,
                                    style: const TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: LactoColors.textoPrincipal,
                                    ),
                                  ),
                                  Text(
                                    p.descripcion,
                                    style: const TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: 12,
                                      color: LactoColors.grisNeutro,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (p == perfilActivo)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: LactoColors.verdeProductivo,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _abrirDialogoModo(BuildContext context) {
    final bloc = context.read<GestionGanaderaBloc>();
    final esDemo = modoOperacion == ModoOperacion.demo;

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    esDemo ? Icons.science_outlined : Icons.verified_outlined,
                    color: esDemo
                        ? LactoColors.terracota
                        : LactoColors.verdeProductivo,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      esDemo
                          ? 'Estás en Modo DEMO (datos de ejemplo)'
                          : 'Estás en Modo Operativo Real',
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: LactoColors.textoPrincipal,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                esDemo
                    ? 'Los registros etiquetados con [DEMO] muestran ejemplos ilustrativos de Tarija (San Lorenzo, Cercado). Al cambiar a Modo Real se retiran los ejemplos y conservas únicamente tus datos reales.'
                    : 'Todos los registros visibles son propios de tu operación diaria. Si deseas practicar o presentar la aplicación, puedes recargar los datos ilustrativos de Tarija cuando lo necesites.',
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 13,
                  height: 1.4,
                  color: LactoColors.grisNeutro,
                ),
              ),
              const SizedBox(height: 16),
              if (esDemo)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('btn_activar_modo_real'),
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      bloc.add(const ActivarModoRealEvent());
                    },
                    icon: const Icon(Icons.cleaning_services_outlined),
                    label: const Text('Pasar a Modo Real (retirar datos DEMO)'),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const Key('btn_cargar_modo_demo'),
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      bloc.add(const CargarModoDemoEvent());
                    },
                    icon: const Icon(Icons.restore_outlined),
                    label: const Text('Cargar datos de ejemplo de Tarija (DEMO)'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esDemo = modoOperacion == ModoOperacion.demo;

    return Container(
      decoration: const BoxDecoration(
        color: LactoColors.superficie,
        border: Border(bottom: BorderSide(color: LactoColors.borde)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  key: const Key('perfil_selector_btn'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _abrirSelectorPerfil(context),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: LactoColors.fondo,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: LactoColors.borde),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: LactoColors.verdeOscuro,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            _iconoPerfil(perfilActivo),
                            size: 17,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Perfil activo',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 10,
                                  color: LactoColors.grisNeutro,
                                ),
                              ),
                              Text(
                                perfilActivo.tituloCompleto,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: LactoColors.textoPrincipal,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.swap_horiz_rounded,
                          size: 19,
                          color: LactoColors.verdeOscuro,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                key: const Key('modo_operacion_btn'),
                borderRadius: BorderRadius.circular(12),
                onTap: () => _abrirDialogoModo(context),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: esDemo
                        ? LactoColors.terracotaSuave
                        : LactoColors.verdeSuave,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: esDemo
                          ? LactoColors.terracota.withValues(alpha: 0.45)
                          : LactoColors.verdeProductivo.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        esDemo
                            ? Icons.science_outlined
                            : Icons.verified_outlined,
                        size: 15,
                        color: esDemo
                            ? LactoColors.terracota
                            : LactoColors.verdeProductivo,
                      ),
                      const SizedBox(height: 1),
                      Text(
                        esDemo ? 'DEMO' : 'REAL',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: esDemo
                              ? LactoColors.terracota
                              : LactoColors.verdeProductivo,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
