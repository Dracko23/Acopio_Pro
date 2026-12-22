package bo.upds.agroacopio.agroacopio_tarija

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.location.Location
import android.location.LocationManager
import android.media.ExifInterface
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.provider.Settings
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import android.util.Log
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import androidx.core.location.LocationManagerCompat
import androidx.core.os.CancellationSignal
import com.google.mlkit.vision.barcode.BarcodeScannerOptions
import com.google.mlkit.vision.barcode.BarcodeScanning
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
    private var instrumentos: Herramientas? = null
    private var speech: SpeechRecognizer? = null
    private var segundosVideo = 30
    private var maxVideo = 12582912
    private var avisoId = ""
    private var avisoHora = 0L
    private var waiting: MethodChannel.Result? = null
    private var method = ""
    private var photo: File? = null
    private val activeCancels = mutableListOf<CancellationSignal>()
    private var locToken = 0
    private var lector: android.speech.tts.TextToSpeech? = null
    private var lecturaPendiente: MethodChannel.Result? = null
    private val mainHandler = Handler(Looper.getMainLooper())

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

    private fun abrirAjustesApp(): Boolean = runCatching {
        startActivity(
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", packageName, null)
            ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        )
        true
    }.getOrDefault(false)

    private fun abrirAjustesUbicacion(): Boolean = runCatching {
        startActivity(
            Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        )
        true
    }.getOrDefault(false)

    private fun esPermisoBloqueado(permiso: String): Boolean {
        val prefs = getSharedPreferences("lactoruta.permisos.v1", MODE_PRIVATE)
        val yaPedido = prefs.getBoolean(permiso, false)
        return yaPedido &&
            checkSelfPermission(permiso) != PackageManager.PERMISSION_GRANTED &&
            !ActivityCompat.shouldShowRequestPermissionRationale(this, permiso)
    }

    private fun marcarPedido(permisos: Array<String>) {
        val ed = getSharedPreferences("lactoruta.permisos.v1", MODE_PRIVATE).edit()
        for (p in permisos) ed.putBoolean(p, true)
        ed.apply()
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        instrumentos = Herramientas(this, engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "lactoruta/lectura").setMethodCallHandler { call, result ->
            when (call.method) {
                "leer" -> leer(call.arguments as? String ?: "", result)
                "parar" -> { silenciar(); result.success(true) }
                else -> result.notImplemented()
            }
        }
        MethodChannel(engine.dartExecutor.binaryMessenger, "lactoruta/campo").setMethodCallHandler { call, result ->
            when (call.method) {
                "abrirAjustes" -> { result.success(abrirAjustesApp()); return@setMethodCallHandler }
                "abrirUbicacion" -> { result.success(abrirAjustesUbicacion()); return@setMethodCallHandler }
                "estadoDictado" -> {
                    val onDevice = Build.VERSION.SDK_INT >= 31 && SpeechRecognizer.isOnDeviceRecognitionAvailable(this)
                    val disponible = onDevice || SpeechRecognizer.isRecognitionAvailable(this)
                    val permiso = checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
                    result.success(mapOf("disponible" to disponible, "local" to onDevice, "permiso" to permiso))
                    return@setMethodCallHandler
                }
            }
            if (waiting != null) {
                result.error("ocupado", "Termina la captura anterior.", null)
                return@setMethodCallHandler
            }
            waiting = result
            method = call.method
            try {
                when (method) {
                    "recordar", "recuperar", "olvidar" -> finishCall(SesionLocal.aplicar(this, method, call.arguments as? String))
                    "aviso" -> {
                        avisoId = requireNotNull(call.argument<String>("id"))
                        avisoHora = call.argument<Number>("hora")?.toLong() ?: 0L
                        if (avisoHora > 0 && Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                            val req = arrayOf(Manifest.permission.POST_NOTIFICATIONS)
                            marcarPedido(req)
                            requestPermissions(req, 77)
                        } else agendar()
                    }
                    "dictar" -> {
                        val onDevice = Build.VERSION.SDK_INT >= 31 && SpeechRecognizer.isOnDeviceRecognitionAvailable(this)
                        val disponible = onDevice || SpeechRecognizer.isRecognitionAvailable(this)
                        if (!disponible) {
                            finishCall(
                                code = "sin_dictado",
                                error = "Este teléfono no tiene servicio de dictado por voz instalado. Puedes grabar una nota de voz sin internet o escribir."
                            )
                        } else if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
                            val req = arrayOf(Manifest.permission.RECORD_AUDIO)
                            marcarPedido(req)
                            requestPermissions(req, 78)
                        } else dictar()
                    }
                    "gps" -> {
                        val tieneFine = checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
                        val tieneCoarse = checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
                        if (!tieneFine && !tieneCoarse) {
                            val req = arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION)
                            marcarPedido(req)
                            requestPermissions(req, 76)
                        } else locate()
                    }
                    "espacio" -> finishCall(filesDir.usableSpace)
                    "video" -> {
                        segundosVideo = (call.argument<Int>("segundos") ?: 30).coerceIn(1, 120)
                        maxVideo = (call.argument<Int>("limite") ?: 12582912).coerceIn(1024, 12582912)
                        if (call.argument<Boolean>("archivo") == true) {
                            startActivityForResult(
                                Intent(Intent.ACTION_OPEN_DOCUMENT).setType("video/*").addCategory(Intent.CATEGORY_OPENABLE),
                                75
                            )
                        } else if (checkSelfPermission(Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED) {
                            val req = arrayOf(Manifest.permission.CAMERA)
                            marcarPedido(req)
                            requestPermissions(req, 79)
                        } else {
                            lanzarVideoSistema()
                        }
                    }
                    "foto", "qr", "ocr" -> {
                        val imagen = call.argument<ByteArray>("imagen")
                        if (imagen != null) {
                            require(imagen.size in 1..6000000)
                            val temporal = File.createTempFile("lectura", ".jpg", cacheDir)
                            photo = temporal
                            temporal.writeBytes(imagen)
                            procesarImagen(RESULT_OK, null)
                            return@setMethodCallHandler
                        }
                        if (call.argument<Boolean>("archivo") == true) {
                            startActivityForResult(
                                Intent(Intent.ACTION_OPEN_DOCUMENT).setType("image/*").addCategory(Intent.CATEGORY_OPENABLE),
                                75
                            )
                        } else if (checkSelfPermission(Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED) {
                            // Como el manifiesto declara CAMERA, Android exige el permiso antes de abrir ACTION_IMAGE_CAPTURE.
                            val req = arrayOf(Manifest.permission.CAMERA)
                            marcarPedido(req)
                            requestPermissions(req, 79)
                        } else {
                            lanzarCamaraSistema()
                        }
                    }
                    else -> { waiting = null; result.notImplemented() }
                }
            } catch (e: Exception) {
                Log.e("LactoRutaCampo", "Error en método $method: ${e.message}", e)
                finishCall(error = "No se pudo abrir la herramienta (${e.javaClass.simpleName}). Prueba elegir una imagen o escribir el dato.")
            }
        }
    }

    private fun lanzarCamaraSistema() {
        val dir = File(cacheDir, "captura").apply { mkdirs() }
        dir.listFiles()?.forEach { it.delete() }
        val file = File.createTempFile("foto", ".jpg", dir)
        photo = file
        val uri = FileProvider.getUriForFile(this, "$packageName.captura", file)
        val intent = Intent(MediaStore.ACTION_IMAGE_CAPTURE)
            .putExtra(MediaStore.EXTRA_OUTPUT, uri)
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
        if (intent.resolveActivity(packageManager) == null) {
            finishCall(error = "No se encontró una app de cámara en este teléfono. Puedes elegir una imagen.")
            return
        }
        startActivityForResult(intent, 75)
    }

    private fun lanzarVideoSistema() {
        val intent = Intent(MediaStore.ACTION_VIDEO_CAPTURE)
            .putExtra(MediaStore.EXTRA_DURATION_LIMIT, segundosVideo)
            .putExtra(MediaStore.EXTRA_SIZE_LIMIT, maxVideo.toLong())
            .putExtra(MediaStore.EXTRA_VIDEO_QUALITY, 0)
        if (intent.resolveActivity(packageManager) == null) {
            finishCall(error = "No se encontró cámara de video disponible.")
            return
        }
        startActivityForResult(intent, 75)
    }

    private fun finishCall(value: Any? = null, error: String? = null, code: String = "captura") {
        val result = waiting ?: return
        waiting = null
        val previous = speech
        speech = null
        runCatching { previous?.destroy() }
        photo?.delete()
        photo = null
        locToken++
        activeCancels.forEach { runCatching { it.cancel() } }
        activeCancels.clear()
        if (error == null) result.success(value) else result.error(code, error, null)
    }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, results: IntArray) {
        super.onRequestPermissionsResult(code, permissions, results)
        if (code == 806) {
            instrumentos?.concedido(permissions, results)
            return
        }
        if (code == 77) {
            if (results.firstOrNull() != PackageManager.PERMISSION_GRANTED) {
                finishCall(code = "permiso_denegado", error = "Sin permiso de notificaciones. Puedes seguir trabajando.")
            } else agendar()
            return
        }
        if (code == 78) {
            if (results.firstOrNull() != PackageManager.PERMISSION_GRANTED) {
                val bloqueado = esPermisoBloqueado(Manifest.permission.RECORD_AUDIO)
                finishCall(
                    code = if (bloqueado) "permiso_bloqueado" else "permiso_denegado",
                    error = if (bloqueado)
                        "Permiso de micrófono bloqueado. Ábrelo en Ajustes para dictar o grabar notas."
                    else
                        "Sin permiso de micrófono. Puedes escribir tu observación."
                )
            } else dictar()
            return
        }
        if (code == 79) {
            if (results.firstOrNull() != PackageManager.PERMISSION_GRANTED) {
                val bloqueado = esPermisoBloqueado(Manifest.permission.CAMERA)
                finishCall(
                    code = if (bloqueado) "permiso_bloqueado" else "permiso_denegado",
                    error = if (bloqueado)
                        "Permiso de cámara bloqueado. Ábrelo en Ajustes para tomar fotos o leer QR."
                    else
                        "Sin permiso de cámara. Puedes elegir una imagen de la galería."
                )
            } else {
                try {
                    if (method == "video") lanzarVideoSistema() else lanzarCamaraSistema()
                } catch (e: Exception) {
                    Log.e("LactoRutaCampo", "Error al iniciar cámara tras permiso: ${e.message}", e)
                    finishCall(error = "No se pudo abrir la cámara. Prueba con una imagen.")
                }
            }
            return
        }
        if (code == 76) {
            if (results.any { it == PackageManager.PERMISSION_GRANTED }) {
                locate()
            } else {
                val bloqueado = esPermisoBloqueado(Manifest.permission.ACCESS_FINE_LOCATION) &&
                    esPermisoBloqueado(Manifest.permission.ACCESS_COARSE_LOCATION)
                finishCall(
                    code = if (bloqueado) "permiso_bloqueado" else "permiso_denegado",
                    error = if (bloqueado)
                        "Permiso de ubicación bloqueado. Ábrelo en Ajustes o toca el mapa para fijar tu finca."
                    else
                        "Sin permiso de ubicación. Toca el mapa para fijar tu lugar manualmente."
                )
            }
        }
    }

    private fun agendar() {
        try { finishCall(AvisoCampo.programar(this, avisoId, avisoHora)) } catch (_: Exception) { finishCall(false) }
    }

    private fun dictar() {
        try {
            val onDevice = Build.VERSION.SDK_INT >= 31 && SpeechRecognizer.isOnDeviceRecognitionAvailable(this)
            val recognizer = if (onDevice) {
                SpeechRecognizer.createOnDeviceSpeechRecognizer(this)
            } else {
                SpeechRecognizer.createSpeechRecognizer(this)
            }
            speech = recognizer
            recognizer.setRecognitionListener(object : RecognitionListener {
                override fun onReadyForSpeech(params: Bundle?) {}
                override fun onBeginningOfSpeech() {}
                override fun onRmsChanged(value: Float) {}
                override fun onBufferReceived(buffer: ByteArray?) {}
                override fun onEndOfSpeech() {}
                override fun onPartialResults(partial: Bundle?) {}
                override fun onEvent(type: Int, params: Bundle?) {}
                override fun onError(error: Int) {
                    if (speech !== recognizer) return
                    val (codigo, msg) = when (error) {
                        SpeechRecognizer.ERROR_NETWORK, SpeechRecognizer.ERROR_NETWORK_TIMEOUT ->
                            "dictado_red" to "El dictado a texto en Android 10 requiere internet o paquete de voz español de Google. También puedes grabar una nota de voz 100 % sin señal o escribir."
                        SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS ->
                            "permiso_bloqueado" to "Falta el permiso de micrófono. Ábrelo en Ajustes."
                        SpeechRecognizer.ERROR_NO_MATCH, SpeechRecognizer.ERROR_SPEECH_TIMEOUT ->
                            "sin_voz" to "No se detectó voz clara. Habla cerca del micrófono o escribe tu observación."
                        SpeechRecognizer.ERROR_AUDIO ->
                            "audio_ocupado" to "No se pudo leer el micrófono. Cierra otras apps de audio e intenta de nuevo."
                        SpeechRecognizer.ERROR_RECOGNIZER_BUSY ->
                            "ocupado" to "El servicio de voz está ocupado. Espera un momento e intenta de nuevo."
                        else ->
                            "dictado_error" to "El dictado a texto no respondió (código $error). En este teléfono requiere voz de Google / red; también puedes grabar una nota de voz local o escribir."
                    }
                    finishCall(code = codigo, error = msg)
                }

                override fun onResults(results: Bundle?) {
                    if (speech === recognizer) {
                        val texto = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)?.firstOrNull()
                        if (texto.isNullOrBlank()) {
                            finishCall(code = "sin_voz", error = "No se reconoció texto. Intenta de nuevo o escribe.")
                        } else {
                            finishCall(texto)
                        }
                    }
                }
            })
            val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
                .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                .putExtra(RecognizerIntent.EXTRA_LANGUAGE, "es-BO")
                .putExtra(RecognizerIntent.EXTRA_LANGUAGE_PREFERENCE, "es-BO")
                .putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
                .putExtra(RecognizerIntent.EXTRA_CALLING_PACKAGE, packageName)
            if (onDevice) {
                intent.putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, true)
            }
            recognizer.startListening(intent)
            mainHandler.postDelayed({
                if (speech === recognizer) {
                    finishCall(code = "sin_voz", error = "Tiempo de dictado agotado. Intenta de nuevo o escribe.")
                }
            }, 20000)
        } catch (e: Exception) {
            Log.e("LactoRutaVoz", "Error iniciando SpeechRecognizer: ${e.message}", e)
            finishCall(error = "No se pudo iniciar el dictado a texto. Puedes grabar una nota de voz local o escribir.")
        }
    }

    private fun formatearUbicacion(p: Location, fuente: String): String {
        val acc = if (p.hasAccuracy()) p.accuracy.toInt().coerceAtLeast(1) else 0
        val sufijo = if (acc > 0) " (±$acc m · $fuente)" else " ($fuente)"
        return "${p.latitude}, ${p.longitude}$sufijo"
    }

    private fun mejorUltimaConocida(manager: LocationManager, fine: Boolean): Location? {
        val proveedores = buildList {
            if (fine) add(LocationManager.GPS_PROVIDER)
            add(LocationManager.NETWORK_PROVIDER)
            add(LocationManager.PASSIVE_PROVIDER)
        }
        var mejor: Location? = null
        val ahora = System.currentTimeMillis()
        for (prov in proveedores) {
            val loc = runCatching { manager.getLastKnownLocation(prov) }.getOrNull() ?: continue
            val edadMs = ahora - loc.time
            if (edadMs > 24L * 60L * 60L * 1000L) continue
            if (mejor == null || loc.time > mejor.time || (kotlin.math.abs(loc.time - mejor.time) < 60_000L && loc.accuracy < mejor.accuracy)) {
                mejor = loc
            }
        }
        return mejor
    }

    private fun locate() {
        try {
            val manager = getSystemService(LOCATION_SERVICE) as LocationManager
            val fine = checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
            val gpsOn = fine && runCatching { manager.isProviderEnabled(LocationManager.GPS_PROVIDER) }.getOrDefault(false)
            val netOn = runCatching { manager.isProviderEnabled(LocationManager.NETWORK_PROVIDER) }.getOrDefault(false)

            if (!gpsOn && !netOn) {
                finishCall(
                    code = "ubicacion_apagada",
                    error = "La ubicación del teléfono está apagada. Actívala en Ajustes o toca el mapa para fijar tu lugar."
                )
                return
            }

            // 1) Si existe una lectura reciente (< 90 s y precisión <= 120 m), responder rápido.
            val ultima = mejorUltimaConocida(manager, fine)
            if (ultima != null) {
                val edadMs = System.currentTimeMillis() - ultima.time
                if (edadMs in 0..90_000L && (!ultima.hasAccuracy() || ultima.accuracy <= 120f)) {
                    val src = if (ultima.provider == LocationManager.GPS_PROVIDER) "GPS" else "Red"
                    finishCall(formatearUbicacion(ultima, src))
                    return
                }
            }

            // 2) Solicitar en paralelo GPS (si disponible) y Red (para interiores) con timeout de 12 s.
            val miToken = ++locToken
            var redRecibida: Location? = null
            var respuestasPendientes = (if (gpsOn) 1 else 0) + (if (netOn) 1 else 0)

            fun finalizarConFallback() {
                if (locToken != miToken || waiting == null) return
                val elegida = redRecibida ?: ultima
                if (elegida != null) {
                    val src = when {
                        elegida === redRecibida -> "Red"
                        elegida.provider == LocationManager.GPS_PROVIDER -> "Último GPS"
                        else -> "Última ubicación"
                    }
                    finishCall(formatearUbicacion(elegida, src))
                } else {
                    finishCall(
                        code = "sin_senal_gps",
                        error = "Sin señal satelital en interiores. Toca el mapa para fijar tu finca manualmente."
                    )
                }
            }

            mainHandler.postDelayed({
                if (locToken == miToken && waiting != null) {
                    finalizarConFallback()
                }
            }, 12_000L)

            if (gpsOn) {
                val gpsCancel = CancellationSignal()
                activeCancels.add(gpsCancel)
                LocationManagerCompat.getCurrentLocation(
                    manager, LocationManager.GPS_PROVIDER, gpsCancel, ContextCompat.getMainExecutor(this)
                ) { point ->
                    if (locToken != miToken || waiting == null) return@getCurrentLocation
                    if (point != null) {
                        finishCall(formatearUbicacion(point, "GPS"))
                    } else {
                        respuestasPendientes--
                        if (respuestasPendientes <= 0) finalizarConFallback()
                    }
                }
            }

            if (netOn) {
                val netCancel = CancellationSignal()
                activeCancels.add(netCancel)
                LocationManagerCompat.getCurrentLocation(
                    manager, LocationManager.NETWORK_PROVIDER, netCancel, ContextCompat.getMainExecutor(this)
                ) { point ->
                    if (locToken != miToken || waiting == null) return@getCurrentLocation
                    if (point != null) {
                        redRecibida = point
                        if (!gpsOn) {
                            finishCall(formatearUbicacion(point, "Red"))
                        } else {
                            // Dar 3.5 s extra al GPS por si logra mejor precisión; si no, entregar Red en interiores.
                            mainHandler.postDelayed({
                                if (locToken == miToken && waiting != null) {
                                    finishCall(formatearUbicacion(point, "Red"))
                                }
                            }, 3500L)
                        }
                    } else {
                        respuestasPendientes--
                        if (respuestasPendientes <= 0) finalizarConFallback()
                    }
                }
            }
        } catch (e: Exception) {
            Log.e("LactoRutaGps", "Error obteniendo ubicación: ${e.message}", e)
            finishCall(code = "sin_senal_gps", error = "Ubicación no disponible. Toca el mapa para fijar tu lugar.")
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == 807) {
            instrumentos?.documento(resultCode, data)
            return
        }
        if (requestCode != 75 || waiting == null) return
        procesarImagen(resultCode, data)
    }

    private fun procesarImagen(resultCode: Int, data: Intent?) {
        if (resultCode != RESULT_OK) return finishCall()
        val uri = photo?.let { Uri.fromFile(it) } ?: data?.data?.takeIf { it.scheme == "content" }
            ?: return finishCall(error = "La imagen no está disponible.")
        val task = method
        Thread {
            try {
                if (task == "video") {
                    val ruta = clipParaCompartir(uri)
                    runOnUiThread { finishCall(ruta) }
                    return@Thread
                }
                fun decode(options: BitmapFactory.Options) =
                    contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, options) }
                val opts = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                decode(opts)
                require(opts.outWidth > 0 && opts.outHeight > 0)
                while (maxOf(opts.outWidth, opts.outHeight) / opts.inSampleSize > 1900) opts.inSampleSize *= 2
                opts.inJustDecodeBounds = false
                val original = requireNotNull(decode(opts))
                val angle = runCatching {
                    contentResolver.openInputStream(uri)?.use {
                        when (ExifInterface(it).getAttributeInt(ExifInterface.TAG_ORIENTATION, 1)) {
                            6 -> 90; 3 -> 180; 8 -> 270; else -> 0
                        }
                    }
                }.getOrNull() ?: 0
                val bitmap = Bitmap.createBitmap(
                    original, 0, 0, original.width, original.height,
                    Matrix().apply { postRotate(angle.toFloat()) }, true
                )
                if (task == "foto") {
                    val bytes = ByteArrayOutputStream().apply { bitmap.compress(Bitmap.CompressFormat.JPEG, 83, this) }.toByteArray()
                    runOnUiThread { finishCall(bytes) }
                } else {
                    val input = InputImage.fromBitmap(bitmap, 0)
                    if (task == "ocr") {
                        val reader = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
                        reader.process(input).addOnCompleteListener {
                            reader.close()
                            if (it.isSuccessful && it.result.text.isNotBlank()) finishCall(it.result.text.take(4096))
                            else finishCall(error = "No se leyó el recibo. Prueba con más luz.")
                        }
                    } else {
                        val scanner = BarcodeScanning.getClient(
                            BarcodeScannerOptions.Builder().setBarcodeFormats(Barcode.FORMAT_QR_CODE).build()
                        )
                        scanner.process(input).addOnCompleteListener {
                            scanner.close()
                            val text = if (it.isSuccessful) it.result.firstOrNull { b -> !b.rawValue.isNullOrBlank() }?.rawValue else null
                            if (text.isNullOrBlank()) finishCall(error = "No se detectó un código QR claro. Enfoca bien o ingrésalo a mano.")
                            else finishCall(text)
                        }
                    }
                }
            } catch (e: Exception) {
                Log.e("LactoRutaImg", "Error procesando $task: ${e.message}", e)
                runOnUiThread {
                    finishCall(
                        error = if (task == "video") "Video incompatible o demasiado grande. Elige un MP4 más corto."
                        else "Usa una foto más clara o escribe el dato."
                    )
                }
            }
        }.start()
    }

    // Remultiplexar solo imagen y sonido. No se copian posición, nombre ni pistas de datos.
    private fun clipParaCompartir(uri: Uri): String {
        val input = android.media.MediaExtractor()
        val file = File.createTempFile("clip", ".mp4", cacheDir)
        try {
            input.setDataSource(this, uri, null)
            val out = android.media.MediaMuxer(file.path, android.media.MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
            try {
                val tracks = mutableMapOf<Int, Int>()
                var video = false
                for (i in 0 until input.trackCount) {
                    val format = input.getTrackFormat(i)
                    val mime = format.getString(android.media.MediaFormat.KEY_MIME)
                    if (mime == "video/avc" && !video) {
                        video = true
                        if (format.containsKey("rotation-degrees")) out.setOrientationHint(format.getInteger("rotation-degrees"))
                    } else if (mime != "audio/mp4a-latm") continue
                    input.selectTrack(i)
                    tracks[i] = out.addTrack(format)
                }
                require(video)
                out.start()
                val data = java.nio.ByteBuffer.allocateDirect(3 * 1024 * 1024)
                val info = android.media.MediaCodec.BufferInfo()
                var used = 0
                while (input.sampleTrackIndex >= 0 && input.sampleTime < segundosVideo * 1000000L) {
                    data.clear()
                    val n = input.readSampleData(data, 0)
                    if (n < 0) break
                    used += n
                    require(used <= maxVideo)
                    info.set(0, n, input.sampleTime, input.sampleFlags and android.media.MediaExtractor.SAMPLE_FLAG_SYNC)
                    out.writeSampleData(tracks.getValue(input.sampleTrackIndex), data, info)
                    if (!input.advance()) break
                }
                out.stop()
            } finally { out.release() }
            require(file.length() in 1L..maxVideo.toLong())
            return file.path
        } catch (e: Exception) {
            file.delete()
            throw e
        } finally { input.release() }
    }

    override fun onPause() {
        silenciar()
        instrumentos?.pausa()
        super.onPause()
    }

    override fun onDestroy() {
        silenciar()
        instrumentos?.cerrar()
        instrumentos = null
        finishCall()
        super.onDestroy()
    }
}
