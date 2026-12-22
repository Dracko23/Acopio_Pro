import 'package:drift/drift.dart';
import '../local/app_database.dart';
import 'equipo_campo.dart';
import 'borradores.dart';

typedef Apunte=({String id,String operacion,String concepto,String unidad,int cantidad,int tarifa,int importe,int minimo,DateTime fecha,String nota});
typedef Existencia=({String concepto,String unidad,int saldo,int minimo});

/// Libro auxiliar local de jornales e insumos. No genera gastos ni movimientos de caja.
class RecursosFinca{
 RecursosFinca(this.db,this.finca){
  if(finca.isEmpty){throw ArgumentError('Elige una finca.');}
 }
 final AppDatabase db;
 final String finca;
 static const tipos=['Jornal','Adelanto','Pago','Entrada','Consumo'];
 String get borrador=>'recurso/$finca';
 late final Future<void> lista=db.customStatement('''CREATE TABLE IF NOT EXISTS recursos_finca(
 finca TEXT NOT NULL, id TEXT NOT NULL, operacion TEXT NOT NULL, concepto TEXT NOT NULL,
 unidad TEXT NOT NULL,cantidad INTEGER NOT NULL,tarifa INTEGER NOT NULL,importe INTEGER NOT NULL,
 minimo INTEGER NOT NULL,fecha INTEGER NOT NULL,nota TEXT NOT NULL,PRIMARY KEY(finca,id))''');
 Future<List<Apunte>> historial()async{
   await lista;
   final filas=await db.customSelect('SELECT * FROM recursos_finca WHERE finca=? ORDER BY fecha DESC,rowid DESC',variables:[Variable.withString(finca)]).get();
   return filas.map((r)=>(id:r.read<String>('id'),operacion:r.read<String>('operacion'),concepto:r.read<String>('concepto'),unidad:r.read<String>('unidad'),cantidad:r.read<int>('cantidad'),tarifa:r.read<int>('tarifa'),importe:r.read<int>('importe'),minimo:r.read<int>('minimo'),fecha:DateTime.fromMillisecondsSinceEpoch(r.read<int>('fecha')),nota:r.read<String>('nota'))).toList();
 }
 static List<Existencia> saldos(List<Apunte> apuntes){
   final valores=<(String,String),Existencia>{};
   for(final a in apuntes.reversed){
    final k=(a.concepto.toLowerCase(),a.unidad);
    final saldo=(valores[k]?.saldo??0)+a.importe;
    valores[k]=(concepto:a.concepto,unidad:a.unidad,saldo:saldo,minimo:a.operacion=='Entrada'?a.minimo:valores[k]?.minimo??0);
   }
   return valores.values.toList();
 }
 Future<void> registrar({required String id,required String operacion,required String concepto,required int centesimas,String unidad='kg',int tarifaCent=0,int minimo=0,String nota=''}) async{
   await lista;
   final esTrabajo=['Jornal','Adelanto','Pago'].contains(operacion);
   final nombre=concepto.trim().replaceAll(RegExp(r'\s+'),' ');
   final medida=esTrabajo?'Bs':unidad;
   if(!tipos.contains(operacion)||id.isEmpty||nombre.isEmpty||nombre.length>100||nota.length>220||centesimas<=0||centesimas>100000000||minimo<0||minimo>100000000||tarifaCent<0||tarifaCent>100000000||(!esTrabajo&&!['kg','L','u'].contains(medida))||medida=='u'&&(centesimas%100!=0||minimo%100!=0)){
     throw const FormatException('Revisa el nombre, la cantidad y la unidad.');
   }
   final valor=switch(operacion){'Jornal'=>(centesimas*tarifaCent+50)~/100,'Entrada'=>centesimas,_=> -centesimas};
   if(valor==0){throw const FormatException('Ingresa la tarifa por jornal.');}
   await db.transaction(()async{
    final movimientos=await historial();
    final previo=movimientos.where((a)=>a.id==id).firstOrNull;
    if(previo!=null){
      if(previo.operacion==operacion&&previo.concepto==nombre&&previo.importe==valor&&previo.unidad==medida&&previo.minimo==minimo&&previo.tarifa==tarifaCent&&previo.cantidad==centesimas&&previo.nota==nota.trim()){return;}
      throw const FormatException('Esta referencia ya fue usada con otros datos.');
    }
    if(esTrabajo&&!(await EquipoCampo(db,finca).leer()).any((e)=>e.activo&&e.tipo=='Personal'&&e.id==nombre)){
      throw const FormatException('Elige un trabajador activo del directorio.');
    }
    final saldo=saldos(movimientos).where((a)=>a.concepto.toLowerCase()==nombre.toLowerCase()&&a.unidad==medida).firstOrNull?.saldo??0;
    if(saldo+valor<0){throw FormatException(esTrabajo?'El importe supera lo pendiente.':'El consumo supera las existencias.');}
    await db.customStatement('INSERT INTO recursos_finca VALUES(?,?,?,?,?,?,?,?,?,?,?)',[finca,id,operacion,nombre,medida,centesimas,tarifaCent,valor,minimo,DateTime.now().millisecondsSinceEpoch,nota.trim()]);
    await Borradores(db).quitar(borrador);
   });
 }
}