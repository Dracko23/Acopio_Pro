import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/perfil_usuario.dart';
import '../../../domain/repositories/importacion_repository.dart';
import '../../../domain/repositories/queseria_repository.dart';
import '../../../domain/repositories/sincronizacion_repository.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_event.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../bloc/ecosistema/ecosistema_rural_bloc.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';
import '../../widgets/perfil_header_bar.dart';
import '../acopiador/acopiador_resumen_screen.dart';
import '../acopiador/acopiador_ruta_screen.dart';
import '../aprende/aprende_screen.dart';
import '../ecosistema/asistente_rural_screen.dart';
import '../ecosistema/comunidad_rural_screen.dart';
import '../ecosistema/mis_documentos_screen.dart';
import '../ecosistema/territorio_recursos_screen.dart';
import '../planta/planta_queseria_screen.dart';
import '../planta/planta_recepcion_screen.dart';
import '../productor/productor_gastos_screen.dart';
import '../productor/productor_hato_screen.dart';
import '../productor/productor_inicio_screen.dart';
import '../productor/productor_ordeno_screen.dart';
import '../productor/productor_pagos_screen.dart';
import '../sincronizacion/sincronizacion_screen.dart';
import 'entrega_form_screen.dart';
import 'registros_screen.dart';

/// Contenedor principal V3 adaptado dinámicamente al perfil activo:
/// - Perfil 1: Productor Ganadero (Inicio, Ordeño, Hato, Gastos, Pagos)
/// - Perfil 2: Acopiador / Recolector (Ruta, Entregas, Resumen, Sincronizar)
/// - Perfil 3: Planta / Quesería (Recepción, Quesería, Sincronizar)
/// - Perfil 4: Aprende y comienza (Guías, Glosario, Simulador)
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.importacionRepository,
    required this.queseriaRepository,
    required this.crearSincronizacionService,
  });

  final ImportacionRepository importacionRepository;
  final QueseriaRepository queseriaRepository;
  final SincronizacionRepository Function() crearSincronizacionService;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final Map<PerfilUsuario, int> _tabPorPerfil = {
    PerfilUsuario.productor: 0,
    PerfilUsuario.acopiador: 0,
    PerfilUsuario.plantaQueseria: 0,
    PerfilUsuario.aprende: 0,
    PerfilUsuario.ecosistemaRural: 0,
  };

  void _irAEcosistemaTab(BuildContext context, int tabIndex) {
    setState(() => _tabPorPerfil[PerfilUsuario.ecosistemaRural] = tabIndex);
    context
        .read<GestionGanaderaBloc>()
        .add(const CambiarPerfilActivoEvent(PerfilUsuario.ecosistemaRural));
  }

  void _seleccionarTab(PerfilUsuario perfil, int idx) {
    setState(() => _tabPorPerfil[perfil] = idx);
  }

  Future<void> _abrirFormularioEntrega() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const EntregaFormScreen(),
      ),
    );
  }

  List<NavigationDestination> _destinosPara(PerfilUsuario perfil) {
    return switch (perfil) {
      PerfilUsuario.productor => const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.water_drop_outlined),
            selectedIcon: Icon(Icons.water_drop_rounded),
            label: 'Ordeño',
          ),
          NavigationDestination(
            icon: Icon(Icons.agriculture_outlined),
            selectedIcon: Icon(Icons.agriculture_rounded),
            label: 'Hato',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Gastos',
          ),
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            selectedIcon: Icon(Icons.payments_rounded),
            label: 'Pagos',
          ),
        ],
      PerfilUsuario.acopiador => const [
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route_rounded),
            label: 'Ruta',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_shipping_outlined),
            selectedIcon: Icon(Icons.local_shipping_rounded),
            label: 'Entregas',
          ),
          NavigationDestination(
            icon: Icon(Icons.assessment_outlined),
            selectedIcon: Icon(Icons.assessment_rounded),
            label: 'Resumen',
          ),
          NavigationDestination(
            icon: Icon(Icons.sync_outlined),
            selectedIcon: Icon(Icons.sync_rounded),
            label: 'Sincronizar',
          ),
        ],
      PerfilUsuario.plantaQueseria => const [
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check_rounded),
            label: 'Recepción',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: 'Quesería',
          ),
          NavigationDestination(
            icon: Icon(Icons.sync_outlined),
            selectedIcon: Icon(Icons.sync_rounded),
            label: 'Sincronizar',
          ),
        ],
      PerfilUsuario.aprende => const [
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Guías',
          ),
          NavigationDestination(
            icon: Icon(Icons.abc_outlined),
            selectedIcon: Icon(Icons.abc_rounded),
            label: 'Glosario',
          ),
          NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate_rounded),
            label: 'Simulador',
          ),
        ],
      PerfilUsuario.ecosistemaRural => const [
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'Comunidad',
          ),
          NavigationDestination(
            icon: Icon(Icons.tips_and_updates_outlined),
            selectedIcon: Icon(Icons.tips_and_updates_rounded),
            label: 'Asistente',
          ),
          NavigationDestination(
            icon: Icon(Icons.terrain_outlined),
            selectedIcon: Icon(Icons.terrain_rounded),
            label: 'Territorio',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_shared_outlined),
            selectedIcon: Icon(Icons.folder_shared_rounded),
            label: 'Documentos',
          ),
        ],
    };
  }

  Widget _cuerpoPara(BuildContext context, PerfilUsuario perfil, int index) {
    return switch (perfil) {
      PerfilUsuario.productor => switch (index) {
          1 => const ProductorOrdenoScreen(),
          2 => const ProductorHatoScreen(),
          3 => const ProductorGastosScreen(),
          4 => const ProductorPagosScreen(),
          _ => ProductorInicioScreen(
              onIrAOrdeno: () => _seleccionarTab(perfil, 1),
              onIrAHato: () => _seleccionarTab(perfil, 2),
              onIrAGastos: () => _seleccionarTab(perfil, 3),
              onIrAPagos: () => _seleccionarTab(perfil, 4),
              onIrAEcosistema: (tab) => _irAEcosistemaTab(context, tab),
            ),
        },
      PerfilUsuario.acopiador => switch (index) {
          1 => RegistrosScreen(
              onNuevaEntrega: _abrirFormularioEntrega,
              importacionRepository: widget.importacionRepository,
            ),
          2 => AcopiadorResumenScreen(
              onIrASincronizar: () => _seleccionarTab(perfil, 3),
            ),
          3 => SincronizacionScreen(
              crearServicio: widget.crearSincronizacionService,
            ),
          _ => const AcopiadorRutaScreen(),
        },
      PerfilUsuario.plantaQueseria => switch (index) {
          1 => const PlantaQueseriaScreen(),
          2 => SincronizacionScreen(
              crearServicio: widget.crearSincronizacionService,
            ),
          _ => const PlantaRecepcionScreen(),
        },
      PerfilUsuario.aprende => AprendeScreen(subTabIndex: index),
      PerfilUsuario.ecosistemaRural => switch (index) {
          1 => const AsistenteRuralScreen(),
          2 => const TerritorioRecursosScreen(),
          3 => const MisDocumentosScreen(),
          _ => const ComunidadRuralScreen(),
        },
    };
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AcopioBloc, AcopioState>(
          listenWhen: (prev, curr) =>
              (curr.successMessage != null &&
                  curr.successMessage != prev.successMessage) ||
              (curr.errorMessage != null &&
                  curr.errorMessage != prev.errorMessage),
          listener: (context, state) {
            final messenger = ScaffoldMessenger.of(context);
            if (state.errorMessage != null) {
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage!),
                    backgroundColor: LactoColors.error,
                  ),
                );
              context.read<AcopioBloc>().add(const LimpiarMensajeAcopioEvent());
            } else if (state.successMessage != null) {
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.successMessage!),
                    backgroundColor: LactoColors.verdeOscuro,
                  ),
                );
              context.read<AcopioBloc>().add(const LimpiarMensajeAcopioEvent());
            }
          },
        ),
        BlocListener<GestionGanaderaBloc, GestionGanaderaState>(
          listenWhen: (prev, curr) => prev.modoOperacion != curr.modoOperacion,
          listener: (context, state) {
            context
                .read<EcosistemaRuralBloc>()
                .add(const CargarEcosistemaRuralEvent());
          },
        ),
        BlocListener<GestionGanaderaBloc, GestionGanaderaState>(
          listenWhen: (prev, curr) =>
              (curr.mensajeExito != null &&
                  curr.mensajeExito != prev.mensajeExito) ||
              (curr.mensajeError != null &&
                  curr.mensajeError != prev.mensajeError),
          listener: (context, state) {
            final messenger = ScaffoldMessenger.of(context);
            if (state.mensajeError != null) {
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.mensajeError!),
                    backgroundColor: LactoColors.error,
                  ),
                );
              context
                  .read<GestionGanaderaBloc>()
                  .add(const LimpiarMensajeGestionEvent());
            } else if (state.mensajeExito != null) {
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.mensajeExito!),
                    backgroundColor: LactoColors.verdeOscuro,
                  ),
                );
              context
                  .read<GestionGanaderaBloc>()
                  .add(const LimpiarMensajeGestionEvent());
            }
          },
        ),
        BlocListener<EcosistemaRuralBloc, EcosistemaRuralState>(
          listenWhen: (prev, curr) =>
              (curr.mensajeExito != null &&
                  curr.mensajeExito != prev.mensajeExito) ||
              (curr.mensajeError != null &&
                  curr.mensajeError != prev.mensajeError),
          listener: (context, state) {
            final messenger = ScaffoldMessenger.of(context);
            if (state.mensajeError != null) {
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.mensajeError!),
                    backgroundColor: LactoColors.error,
                  ),
                );
              context
                  .read<EcosistemaRuralBloc>()
                  .add(const LimpiarMensajeEcosistemaEvent());
            } else if (state.mensajeExito != null) {
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.mensajeExito!),
                    backgroundColor: LactoColors.azulTinta,
                  ),
                );
              context
                  .read<EcosistemaRuralBloc>()
                  .add(const LimpiarMensajeEcosistemaEvent());
            }
          },
        ),
      ],
      child: BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
        builder: (context, gState) {
          final perfil = gState.perfilActivo;
          final destinos = _destinosPara(perfil);
          final tabIndex =
              (_tabPorPerfil[perfil] ?? 0).clamp(0, destinos.length - 1);

          return Scaffold(
            backgroundColor: LactoColors.fondo,
            body: Column(
              children: [
                PerfilHeaderBar(
                  perfilActivo: perfil,
                  modoOperacion: gState.modoOperacion,
                  onPerfilSeleccionado: (nuevo) {
                    context
                        .read<GestionGanaderaBloc>()
                        .add(CambiarPerfilActivoEvent(nuevo));
                  },
                ),
                Expanded(
                  child: _cuerpoPara(context, perfil, tabIndex),
                ),
              ],
            ),
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: LactoColors.borde)),
              ),
              child: NavigationBar(
                selectedIndex: tabIndex,
                onDestinationSelected: (i) => _seleccionarTab(perfil, i),
                destinations: destinos,
              ),
            ),
          );
        },
      ),
    );
  }
}
