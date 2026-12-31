import CoreText
import Foundation
import WurdaDesign
import WurdaDictionaryCore

enum OldNorseFonts {
    private static let lock = NSLock()
    private nonisolated(unsafe) static var didRegister = false

    static func registerIfNeeded() {
        lock.lock()
        defer { lock.unlock() }
        guard !didRegister else { return }
        didRegister = true

        WurdaFonts.registerAll()

        if let fontURL = Bundle.main.url(forResource: "BabelStoneRunicStaveless", withExtension: "ttf", subdirectory: "Fonts")
            ?? Bundle.main.url(forResource: "BabelStoneRunicStaveless", withExtension: "ttf") {
            CTFontManagerRegisterFontsForURL(fontURL as CFURL, .process, nil)
        }
    }
}

enum OldNorseConfig {
    static let current = AppConfig(
        appDisplayName: "Old Norse Dictionary",
        languageName: "Old Norse",
        languageCode: "non",
        secondaryLanguageCodes: ["gmq-ogt"],
        secondaryLanguageSectionTitles: ["gmq-ogt": "On Gotland (Old Gutnish)"],
        defaultPairingId: "non.younger-futhark.long-branch",
        scriptName: "Younger Futhark",
        orthographyNote: "Old Norse in Younger Futhark (long-branch, short-twig, and staveless) and medieval runes, measured from Rundata inscriptions.",
        customRunicFontByScriptId: ["younger-futhark.staveless": "BabelStoneRunicStaveless"],
        packsSubdirectory: "Packs",
        photosSubdirectory: "Photos",
        mapSubdirectory: "Map",
        lexiconPackPrefixes: ["wurda-lexicon-non-", "wurda-lexicon-gmq-ogt-"],
        inscriptionsPackPrefixes: [
            "wurda-inscriptions-viking-age-",
            "wurda-inscriptions-medieval-",
            "wurda-inscriptions-gotland-medieval-",
        ],
        wordIndexResourceName: "word-index",
        wordIndexExtension: "json",
        accent: .blue,
        iosTabs: [.words, .runes, .inscriptions, .saved, .more],
        macSidebarGroups: [
            MacSidebarGroupConfig(title: "Dictionary", items: [.words, .inscriptions, .wordOfTheDay]),
            MacSidebarGroupConfig(title: "Tools", items: [.runes, .verse]),
            MacSidebarGroupConfig(title: "Library", items: [.savedWords, .compare, .drafts]),
        ],
        showNameBuilder: false,
        alphabetConfig: .oldNorse,
        wordRowBadgeMode: .carvedOnly,
        showCarvedFilter: true,
        treatUnknownPOSAsAffixOnlyWithHyphen: true,
        inscriptionFilterChips: [
            AppConfig.InscriptionFilterChip(key: "viking-age", title: "Viking Age", corpusPrefix: "viking-age"),
            AppConfig.InscriptionFilterChip(key: "medieval", title: "Medieval", corpusPrefix: "medieval"),
            AppConfig.InscriptionFilterChip(key: "gotland-medieval", title: "Gotland", corpusPrefix: "gotland-medieval"),
        ],
        wordOfTheDayStrategy: .fixedList([
            AppConfig.FeaturedCarvedItem(entryId: "non/austr-1", signum: "Sö 148"),
            AppConfig.FeaturedCarvedItem(entryId: "non/barn-1", signum: "U 332"),
            AppConfig.FeaturedCarvedItem(entryId: "non/bjarga-1", signum: "Ög 99"),
            AppConfig.FeaturedCarvedItem(entryId: "non/bondi-1", signum: "Ög 192"),
            AppConfig.FeaturedCarvedItem(entryId: "non/brodir-1", signum: "Vr 2"),
            AppConfig.FeaturedCarvedItem(entryId: "non/bru-1", signum: "U 316"),
            AppConfig.FeaturedCarvedItem(entryId: "non/bryti-1", signum: "DR 40"),
            AppConfig.FeaturedCarvedItem(entryId: "non/daudr-1", signum: "Ög 184"),
            AppConfig.FeaturedCarvedItem(entryId: "non/dottir-1", signum: "U 314"),
            AppConfig.FeaturedCarvedItem(entryId: "non/drengr-1", signum: "DR 288"),
            AppConfig.FeaturedCarvedItem(entryId: "non/drottning-1", signum: "DR 26"),
            AppConfig.FeaturedCarvedItem(entryId: "non/drukna-1", signum: "U 455"),
            AppConfig.FeaturedCarvedItem(entryId: "non/fadir-1", signum: "Sö 240"),
            AppConfig.FeaturedCarvedItem(entryId: "non/fara-1", signum: "U 636"),
            AppConfig.FeaturedCarvedItem(entryId: "non/felagi-1", signum: "DR 262"),
            AppConfig.FeaturedCarvedItem(entryId: "non/gera-1", signum: "DR 238"),
            AppConfig.FeaturedCarvedItem(entryId: "non/godr-1", signum: "E 4"),
            AppConfig.FeaturedCarvedItem(entryId: "non/gull-1", signum: "Sö 163"),
            AppConfig.FeaturedCarvedItem(entryId: "non/haugr-1", signum: "U 135"),
            AppConfig.FeaturedCarvedItem(entryId: "non/hella-1", signum: "Ög 45"),
            AppConfig.FeaturedCarvedItem(entryId: "non/hjalpa-1", signum: "U 804"),
            AppConfig.FeaturedCarvedItem(entryId: "non/hoggva-1", signum: "DR 393"),
            AppConfig.FeaturedCarvedItem(entryId: "non/huskarl-1", signum: "U 335"),
            AppConfig.FeaturedCarvedItem(entryId: "non/kambr-1", signum: "E 4"),
            AppConfig.FeaturedCarvedItem(entryId: "non/kona-1", signum: "U 280"),
            AppConfig.FeaturedCarvedItem(entryId: "non/konungr-1", signum: "DR 41"),
            AppConfig.FeaturedCarvedItem(entryId: "non/kristr-1", signum: "DR 390"),
            AppConfig.FeaturedCarvedItem(entryId: "non/kross-1", signum: "IM MM132"),
            AppConfig.FeaturedCarvedItem(entryId: "non/kumbl-1", signum: "DR 17"),
            AppConfig.FeaturedCarvedItem(entryId: "non/kvikr-1", signum: "U 164"),
            AppConfig.FeaturedCarvedItem(entryId: "non/madr-1", signum: "N 244"),
            AppConfig.FeaturedCarvedItem(entryId: "non/magr-2", signum: "DR 69"),
            AppConfig.FeaturedCarvedItem(entryId: "non/mildr-1", signum: "DR 291"),
            AppConfig.FeaturedCarvedItem(entryId: "non/modir-1", signum: "N A53"),
            AppConfig.FeaturedCarvedItem(entryId: "non/njota-1", signum: "DR 211"),
            AppConfig.FeaturedCarvedItem(entryId: "non/ond-2", signum: "U 804"),
            AppConfig.FeaturedCarvedItem(entryId: "non/orrosta-1", signum: "Vg 40"),
            AppConfig.FeaturedCarvedItem(entryId: "non/reisa-1", signum: "Sö 123"),
            AppConfig.FeaturedCarvedItem(entryId: "non/rista-1", signum: "U 268"),
            AppConfig.FeaturedCarvedItem(entryId: "non/run-1", signum: "U 251"),
            AppConfig.FeaturedCarvedItem(entryId: "non/setja-1", signum: "Ög 38"),
            AppConfig.FeaturedCarvedItem(entryId: "non/skip-1", signum: "DR 335"),
            AppConfig.FeaturedCarvedItem(entryId: "non/sonr-1", signum: "U 244"),
            AppConfig.FeaturedCarvedItem(entryId: "non/steinn-1", signum: "Ög 38"),
            AppConfig.FeaturedCarvedItem(entryId: "non/systir-1", signum: "Vg 79"),
            AppConfig.FeaturedCarvedItem(entryId: "non/thegn-1", signum: "Vg 150"),
        ]),
        carvedInRunes: [
            AppConfig.FeaturedCarvedItem(entryId: "non/konungr-1", signum: "N 600"),
            AppConfig.FeaturedCarvedItem(entryId: "non/bru-1", signum: "U 316"),
            AppConfig.FeaturedCarvedItem(entryId: "non/kambr-1", signum: "E 4"),
            AppConfig.FeaturedCarvedItem(entryId: "non/steinn-1", signum: "Ög 38"),
            AppConfig.FeaturedCarvedItem(entryId: "non/kumbl-1", signum: "DR 17"),
            AppConfig.FeaturedCarvedItem(entryId: "non/skip-1", signum: "DR 335"),
        ],
        exampleSearches: [
            AppConfig.ExampleSearchItem(query: "wolf", label: "wolf", hint: "meaning"),
            AppConfig.ExampleSearchItem(query: "konungr", label: "konungr", hint: "headword"),
            AppConfig.ExampleSearchItem(query: "hond", label: "hǫnd", hint: "without accent"),
        ],
        runesWriteExample: "konungr",
        verseExample: "land",
        verseEasyToRhymeLemmas: ["fall", "land", "borg", "steinn", "dagr", "skip"],
        runeKeyboardRowOrder: nil,
        runeKeyboardOverrideKeys: [],
        savedDataFileName: "old-norse-saved-v1.json",
        syncStateFileName: "old-norse-saved-sync-v1.json",
        settingsKeyPrefix: "non.",
        inscriptionsCredit: "Based on the Scandinavian Runic-text Database, Uppsala University (ODbL)",
        licencesSubtitle: "Wiktionary (CC BY-SA 4.0), Zoëga (1910), Pipping (1905-1907), and Rundata (ODbL)",
        wiktionaryCreditShort: "Dictionary data: Wiktionary via kaikki.org (CC BY-SA 4.0) and Zoëga (1910).",
        wiktionaryCreditFull: "Dictionary data: English Wiktionary contributors via kaikki.org (wiktextract; Tatu Ylonen, LREC 2022) and Wurda contributors, licensed under CC BY-SA 4.0.",
        wiktionaryLicenseName: "CC BY-SA 4.0",
        inscriptionsLicenseName: "ODbL 1.0",
        additionalDictionaryCredits: [
            AppConfig.DictionaryCredit(
                title: "Zoëga (1910)",
                body: "Geir T. Zoëga, A Concise Dictionary of Old Icelandic (Oxford, 1910), public domain book; scans by Sean Crist for the Germanic Lexicon Project; digital text via Northvegr, Tim Stridmann and old-icelandic-zoega 1.2.5; no licence is stated for the digital text."
            ),
            AppConfig.DictionaryCredit(
                title: "Pipping (1905-1907)",
                body: "Hugo Pipping, Guta lag och Guta saga jämte ordbok (Copenhagen, 1905-1907), public domain; English meanings translated from Pipping's Swedish by Wurda contributors, CC BY-SA 4.0.",
                licenseName: "CC BY-SA 4.0",
                licenseURL: URL(string: "https://creativecommons.org/licenses/by-sa/4.0/")!
            ),
        ],
        photosCredit: AppConfig.PhotosCredit(
            summary: "All bundled photos, drawings, and list thumbnails are stored offline as AVIF inside this app on iPhone, iPad, and Mac (full pictures resized to at most 800 px, thumbnails 200 px square). No photos are loaded from a network. Each picture is in the public domain or under a Creative Commons licence, and its page lists the creator, licence, changes, and source.",
            collectionTitle: "Inscription photo collection (photos-2026.12.28-2)",
            collectionURL: URL(string: "https://github.com/andskur/wurda-inscriptions/releases/tag/photos-2026.12.28-2")!,
            sources: [
                AppConfig.PhotosCredit.SourceLink(name: "Swedish National Heritage Board (Riksantikvarieämbetet)", url: URL(string: "https://pub.raa.se/")!),
                AppConfig.PhotosCredit.SourceLink(name: "National Museum of Denmark (Nationalmuseet)", url: URL(string: "https://samlinger.natmus.dk/")!),
                AppConfig.PhotosCredit.SourceLink(name: "Swedish History Museum (Historiska museet)", url: URL(string: "https://samlingar.shm.se/")!),
                AppConfig.PhotosCredit.SourceLink(name: "Wikimedia Commons", url: URL(string: "https://commons.wikimedia.org/")!),
            ]
        ),
        appLicenseSummary: "Old Norse Dictionary, wurda-dictionary-ui, and wurda-design are released under the MIT License. wurda-swift is released under the Mozilla Public License 2.0 (MPL-2.0).",
        fontCredits: [
            AppConfig.FontCredit(name: "Wurda Runes", copyright: "Copyright (c) Wurda contributors (MIT License).", licenseName: "MIT License"),
            AppConfig.FontCredit(name: "Inter v4.1", copyright: "Copyright (c) 2016 The Inter Project Authors."),
            AppConfig.FontCredit(name: "Source Serif 4 (4.005R)", copyright: "Copyright 2014 - 2023 Adobe, with Reserved Font Name 'Source'."),
            AppConfig.FontCredit(name: "Noto Sans Runic v2.002", copyright: "Copyright 2022 The Noto Project Authors."),
            AppConfig.FontCredit(name: "Noto Sans Gothic v2.001", copyright: "Copyright 2022 The Noto Project Authors."),
            AppConfig.FontCredit(name: "BabelStone Runic Staveless v3.002", copyright: "Copyright (c) 2018, Andrew West (www.babelstone.co.uk), with Reserved Font Name BabelStone."),
        ],
        externalWebBaseURL: URL(string: "https://app.wurda.net")!,
        issueReportBaseURLString: "https://github.com/andskur/wurda-lexicon-data/issues/new",
        dataReleasesURL: URL(string: "https://github.com/andskur/wurda-lexicon-data/releases")!,
        wiktionaryLicenseURL: URL(string: "https://creativecommons.org/licenses/by-sa/4.0/")!,
        inscriptionsLicenseURL: URL(string: "https://opendatacommons.org/licenses/odbl/1-0/")!,
        inscriptionsSourceURL: URL(string: "https://www.nordiska.uu.se/forskn/samnord.htm")!,
        silOFLLicenseURL: URL(string: "https://scripts.sil.org/OFL")!,
        appSourceURL: URL(string: "https://github.com/andskur/OldNorseDictionary")!,
        wordPageSectionOrder: .etymologyBeforeDescendants,
        showExternalWebLinks: true,
        showTranslationCard: true,
        showNormalizedReadingCard: true,
        showWordVariantRunes: true,
        showGroupedMeaningsCard: true,
        showHeadwordVariantMatchNote: true,
        inscriptionsSourceLinkTitle: "Rundata source",
        labelsGuideMenuSubtitle: "Carved words, generated forms, and descendants",
        wordSearchPlaceholder: "English, Old Norse or a form",
        macWordsSearchPlaceholder: "Search words",
        inscriptionsSearchPlaceholder: "Search place, number or words",
        macInscriptionsSearchPlaceholder: "Search inscriptions",
        macWindowAutosaveName: "OldNorseDictionaryMainWindow",
        macPreferredInscriptionSignum: "DR 42",
        runesWriteHintText: "Type an Old Norse word. English is not turned into runes.",
        runesReadExample: "ᚴᚢᚾᚢᚴᛦ",
        showInscriptionCountryFilter: true,
        nameBuilderDefaultFirst: "",
        nameBuilderDefaultSecond: "",
        nameBuilderFallbackSignum: "",
        nameBuilderFallbackText: "",
        savedWordsPrivacyNotePhone: "Saved words stay on your iPhone and Apple Watch. There is no account.",
        savedWordsPrivacyNoteOther: "Saved words stay on this device. There is no account.",
        attestedLabelExplanation: "Dictionary headwords come from Wiktionary, Zoëga (1910), and Pipping (1905-1907). Words marked carved also appear in a runic inscription.",
        reconstructedLabelExplanation: "Generated table forms and draft inscriptions are built from rules and are always marked reconstructed.",
        generatedFormsExplanation: "Every generated table form and every draft inscription is always labelled reconstructed, even when its spelling happens to match a carved word.",
        showNameBuilderLabelsGuide: false
    )
}
