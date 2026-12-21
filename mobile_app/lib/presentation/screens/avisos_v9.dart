import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/repositories/bitacora_v9.dart';

class CentroAvisos extends StatefulWidget{
 const CentroAvisos(this.libro,{super.key});
 final BitacoraV9 libro;
 @override State<CentroAvisos> createState()=>_CentroAvisosState();
}
class _CentroAvisosState extends State<CentroAvisos>{
 List<AvisoCampo> filas=[];
 Set<String> mute={};
 int modo=0;
 bool ocupado=false;
 @override void initState(){super.initState();actualizar();}
 Future<void> actualizar([Future<void> Function()? accion,String? ruta])async{
  if(ocupado)return;
  setState(()=>ocupado=true);
  try{
   await accion?.call();
   final registros=await widget.libro.avisos();
   final silencios=await widget.libro.silencios();
   if(!mounted)return;
   setState((){filas=registros;mute=silencios;});
   if(ruta!=null)Navigator.pop(context,ruta);
  }catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('No se pudo actualizar el centro de avisos.')));}
  finally{if(mounted)setState(()=>ocupado=false);}
 }
 Future<void> posponer(String clave)async{
  final ahora=DateTime.now();
  final hora=await showTimePicker(context:context,initialTime:TimeOfDay.fromDateTime(ahora.add(const Duration(hours:1))),helpText:'Volver a mostrar desde');
  if(!mounted||hora==null)return;
  var fecha=DateTime(ahora.year,ahora.month,ahora.day,hora.hour,hora.minute);
  if(!fecha.isAfter(ahora))fecha=fecha.add(const Duration(days:1));
  await actualizar(()=>widget.libro.leer(clave,hasta:fecha));
 }
 @override Widget build(BuildContext context){
  final ahora=DateTime.now();
  final avisos=filas.where((a)=>modo==1||!a.leido&&!mute.contains(a.regla.categoria)&&!a.espera.isAfter(ahora)).toList();
  return Scaffold(appBar:AppBar(title:const Text('Mis avisos'),actions:[IconButton(tooltip:'Actualizar avisos',onPressed:()=>actualizar(),icon:const Icon(Icons.refresh))]),
  body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:760),child:ListView(padding:const EdgeInsets.all(16),children:[
   Wrap(spacing:6,children:[for(final (i,n) in ['Nuevos','Historial','Ajustes'].indexed)ChoiceChip(selected:modo==i,label:Text(n),onSelected:(_)=>setState(()=>modo=i))]),
   if(ocupado)const LinearProgressIndicator(),
   const SizedBox(height:14),
   if(modo==2)...[
     ListTile(leading:const Icon(Icons.alarm_add),title:const Text('Recordar un ordeño'),subtitle:const Text('Elige día y hora. Activa el aviso del teléfono al confirmar.'),onTap:()=>Navigator.pop(context,'recordar')),
     const Divider(),const Text('Mostrar en Nuevos',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18)),
     for(final c in ReglaCampo.categorias)SwitchListTile(title:Text(c),value:!mute.contains(c),onChanged:ocupado?null:(v)=>actualizar(()=>widget.libro.silenciar(c,!v)))
   ]else if(avisos.isEmpty&&!ocupado)...[
     const SizedBox(height:40),const Icon(Icons.notifications_none,size:45),const SizedBox(height:10),
     Text(modo==0?'Estás al día':'Sin avisos guardados',textAlign:TextAlign.center),
   ]else for(final a in avisos)Card(margin:const EdgeInsets.only(bottom:12),child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Row(children:[Icon(a.leido?Icons.done_all:Icons.notifications_active_outlined,color:Theme.of(context).colorScheme.primary),const SizedBox(width:10),Expanded(child:Text('${a.regla.categoria} · ${DateFormat('dd/MM HH:mm').format(a.fecha)}'))]),
     const SizedBox(height:8),Text(a.regla.titulo,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w700)),
     if(a.espera.isAfter(ahora))Text('Hasta ${DateFormat('dd/MM HH:mm').format(a.espera)}'),
     Wrap(spacing:8,children:[
      FilledButton.tonal(onPressed:()=>actualizar(()=>widget.libro.leer(a.regla.clave),a.regla.ruta),child:const Text('Abrir')),
      if(!a.leido)...[TextButton(onPressed:()=>actualizar(()=>widget.libro.leer(a.regla.clave)),child:const Text('Marcar leído')),TextButton(onPressed:()=>posponer(a.regla.clave),child:const Text('Posponer'))]
     ])
   ])))
  ])))));
 }
}