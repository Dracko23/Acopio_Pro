package bo.upds.agroacopio.agroacopio_tarija

import android.app.Activity
import android.graphics.*
import android.hardware.Camera
import android.os.SystemClock
import android.util.Log
import com.google.mlkit.vision.barcode.BarcodeScanner
import com.google.mlkit.vision.barcode.BarcodeScannerOptions
import com.google.mlkit.vision.barcode.BarcodeScanning
import com.google.mlkit.vision.barcode.common.Barcode
import com.google.mlkit.vision.common.InputImage
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.view.TextureRegistry
import java.io.ByteArrayOutputStream
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Vista previa de la cámara para Texture de Flutter con captura segura y
 * escaneo QR en tiempo real mediante ML Kit (compatible con Android 10 / armeabi-v7a).
 * No escribe imágenes en la galería.
 */
@Suppress("DEPRECATION")
class CamaraCampo(private val activity: Activity, private val engine: FlutterEngine) {
    private var actual: Camera? = null
    private var superficie: TextureRegistry.SurfaceTextureEntry? = null
    private var pendiente: MethodChannel.Result? = null
    private var rotacion = 0
    private var previewWidth = 640
    private var previewHeight = 480
    private var flashSoportado = false
    private var linternaSoportada = false
    private var qrScanner: BarcodeScanner? = null
    private val procesandoFrame = AtomicBoolean(false)
    private val qrEntregado = AtomicBoolean(false)
    private var ultimoAnalisisMs = 0L

    fun abrir(
        frontal: Boolean,
        escanearQr: Boolean = false,
        onQrDetectado: ((String) -> Unit)? = null
    ): Map<String, Any> {
        cerrar()
        val total = Camera.getNumberOfCameras()
        require(total > 0) { "No hay cámaras disponibles en este dispositivo." }
        val info = Camera.CameraInfo()
        val lado = if (frontal) Camera.CameraInfo.CAMERA_FACING_FRONT else Camera.CameraInfo.CAMERA_FACING_BACK
        var id = -1
        for (i in 0 until total) {
            Camera.getCameraInfo(i, info)
            if (info.facing == lado) {
                id = i
                break
            }
        }
        if (id < 0) {
            id = 0
            Camera.getCameraInfo(0, info)
        }
        val esFrontal = info.facing == Camera.CameraInfo.CAMERA_FACING_FRONT

        val c = Camera.open(id)
        actual = c
        val p = c.parameters

        val size = p.supportedPreviewSizes
            ?.filter { it.width in 640..1280 && it.height >= 480 }
            ?.minByOrNull { kotlin.math.abs(it.width - 960) }
            ?: p.supportedPreviewSizes?.filter { it.width <= 1280 }?.maxByOrNull { it.width }
            ?: p.previewSize
        previewWidth = size.width
        previewHeight = size.height
        runCatching {
            p.setPreviewSize(size.width, size.height)
            c.parameters = p
        }.onFailure { Log.w("LactoRutaCam", "setPreviewSize fallback: ${it.message}") }

        runCatching {
            val p2 = c.parameters
            val foto = p2.supportedPictureSizes
                ?.filter { it.width <= 2048 }
                ?.maxByOrNull { it.width }
                ?: p2.supportedPictureSizes?.minByOrNull { it.width }
            if (foto != null) {
                p2.setPictureSize(foto.width, foto.height)
                p2.setRotation(0)
                runCatching { p2.removeGpsData() }
                c.parameters = p2
            }
        }.onFailure { Log.w("LactoRutaCam", "setPictureSize fallback: ${it.message}") }

        runCatching {
            val p3 = c.parameters
            val modos = p3.supportedFocusModes.orEmpty()
            val enfoque = when {
                escanearQr && modos.contains(Camera.Parameters.FOCUS_MODE_CONTINUOUS_VIDEO) ->
                    Camera.Parameters.FOCUS_MODE_CONTINUOUS_VIDEO
                modos.contains(Camera.Parameters.FOCUS_MODE_CONTINUOUS_PICTURE) ->
                    Camera.Parameters.FOCUS_MODE_CONTINUOUS_PICTURE
                modos.contains(Camera.Parameters.FOCUS_MODE_AUTO) ->
                    Camera.Parameters.FOCUS_MODE_AUTO
                else -> null
            }
            if (enfoque != null) {
                p3.focusMode = enfoque
                c.parameters = p3
            }
        }.onFailure { Log.w("LactoRutaCam", "focusMode fallback: ${it.message}") }

        val flashModes = runCatching { c.parameters.supportedFlashModes.orEmpty() }.getOrDefault(emptyList())
        linternaSoportada = !esFrontal && flashModes.contains(Camera.Parameters.FLASH_MODE_TORCH)
        flashSoportado = !esFrontal && (linternaSoportada || flashModes.contains(Camera.Parameters.FLASH_MODE_ON))

        val grados = activity.windowManager.defaultDisplay.rotation * 90
        rotacion = if (esFrontal) (info.orientation + grados) % 360 else (info.orientation - grados + 360) % 360
        val displayOrient = if (esFrontal) (360 - rotacion) % 360 else rotacion
        c.setDisplayOrientation(displayOrient)

        val actualSize = runCatching { c.parameters.previewSize }.getOrNull() ?: size
        previewWidth = actualSize.width
        previewHeight = actualSize.height

        val tx = engine.renderer.createSurfaceTexture()
        superficie = tx
        tx.surfaceTexture().setDefaultBufferSize(previewWidth, previewHeight)
        c.setPreviewTexture(tx.surfaceTexture())

        if (escanearQr && onQrDetectado != null) {
            qrEntregado.set(false)
            procesandoFrame.set(false)
            ultimoAnalisisMs = 0L
            val scanner = BarcodeScanning.getClient(
                BarcodeScannerOptions.Builder()
                    .setBarcodeFormats(Barcode.FORMAT_QR_CODE)
                    .build()
            )
            qrScanner = scanner
            val rotacionAnalisis = rotacion
            val w = previewWidth
            val h = previewHeight
            c.setPreviewCallback { data, _ ->
                if (data == null || qrEntregado.get()) return@setPreviewCallback
                val ahora = SystemClock.elapsedRealtime()
                if (ahora - ultimoAnalisisMs < 280L) return@setPreviewCallback
                if (!procesandoFrame.compareAndSet(false, true)) return@setPreviewCallback
                ultimoAnalisisMs = ahora
                val copia = data.copyOf()
                try {
                    val img = InputImage.fromByteArray(copia, w, h, rotacionAnalisis, InputImage.IMAGE_FORMAT_NV21)
                    scanner.process(img)
                        .addOnSuccessListener { codes ->
                            val raw = codes.firstOrNull { !it.rawValue.isNullOrBlank() }?.rawValue?.trim()
                            if (raw != null && qrEntregado.compareAndSet(false, true)) {
                                activity.runOnUiThread { onQrDetectado(raw) }
                            }
                        }
                        .addOnCompleteListener {
                            procesandoFrame.set(false)
                        }
                } catch (_: Exception) {
                    procesandoFrame.set(false)
                }
            }
        }

        c.startPreview()
        val proporcion = if (rotacion % 180 == 0) {
            previewWidth.toDouble() / previewHeight
        } else {
            previewHeight.toDouble() / previewWidth
        }
        return mapOf(
            "id" to tx.id(),
            "flash" to flashSoportado,
            "linterna" to linternaSoportada,
            "proporcion" to proporcion
        )
    }

    fun flash(on: Boolean, linterna: Boolean = false) {
        val c = actual ?: return
        val p = c.parameters
        val modos = p.supportedFlashModes.orEmpty()
        val objetivo = if (!on) {
            Camera.Parameters.FLASH_MODE_OFF
        } else if (linterna && modos.contains(Camera.Parameters.FLASH_MODE_TORCH)) {
            Camera.Parameters.FLASH_MODE_TORCH
        } else if (modos.contains(Camera.Parameters.FLASH_MODE_ON)) {
            Camera.Parameters.FLASH_MODE_ON
        } else if (modos.contains(Camera.Parameters.FLASH_MODE_TORCH)) {
            Camera.Parameters.FLASH_MODE_TORCH
        } else {
            return
        }
        p.flashMode = objetivo
        c.parameters = p
    }

    fun reanudarQr() {
        qrEntregado.set(false)
    }

    fun foto(r: MethodChannel.Result) {
        val c = requireNotNull(actual) { "Cámara no inicializada." }
        require(pendiente == null && activity.cacheDir.usableSpace > 3000000L)
        val angulo = rotacion
        pendiente = r
        runCatching { c.setPreviewCallback(null) }
        c.takePicture(null, null, Camera.PictureCallback { bytes, _ ->
            Thread {
                val nuevo = runCatching {
                    val o = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                    BitmapFactory.decodeByteArray(bytes, 0, bytes.size, o)
                    o.inJustDecodeBounds = false
                    while (maxOf(o.outWidth, o.outHeight) / o.inSampleSize > 2000) o.inSampleSize *= 2
                    val raw = BitmapFactory.decodeByteArray(bytes, 0, bytes.size, o)
                    val bmp = Bitmap.createBitmap(
                        raw, 0, 0, raw.width, raw.height,
                        Matrix().apply { postRotate(angulo.toFloat()) }, true
                    )
                    val data = ByteArrayOutputStream()
                    require(bmp.compress(Bitmap.CompressFormat.JPEG, 85, data))
                    bmp.recycle()
                    if (raw !== bmp) raw.recycle()
                    data.toByteArray()
                }.onFailure { Log.e("LactoRutaCam", "Error procesando foto: ${it.message}") }.getOrNull()
                activity.runOnUiThread {
                    if (pendiente === r) {
                        pendiente = null
                        r.success(nuevo)
                        cerrar()
                    }
                }
            }.start()
        })
    }

    fun cerrar() {
        qrEntregado.set(true)
        pendiente?.success(null)
        pendiente = null
        runCatching { actual?.setPreviewCallback(null) }
        runCatching {
            actual?.let { c ->
                val p = c.parameters
                if (p.supportedFlashModes?.contains(Camera.Parameters.FLASH_MODE_OFF) == true) {
                    p.flashMode = Camera.Parameters.FLASH_MODE_OFF
                    c.parameters = p
                }
            }
        }
        runCatching { actual?.stopPreview() }
        runCatching { actual?.release() }
        actual = null
        runCatching { qrScanner?.close() }
        qrScanner = null
        runCatching { superficie?.release() }
        superficie = null
    }
}
