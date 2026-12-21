import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/domain/usecases/domain_validation_exception.dart';

void main() {
  test('crea una jornada abierta y evita duplicar ruta, fecha y turno',
      () async {
    final database =
        AppDatabase.forTesting(NativeDatabase.memory(), seedDemoData: false);
    addTearDown(database.close);
    final repository = AcopioRepositoryImpl(database: database);

    await repository.inicializarPrimeraFinca(
      nombreFinca: 'Finca de prueba',
      municipio: 'San Lorenzo',
    );
    final ruta = (await repository.getRutas()).single;
    final responsable = (await repository.getRecolectores()).single;
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final fecha = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 7);

    await repository.crearJornada(
      rutaAcopioId: ruta.id,
      recolectorId: responsable.id,
      fechaJornada: fecha,
      turno: 'Tarde',
    );

    final jornadas = await repository.getJornadas();
    expect(jornadas, hasLength(2));
    expect(
        jornadas.any((j) =>
            j.fechaJornada.toLocal().day == fecha.day && j.turno == 'Tarde'),
        isTrue);

    await expectLater(
      repository.crearJornada(
        rutaAcopioId: ruta.id,
        recolectorId: responsable.id,
        fechaJornada: fecha.add(const Duration(hours: 2)),
        turno: 'Tarde',
      ),
      throwsA(isA<DomainValidationException>()),
    );
  });
}
