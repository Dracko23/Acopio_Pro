package bo.upds.agroacopio.agroacopio_tarija

import android.Manifest
import android.os.Bundle
import android.os.Build
import android.speech.RecognitionListener
import android.speech.SpeechRecognizer
import android.speech.RecognizerIntent
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.location.LocationManager
import android.media.ExifInterface
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import androidx.core.content.FileProvider
import androidx.core.location.LocationManagerCompat
import androidx.core.os.CancellationSignal
import androidx.core.content.ContextCompat
import com.google.mlkit.vision.barcode.BarcodeScanning
import com.google.mlkit.vision.barcode.BarcodeScannerOptions
import com.google.mlkit.vision.barcode.common.Barcode
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File

class MainActivity : FlutterActivity() {
    private var instrumentos:Herramientas?=null
    private var speech: SpeechRecognizer? = null
    private var segundosVideo = 30
    private var maxVideo = 12582912
    private var avisoId = ""
    private var avisoHora=0L
    private var waiting: MethodChannel.Result? = null
    private var method = ""
    private var photo: File? = null
    private var cancel: CancellationSignal? = null
    private var lector: android.speech.tts.TextToSpeech? = null
    private var lecturaPendiente: MethodChannel.Result? = null
    private fun silenciar() {
        val voz = lector
        lector = null
        voz?.stop()
        voz?.shutdown()
        lecturaPendiente?.success(false)
        lecturaPendiente = null
    }

    private fun leer(texto: String, respuesta: MethodChannel.Result) {
        silenciar()
        lecturaPendiente = respuesta
        try {
            lector = android.speech.tts.TextToSpeech(applicationContext) { estado ->
                runOnUiThread {
                    if (lecturaPendiente !== respuesta) return@runOnUiThread
                    val voz = lector
                    val ok = try {
                        val instalada = voz?.voices?.filter {
                            it.locale.language == "es" && !it.isNetworkConnectionRequired &&
                              !it.features.orEmpty().contains(android.speech.tts.TextToSpeech.Engine.KEY_FEATURE_NOT_INSTALLED)
                        }?.maxByOrNull { if (it.locale.country == "BO") 1 else 0 }
                        estado == android.speech.tts.TextToSpeech.SUCCESS && voz != null && instalada != null &&
                            voz.setVoice(instalada) == android.speech.tts.TextToSpeech.SUCCESS &&
                            voz.speak(texto.take(3500), android.speech.tts.TextToSpeech.QUEUE_FLUSH, null, "lactoia") == android.speech.tts.TextToSpeech.SUCCESS
                    } catch (_: Exception) { false }
                    lecturaPendiente = null
                    respuesta.success(ok)
                    if (!ok) silenciar()
                }
            }
        } catch (_: Exception) { silenciar() }
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        instrumentos=Herramientas(this,engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "lactoruta/lectura").setMethodCallHandler { call, result ->
            when(call.method) {
                "leer" -> leer(call.arguments as? String ?: "", result)
                "parar" -> { silenciar(); result.success(true) }
                else -> result.notImplemented()
            }
        }
        MethodChannel(engine.dartExecutor.binaryMessenger, "lactoruta/campo").setMethodCallHandler { call, result ->
            if (waiting != null) {
                result.error("ocupado","Termina la captura anterior.",null)
                return@setMethodCallHandler
            }
            waiting = result
            method = call.method
            try {
                when (method) {
                    "recordar","recuperar","olvidar" -> finishCall(SesionLocal.aplicar(this,method,call.arguments as? String))
                    "aviso" -> {
                        avisoId=requireNotNull(call.argument<String>("id"))
                        avisoHora=call.argument<Number>("hora")?.toLong()?:0L
                        if(avisoHora>0 && Build.VERSION.SDK_INT>=33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS)!=PackageManager.PERMISSION_GRANTED)
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS),77)
                        else agendar()
                    }
                    "dictar" -> {
                        if(Build.VERSION.SDK_INT<31 || !SpeechRecognizer.isOnDeviceRecognitionAvailable(this))
                            finishCall(error="Este teléfono no admite dictado local. Escribe tu observación.")
                        else if(checkSelfPermission(Manifest.permission.RECORD_AUDIO)!=PackageManager.PERMISSION_GRANTED)
                            requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO),78)
                        else dictar()
                    }
                    "gps" -> {
                        if (checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
                            requestPermissions(arrayOf(Manifest.permission.ACCESS_FINE_LOCATION,Manifest.permission.ACCESS_COARSE_LOCATION),76)
                        } else locate()
                    }
                    "espacio" -> finishCall(filesDir.usableSpace)
                    "video" -> {
                        segundosVideo=(call.argument<Int>("segundos")?:30).coerceIn(1,120)
                        maxVideo=(call.argument<Int>("limite")?:12582912).coerceIn(1024,12582912)
                        val intent = if(call.argument<Boolean>("archivo")==true)
                            Intent(Intent.ACTION_OPEN_DOCUMENT).setType("video/*").addCategory(Intent.CATEGORY_OPENABLE)
                        else Intent(MediaStore.ACTION_VIDEO_CAPTURE)
                          .putExtra(MediaStore.EXTRA_DURATION_LIMIT,segundosVideo)
                          .putExtra(MediaStore.EXTRA_SIZE_LIMIT,maxVideo.toLong())
                          .putExtra(MediaStore.EXTRA_VIDEO_QUALITY,0)
                        startActivityForResult(intent,75)
                    }
                    "foto","qr","ocr" -> {
                        val imagen=call.argument<ByteArray>("imagen")
                        if(imagen!=null){
                            require(imagen.size in 1..6000000)
                            val temporal=File.createTempFile("lectura",".jpg",cacheDir)
                            photo=temporal
                            temporal.writeBytes(imagen)
                            procesarImagen(RESULT_OK,null)
                            return@setMethodCallHandler
                        }

                        if (call.argument<Boolean>("archivo") == true) {
                            startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT).setType("image/*").addCategory(Intent.CATEGORY_OPENABLE),75)
                        } else {
                            val dir = File(cacheDir,"captura").apply { mkdirs() }
                            dir.listFiles()?.forEach { it.delete() }
                            val file = File.createTempFile("foto",".jpg",dir)
                            photo = file
                            val uri = FileProvider.getUriForFile(this,"$packageName.captura",file)
                            // La aplicación de cámara del sistema administra su propio permiso.
                            startActivityForResult(Intent(MediaStore.ACTION_IMAGE_CAPTURE)
                                .putExtra(MediaStore.EXTRA_OUTPUT,uri)
                                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION),75)
                        }
                    }
                    else -> { waiting = null; result.notImplemented() }
                }
            } catch (_: Exception) { finishCall(error="No se pudo abrir. Prueba con una imagen o escribe el dato.") }
        }
    }
    private fun finishCall(value: Any? = null, error: String? = null) {
        val result = waiting ?: return
        waiting = null
        val previous=speech
        speech=null
        previous?.destroy()
        photo?.delete()
        photo = null
        cancel?.cancel()
        cancel = null
        if(error == null) result.success(value) else result.error("captura",error,null)
    }
    override fun onRequestPermissionsResult(code:Int, permissions:Array<out String>, results:IntArray) {
        super.onRequestPermissionsResult(code, permissions, results)
        if(code==806){instrumentos?.concedido(results);return}
        if(code==77 || code==78){
            if(results.firstOrNull()!=PackageManager.PERMISSION_GRANTED) finishCall(error="Permiso denegado. Puedes seguir trabajando.")
            else if(code==77) agendar() else dictar()
            return
        }
        if (code == 76) {
            if(results.any { it == PackageManager.PERMISSION_GRANTED }) locate()
            else finishCall(error="Sin permiso de ubicación. Puedes registrar la llegada sin GPS.")
        }
    }
    private fun agendar(){
        try{finishCall(AvisoCampo.programar(this,avisoId,avisoHora))}catch(_:Exception){finishCall(false)}
    }
    private fun dictar(){
        if(Build.VERSION.SDK_INT<31)return finishCall()
        try{
            val recognizer=SpeechRecognizer.createOnDeviceSpeechRecognizer(this)
            speech=recognizer
            recognizer.setRecognitionListener(object:RecognitionListener{
                override fun onReadyForSpeech(params: Bundle?){}
                override fun onBeginningOfSpeech(){}
                override fun onRmsChanged(value:Float){}
                override fun onBufferReceived(buffer:ByteArray?){}
                override fun onEndOfSpeech(){}
                override fun onPartialResults(partial:Bundle?){}
                override fun onEvent(type:Int,params:Bundle?){}
                override fun onError(error:Int){if(speech===recognizer) finishCall(error="No se pudo dictar. Escribe la observación.")}
                override fun onResults(results:Bundle?){
                    if(speech===recognizer)finishCall(results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)?.firstOrNull())
                }
            })
            recognizer.startListening(Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
                .putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE,true)
                .putExtra(RecognizerIntent.EXTRA_LANGUAGE,"es-BO")
                .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL,RecognizerIntent.LANGUAGE_MODEL_FREE_FORM))
            Handler(Looper.getMainLooper()).postDelayed({if(speech===recognizer)finishCall()},30000)
        }catch(_:Exception){finishCall(error="No se pudo iniciar el dictado.")}
    }
    private fun locate() {
        try {
            val manager = getSystemService(LOCATION_SERVICE) as LocationManager
            val precise = checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
            val provider = if(precise && manager.isProviderEnabled(LocationManager.GPS_PROVIDER)) LocationManager.GPS_PROVIDER else LocationManager.NETWORK_PROVIDER
            if (!manager.isProviderEnabled(provider)) return finishCall(error="Ubicación desactivada.")
            val token = CancellationSignal()
            cancel = token
            Handler(Looper.getMainLooper()).postDelayed({ if(cancel === token) finishCall(error="No se encontró señal GPS.") },15000)
            LocationManagerCompat.getCurrentLocation(manager,provider,token,ContextCompat.getMainExecutor(this)) { point ->
                if(cancel === token) {
                    if(point == null) finishCall(error="Ubicación no disponible.")
                    else finishCall("${point.latitude}, ${point.longitude} (±${point.accuracy.toInt()} m)")
                }
            }
        } catch (_: Exception) { finishCall(error="Ubicación no disponible.") }
    }

    override fun onActivityResult(requestCode:Int, resultCode:Int, data:Intent?) {
        super.onActivityResult(requestCode,resultCode,data)
        if(requestCode==807){instrumentos?.documento(resultCode,data);return}
        if (requestCode != 75 || waiting == null) return
        procesarImagen(resultCode,data)
    }
    private fun procesarImagen(resultCode:Int,data:Intent?){
        if (resultCode != RESULT_OK) return finishCall()
        val uri = photo?.let { Uri.fromFile(it) } ?: data?.data?.takeIf { it.scheme == "content" }
            ?: return finishCall(error="La imagen no está disponible.")
        val task = method
        Thread {
            try {
                if(task=="video"){
                    val ruta=clipParaCompartir(uri)
                    runOnUiThread {finishCall(ruta)}
                    return@Thread
                }
                fun decode(options:BitmapFactory.Options) = contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it,null,options) }
                val opts = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                decode(opts)
                require(opts.outWidth>0 && opts.outHeight>0)
                while (maxOf(opts.outWidth,opts.outHeight)/opts.inSampleSize > 1900) opts.inSampleSize *= 2
                opts.inJustDecodeBounds = false
                val original = requireNotNull(decode(opts))
                val angle = runCatching { contentResolver.openInputStream(uri)?.use {
                    when(ExifInterface(it).getAttributeInt(ExifInterface.TAG_ORIENTATION,1)) { 6 -> 90; 3 -> 180; 8 -> 270; else -> 0 }
                } }.getOrNull() ?: 0
                val bitmap = Bitmap.createBitmap(original,0,0,original.width,original.height,Matrix().apply {postRotate(angle.toFloat())},true)
                if(task=="foto") {
                    val bytes = ByteArrayOutputStream().apply { bitmap.compress(Bitmap.CompressFormat.JPEG,83,this) }.toByteArray()
                    runOnUiThread { finishCall(bytes) }
                } else {
                    val input = InputImage.fromBitmap(bitmap,0)
                    if(task=="ocr"){
                        val reader=TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
                        reader.process(input).addOnCompleteListener {
                            reader.close()
                            if (it.isSuccessful && it.result.text.isNotBlank()) finishCall(it.result.text.take(4096))
                            else finishCall(error="No se leyó el recibo. Prueba con más luz.")
                        }
                    }else{
                        val scanner=BarcodeScanning.getClient(BarcodeScannerOptions.Builder().setBarcodeFormats(Barcode.FORMAT_QR_CODE).build())
                        scanner.process(input).addOnCompleteListener {
                            scanner.close()
                            val text=if (it.isSuccessful) it.result.singleOrNull()?.rawValue else null
                            if(text.isNullOrBlank())finishCall(error="Enfoca un solo código QR.") else finishCall(text)
                        }
                    }
                }
            }catch(_: Exception){runOnUiThread { finishCall(error=if(task=="video")"Video incompatible o demasiado grande. Elige un MP4 más corto." else "Usa una foto más clara o escribe el dato.") }}
        }.start()
    }
    // Remultiplexar solo imagen y sonido. No se copian posición, nombre ni pistas de datos.
    private fun clipParaCompartir(uri:Uri):String{
        val input=android.media.MediaExtractor()
        val file=File.createTempFile("clip",".mp4",cacheDir)
        try{
            input.setDataSource(this,uri,null)
            val out=android.media.MediaMuxer(file.path,android.media.MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
            try{
                val tracks=mutableMapOf<Int,Int>()
                var video=false
                for(i in 0 until input.trackCount){
                    val format=input.getTrackFormat(i)
                    val mime=format.getString(android.media.MediaFormat.KEY_MIME)
                    if(mime=="video/avc" && !video){
                        video=true
                        if(format.containsKey("rotation-degrees")) out.setOrientationHint(format.getInteger("rotation-degrees"))
                    } else if(mime!="audio/mp4a-latm")continue
                    input.selectTrack(i)
                    tracks[i]=out.addTrack(format)
                }
                require(video)
                out.start()
                val data=java.nio.ByteBuffer.allocateDirect(3*1024*1024)
                val info=android.media.MediaCodec.BufferInfo()
                var used=0
                while(input.sampleTrackIndex>=0 && input.sampleTime<segundosVideo*1000000L){
                    data.clear()
                    val n=input.readSampleData(data,0)
                    if(n<0)break
                    used+=n
                    require(used<=maxVideo)
                    info.set(0,n,input.sampleTime,input.sampleFlags and android.media.MediaExtractor.SAMPLE_FLAG_SYNC)
                    out.writeSampleData(tracks.getValue(input.sampleTrackIndex),data,info)
                    if(!input.advance())break
                }
                out.stop()
            }finally{out.release()}
            require(file.length() in 1L..maxVideo.toLong())
            return file.path
        }catch(e:Exception){file.delete();throw e}finally{input.release()}
    }

    override fun onPause(){silenciar();instrumentos?.pausa();super.onPause()}
    override fun onDestroy() {
        silenciar()
        instrumentos?.cerrar();instrumentos=null
        finishCall()
        super.onDestroy()
    }
}