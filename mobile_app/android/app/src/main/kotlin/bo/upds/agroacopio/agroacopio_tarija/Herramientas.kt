package bo.upds.agroacopio.agroacopio_tarija

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.*
import android.location.*
import android.media.MediaPlayer
import android.media.MediaRecorder
import android.net.Uri
import android.os.*
import android.provider.Settings
import android.util.Log
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.math.*

// Adaptador de hardware. El recorrido, su estado y la persistencia se gestionan en Dart.
@Suppress("DEPRECATION")
class Herramientas(private val a: Activity, engine: FlutterEngine) : SensorEventListener, LocationListener {
    private val sm = a.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private val lm = a.getSystemService(Context.LOCATION_SERVICE) as LocationManager
    private val accel = sm.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
    private val mag = sm.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
    private var g: FloatArray? = null
    private var norte: FloatArray? = null
    private var pos: Location? = null
    private var permisos: MethodChannel.Result? = null
    private var permisoPendiente: String? = null
    private var exportar: Pair<String, MethodChannel.Result>? = null
    private var grabador: MediaRecorder? = null
    private var grabacionInicioMs: Long = 0L
    private var reproductor: MediaPlayer? = null
    private var audio: File? = null
    private val canal = MethodChannel(engine.dartExecutor.binaryMessenger, "lactoruta/herramientas")
    private val camara = CamaraCampo(a, engine)
    private fun permiso(p: String) = ContextCompat.checkSelfPermission(a, p) == PackageManager.PERMISSION_GRANTED
    private fun sensor(tipo: Int) = sm.getDefaultSensor(tipo) != null
    private fun hay(nombre: String) = a.packageManager.hasSystemFeature(nombre)

    private fun permisoDeTipo(tipo: Any?): String = when (tipo) {
        "audio" -> Manifest.permission.RECORD_AUDIO
        "camara" -> Manifest.permission.CAMERA
        else -> Manifest.permission.ACCESS_FINE_LOCATION
    }

    private fun estadoPermiso(p: String): String {
        if (permiso(p)) return "concedido"
        val prefs = a.getSharedPreferences("lactoruta.permisos.v1", Context.MODE_PRIVATE)
        val yaPedido = prefs.getBoolean(p, false)
        return if (yaPedido && !ActivityCompat.shouldShowRequestPermissionRationale(a, p)) "bloqueado" else "denegado"
    }

    init {
        canal.setMethodCallHandler { call, r ->
            try {
                when (call.method) {
                    "capacidades" -> r.success(
                        mapOf(
                            "GPS" to hay(PackageManager.FEATURE_LOCATION_GPS),
                            "Acelerómetro" to (accel != null),
                            "Magnetómetro" to (mag != null),
                            "Giroscopio" to sensor(Sensor.TYPE_GYROSCOPE),
                            "Luz" to sensor(Sensor.TYPE_LIGHT),
                            "Barómetro" to sensor(Sensor.TYPE_PRESSURE),
                            "Cámara" to hay(PackageManager.FEATURE_CAMERA_ANY),
                            "Cámara trasera" to hay(PackageManager.FEATURE_CAMERA),
                            "Cámara frontal" to hay(PackageManager.FEATURE_CAMERA_FRONT),
                            "Flash" to hay(PackageManager.FEATURE_CAMERA_FLASH),
                            "Micrófono" to hay(PackageManager.FEATURE_MICROPHONE),
                            "Bluetooth" to hay(PackageManager.FEATURE_BLUETOOTH),
                            "NFC" to hay(PackageManager.FEATURE_NFC),
                            "Vibración" to (a.getSystemService(Context.VIBRATOR_SERVICE) as Vibrator).hasVibrator()
                        )
                    )
                    "permisoEstado" -> {
                        val p = permisoDeTipo(call.arguments)
                        r.success(estadoPermiso(p))
                    }
                    "abrirAjustes" -> {
                        a.startActivity(
                            Intent(
                                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                                Uri.fromParts("package", a.packageName, null)
                            ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        )
                        r.success(true)
                    }
                    "abrirUbicacion" -> {
                        a.startActivity(
                            Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS)
                                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        )
                        r.success(true)
                    }
                    "autorizar" -> {
                        val p = permisoDeTipo(call.arguments)
                        if (permiso(p)) r.success(true)
                        else if (permisos != null) r.success(false)
                        else {
                            permisos = r
                            permisoPendiente = p
                            val req = if (p == Manifest.permission.ACCESS_FINE_LOCATION) {
                                arrayOf(p, Manifest.permission.ACCESS_COARSE_LOCATION)
                            } else arrayOf(p)
                            val ed = a.getSharedPreferences("lactoruta.permisos.v1", Context.MODE_PRIVATE).edit()
                            for (item in req) ed.putBoolean(item, true)
                            ed.apply()
                            a.requestPermissions(req, 806)
                        }
                    }
                    "iniciar" -> {
                        val tieneFine = permiso(Manifest.permission.ACCESS_FINE_LOCATION)
                        val tieneCoarse = permiso(Manifest.permission.ACCESS_COARSE_LOCATION)
                        if (!tieneFine && !tieneCoarse) {
                            r.error("permiso_denegado", "Sin permiso de ubicación.", null)
                            return@setMethodCallHandler
                        }
                        val gpsOn = tieneFine && runCatching { lm.isProviderEnabled(LocationManager.GPS_PROVIDER) }.getOrDefault(false)
                        val netOn = runCatching { lm.isProviderEnabled(LocationManager.NETWORK_PROVIDER) }.getOrDefault(false)
                        if (!gpsOn && !netOn) {
                            r.error("ubicacion_apagada", "La ubicación del teléfono está apagada.", null)
                            return@setMethodCallHandler
                        }
                        pos = runCatching {
                            (if (gpsOn) lm.getLastKnownLocation(LocationManager.GPS_PROVIDER) else null)
                                ?: (if (netOn) lm.getLastKnownLocation(LocationManager.NETWORK_PROVIDER) else null)
                        }.getOrNull()
                        if (gpsOn) lm.requestLocationUpdates(LocationManager.GPS_PROVIDER, 2500L, 2f, this)
                        if (netOn) lm.requestLocationUpdates(LocationManager.NETWORK_PROVIDER, 3500L, 5f, this)
                        r.success(true)
                    }
                    "orientar" -> {
                        accel?.let { sm.registerListener(this, it, SensorManager.SENSOR_DELAY_NORMAL) }
                        mag?.let { sm.registerListener(this, it, SensorManager.SENSOR_DELAY_NORMAL) }
                        r.success(null)
                    }
                    "noOrientar" -> { sm.unregisterListener(this); g = null; norte = null; r.success(null) }
                    "detener" -> { detener(); r.success(null) }
                    "muestra" -> r.success(muestra())
                    "exportar" -> {
                        require(exportar == null)
                        val texto = call.arguments as String
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
                            .setType("application/geo+json").putExtra(Intent.EXTRA_TITLE, "recorrido.geojson")
                        a.startActivityForResult(intent, 807)
                        exportar = Pair(texto, r)
                    }
                    "grabar" -> {
                        if (!permiso(Manifest.permission.RECORD_AUDIO)) {
                            val code = if (estadoPermiso(Manifest.permission.RECORD_AUDIO) == "bloqueado") "permiso_bloqueado" else "permiso_denegado"
                            r.error(code, "Falta permiso de micrófono para grabar la nota de voz.", null)
                            return@setMethodCallHandler
                        }
                        require(a.cacheDir.usableSpace > 2097152L) { "Espacio insuficiente en caché." }
                        soltar()
                        val f = File.createTempFile("nota", ".m4a", a.cacheDir)
                        audio = f
                        val m = MediaRecorder()
                        grabador = m
                        m.setAudioSource(MediaRecorder.AudioSource.MIC)
                        m.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
                        m.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
                        m.setAudioEncodingBitRate(64000)
                        m.setAudioSamplingRate(44100)
                        m.setMaxDuration(47000)
                        m.setMaxFileSize(500000L)
                        m.setOutputFile(f.absolutePath)
                        m.prepare()
                        m.start()
                        grabacionInicioMs = SystemClock.elapsedRealtime()
                        r.success(null)
                    }
                    "terminar" -> {
                        val m = requireNotNull(grabador) { "No hay grabación activa." }
                        val duracion = SystemClock.elapsedRealtime() - grabacionInicioMs
                        if (duracion < 550L) {
                            soltar()
                            r.error("muy_corta", "Grabación demasiado corta. Habla al menos 1 segundo antes de detener.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            m.stop()
                        } catch (e: RuntimeException) {
                            Log.w("LactoRutaAudio", "MediaRecorder.stop falló: ${e.message}")
                            soltar()
                            r.error("audio_error", "No se pudo cerrar el audio. Intenta grabar un poco más largo.", null)
                            return@setMethodCallHandler
                        }
                        val f = requireNotNull(audio)
                        require(f.length() in 100L..500000L) { "Archivo de audio vacío o fuera de rango (${f.length()} B)." }
                        val bytes = f.readBytes()
                        soltar()
                        r.success(bytes)
                    }
                    "escuchar" -> {
                        soltar()
                        val b = call.arguments as ByteArray
                        require(b.size in 100..500000)
                        val f = File.createTempFile("nota", ".m4a", a.cacheDir)
                        audio = f
                        f.writeBytes(b)
                        val player = MediaPlayer()
                        reproductor = player
                        player.setDataSource(f.absolutePath)
                        player.setOnCompletionListener { if (reproductor === it) soltar() }
                        player.prepare()
                        player.start()
                        r.success(player.duration)
                    }
                    "silencio" -> { soltar(); r.success(null) }
                    "abrirCamara" -> {
                        if (!permiso(Manifest.permission.CAMERA)) {
                            val code = if (estadoPermiso(Manifest.permission.CAMERA) == "bloqueado") "permiso_bloqueado" else "permiso_denegado"
                            r.error(code, "Falta permiso de cámara.", null)
                            return@setMethodCallHandler
                        }
                        r.success(camara.abrir(call.arguments == true))
                    }
                    "abrirEscanerQr" -> {
                        if (!permiso(Manifest.permission.CAMERA)) {
                            val code = if (estadoPermiso(Manifest.permission.CAMERA) == "bloqueado") "permiso_bloqueado" else "permiso_denegado"
                            r.error(code, "Falta permiso de cámara para escanear QR.", null)
                            return@setMethodCallHandler
                        }
                        r.success(
                            camara.abrir(frontal = false, escanearQr = true) { valor ->
                                canal.invokeMethod("qrDetectado", valor)
                            }
                        )
                    }
                    "reanudarQr" -> { camara.reanudarQr(); r.success(null) }
                    "flash" -> { camara.flash(call.arguments == true, linterna = false); r.success(null) }
                    "linterna" -> { camara.flash(call.arguments == true, linterna = true); r.success(null) }
                    "disparar" -> camara.foto(r)
                    "cerrarCamara" -> { camara.cerrar(); r.success(null) }
                    else -> r.notImplemented()
                }
            } catch (e: Exception) {
                Log.e("LactoRutaHerr", "Error en ${call.method}: ${e.message}", e)
                if (call.method == "autorizar") {
                    permisos = null
                    permisoPendiente = null
                }
                if (call.method in listOf("grabar", "terminar", "escuchar")) soltar()
                if (call.method in listOf("abrirCamara", "abrirEscanerQr", "disparar")) camara.cerrar()
                r.error("no_disponible", "Revisa el permiso, el espacio libre y la disponibilidad del dispositivo.", null)
            }
        }
    }

    fun concedido(permissions: Array<out String>, resultados: IntArray) {
        val ok = resultados.any { it == PackageManager.PERMISSION_GRANTED }
        permisos?.success(ok)
        permisos = null
        permisoPendiente = null
    }

    fun documento(result: Int, data: Intent?) {
        val (texto, r) = exportar ?: return
        exportar = null
        val uri = data?.data
        if (result != Activity.RESULT_OK || uri == null) {
            r.success(false)
            return
        }
        Thread {
            val ok = try {
                requireNotNull(a.contentResolver.openOutputStream(uri)).bufferedWriter().use { it.write(texto) }
                true
            } catch (_: Exception) { false }
            a.runOnUiThread { r.success(ok) }
        }.start()
    }

    private fun muestra(): Map<String, Any> {
        val d = mutableMapOf<String, Any>()
        val bat = (a.getSystemService(Context.BATTERY_SERVICE) as BatteryManager).getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
        if (bat in 0..100) d["bateria"] = bat
        val v = g
        val n = norte
        if (v != null) {
            d["angulo"] = Math.toDegrees(atan2(hypot(v[0], v[1]).toDouble(), abs(v[2]).toDouble()))
            val rot = FloatArray(9)
            if (n != null && SensorManager.getRotationMatrix(rot, null, v, n)) {
                d["orientacion"] = (Math.toDegrees(SensorManager.getOrientation(rot, FloatArray(3))[0].toDouble()) + 360) % 360
            }
        }
        pos?.let { p ->
            if (SystemClock.elapsedRealtimeNanos() - p.elapsedRealtimeNanos < 20_000_000_000L) {
                d["lat"] = p.latitude
                d["lon"] = p.longitude
                d["hora"] = p.time
                if (p.hasAccuracy()) d["precision"] = p.accuracy.toDouble()
                if (p.hasAltitude()) d["altitud"] = p.altitude
                if (p.hasSpeed()) d["velocidad"] = p.speed * 3.6
                if (p.hasBearing() && p.hasSpeed() && p.speed > 0.8) d["rumbo"] = p.bearing.toDouble()
            }
        }
        return d
    }

    override fun onLocationChanged(p: Location) {
        val actual = pos
        if (actual == null || p.provider == LocationManager.GPS_PROVIDER || actual.provider != LocationManager.GPS_PROVIDER || p.accuracy <= actual.accuracy) {
            pos = p
        }
    }

    override fun onProviderDisabled(p: String) {
        if (pos?.provider == p) pos = null
    }

    override fun onProviderEnabled(p: String) {}
    override fun onStatusChanged(p: String, status: Int, extras: Bundle?) {}

    override fun onSensorChanged(e: SensorEvent) {
        when (e.sensor.type) {
            Sensor.TYPE_ACCELEROMETER -> g = e.values.clone()
            Sensor.TYPE_MAGNETIC_FIELD -> norte = if (e.accuracy == SensorManager.SENSOR_STATUS_UNRELIABLE) null else e.values.clone()
        }
    }

    override fun onAccuracyChanged(s: Sensor, v: Int) {}

    private fun detener() {
        sm.unregisterListener(this)
        try { lm.removeUpdates(this) } catch (_: SecurityException) {}
        pos = null; g = null; norte = null
    }

    private fun soltar() {
        runCatching { grabador?.release() }
        grabador = null
        runCatching { reproductor?.release() }
        reproductor = null
        audio?.delete()
        audio = null
    }

    fun pausa() {
        detener()
        soltar()
        camara.cerrar()
    }

    fun cerrar() {
        pausa()
        permisos?.success(false)
        permisos = null
        permisoPendiente = null
        exportar?.second?.success(false)
        exportar = null
        canal.setMethodCallHandler(null)
    }
}
