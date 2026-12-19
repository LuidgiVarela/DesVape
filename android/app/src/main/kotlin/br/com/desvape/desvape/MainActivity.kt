package br.com.desvape.desvape

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.FlutterInjector
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.SoundPool
import android.provider.Settings
import android.content.Intent
import android.net.Uri
import android.os.Build

class MainActivity : FlutterActivity() {
    private var pool: SoundPool? = null
    private val sounds = mutableMapOf<String, Int>()
    private val loaded = mutableSetOf<Int>()
    private var stream = 0
    private var resumed = false
    private var mascotAnimating = false
    private var previousRefreshRate: Float? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "desvape/mascot_display")
            .setMethodCallHandler { call, result ->
                val active = call.arguments as? Boolean
                if (call.method != "prefer60Hz" || active == null) {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                mascotAnimating = active
                applyMascotRefreshRate()
                result.success(null)
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "desvape/app_settings")
            .setMethodCallHandler { call, result ->
                if (call.method == "timeZone") { result.success(java.util.TimeZone.getDefault().id); return@setMethodCallHandler }
                if (call.method != "openSettings") { result.notImplemented(); return@setMethodCallHandler }
                try {
                    startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName")))
                    result.success(null)
                } catch (_: Exception) { result.error("unavailable", null, null) }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "desvape/mascot_sound")
            .setMethodCallHandler { call, result ->
                if (call.method != "play") { result.notImplemented(); return@setMethodCallHandler }
                val id = sounds[call.arguments as? String]
                val manager = getSystemService(AUDIO_SERVICE) as AudioManager
                if (resumed && id != null && loaded.contains(id) &&
                    manager.ringerMode == AudioManager.RINGER_MODE_NORMAL &&
                    manager.getStreamVolume(AudioManager.STREAM_SYSTEM) > 0 &&
                    Settings.System.getInt(contentResolver, Settings.System.SOUND_EFFECTS_ENABLED, 1) != 0) {
                    pool?.stop(stream)
                    stream = pool?.play(id, .6f, .6f, 1, 0, 1f) ?: 0
                }
                result.success(null)
            }
    }

    override fun onFlutterUiDisplayed() {
        super.onFlutterUiDisplayed()
        window.decorView.post {
            if (!isDestroyed && pool == null) prepareMascotSounds()
        }
    }

    private fun prepareMascotSounds() {
        val audio = SoundPool.Builder().setMaxStreams(1).setAudioAttributes(
            AudioAttributes.Builder().setLegacyStreamType(AudioManager.STREAM_SYSTEM).build()
        ).build()
        pool = audio
        audio.setOnLoadCompleteListener { _, id, status -> if (status == 0) loaded.add(id) }
        val loader = FlutterInjector.instance().flutterLoader()
        for (name in listOf("happy1", "happy2", "curious", "calm", "attention", "celebrate")) {
            try {
                assets.openFd(loader.getLookupKeyForAsset("assets/mascot3d/sounds/$name.wav")).use {
                    sounds[name] = audio.load(it, 1)
                }
            } catch (_: Exception) { /* Optional feedback never blocks the app. */ }
        }
    }
    private fun applyMascotRefreshRate() {
        // API 34+ resolves a rate preference independently of the display mode.
        if (Build.VERSION.SDK_INT < 34) return
        val attributes = window.attributes
        if (resumed && mascotAnimating) {
            if (previousRefreshRate != null) return
            previousRefreshRate = attributes.preferredRefreshRate
            attributes.preferredRefreshRate = 60f
        } else {
            attributes.preferredRefreshRate = previousRefreshRate ?: return
            previousRefreshRate = null
        }
        window.attributes = attributes
    }

    override fun onResume() {
        super.onResume()
        resumed = true
        applyMascotRefreshRate()
    }
    override fun onPause() {
        resumed = false
        applyMascotRefreshRate()
        pool?.stop(stream)
        super.onPause()
    }
    override fun onDestroy() { pool?.release(); pool = null; super.onDestroy() }
}
