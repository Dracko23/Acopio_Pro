package bo.upds.agroacopio.agroacopio_tarija

import android.app.*
import android.content.*
import android.os.Build
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import androidx.core.app.NotificationCompat
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

internal object SesionLocal {
    const val alias = "lactoruta.sesion.v1"
    private fun key(): SecretKey {
        val store = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        return store.getKey(alias,null) as? SecretKey ?: KeyGenerator.getInstance("AES","AndroidKeyStore").apply {
            init(KeyGenParameterSpec.Builder(alias,KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM).setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE).build())
        }.generateKey()
    }
    fun aplicar(context: Context,method:String,value:String?):String? {
        val prefs=context.getSharedPreferences(alias,Context.MODE_PRIVATE)
        val cipher=Cipher.getInstance("AES/GCM/NoPadding")
        when(method){
            "olvidar" -> check(prefs.edit().clear().commit())
            "recordar" -> {
                cipher.init(Cipher.ENCRYPT_MODE,key())
                val raw=cipher.iv+cipher.doFinal(requireNotNull(value).toByteArray())
                check(prefs.edit().putString("datos",Base64.encodeToString(raw,Base64.NO_WRAP)).commit())
            }
            "recuperar" -> {
                val raw=Base64.decode(prefs.getString("datos",null)?:return null,Base64.NO_WRAP)
                cipher.init(Cipher.DECRYPT_MODE,key(),GCMParameterSpec(128,raw,0,12))
                return String(cipher.doFinal(raw,12,raw.size-12),Charsets.UTF_8)
            }
        }
        return null
    }
}

class AvisoCampo: BroadcastReceiver(){
    companion object {
        const val channel="agenda"
        fun programar(c:Context,id:String,hora:Long):Boolean{
            val service=c.getSystemService(AlarmManager::class.java)
            val n=c.getSystemService(NotificationManager::class.java)
            val intent=Intent(c,AvisoCampo::class.java).setAction(id)
            val p=PendingIntent.getBroadcast(c,0,intent,PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            service.cancel(p)
            n.cancel(id.hashCode())
            if(hora==0L)return true
            if(!n.areNotificationsEnabled()||hora<=System.currentTimeMillis())return false
            if(Build.VERSION.SDK_INT>=26){
                n.createNotificationChannel(NotificationChannel(channel,"Agenda de campo",NotificationManager.IMPORTANCE_DEFAULT))
                if(n.getNotificationChannel(channel)?.importance==NotificationManager.IMPORTANCE_NONE)return false
            }
            service.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP,hora,p)
            return true
        }
    }
    override fun onReceive(context:Context,intent:Intent){
        val n=context.getSystemService(NotificationManager::class.java)
        if(!n.areNotificationsEnabled())return
        val open=PendingIntent.getActivity(context,0,Intent(context,MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        val msg=NotificationCompat.Builder(context,channel)
            .setSmallIcon(android.R.drawable.ic_dialog_info).setContentTitle("Agenda de LactoRuta")
            .setContentText("Tienes una actividad prevista. Revisa tu agenda.")
            .setContentIntent(open).setAutoCancel(true).build()
        try{n.notify(intent.action.hashCode(),msg)}catch(_:SecurityException){return}
    }
}