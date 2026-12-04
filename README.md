# Wordly

A Flutter translator app: translate typed text on-device, hold a two-speaker spoken conversation, and keep the translations you want to revisit. Built with ML Kit, a native Kotlin speech layer, Cubit state management, Hive local storage and Firebase Authentication. The translation feature follows a data / domain / presentation split.

> Package: `com.devora.depi_final_project` · Min SDK 26 · Compile SDK 37 · Dart `^3.13.2` · DEPI Final Graduation Project

---

## Features

### Accounts
- Email and password sign up, log in, password reset and log out through **Firebase Authentication** (`AuthService`).
- The app follows the Firebase session: a `StreamBuilder<User?>` in `MyApp` shows `MainShell` when signed in and `LoginScreen` when signed out.
- Form validation in one place (`AuthValidators`). A new password needs at least 6 characters, a number and a special symbol, with a live checklist (`PasswordRequirements`).
- Firebase error codes are mapped to readable messages (`AuthException`).

### Text translation
- On-device translation with **ML Kit Translation**; the language list is `TranslationLanguage.supported`.
- Source and target pickers with an animated swap button. Choosing the same language on both sides swaps the pair.
- Model check for the selected pair, with a download panel when a model is missing (`TranslationModelsCubit`, `MissingTranslationModelsPanel`).
- Input up to 5,000 characters, with paste, clear, character counter, listen and copy.
- Right-to-left rendering for Arabic, Persian, Hebrew and Urdu results.
- Spoken playback: on Android through ML Kit GenAI Text-to-Speech with Android `TextToSpeech` as fallback; on other platforms through `flutter_tts`.

### Live speech (conversation mode, Android)
- Two speakers take turns in English, Arabic, Spanish, German or French.
- Before the session starts, the app asks for the microphone, then prepares translation models, a speech recognizer for each language and an offline voice for each language.
- Speech recognition uses **ML Kit GenAI Speech Recognition** on Android 12+ where the device supports it, and **Vosk** models downloaded by the app when ML Kit reports no support.
- Turn flow: listen → finalize → translate → show original and translation cards → speak the translation → wait for the next speaker.
- A tap on the mic ends or starts a turn. Silence detection can also finalize a turn after about 1.9 s of quiet.
- A double tap, the back arrow or system back ends the session.
- Translations can be replayed while the session is waiting.
- One WAV file per session holds the original microphone audio only (16 kHz, mono, 16-bit). Synthesized speech is not recorded.
- Session metadata and turns are saved in Hive.

### Favourites
- Star a text translation to save it; star again to remove it.
- Saved entries are separated by Firebase account (`<uid>:<favoriteId>` keys).
- Search across source text, translation and language names; listen, copy, and remove with **Undo**.
- The drawer shows a live count of saved items.

### Profile and settings
- Edit display name, email and photo; only changed fields are saved.
- Changing email asks for the current password and sends a confirmation link to the new address.
- Profile photo from gallery or camera, stored on the device per account. Every avatar updates through a `ValueNotifier`.
- Default language pair, list of downloaded translation packs, and a **Wi-Fi only** switch for translation model downloads.

### Offline behaviour

| Needs internet | Works on-device after setup |
|---|---|
| Sign up, log in, password reset, email and name changes | Text translation |
| First download of translation models | Speech recognition (ML Kit or Vosk) |
| First download of speech models and ML Kit voices | Conversation playback with an installed Android voice |
| | Favourites, preferences, session recordings |

Fonts are loaded through `google_fonts`, which downloads and caches them at runtime.

---

## Architecture

```
presentation  →  domain  ←  data
(pages, Cubits)  (entities,   (data sources, repository
                 contracts,    implementations, platform
                 use cases)    services)
                                   │
                                   │ MethodChannel / EventChannel
                                   ▼
                           Android (Kotlin)
```

- **Layering**: `lib/features/translation/` is split into `data`, `domain` and `presentation`. Authentication, profile and shared widgets live outside it in `lib/services/`, `lib/screens/` and `lib/presentation/`.
- **State management**: Cubit (`flutter_bloc`). Four app-level Cubits (translation, models, preferences, favourites) are provided in `MyApp`; `ConversationCubit` is created per speech session.
- **Dependency injection**: manual. `TranslationFeatureDependencies` builds data sources, repositories and use cases once and creates Cubits on request.
- **Repository pattern**: the domain declares `abstract interface class` contracts; the data layer implements them.
- **Use cases**: one callable class per action (`TranslateText`, `AddFavorite`, …).
- **Singletons**: `AuthService.instance` and `ProfilePhotoService.instance`.
- **Navigation**: `Navigator` with `MaterialPageRoute`; a drawer over an `IndexedStack` for Translate / Favourites / Settings; a `TabBar` for Text / Live Speech.
- **Stale-result protection**: version counters (`_requestVersion`, `_turnVersion`, `_operation`) discard results from superseded requests.

### Approaches worth knowing

**One microphone, several consumers.** Android's `AudioRecord` is the only capture source. Each buffer goes to the session WAV file, and also either into a pipe read by ML Kit or, as `audioChunk` events, to Vosk in Dart.

**Recognizer fallback behind one interface.** `VoskFallbackSpeechRecognitionService` implements `SpeechRecognitionService`, so the Cubit does not need to know which engine is active.

**Explicit conversation phases.** `ConversationPhase`: `checkingOfflineSupport`, `preparingOfflineSupport`, `listening`, `finalizingTurn`, `translating`, `speakingTranslation`, `pausedReady`, `ending`, `ended`, `error`.

**Optimistic UI.** Favourites update immediately and roll back if the Hive write fails.

### Data flow: text translation
```
TextToTextScreen → TranslationCubit.translateText()
  → TranslateText (validates input and pair)
  → TranslationRepositoryImpl → MlKitTranslationDataSource
  → GoogleMlKitTranslationClient (opens a translator, translates, closes it)
  → TranslationState.success → TranslationResultCard
```

### Data flow: one conversation turn
```
mic tap / silence → ConversationCubit._finalizeTurn()
  → SpeechRecognitionService.stopListening()
  → TranslateText → ConversationTurn
  → ConversationRepository.saveTurn() (Hive)
  → SpeechSynthesisService.speakOffline() → pausedReady (next speaker)
```

### Platform channels

| Channel | Type | Methods / events |
|---|---|---|
| `wordly/conversation_audio` | Method | `requestMicrophonePermission`, `checkRecognition`, `prepareRecognition`, `startSession`, `startTurn`, `stopTurn`, `cancelTurn`, `endSession` |
| `wordly/conversation_audio/events` | Event | `partial`, `audioLevel`, `audioChunk`, `error`, `downloadProgress`, `downloadError` |
| `wordly/genai_tts` | Method | `speak`, `speakOffline`, `prepareOfflineVoice`, `stop` |

### Local storage

| Where | Content |
|---|---|
| Hive `translation_preferences` | Source, target, Wi-Fi only |
| Hive `translation_model_metadata` | Per-language status and timestamps |
| Hive `translation_favorites` | Favourites keyed by account |
| Hive `conversation_sessions` | Sessions and their turns (`session:<id>`) |
| App documents `profile_photos/<uid>/` | Profile photo |
| Android files `wordly/conversations/` | `<sessionId>_original.wav` |

---

## Tech Stack

| Category | Technology |
|---|---|
| Languages | Dart (Flutter ≥ 3.47), Kotlin 2.4.0 |
| Build | Gradle 9.4.1 (Kotlin DSL), Android Gradle Plugin 9.2.1, Java 17 |
| State | flutter_bloc 9.1.2 (Cubit) |
| Translation | google_mlkit_translation 1.0.3 |
| Speech recognition | ML Kit GenAI Speech Recognition 1.0.0-alpha2, vosk_flutter_service 0.1.3 |
| Speech synthesis | ML Kit GenAI TTS 1.0.0-alpha1, Android TextToSpeech, flutter_tts 4.2.5 |
| Authentication | firebase_core 5.2.0, firebase_auth 7.1.0, Google Services plugin 4.4.4 |
| Local storage | hive_ce 2.24.0, path_provider 2.1.6 |
| Media | image_picker 1.2.4 |
| UI | Material, google_fonts 6.3.3 (Inter, Plus Jakarta Sans), flutter_svg 2.5.1, cupertino_icons 1.0.9 |
| Linting | flutter_lints 6.0.0 |

---

## Project Structure

```
Wordly/
├── android/app/src/main/
│   ├── AndroidManifest.xml
│   └── kotlin/com/devora/depi_final_project/   # native speech layer
├── ios/                                        # iOS runner
├── assets/
│   ├── icons/                                  # SVG artwork
│   └── images/                                 # profile image (1x, 2x, 3x)
├── lib/
│   ├── main.dart                               # startup, providers, shell
│   ├── firebase_options.dart                   # generated Firebase config
│   ├── features/translation/
│   │   ├── data/
│   │   │   ├── datasources/                    # Hive and ML Kit access
│   │   │   ├── repositories/                   # contract implementations
│   │   │   └── services/                       # audio, TTS, Vosk
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   ├── repositories/                   # contracts
│   │   │   ├── services/                       # speech and session contracts
│   │   │   └── usecases/
│   │   ├── presentation/
│   │   │   ├── cubit/
│   │   │   ├── state/
│   │   │   ├── pages/
│   │   │   └── services/
│   │   └── translation_feature_dependencies.dart
│   ├── presentation/
│   │   ├── utils/                              # colors, styles, assets, validators
│   │   └── widgets/                            # reusable widgets by area
│   ├── screens/                                # auth, profile, favourites, settings, speech
│   └── services/                               # auth and profile photo
├── pubspec.yaml
└── analysis_options.yaml
```

---

## External Services

| Service | Used for |
|---|---|
| Firebase Authentication | Accounts |
| ML Kit | Translation models, speech recognition models, voices |
| `alphacephei.com/vosk/models/` | Vosk model downloads |

Vosk models by language:

| Language | Model |
|---|---|
| English | `vosk-model-small-en-us-0.15` |
| Arabic | `vosk-model-ar-mgb2-0.4` |
| Spanish | `vosk-model-small-es-0.42` |
| German | `vosk-model-small-de-0.15` |
| French | `vosk-model-small-fr-0.22` |

---

## Permissions

Declared for Android in `AndroidManifest.xml`:

- `INTERNET`: Firebase and model downloads
- `RECORD_AUDIO`: conversation mode, requested at session start
- `<queries>`: `android.speech.RecognitionService` and `PROCESS_TEXT`

Declared for iOS in `Info.plist`: photo library and camera usage descriptions.

---

## Code Reference: every file, what it does, and why

Organized inside out: domain, data, presentation, app shell, then native Android. Files are documented by purpose and main members, not line by line.

### `domain/`: rules and contracts

Paths are relative to `lib/features/translation/`.

| File | Purpose |
|---|---|
| `domain/entities/translation_language.dart` | A language (`code`, `name`, `nativeName`) plus the `supported` list, `fromCode()`, `recognitionLocale` (for example `en` → `en-US`) and `isRtl`. |
| `domain/entities/translation_model_status.dart` | Whether a model is downloaded, when it was checked and when it was downloaded. |
| `domain/entities/translation_preferences.dart` | Source, target and `wifiOnly`. Defaults: English → Arabic, Wi-Fi only. |
| `domain/entities/favorite_translation.dart` | A starred translation. `buildId()` derives a stable id from the pair and trimmed source text, so saving twice does not duplicate. |
| `domain/entities/conversation_session.dart` | One conversation: id, languages, start and end times, audio path; `copyWith()` and `toMap()`. |
| `domain/entities/conversation_turn.dart` | `ConversationSpeaker` (with `label` and `next`) and one turn: speaker, languages, original, translation, time, status. |
| `domain/entities/conversation_state.dart` | `ConversationPhase` and the immutable state behind the session screen: active speaker, interim text, audio level, messages, turns. |
| `domain/repositories/translation_repository.dart` | `translate()` contract. |
| `domain/repositories/translation_model_repository.dart` | `getStatuses()`, `getManagedStatuses()`, `download()`. |
| `domain/repositories/translation_preferences_repository.dart` | `getPreferences()`, `savePreferences()`. |
| `domain/repositories/favorites_repository.dart` | `getAll()`, `save()`, `remove()`. |
| `domain/services/conversation_services.dart` | Contracts for conversation mode: `SpeechRecognitionService`, `SessionAudioRecorder`, `SpeechSynthesisService`, `ConversationRepository`, plus `SpeechRecognitionEvent` and `OfflineRecognitionStatus`. Keeps the Cubit independent of platform code. |
| `domain/usecases/translation_use_cases.dart` | `TranslateText` (rejects empty text, identical or unsupported languages), model status and download use cases, preference use cases, and `TranslationFailure` for user-facing errors. |
| `domain/usecases/favorites_use_cases.dart` | `GetFavorites`, `AddFavorite`, `RemoveFavorite`. |

### `data/`: storage, ML Kit and platform services

| File | Purpose |
|---|---|
| `data/datasources/mlkit_translation_datasource.dart` | Wraps the ML Kit plugin behind `MlKitTranslationClient`, `MlKitTranslationModelManager` and `TranslationSession`, which allows injecting fakes. Validates codes and closes each translator after use. |
| `data/datasources/hive_translation_datasource.dart` | Reads and writes preferences and model metadata. Falls back to defaults for invalid data and queues writes so they persist in order. |
| `data/datasources/hive_favorites_datasource.dart` | Per-account favourites, newest first, skipping malformed entries. |
| `data/datasources/hive_conversation_data_source.dart` | Stores sessions and turns as maps, so no generated Hive adapters are needed. |
| `data/repositories/translation_repository_impl.dart` | Passes translation requests to the ML Kit data source. |
| `data/repositories/translation_model_repository_impl.dart` | Checks statuses, shares an in-flight download per language, downloads sequentially and records metadata. |
| `data/repositories/translation_preferences_repository_impl.dart` | Preferences contract over Hive. |
| `data/repositories/favorites_repository_impl.dart` | Favourites contract over Hive. |
| `data/repositories/hive_conversation_repository.dart` | Conversation contract over Hive. |
| `data/services/android_conversation_audio_service.dart` | Dart side of the conversation channels; turns native maps into `SpeechRecognitionEvent`s. Implements recognition and session recording. |
| `data/services/vosk_fallback_speech_recognition_service.dart` | Chooses ML Kit or Vosk per locale, downloads and loads Vosk models, feeds PCM chunks to the recognizer through a sequential queue and builds the transcript. |
| `data/services/android_offline_speech_synthesis_service.dart` | Offline voice preparation, playback and stop over `wordly/genai_tts`. |

### `presentation/` (feature): state and orchestration

| File | Purpose |
|---|---|
| `presentation/cubit/translation_cubit.dart` | Input, translate and clear; ignores stale results. |
| `presentation/cubit/translation_models_cubit.dart` | `check()` and `downloadMissing()` for the selected pair. |
| `presentation/cubit/translation_preferences_cubit.dart` | Loads and saves the pair and Wi-Fi rule without overwriting changes made during loading. |
| `presentation/cubit/favorites_cubit.dart` | `load()`, `reloadForAccount()`, `search()`, `toggle()`, `add()`, `remove()`. |
| `presentation/cubit/conversation_cubit.dart` | The conversation engine: `prepareAndStart()`, `onMicrophoneTap()`, `replayTranslation()`, `endSession()`, silence detection and error recovery. |
| `presentation/state/translation_state.dart` | `initial`, `translating`, `success`, `error`. |
| `presentation/state/translation_models_state.dart` | `initial`, `checking`, `missing`, `downloading`, `ready`, `error`. |
| `presentation/state/translation_preferences_state.dart` | Selected pair, Wi-Fi rule, error message. |
| `presentation/state/favorites_state.dart` | Items, query, loading; `visibleItems` applies the search. |
| `presentation/pages/text_to_text_screen.dart` | Connects the Cubits to `TextToTextView`; handles paste, speech and snack bars. |
| `presentation/services/translation_speech_service.dart` | Playback for the text and favourites screens, with locale fallbacks and a playing-state callback. |
| `translation_feature_dependencies.dart` | Composition root for the feature. |

### App entry, services and screens

Paths from here are relative to `lib/`.

| File | Purpose |
|---|---|
| `main.dart` | Initializes Firebase, the photo service and Hive boxes; provides Cubits; reloads favourites on account change; defines `MyApp` and `MainShell`. Shows a fallback message if local storage cannot start. |
| `firebase_options.dart` | FlutterFire-generated options for Android and iOS. |
| `services/auth_service.dart` | The only wrapper around `FirebaseAuth`: sign in/up/out, reset, re-authenticate, update name, email and password. |
| `services/profile_photo_service.dart` | Saves, loads and removes the per-account photo; new filenames avoid stale image cache. |
| `screens/splash_screen.dart` | Splash widget that waits 2 s, then fades to a screen supplied by a builder. |
| `screens/auth_screens/login_screen.dart` | Login form logic; opens sign up and reset screens. |
| `screens/auth_screens/sign_up_screen.dart` | Account creation form logic. |
| `screens/auth_screens/forgot_password_screen.dart` | Sends the reset email and returns `true` on success. |
| `screens/auth_screens/sign_in_screen.dart` | Placeholder file with no code. |
| `screens/edit_profile_screen.dart` | Name, email and photo editing with a password prompt for email changes. |
| `screens/favourites_screen.dart` | Search, list, listen, copy, remove and undo; empty states. |
| `screens/settings_screen.dart` | Account card, edit profile, log out and translation preferences. |
| `screens/translation_screens/translation_screens.dart` | `TranslationMainScreen`: the Text / Live Speech tabs. |
| `screens/translation_screens/speech_to_speech_screen.dart` | Conversation language selection and start button. |
| `screens/translation_screens/speech_to_speech_session_screen.dart` | Session timeline, live transcript, control panel and safe exit (`PopScope`). |

### Shared utilities

Paths from here are relative to `lib/presentation/`.

| File | Purpose |
|---|---|
| `utils/app_colors.dart` | Color palette. |
| `utils/app_styles.dart` | Central text styles built on Inter and Plus Jakarta Sans. |
| `utils/app_assets.dart` | Asset path constants. |
| `utils/auth_validators.dart` | Email, password and name rules shared by forms and checklist. |

### Reusable widgets

Paths are relative to `lib/presentation/widgets/`. Most are stateless and receive data and callbacks from their parent.

| File | Purpose |
|---|---|
| `app_bar_widgets/wordly_appbar_widget.dart` | App bar with logo and optional profile avatar. |
| `app_bar_widgets/wordly_logo.dart` | SVG logo. |
| `auth_widgets/auth_card.dart` | White card around auth forms. |
| `auth_widgets/auth_header.dart` | Large logo and optional title. |
| `auth_widgets/email_input_field.dart` | Labelled, validated email field. |
| `auth_widgets/name_input_field.dart` | Labelled full-name field. |
| `auth_widgets/password_input_field.dart` | Password field with show/hide. |
| `auth_widgets/password_requirements.dart` | Live password checklist. |
| `auth_widgets/login_form_card.dart` | Email, password and forgot link. |
| `auth_widgets/sign_up_form_card.dart` | Sign-up fields, checklist and button. |
| `auth_widgets/login_button.dart` | Login button. |
| `auth_widgets/sign_up_button.dart` | Sign-up button. |
| `auth_widgets/send_reset_email_button.dart` | Reset email button. |
| `auth_widgets/forgot_password_button.dart` | Forgot password link. |
| `auth_widgets/sign_up_prompt.dart` | Link from login to sign up. |
| `auth_widgets/log_in_prompt.dart` | Link from sign up to login. |
| `auth_widgets/reset_email_sent_snack_bar.dart` | Confirmation snack bar. |
| `custom_widgets/custom_button.dart` | Full-width rounded button. |
| `custom_widgets/custom_text_filed.dart` | Shared `TextFormField` styling and options. |
| `drawer_widgets/drawer.dart` | `WordlyDrawer`: profile, destinations, log out. |
| `drawer_widgets/custom_drawer_header_widget.dart` | Title and close button. |
| `drawer_widgets/drawer_item_widget.dart` | Selectable drawer row. |
| `drawer_widgets/profile_list_tile_widget.dart` | Avatar, name and email. |
| `drawer_widgets/count_badge.dart` | Favourite count. |
| `mockup_img_widget.dart` | Circular asset image. |
| `profile_widgets/profile_avatar.dart` | `ProfileAvatarView` (given file) and `ProfileAvatar` (current user, auto-updating). |
| `settings_widgets/settings_section_card.dart` | Titled settings card. |
| `settings_widgets/settings_group.dart` | Rows separated by dividers. |
| `settings_widgets/settings_tile.dart` | Icon, title, subtitle, trailing action. |
| `settings_widgets/offline_packs_tile.dart` | Downloaded packs, with loading and error text. |
| `settings_widgets/user_info_card.dart` | Account summary. |
| `settings_widgets/language_badge.dart` | Circular language code. |
| `settings_widgets/full_width_icon_outlined_button.dart` | Outlined action button. |
| `splash_widgets/splash_body_widget.dart` | Splash background. |
| `splash_widgets/splash_logo_widget.dart` | Splash logo image. |
| `translation/custom_tab_bar.dart` | Text / Live Speech tab bar. |
| `translation/text_to_text_view.dart` | Layout of the text translation screen. |
| `translation/text_translation_input_card.dart` | Editor and its actions. |
| `translation/translation_result_card.dart` | Result with listen, favourite and copy. |
| `translation/missing_translation_models_panel.dart` | Model download prompt. |
| `translation/ready_to_translate_state.dart` | Empty state. |
| `translation/translation_settings_section.dart` | Language defaults, packs and Wi-Fi switch. |
| `translation/favorite_translation_card.dart` | Saved entry; `formatSavedTime()` formats the date. |
| `translation/speaker_language_pair_selector.dart` | Responsive pair of language cards with swap. |
| `translation/speaker_language_card.dart` | Language menu card with animated change. |
| `translation/speaker_language_card_content.dart` | Wide and compact card contents. |
| `translation/language_swap_button.dart` | Rotating swap button. |
| `translation/start_bilingual_chat_card.dart` | Intro card sized to its measured text. |
| `translation/bilingual_chat_icon_widget.dart` | Scaled ear and chat artwork. |
| `translation/speech_start_control.dart` | Start microphone button. |
| `translation/speech_session_header.dart` | Back, logo and avatar. |
| `translation/speech_session_setup_card.dart` | Preparation progress or error. |
| `translation/speech_session_live_transcript_card.dart` | In-progress transcript. |
| `translation/speech_session_utterance_card.dart` | Original or translated turn card. |
| `translation/speech_session_waveform.dart` | Bar waveform. |
| `translation/speech_session_control_panel.dart` | Status, waveform and mic gestures. |

### Native Android (Kotlin)

Paths are relative to `android/app/src/main/kotlin/com/devora/depi_final_project/`.

| File | Purpose |
|---|---|
| `MainActivity.kt` | Registers both channel handlers, forwards permission results and disposes them. |
| `ConversationSpeechChannelHandler.kt` | Routes conversation calls to the controller, requests the microphone permission and posts events on the main thread. |
| `OfflineSpeechRecognitionController.kt` | Picks the ML Kit recognizer mode (advanced, then basic), downloads models, captures audio, streams it to ML Kit or Dart, computes RMS audio level and serializes turn operations with a `Mutex`. |
| `SessionWavWriter.kt` | Reserves a 44-byte header, appends PCM, then writes the final WAV header. |
| `SpeechChannelHandler.kt` | Validates TTS calls and ensures a replaced request is answered once. |
| `SpeechSynthesizerController.kt` | ML Kit GenAI synthesis with Android fallback, plus the offline-only path. |
| `AndroidTextToSpeech.kt` | Manages the Android engine, voice selection and suspendable playback. |
| `SpeechLocaleResolver.kt` | Maps language codes to speech locales with a language-only fallback. |

---

## Getting Started

### Prerequisites
- Flutter 3.47 or newer
- Android SDK 37 and JDK 17
- A Firebase project with Email/Password sign-in enabled

### Build & Run
```bash
git clone https://github.com/youssef-shokry/Wordly.git
cd Wordly
flutter pub get
flutter run
```
Use a physical Android device (API 26+) for conversation mode. Android 12+ is required for ML Kit speech recognition; older versions use Vosk. Install Android voice data for both conversation languages.

To use your own Firebase project:
```bash
flutterfire configure
```

---

## Credits
Made by Youssef Ahmed Ali, Marwan Osama, Mohamed Ahmed Shehata and Karim Mohsen.
