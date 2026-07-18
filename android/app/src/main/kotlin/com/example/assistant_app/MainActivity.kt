package com.example.assistant_app

import android.content.Intent
import android.os.Bundle
import android.speech.tts.TextToSpeech
import android.util.Log
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity: FlutterActivity(), TextToSpeech.OnInitListener {
    private val CHANNEL = "com.assistant_app/native"
    private var tts: TextToSpeech? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        tts = TextToSpeech(this, this)
    }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startListening" -> {
                    val lang = call.argument<String>("lang") ?: "en"
                    startListening(lang)
                    result.success(null)
                }
                "stopListening" -> {
                    stopListening()
                    result.success(null)
                }
                "speak" -> {
                    val text = call.argument<String>("text") ?: ""
                    val lang = call.argument<String>("lang") ?: "en"
                    speakText(text, lang)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun startListening(lang: String?) {
        Log.i("Assistant", "startListening called (lang=$lang)")
        val intent = Intent(this, ListeningService::class.java)
        intent.action = "START_LISTEN"
        intent.putExtra("lang", lang)
        startService(intent)
    }

    private fun stopListening() {
        Log.i("Assistant", "stopListening called")
        val intent = Intent(this, ListeningService::class.java)
        intent.action = "STOP_LISTEN"
        startService(intent)
    }

    private fun speakText(text: String, lang: String) {
        Log.i("Assistant", "speak: $text ($lang)")
        val locale = if (lang.startsWith("pl")) Locale("pl","PL") else Locale.ENGLISH
        tts?.language = locale
        tts?.speak(text, TextToSpeech.QUEUE_FLUSH, null, "assistant_tts")
    }

    override fun onInit(status: Int) {
        if (status == TextToSpeech.SUCCESS) {
            tts?.language = Locale.ENGLISH
        } else {
            Log.w("Assistant", "TTS init failed: $status")
        }
    }

    override fun onDestroy() {
        tts?.stop()
        tts?.shutdown()
        super.onDestroy()
    }
}
package com.example.assistant_app

import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity()
