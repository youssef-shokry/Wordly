package com.devora.depi_final_project

import java.util.Locale

/** Maps translation language codes to locales supported by the speech engines. */
internal object SpeechLocaleResolver {
    /** Resolves a language code to the preferred locale for speech playback. */
    fun resolve(languageCode: String): Locale = when (languageCode.lowercase(Locale.ROOT)) {
        "ar" -> Locale.forLanguageTag("ar-XA")
        "en" -> Locale.US
        "da" -> Locale.forLanguageTag("da-DK")
        "de" -> Locale.GERMANY
        "es" -> Locale.forLanguageTag("es-ES")
        "fr" -> Locale.FRANCE
        "hi" -> Locale.forLanguageTag("hi-IN")
        "id" -> Locale.forLanguageTag("id-ID")
        "it" -> Locale.ITALY
        "ja" -> Locale.JAPAN
        "ko" -> Locale.KOREA
        "no" -> Locale.forLanguageTag("nb-NO")
        "nl" -> Locale.forLanguageTag("nl-NL")
        "pl" -> Locale.forLanguageTag("pl-PL")
        "pt" -> Locale.forLanguageTag("pt-BR")
        "ru" -> Locale.forLanguageTag("ru-RU")
        "sv" -> Locale.forLanguageTag("sv-SE")
        "tr" -> Locale.forLanguageTag("tr-TR")
        else -> Locale.forLanguageTag(languageCode)
    }

    /** Adds a language-only fallback when the exact locale is unavailable. */
    fun fallbackCandidates(locale: Locale): List<Locale> =
        listOf(locale, Locale.forLanguageTag(locale.language)).distinct()
}
