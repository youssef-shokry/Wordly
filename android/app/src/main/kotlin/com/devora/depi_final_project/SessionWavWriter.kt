package com.devora.depi_final_project

import java.io.File
import java.io.RandomAccessFile

/** Writes 16 kHz mono PCM into one finalized WAV file for a conversation. */
internal class SessionWavWriter(file: File) {
    private val randomAccessFile = RandomAccessFile(file, "rw")
    private var dataLength = 0L
    private var closed = false

    val path: String = file.absolutePath

    init {
        randomAccessFile.setLength(0)
        randomAccessFile.write(ByteArray(HEADER_LENGTH))
    }

    @Synchronized
    fun write(bytes: ByteArray, length: Int) {
        check(!closed) { "The conversation audio file is already closed." }
        if (length <= 0) return
        randomAccessFile.seek(HEADER_LENGTH + dataLength)
        randomAccessFile.write(bytes, 0, length)
        dataLength += length
    }

    @Synchronized
    fun finish(): String {
        if (!closed) {
            randomAccessFile.seek(0)
            writeHeader(dataLength)
            randomAccessFile.fd.sync()
            randomAccessFile.close()
            closed = true
        }
        return path
    }

    private fun writeHeader(pcmLength: Long) {
        randomAccessFile.writeBytes("RIFF")
        writeIntLittleEndian((pcmLength + 36).toInt())
        randomAccessFile.writeBytes("WAVE")
        randomAccessFile.writeBytes("fmt ")
        writeIntLittleEndian(16)
        writeShortLittleEndian(1)
        writeShortLittleEndian(CHANNEL_COUNT)
        writeIntLittleEndian(SAMPLE_RATE)
        writeIntLittleEndian(SAMPLE_RATE * CHANNEL_COUNT * BITS_PER_SAMPLE / 8)
        writeShortLittleEndian(CHANNEL_COUNT * BITS_PER_SAMPLE / 8)
        writeShortLittleEndian(BITS_PER_SAMPLE)
        randomAccessFile.writeBytes("data")
        writeIntLittleEndian(pcmLength.toInt())
    }

    private fun writeIntLittleEndian(value: Int) {
        randomAccessFile.write(value and 0xff)
        randomAccessFile.write((value shr 8) and 0xff)
        randomAccessFile.write((value shr 16) and 0xff)
        randomAccessFile.write((value shr 24) and 0xff)
    }

    private fun writeShortLittleEndian(value: Int) {
        randomAccessFile.write(value and 0xff)
        randomAccessFile.write((value shr 8) and 0xff)
    }

    companion object {
        private const val HEADER_LENGTH = 44
        private const val CHANNEL_COUNT = 1
        private const val SAMPLE_RATE = 16_000
        private const val BITS_PER_SAMPLE = 16
    }
}
