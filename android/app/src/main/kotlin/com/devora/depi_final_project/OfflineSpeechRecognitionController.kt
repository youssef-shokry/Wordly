package com.devora.depi_final_project

import android.content.Context
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Build
import android.os.ParcelFileDescriptor
import com.google.mlkit.genai.common.DownloadStatus
import com.google.mlkit.genai.common.FeatureStatus
import com.google.mlkit.genai.common.audio.AudioSource
import com.google.mlkit.genai.speechrecognition.SpeechRecognition
import com.google.mlkit.genai.speechrecognition.SpeechRecognizer as MlKitSpeechRecognizer
import com.google.mlkit.genai.speechrecognition.SpeechRecognizerOptions
import com.google.mlkit.genai.speechrecognition.SpeechRecognizerResponse
import com.google.mlkit.genai.speechrecognition.speechRecognizerOptions
import com.google.mlkit.genai.speechrecognition.speechRecognizerRequest
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.collect
import kotlinx.coroutines.joinAll
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.util.Locale
import kotlin.math.sqrt

/** Streams one AudioRecord source to ML Kit and to the original-only WAV file. */
internal class OfflineSpeechRecognitionController(
    context: Context,
    private val sendEvent: (Map<String, Any?>) -> Unit,
) {
    private val appContext = context.applicationContext
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private val turnMutex = Mutex()
    private val selectedModes = mutableMapOf<String, Int>()
    private var sessionWriter: SessionWavWriter? = null
    private var activeTurn: ActiveTurn? = null

    suspend fun checkRecognition(localeTag: String): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return "unavailable"
        val locale = resolveLocale(localeTag)
        var downloadableMode: Int? = null
        for (mode in listOf(
            SpeechRecognizerOptions.Mode.MODE_ADVANCED,
            SpeechRecognizerOptions.Mode.MODE_BASIC,
        )) {
            val recognizer = createRecognizer(locale, mode)
            val status = try {
                recognizer.checkStatus()
            } catch (_: Exception) {
                FeatureStatus.UNAVAILABLE
            } finally {
                recognizer.close()
            }
            when (status) {
                FeatureStatus.AVAILABLE -> {
                    selectedModes[locale.toLanguageTag()] = mode
                    return "available"
                }
                FeatureStatus.DOWNLOADABLE -> {
                    if (downloadableMode == null) downloadableMode = mode
                }
            }
        }
        if (downloadableMode != null) {
            selectedModes[locale.toLanguageTag()] = downloadableMode
            return "downloadable"
        }
        return "unavailable"
    }

    suspend fun prepareRecognition(localeTag: String): Boolean {
        val currentStatus = checkRecognition(localeTag)
        if (currentStatus == "available") return true
        if (currentStatus != "downloadable") return false
        val locale = resolveLocale(localeTag)
        val mode = selectedModes[locale.toLanguageTag()] ?: return false
        val recognizer = createRecognizer(locale, mode)
        return try {
            var failed = false
            var totalBytes = 0L
            recognizer.download().collect { status ->
                when (status) {
                    is DownloadStatus.DownloadFailed -> {
                        failed = true
                        sendEvent(
                            mapOf(
                                "type" to "downloadError",
                                "message" to (status.e.message ?: "Speech model download failed."),
                            ),
                        )
                    }
                    is DownloadStatus.DownloadStarted -> {
                        totalBytes = status.bytesToDownload
                        sendEvent(
                            mapOf(
                                "type" to "downloadProgress",
                                "downloadedBytes" to 0L,
                                "totalBytes" to totalBytes,
                            ),
                        )
                    }
                    is DownloadStatus.DownloadProgress -> sendEvent(
                        mapOf(
                            "type" to "downloadProgress",
                            "downloadedBytes" to status.totalBytesDownloaded,
                            "totalBytes" to totalBytes,
                        ),
                    )
                    else -> Unit
                }
            }
            !failed && recognizer.checkStatus() == FeatureStatus.AVAILABLE
        } catch (_: Exception) {
            false
        } finally {
            recognizer.close()
        }
    }

    fun startSession(sessionId: String): String {
        check(sessionWriter == null) { "A conversation recording is already open." }
        val safeId = sessionId.replace(Regex("[^A-Za-z0-9_-]"), "_")
        val directory = File(appContext.filesDir, "wordly/conversations").apply {
            if (!exists() && !mkdirs()) {
                throw IOException("Could not create the conversation audio folder.")
            }
        }
        val file = File(directory, "${safeId}_original.wav")
        val writer = SessionWavWriter(file)
        sessionWriter = writer
        return writer.path
    }

    suspend fun startTurn(localeTag: String, useVosk: Boolean) = turnMutex.withLock {
        check(sessionWriter != null) { "Start the conversation before listening." }
        check(activeTurn == null) { "Speech recognition is already listening." }
        var recognizer: MlKitSpeechRecognizer? = null
        var audioSource: AudioSource? = null
        var writerDescriptor: ParcelFileDescriptor? = null
        if (!useVosk) {
            val locale = resolveLocale(localeTag)
            val mode = selectedModes[locale.toLanguageTag()]
                ?: throw IllegalStateException("Offline speech support was not prepared for $localeTag.")
            recognizer = createRecognizer(locale, mode)
            if (recognizer.checkStatus() != FeatureStatus.AVAILABLE) {
                recognizer.close()
                throw IllegalStateException("Offline speech support is no longer available for $localeTag.")
            }
            val pipe = ParcelFileDescriptor.createPipe()
            audioSource = AudioSource.fromPfd(pipe[0], AudioSource.Mode.STREAMING)
            writerDescriptor = pipe[1]
        }
        val recordBufferSize = AudioRecord.getMinBufferSize(
            SAMPLE_RATE,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
        )
        if (recordBufferSize <= 0) {
            audioSource?.close()
            writerDescriptor?.close()
            recognizer?.close()
            throw IllegalStateException("This device cannot start microphone capture.")
        }
        val audioRecord = AudioRecord(
            MediaRecorder.AudioSource.VOICE_RECOGNITION,
            SAMPLE_RATE,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
            maxOf(recordBufferSize, SAMPLE_RATE / 2),
        )
        if (audioRecord.state != AudioRecord.STATE_INITIALIZED) {
            audioRecord.release()
            audioSource?.close()
            writerDescriptor?.close()
            recognizer?.close()
            throw IllegalStateException("This device could not initialize microphone capture.")
        }

        val turn = ActiveTurn(
            useVosk = useVosk,
            recognizer = recognizer,
            audioSource = audioSource,
            writerDescriptor = writerDescriptor,
            audioRecord = audioRecord,
        )
        activeTurn = turn
        if (!useVosk) {
            val mlKitRecognizer = checkNotNull(recognizer)
            val source = checkNotNull(audioSource)
            val request = speechRecognizerRequest { this.audioSource = source }
            turn.recognitionJob = scope.launch {
                try {
                    mlKitRecognizer.startRecognition(request).collect { response ->
                    when (response) {
                        is SpeechRecognizerResponse.PartialTextResponse -> sendEvent(
                            mapOf(
                                "type" to "partial",
                                "text" to turn.currentText(response.text),
                            ),
                        )
                        is SpeechRecognizerResponse.FinalTextResponse -> {
                            turn.addFinalText(response.text)
                            sendEvent(
                                mapOf(
                                    "type" to "partial",
                                    "text" to turn.finalText(),
                                ),
                            )
                        }
                        is SpeechRecognizerResponse.AudioLevelResponse -> Unit
                        is SpeechRecognizerResponse.ErrorResponse -> {
                            turn.errorMessage = response.e.message
                            sendEvent(
                                mapOf(
                                    "type" to "error",
                                    "message" to (response.e.message ?: "Speech recognition failed."),
                                ),
                            )
                        }
                        is SpeechRecognizerResponse.CompletedResponse -> Unit
                    }
                    }
                } catch (cancelled: CancellationException) {
                    throw cancelled
                } catch (error: Exception) {
                    turn.errorMessage = error.message ?: "Speech recognition failed."
                    sendEvent(mapOf("type" to "error", "message" to turn.errorMessage))
                }
            }
        }

        withContext(Dispatchers.IO) {
            try {
                audioRecord.startRecording()
                check(audioRecord.recordingState == AudioRecord.RECORDSTATE_RECORDING) {
                    "The device did not start microphone capture."
                }
            } catch (error: Exception) {
                turn.recognitionJob?.cancel()
                activeTurn = null
                audioRecord.release()
                audioSource?.close()
                writerDescriptor?.close()
                recognizer?.close()
                throw error
            }
        }
        turn.isRecording = true
        turn.recordingJob = scope.launch(Dispatchers.IO) { recordAndForward(turn) }
    }

    suspend fun stopTurn(): String = turnMutex.withLock {
        val turn = activeTurn ?: return ""
        stopAudioCapture(turn)
        if (!turn.useVosk) {
            closePipeWriter(turn)
            val recognitionFinished = withTimeoutOrNull(RECOGNITION_FINISH_TIMEOUT_MS) {
                turn.recognitionJob?.join()
                true
            } == true
            if (!recognitionFinished) {
                turn.recognizer?.stopRecognition()
                turn.recognitionJob?.cancel()
                turn.recognitionJob?.join()
            }
        }
        closeTurn(turn)
        if (turn.errorMessage != null) throw IllegalStateException(turn.errorMessage)
        return turn.finalText()
    }

    suspend fun cancelTurn() = turnMutex.withLock {
        val turn = activeTurn ?: return@withLock
        cancelTurnInternal(turn)
    }

    suspend fun endSession(): String = turnMutex.withLock {
        activeTurn?.let { cancelTurnInternal(it) }
        val writer = sessionWriter ?: return@withLock ""
        sessionWriter = null
        withContext(Dispatchers.IO) { writer.finish() }
    }

    suspend fun dispose() {
        endSession()
        selectedModes.clear()
        scope.cancel()
    }

    private suspend fun cancelTurnInternal(turn: ActiveTurn) {
        turn.isRecording = false
        stopAudioCapture(turn)
        closePipeWriter(turn)
        turn.recognizer?.stopRecognition()
        turn.recordingJob?.cancel()
        turn.recognitionJob?.cancel()
        listOfNotNull(turn.recordingJob, turn.recognitionJob).joinAll()
        closeTurn(turn)
    }

    private suspend fun recordAndForward(turn: ActiveTurn) {
        val buffer = ByteArray(BUFFER_SIZE)
        var lastLevelEventAt = 0L
        try {
            val output = turn.writerDescriptor?.let { FileOutputStream(it.fileDescriptor) }
            turn.pipeOutput = output
            while (turn.isRecording) {
                val read = turn.audioRecord.read(buffer, 0, buffer.size)
                if (read <= 0) {
                    if (read < 0 && turn.isRecording) {
                        turn.errorMessage = "Microphone capture stopped unexpectedly."
                        sendEvent(mapOf("type" to "error", "message" to turn.errorMessage))
                    }
                    break
                }
                output?.write(buffer, 0, read)
                sessionWriter?.write(buffer, read)
                if (turn.useVosk) {
                    sendEvent(mapOf("type" to "audioChunk", "pcm" to buffer.copyOf(read)))
                }
                val now = System.currentTimeMillis()
                if (now - lastLevelEventAt >= AUDIO_LEVEL_EVENT_INTERVAL_MS) {
                    sendEvent(mapOf("type" to "audioLevel", "audioLevel" to audioLevel(buffer, read)))
                    lastLevelEventAt = now
                }
            }
            output?.flush()
        } catch (cancelled: CancellationException) {
            throw cancelled
        } catch (error: Exception) {
            turn.errorMessage = error.message ?: "Microphone capture failed."
            sendEvent(mapOf("type" to "error", "message" to turn.errorMessage))
        } finally {
            try {
                turn.pipeOutput?.close()
            } catch (_: IOException) {
                // The stop path may already have closed the pipe.
            }
        }
    }

    private fun audioLevel(buffer: ByteArray, length: Int): Double {
        if (length < 2) return 0.0
        var energy = 0.0
        var samples = 0
        var index = 0
        while (index + 1 < length) {
            val sample = ((buffer[index + 1].toInt() shl 8) or
                (buffer[index].toInt() and 0xff)).toShort().toInt()
            val normalized = sample / 32768.0
            energy += normalized * normalized
            samples++
            index += 2
        }
        return if (samples == 0) 0.0 else (sqrt(energy / samples) * 4.0).coerceIn(0.0, 1.0)
    }

    private suspend fun stopAudioCapture(turn: ActiveTurn) {
        turn.isRecording = false
        withContext(Dispatchers.IO) {
            try {
                if (turn.audioRecord.recordingState == AudioRecord.RECORDSTATE_RECORDING) {
                    turn.audioRecord.stop()
                }
            } catch (_: IllegalStateException) {
                // AudioRecord may already have stopped after a device error.
            }
        }
        turn.recordingJob?.join()
    }

    private fun closePipeWriter(turn: ActiveTurn) {
        try {
            turn.pipeOutput?.close()
        } catch (_: IOException) {
            // The recording job may already have closed its output stream.
        }
        try {
            turn.writerDescriptor?.close()
        } catch (_: IOException) {
            // The output stream may already have closed the descriptor.
        }
    }

    private suspend fun closeTurn(turn: ActiveTurn) {
        try {
            turn.audioSource?.close()
        } catch (_: Exception) {
            // Source close is best-effort after recognition collection ends.
        }
        try {
            turn.audioRecord.release()
        } catch (_: Exception) {
            // Capture has already stopped.
        }
        turn.recognizer?.close()
        if (activeTurn === turn) activeTurn = null
        sendEvent(mapOf("type" to "audioLevel", "audioLevel" to 0.0))
    }

    private fun createRecognizer(locale: Locale, mode: Int): MlKitSpeechRecognizer =
        SpeechRecognition.getClient(
            speechRecognizerOptions {
                this.locale = locale
                preferredMode = mode
            },
        )

    private fun resolveLocale(localeTag: String): Locale {
        val locale = Locale.forLanguageTag(localeTag)
        require(locale.language.isNotEmpty()) { "Invalid speech locale: $localeTag" }
        return locale
    }

    private class ActiveTurn(
        val useVosk: Boolean,
        val recognizer: MlKitSpeechRecognizer?,
        val audioSource: AudioSource?,
        val writerDescriptor: ParcelFileDescriptor?,
        val audioRecord: AudioRecord,
    ) {
        @Volatile var isRecording = false
        @Volatile var errorMessage: String? = null
        var pipeOutput: FileOutputStream? = null
        var recordingJob: Job? = null
        var recognitionJob: Job? = null
        private val finalSegments = mutableListOf<String>()

        fun addFinalText(text: String) {
            val value = text.trim()
            if (value.isNotEmpty()) finalSegments.add(value)
        }

        fun currentText(partial: String): String =
            (finalSegments + partial.trim()).filter(String::isNotEmpty).joinToString(" ")

        fun finalText(): String = finalSegments.joinToString(" ").trim()
    }

    companion object {
        private const val SAMPLE_RATE = 16_000
        private const val BUFFER_SIZE = 3_200
        private const val AUDIO_LEVEL_EVENT_INTERVAL_MS = 120L
        private const val RECOGNITION_FINISH_TIMEOUT_MS = 12_000L
    }
}
