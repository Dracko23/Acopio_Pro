import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import '../local/app_database.dart';
import '../../domain/usecases/lacto_ia.dart';

typedef Intercambio = ({String pregunta,String respuesta, DateTime hora});
typedef Ficha = Map<String,dynamic>;

/// La única información compartida por las fincas es el índice de fichas públicas.
class BibliotecaLocal {
 BibliotecaLocal(this.db);
 final AppDatabase db;
 static Future<List<Ficha>>? _fichas;
 static Future<List<Ficha>> cargar() async => (jsonDecode(await rootBundle.loadString('assets/lactoia/biblioteca.json')) as List).cast<Ficha>();
 Future<List<Ficha>> buscar(String entrada) async {
  final fichas=await (_fichas??=cargar());
  if(entrada.trim().isEmpty)return fichas;
  final tokens=normalizar(entrada).split(RegExp(r'[^a-zñ0-9]+')).where((v)=>v.length>=3 && !const ['que','como','por','una','para','con','los','del','las','cuando','donde','sobre','puedo','cual','quiero','saber','hay'].contains(v)).take(10).toSet();
  if(tokens.isEmpty)return [];
  try{
    await db.transaction(()async{
      await db.customStatement("CREATE VIRTUAL TABLE IF NOT EXISTS fichas_v90 USING fts5(titulo,tema,contenido,tokenize='unicode61 remove_diacritics 2')");
      final total=await db.customSelect('SELECT count(*) AS n FROM fichas_v90').getSingle();
      if(total.read<int>('n')!=fichas.length){
        await db.customStatement('DELETE FROM fichas_v90');
        for(final (i,f) in fichas.indexed){
          await db.customStatement('INSERT INTO fichas_v90(rowid,titulo,tema,contenido) VALUES(?,?,?,?)',[i+1,f['titulo'],f['tema'],f['contenido']]);
        }
      }
    });
    final filas=await db.customSelect('SELECT rowid AS n FROM fichas_v90 WHERE fichas_v90 MATCH ? ORDER BY bm25(fichas_v90,6,4,1) LIMIT 10',variables:[Variable.withString(tokens.map((v)=>'"$v"*').join(' OR '))]).get();
    return filas.map((f)=>fichas[f.read<int>('n')-1]).toList();
  }catch(_){
    return fichas.where((f)=>tokens.any(normalizar("${f['titulo']} ${f['tema']} ${f['contenido']}").contains)).toList();
  }
 }
}

class BitacoraV9 {
 BitacoraV9(this.db,this.ambito){if(ambito.trim().isEmpty)throw ArgumentError('Falta el ámbito');}
 final AppDatabase db;
 final String ambito;
 late final Future<void> lista=_abrir();
 Future<void> _abrir()async{
   await db.customStatement('CREATE TABLE IF NOT EXISTS consultas_v9 (id INTEGER PRIMARY KEY, ambito TEXT NOT NULL,pregunta TEXT NOT NULL,respuesta TEXT NOT NULL,fecha INTEGER NOT NULL)');
   await db.customStatement('CREATE TABLE IF NOT EXISTS avisos_v9 (ambito TEXT NOT NULL,clave TEXT NOT NULL,categoria TEXT NOT NULL,titulo TEXT NOT NULL,ruta TEXT NOT NULL,fecha INTEGER NOT NULL,leido INTEGER DEFAULT 0,esperar INTEGER DEFAULT 0, PRIMARY KEY(ambito,clave))');
   await db.customStatement('CREATE TABLE IF NOT EXISTS reglas_v9 (ambito TEXT NOT NULL,categoria TEXT NOT NULL,activo INTEGER NOT NULL,PRIMARY KEY(ambito,categoria))');
 }
 Future<void> anotar(Intercambio par) async {
   await lista;
   await db.transaction(() async {
     await db.customStatement('INSERT INTO consultas_v9(ambito,pregunta,respuesta,fecha) VALUES(?,?,?,?)',[ambito,par.pregunta,par.respuesta,par.hora.millisecondsSinceEpoch]);
     await db.customStatement('DELETE FROM consultas_v9 WHERE ambito=? AND id NOT IN (SELECT id FROM consultas_v9 WHERE ambito=? ORDER BY id DESC LIMIT 30)',[ambito,ambito]);
   });
 }
 Future<List<Intercambio>> historial()async{
   await lista;
   return (await db.customSelect('SELECT * FROM consultas_v9 WHERE ambito=? ORDER BY id',variables:[Variable.withString(ambito)]).get()).map((r)=>(pregunta:r.read<String>('pregunta'),respuesta:r.read<String>('respuesta'),hora:DateTime.fromMillisecondsSinceEpoch(r.read<int>('fecha')))).toList();
 }
 Future<void> borrar() async{ await lista;await db.customStatement('DELETE FROM consultas_v9 WHERE ambito=?',[ambito]);}
 Future<Set<String>> silencios()async{
   await lista;
   return (await db.customSelect('SELECT categoria FROM reglas_v9 WHERE ambito=? AND activo=0',variables:[Variable.withString(ambito)]).get()).map((r)=>r.read<String>('categoria')).toSet();
 }
 Future<void> silenciar(String categoria,bool valor)async{
   await lista;
   await db.customStatement('INSERT OR REPLACE INTO reglas_v9 VALUES(?,?,?)',[ambito,categoria,valor?0:1]);
 }
 Future<void> evaluar(Iterable<ReglaCampo> reglas,DateTime fecha)async{
   await lista;
   await db.transaction(()async{
    final silenciadas=await silencios();
    final existentes=await avisos();
    final activos=<String>{};
    for(final r in reglas){
      activos.add(r.clave);
      if(silenciadas.contains(r.categoria))continue;
      await db.customStatement('''INSERT INTO avisos_v9(ambito,clave,categoria,titulo,ruta,fecha) VALUES(?,?,?,?,?,?)
          ON CONFLICT(ambito,clave) DO UPDATE SET titulo=excluded.titulo,fecha=excluded.fecha,leido=0,ruta=excluded.ruta
          WHERE avisos_v9.titulo<>excluded.titulo''',[ambito,r.clave,r.categoria,r.titulo,r.ruta,fecha.millisecondsSinceEpoch]);
    }
    for(final anterior in existentes.where((a)=> !a.leido&&!activos.contains(a.regla.clave))){
     await leer(anterior.regla.clave);
    }
    await db.customStatement('DELETE FROM avisos_v9 WHERE ambito=? AND leido=1 AND fecha<?',[ambito,fecha.subtract(const Duration(days:90)).millisecondsSinceEpoch]);
   });
 }
 Future<List<AvisoCampo>> avisos()async{
   await lista;
   return (await db.customSelect('SELECT * FROM avisos_v9 WHERE ambito=? ORDER BY leido, fecha DESC, rowid DESC',variables:[Variable.withString(ambito)]).get()).map((r)=>(
     regla:ReglaCampo(r.read<String>('clave'),r.read<String>('categoria'),r.read<String>('titulo'),r.read<String>('ruta')),
     leido:r.read<int>('leido')==1,fecha:DateTime.fromMillisecondsSinceEpoch(r.read<int>('fecha')),espera:DateTime.fromMillisecondsSinceEpoch(r.read<int>('esperar')))).toList();
 }
 Future<void> leer(String clave,{DateTime? hasta})async{
   await lista;
   await db.customStatement('UPDATE avisos_v9 SET leido=?,esperar=? WHERE ambito=? AND clave=?',[hasta==null?1:0,hasta?.millisecondsSinceEpoch??0,ambito,clave]);
 }
}
typedef AvisoCampo=({ReglaCampo regla,bool leido,DateTime fecha,DateTime espera});

class ReglaCampo{
 const ReglaCampo(this.clave,this.categoria,this.titulo,this.ruta);
 final String clave,categoria,titulo,ruta;
 static const categorias=['Producción','Entregas','Acopio','Pagos','Ganado','Inventario','Agenda','Clima','Comunidad','Seguridad'];
 static Iterable<ReglaCampo> jornada(ResumenFinca r,{bool revisarClima=false,bool pendienteRed=false,bool hayDiferencia=false,int tareas=0,int escasos=0,int salud=0,int mensajes=0})sync*{
   for(final (periodo,fecha) in [('Día',r.hoy),('Semana',r.semana),('Mes',r.mes)]){
     final n=r.producido(fecha);
     if(n>0)yield ReglaCampo('$periodo/${fecha.millisecondsSinceEpoch}','Producción','$periodo · ${litros(n)} registrados','indicadores');
   }
   final ayer=r.hoy.subtract(const Duration(days:1)),previo=ayer.subtract(const Duration(days:1));
   final a=r.producido(ayer,r.hoy),b=r.producido(previo,ayer);
   if(a>0&&b>0&&a<b*.8)yield ReglaCampo('caida/$ayer','Producción','Ayer se registró ${((1-a/b)*100).round()} % menos que el día anterior. Revisa los turnos.','indicadores');
   if(r.pendientes.isNotEmpty)yield ReglaCampo('pendiente','Entregas','Por confirmar · ${litros(r.porConfirmar)} en ${r.pendientes.length} entregas','entregas');
   if(r.saldo>0)yield ReglaCampo('cobrar','Pagos','Por cobrar · ${moneda(r.saldo/100)}','cobros');
   if(r.pagos.isNotEmpty){
    final p=r.pagos.first;
    yield ReglaCampo('pago/${p.id}','Pagos','Cobro de ${moneda(p.montoBs)}${r.saldo==0?' · Sin saldo pendiente':''}','cobros');
   }
   if(r.entregas.isNotEmpty){
    final e=r.entregas.reduce((a,b)=>a.fechaHoraEntrega.isAfter(b.fechaHoraEntrega)?a:b);
    yield ReglaCampo('recepcion/${e.id}','Acopio','Recibidos ${litros(e.cantidadLitros)} · Aceptados ${litros(e.litrosAceptados)} · Rechazados ${litros(e.rechazoTotal)}','boleta/${e.id}');
   }
   if(hayDiferencia)yield const ReglaCampo('diferencia','Entregas','Revisa las diferencias entre la entrega y la recepción.','conexion');
   if(revisarClima)yield const ReglaCampo('pronostico','Clima','Tu pronóstico guardado necesita actualizarse.','clima');
   if(pendienteRed)yield const ReglaCampo('red','Seguridad','Hay cambios locales por enviar.','conexion');
   if(tareas>0)yield ReglaCampo('agenda/${r.hoy}','Agenda','Tareas pendientes para hoy o anteriores · $tareas','agenda');
   if(escasos>0)yield ReglaCampo('stock','Inventario','Existencias bajas · $escasos','inventario');
   if(salud>0)yield ReglaCampo('ganado','Ganado','Controles pendientes · $salud','ganado');
   if(mensajes>0)yield ReglaCampo('mensajes','Comunidad','Conversaciones sin leer · $mensajes','comunidad');
 }
}
