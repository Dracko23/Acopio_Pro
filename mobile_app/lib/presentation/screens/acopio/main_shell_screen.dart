import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/repositories/importacion_repository.dart';
import '../../../domain/repositories/queseria_repository.dart';
import '../../../domain/repositories/sincronizacion_repository.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_event.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../queseria/queseria_costos_screen.dart';
import '../sincronizacion/sincronizacion_screen.dart';
import 'entrega_form_screen.dart';
import 'inicio_screen.dart';
import 'productores_screen.dart';
import 'registros_screen.dart';

/// Contenedor principal con 5 pestañas reales para el sector lechero de Tarija:
/// Inicio, Acopio, Hato, Quesería y Sincronizar.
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
  int _selectedIndex = 0;

  void _irAPestana(int index) {
    setState(() => _selectedIndex = index);
  }

  Future<void> _abrirFormularioNuevo() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const EntregaFormScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AcopioBloc, AcopioState>(
      listenWhen: (prev, curr) =>
          (curr.successMessage != null &&
              curr.successMessage != prev.successMessage) ||
          (curr.errorMessage != null && curr.errorMessage != prev.errorMessage),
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
                backgroundColor: LactoColors.valleOscuro,
              ),
            );
          context.read<AcopioBloc>().add(const LimpiarMensajeAcopioEvent());
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            InicioScreen(
              onNuevaEntrega: _abrirFormularioNuevo,
              onVerEntregas: () => _irAPestana(1),
              onVerProductores: () => _irAPestana(2),
              onIrAQueseria: () => _irAPestana(3),
              onIrASincronizar: () => _irAPestana(4),
            ),
            RegistrosScreen(
              onNuevaEntrega: _abrirFormularioNuevo,
              importacionRepository: widget.importacionRepository,
            ),
            const ProductoresScreen(),
            QueseriaCostosScreen(
              queseriaRepository: widget.queseriaRepository,
            ),
            SincronizacionScreen(
              crearServicio: widget.crearSincronizacionService,
            ),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: LactoColors.borde)),
          ),
          child: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _irAPestana,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Inicio',
              ),
              NavigationDestination(
                icon: Icon(Icons.local_shipping_outlined),
                selectedIcon: Icon(Icons.local_shipping_rounded),
                label: 'Acopio',
              ),
              NavigationDestination(
                icon: Icon(Icons.agriculture_outlined),
                selectedIcon: Icon(Icons.agriculture_rounded),
                label: 'Hato',
              ),
              NavigationDestination(
                icon: Icon(Icons.calculate_outlined),
                selectedIcon: Icon(Icons.calculate_rounded),
                label: 'Quesería',
              ),
              NavigationDestination(
                icon: Icon(Icons.sync_outlined),
                selectedIcon: Icon(Icons.sync_rounded),
                label: 'Sincronizar',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
