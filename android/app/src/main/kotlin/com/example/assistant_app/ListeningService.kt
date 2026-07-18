package com.example.assistant_app

import android.app.Service
import android.content.Intent
import android.os.Bundle
import android.os.IBinder
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import android.speech.tts.TextToSpeech
import android.util.Log
import java.util.Locale

class ListeningService : Service(), TextToSpeech.OnInitListener {

    private var running = false
    private var speechRecognizer: SpeechRecognizer? = null
    private var tts: TextToSpeech? = null
    private var currentLang: String = "en"

    override fun onBind(intent: Intent?): IBinder? {
        return null
    }

    override fun onCreate() {
        super.onCreate()
        tts = TextToSpeech(this, this)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val action = intent?.action
        val lang = intent?.getStringExtra("lang") ?: "en"
        currentLang = lang
        when(action) {
            "START_LISTEN" -> startListening(lang)
            "STOP_LISTEN" -> stopListening()
            else -> Log.i("AssistantService", "Unknown action: $action")
        }
        return START_STICKY
    }

    private fun startListening(lang: String?) {
        if (running) return
        running = true
        Log.i("AssistantService", "Listening started (SpeechRecognizer)")

        if (SpeechRecognizer.isRecognitionAvailable(this)) {
            speechRecognizer = SpeechRecognizer.createSpeechRecognizer(this)
            speechRecognizer?.setRecognitionListener(object : RecognitionListener {
                override fun onReadyForSpeech(params: Bundle?) { Log.d("AssistantService", "ready") }
                override fun onRmsChanged(rmsdB: Float) {}
                override fun onBufferReceived(buffer: ByteArray?) {}
                override fun onPartialResults(partialResults: Bundle?) {}
                override fun onEvent(eventType: Int, params: Bundle?) {}
                override fun onBeginningOfSpeech() { Log.d("AssistantService", "begin") }
                override fun onEndOfSpeech() { Log.d("AssistantService", "end") }
                override fun onError(error: Int) {
                    Log.w("AssistantService", "Speech error: $error")
                    running = false
                }

                override fun onResults(results: Bundle?) {
                    val matches = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                    val text = if (!matches.isNullOrEmpty()) matches[0] else ""
                    Log.i("AssistantService", "Recognized: $text")
                    if (text.isNotEmpty()) {
                        speakText(text)
                    }
                    running = false
                }
            })

            val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
            intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            val locale = if ((lang ?: "en").startsWith("pl")) Locale("pl","PL") else Locale.ENGLISH
            intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE, locale.toLanguageTag())
            intent.putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, false)
            speechRecognizer?.startListening(intent)
        } else {
            Log.w("AssistantService", "Speech recognition not available on device")
            running = false
        }
    }

    private fun stopListening() {
        if (!running) return
        speechRecognizer?.stopListening()
        speechRecognizer?.destroy()
        speechRecognizer = null
        running = false
        Log.i("AssistantService", "Listening stopped")
    }

    private fun speakText(text: String) {
        val locale = if (currentLang.startsWith("pl")) Locale("pl","PL") else Locale.ENGLISH
        tts?.language = locale
        tts?.speak(text, TextToSpeech.QUEUE_FLUSH, null, "assistant_service_tts")
    }

    override fun onInit(status: Int) {
        if (status == TextToSpeech.SUCCESS) {
            tts?.language = Locale.ENGLISH
        } else {
            Log.w("AssistantService", "TTS init failed: $status")
        }
    }

    override fun onDestroy() {
        speechRecognizer?.destroy()
        tts?.stop()
        tts?.shutdown()
        super.onDestroy()
    }
}
