package bo.upds.agroacopio.agroacopio_tarija

import android.app.Activity
import android.hardware.Camera
import android.graphics.*
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.view.TextureRegistry
import java.io.ByteArrayOutputStream

/** Vista previa de la cámara para Texture de Flutter. No escribe imágenes en la galería. */
@Suppress("DEPRECATION")
class CamaraCampo(private val activity: Activity, private val engine: FlutterEngine) {
    private var actual: Camera?=null
    private var superficie: TextureRegistry.SurfaceTextureEntry?=null
    private var pendiente: MethodChannel.Result?=null
    private var rotacion=0
    fun abrir(frontal:Boolean):Map<String,Any>{
        cerrar()
        val info=Camera.CameraInfo()
        val lado=if(frontal)Camera.CameraInfo.CAMERA_FACING_FRONT else Camera.CameraInfo.CAMERA_FACING_BACK
        val id=(0 until Camera.getNumberOfCameras()).first{
            Camera.getCameraInfo(it,info); info.facing==lado
        }
        val c=Camera.open(id)
        actual=c
        val p=c.parameters
        val size=p.supportedPreviewSizes.filter{it.width<=1280}.maxByOrNull{it.width}?:p.previewSize
        p.setPreviewSize(size.width,size.height)
        val foto=p.supportedPictureSizes.filter{it.width<=2048}.maxByOrNull{it.width}?:p.supportedPictureSizes.minBy{it.width}
        p.setPictureSize(foto.width,foto.height)
        if(p.supportedFocusModes?.contains(Camera.Parameters.FOCUS_MODE_CONTINUOUS_PICTURE)==true)
            p.focusMode=Camera.Parameters.FOCUS_MODE_CONTINUOUS_PICTURE
        val grados=activity.windowManager.defaultDisplay.rotation*90
        rotacion=if(frontal)(info.orientation+grados)%360 else (info.orientation-grados+360)%360
        c.setDisplayOrientation(if(frontal)(360-rotacion)%360 else rotacion)
        p.setRotation(0)
        p.removeGpsData()
        c.parameters=p
        val tx=engine.renderer.createSurfaceTexture()
        superficie=tx
        tx.surfaceTexture().setDefaultBufferSize(size.width,size.height)
        c.setPreviewTexture(tx.surfaceTexture())
        c.startPreview()
        return mapOf("id" to tx.id(),"flash" to (p.supportedFlashModes?.contains("on")==true),
          "proporcion" to if(rotacion%180==0)size.width.toDouble()/size.height else size.height.toDouble()/size.width)
    }
    fun flash(on:Boolean){
        val c=requireNotNull(actual)
        c.parameters=c.parameters.apply {flashMode=if(on)"on" else "off"}
    }
    fun foto(r:MethodChannel.Result){
        val c=requireNotNull(actual)
        require(pendiente==null && activity.cacheDir.usableSpace>3000000L)
        val angulo=rotacion
        pendiente=r
        c.takePicture(null,null,Camera.PictureCallback {bytes,_ ->
            Thread{
                val nuevo=runCatching{
                    val o=BitmapFactory.Options().apply{inJustDecodeBounds=true}
                    BitmapFactory.decodeByteArray(bytes,0,bytes.size,o)
                    o.inJustDecodeBounds=false
                    while(maxOf(o.outWidth,o.outHeight)/o.inSampleSize>2000)o.inSampleSize*=2
                    val raw=BitmapFactory.decodeByteArray(bytes,0,bytes.size,o)
                    val bmp=Bitmap.createBitmap(raw,0,0,raw.width,raw.height,Matrix().apply{postRotate(angulo.toFloat())},true)
                    val data=ByteArrayOutputStream()
                    require(bmp.compress(Bitmap.CompressFormat.JPEG,85,data))
                    bmp.recycle()
                    if(raw!==bmp)raw.recycle()
                    data.toByteArray()
                }.getOrNull()
                activity.runOnUiThread {if(pendiente===r){pendiente=null;r.success(nuevo);cerrar()}}
            }.start()
        })
    }
    fun cerrar(){
        pendiente?.success(null);pendiente=null
        runCatching{actual?.stopPreview()}
        actual?.release();actual=null
        superficie?.release();superficie=null
    }
}