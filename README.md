# Assistant App (prototype)

This is a Flutter-based prototype for a local voice assistant with a polished, phone-like full-screen UI intended to match the provided design.

Key points
- Target: Android APK (tested on Android 12, EMUI 14.2.0 — Huawei device)
- UI: Full-screen gradient, large time display, animated waveform, round microphone button
- Languages: Polish and English (UI switch)
- Native integration points are stubs (method channel): `com.assistant_app/native`

Next steps to make it fully functional
- Implement native Android service for STT (Vosk) and TTS (Android TTS) using the method channel
- Integrate a local LLM (llama.cpp/ggml) via JNI or a background Kotlin service for RAG and response generation
- Add permission handling, background execution and overlay presentation if required

Run (requires Flutter SDK):

```bash
cd assistant_app
flutter pub get
flutter run -d <device>
```

Android notes
- For Android build, ensure the Flutter Android project files are present (this scaffold includes basic Kotlin stubs). If you created the Flutter project with `flutter create`, copy the `lib/` files over.
- Permissions: the app requires `RECORD_AUDIO` and `FOREGROUND_SERVICE`. On Android 12 (EMUI 14.2.0) ensure microphone permission is granted at runtime.
- TTS: implemented via Android `TextToSpeech` in `MainActivity.kt`.
- STT: `ListeningService.kt` contains stubs. To enable offline STT, integrate Vosk (native) or other library and connect it to the service.

Build APK

```bash
cd assistant_app
flutter build apk --release
```

CI build (GitHub Actions)

I added a GitHub Actions workflow that builds the release APK and uploads it as an artifact. To use it:

- Commit and push the `assistant_app` folder to a GitHub repository (push to `main` or `master`).
- Open the repository Actions tab and run the `Build APK` workflow manually or wait for a push.
- After the workflow succeeds, download the artifact named `assistant_app-release.apk` from the workflow run.

