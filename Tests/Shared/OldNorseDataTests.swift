import Foundation
import Wurda
import WurdaDictionaryCore
import XCTest

final class OldNorseDataTests: XCTestCase {
    func testConfigExcludesNameBuilderAndUsesBlueAccentAndExactCredits() {
        let cfg = OldNorseConfig.current
        XCTAssertEqual(cfg.appDisplayName, "Old Norse Dictionary")
        XCTAssertEqual(cfg.languageCode, "non")
        XCTAssertEqual(cfg.secondaryLanguageCodes, ["gmq-ogt"])
        XCTAssertEqual(cfg.accent, .blue)
        XCTAssertFalse(cfg.showNameBuilder)
        XCTAssertTrue(cfg.showCarvedFilter)
        XCTAssertTrue(cfg.treatUnknownPOSAsAffixOnlyWithHyphen)
        XCTAssertTrue(cfg.showHeadwordVariantMatchNote)
        XCTAssertEqual(cfg.iosTabs, [.words, .runes, .inscriptions, .saved, .more])
        XCTAssertEqual(cfg.customRunicFontByScriptId["younger-futhark.staveless"], "BabelStoneRunicStaveless")
        XCTAssertEqual(cfg.carvedInRunes.count, 6)
        if case .fixedList(let items) = cfg.wordOfTheDayStrategy {
            XCTAssertEqual(items.count, 46)
        } else {
            XCTFail("Expected fixedList wordOfTheDayStrategy")
        }
        XCTAssertEqual(cfg.fontCredits.count, 6)
        XCTAssertEqual(cfg.additionalDictionaryCredits.count, 2)
    }

    func testPrivacyManifestIsBundledWithNoTracking() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let data = try Data(contentsOf: url)
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])
        XCTAssertEqual(plist["NSPrivacyTracking"] as? Bool, false)
        let collected = plist["NSPrivacyCollectedDataTypes"] as? [[String: Any]]
        XCTAssertEqual(collected?.count, 0)
    }

    func testRealPacksLoadAndVerifySearchesAndFeaturedLists() async throws {
        let service = try EngineService.loadFromBundle(config: OldNorseConfig.current)
        let bundle = await service.startupBundle()
        XCTAssertEqual(bundle.wordIndex.count, 30737)
        XCTAssertEqual(bundle.metadata.inscriptionCount, 6164)

        let byID = Dictionary(uniqueKeysWithValues: bundle.wordIndex.entries.map { ($0.id, $0) })
        let carvedCount = bundle.wordIndex.entries.filter(\.carved).count
        XCTAssertGreaterThan(carvedCount, 400)
        XCTAssertEqual(byID["non/konungr-1"]?.carved, true)

        for item in OldNorseConfig.current.carvedInRunes {
            XCTAssertNotNil(byID[item.entryId], "Missing carved featured entry \(item.entryId)")
        }
        if case .fixedList(let wotdItems) = OldNorseConfig.current.wordOfTheDayStrategy {
            for item in wotdItems {
                XCTAssertNotNil(byID[item.entryId], "Missing WOTD entry \(item.entryId)")
            }
        }

        // Required search assertions
        let king = try await service.search(SearchRequest(query: "king", language: "non", mode: .auto, limit: 5, typos: true))
        XCTAssertEqual(king.hits.first?.entryId, "non/konungr-1")

        let die = try await service.search(SearchRequest(query: "die", language: "non", mode: .auto, limit: 5, typos: true))
        XCTAssertEqual(die.hits.first?.entryId, "non/deyja-1")

        let sword = try await service.search(SearchRequest(query: "sword", language: "non", mode: .auto, limit: 5, typos: true))
        XCTAssertEqual(sword.hits.first?.entryId, "non/sverd-1")

        let obygd = try await service.search(SearchRequest(query: "óbyggð", language: "non", mode: .auto, limit: 5, typos: true))
        XCTAssertTrue(obygd.hits.contains { $0.lemma == "úbygð" })

        let loft = try await service.search(SearchRequest(query: "loft", language: "non", mode: .auto, limit: 5, typos: true))
        XCTAssertEqual(loft.hits.first?.lemma, "lopt")
        XCTAssertEqual(loft.hits.first?.matched.kind, .headwordVariant)
    }

    func testKonungrTableRegionalAndInscriptions() async throws {
        let service = try EngineService.loadFromBundle(config: OldNorseConfig.current)
        let entry = try await service.entry(EntryRequest(idOrLemma: "non/konungr-1", language: "non"))
        guard case .found(let detail) = entry else {
            return XCTFail("Expected found EntryDetail for non/konungr-1")
        }

        // Paradigm table with article (Definite=Def)
        let paradigm = try await service.paradigm("non/konungr-1")
        let tables = ParadigmGridBuilder.build(rows: paradigm.rows).tables
        XCTAssertFalse(tables.isEmpty)
        XCTAssertTrue(paradigm.rows.contains { $0.slot.contains("Definite=Def") || $0.slot.contains("Def") })

        // Regional Old Gutnish cunungr
        let regionalLemmas = (detail.regional ?? []).flatMap { $0.words.map(\.entry.lemma) }
        XCTAssertTrue(regionalLemmas.contains("cunungr"), "Expected Gutnish cunungr, got \(regionalLemmas)")

        // Inscriptions linked to konungr
        let atts = try await service.attestations("non/konungr-1")
        XCTAssertGreaterThan(atts.attestations.count, 0)
    }

    func testFullInscriptionRunesNotesAndReasons() async throws {
        let service = try EngineService.loadFromBundle(config: OldNorseConfig.current)
        let allIns = try await service.inscriptions().inscriptions
        XCTAssertEqual(allIns.count, 6164)

        let u19 = try await service.inscription("U 19")
        XCTAssertEqual(u19.runes, "᛬ ᚠᚱᛂᚤᛋᛏᛁᚾ ᛬ ᚱᛂᛁᛋᛏᛁ ᛬ ᛋᛏᛂᛁᚾ ᛬ ᚦᛂᚾᛋᛅ ᛬ ᛂᚠᛏᛁᛦ ᛬ ᚼᛅᚦᛋᚴᛅ ᛬ ᚠᛅᚦᚢᚱ ᛋᛁᚾ ᛬")
        XCTAssertFalse((u19.runesNote ?? "").isEmpty)

        let ir1 = try await service.inscription("IR 1")
        XCTAssertEqual(ir1.runes, "ᛏᚬᛘᚾᛅᛚ ᛋᛂᛚᛋᚼᚬᚠᚬᚦ ᛅ ᛋᚬᛂᚱᚦ ᚦᛂᛏᛅ")
        XCTAssertFalse((ir1.runesNote ?? "").isEmpty)

        let u11 = try await service.inscription("U 11")
        XCTAssertTrue((u11.runes ?? "").contains("ᛚᛁᛏᚢ ᛬ ᚱᛁᛋ… …- ᛬ ᚦᛅᚢᚾ ᛬ ᚼᛁᚬᚾ ᛬ ᛂᚠᛏᛁᛦ …ᚴ ᛬ ᛘᛂᚱᚴᛁ"))
        XCTAssertFalse((u11.runesNote ?? "").isEmpty)

        let dr42 = try await service.inscription("DR 42")
        XCTAssertFalse((dr42.runes ?? "").isEmpty)
        XCTAssertFalse((dr42.runesNote ?? "").isEmpty)

        let nb459 = try await service.inscription("N B459")
        XCTAssertNil(nb459.runes)
        XCTAssertEqual(nb459.runesReason, "contains_latin_letters")
        XCTAssertEqual(AppFormatting.formatNoRunesReason(nb459.runesReason), "Carved in Latin letters.")

        let noCertain = try XCTUnwrap(allIns.first { $0.runesReason == "no_certain_runes" })
        XCTAssertNil(noCertain.runes)
        XCTAssertEqual(AppFormatting.formatNoRunesReason(noCertain.runesReason), "No rune is read with certainty.")

        let hs14 = try await service.inscription("Hs 14")
        XCTAssertEqual(hs14.runeVariant, ["staveless"])
        XCTAssertEqual(
            OldNorseConfig.current.inscriptionRunicFontName(runeVariant: hs14.runeVariant),
            "BabelStoneRunicStaveless"
        )
    }

    func testUnknownPOSAffixRuleAndCorpusFilters() async throws {
        let cfg = OldNorseConfig.current
        XCTAssertEqual(
            AppFormatting.humanPOS("x", lemma: "-ligr", config: cfg),
            "affix"
        )
        XCTAssertEqual(
            AppFormatting.humanPOS("x", lemma: "heimr", config: cfg),
            ""
        )

        let service = try EngineService.loadFromBundle(config: cfg)
        let allIns = try await service.inscriptions().inscriptions
        let viking = InscriptionFilterHelper.filteredInscriptions(allIns, query: "", selectedChipKey: "viking-age", selectedCountry: nil, config: cfg)
        let medieval = InscriptionFilterHelper.filteredInscriptions(allIns, query: "", selectedChipKey: "medieval", selectedCountry: nil, config: cfg)
        let gotland = InscriptionFilterHelper.filteredInscriptions(allIns, query: "", selectedChipKey: "gotland-medieval", selectedCountry: nil, config: cfg)
        XCTAssertEqual(viking.count, 3400)
        XCTAssertEqual(medieval.count, 2462)
        XCTAssertEqual(gotland.count, 302)
    }

    #if !os(watchOS)
    func testBundledPhotosMatchCountsAndRequiredInscriptions() async throws {
        let store = InscriptionPhotoStore.loadFromBundle(
            subdirectory: OldNorseConfig.current.photosSubdirectory
        )
        let summary = try XCTUnwrap(store.summary)
        XCTAssertEqual(summary.photoCount, 2536)
        XCTAssertEqual(summary.inscriptionsWithPhotosCount, 2536)
        XCTAssertEqual(summary.linksOnlyCount, 3599)
        XCTAssertEqual(store.bundledPhotoIDs.count, 2536)
        XCTAssertEqual(store.thumbnailURLs.count, 2536)
        XCTAssertEqual(store.defaultThumbnailKinds.count, 6164)
        XCTAssertEqual(store.defaultThumbnailKind(for: "dr-1"), .stone)
        XCTAssertEqual(store.defaultThumbnailKind(for: "n-611"), .wood)
        XCTAssertEqual(store.defaultThumbnailKind(for: "g-388"), .metal)
        XCTAssertEqual(store.defaultThumbnailKind(for: "n-469"), .other)
        XCTAssertEqual(store.defaultThumbnailKind(for: "unknown-id"), .other)
        XCTAssertEqual(store.defaultThumbnailKinds.values.filter { $0 == .stone }.count, 2866)
        XCTAssertEqual(store.defaultThumbnailKinds.values.filter { $0 == .wood }.count, 1634)
        XCTAssertEqual(store.defaultThumbnailKinds.values.filter { $0 == .metal }.count, 454)
        XCTAssertEqual(store.defaultThumbnailKinds.values.filter { $0 == .other }.count, 1210)

        for id in ["dr-42", "u-316", "dr-104", "g-1", "gr-1"] {
            if case .photos(let list) = await store.content(for: id) {
                XCTAssertEqual(list.count, 1, "Expected 1 photo for \(id)")
                XCTAssertNotNil(store.thumbnailURL(for: id), "Expected thumbnail for \(id)")
                let caption = InscriptionPhotoCaptionBuilder.caption(for: list[0].photo)
                let links = caption.runs.compactMap(\.link)
                XCTAssertTrue(links.contains(list[0].photo.licenceURL))
                XCTAssertTrue(links.contains(list[0].photo.sourceURL))
            } else {
                XCTFail("Expected 1 photo for \(id)")
            }
        }

        if case .linkOnly(let og136) = await store.content(for: "og-136") {
            XCTAssertEqual(og136.label, "Swedish National Heritage Board")
            XCTAssertEqual(og136.reason, .noOpenPhoto)
            let notice = String(InscriptionPhotoCaptionBuilder.linkNotice(for: og136).characters)
            XCTAssertTrue(notice.contains("We have no openly licensed photo of this find."))
            XCTAssertTrue(notice.contains("See its pictures at Swedish National Heritage Board"))
        } else {
            XCTFail("Expected linkOnly for og-136")
        }

        for id in ["ol-7", "u-933", "u-938", "u-939", "u-940"] {
            XCTAssertFalse(store.bundledPhotoIDs.contains(id), "Remote-only \(id) must not be in bundledPhotoIDs")
            XCTAssertNil(store.thumbnailURL(for: id), "Remote-only \(id) must not have a local thumbnail")
            if case .linkOnly(let link) = await store.content(for: id) {
                XCTAssertEqual(link.reason, .notBundled, "Expected .notBundled for \(id)")
                XCTAssertEqual(link.label, "Wikimedia Commons", "Expected Wikimedia Commons for \(id)")
                XCTAssertEqual(link.url.host, "commons.wikimedia.org", "Expected commons host for \(id)")
                let notice = String(InscriptionPhotoCaptionBuilder.linkNotice(for: link).characters)
                XCTAssertTrue(notice.contains("The photo of this find is not in the app."), "Unexpected notice for \(id): \(notice)")
                XCTAssertTrue(notice.contains("See its pictures at Wikimedia Commons"), "Unexpected notice for \(id): \(notice)")
                XCTAssertFalse(notice.contains("We have no openly licensed photo of this find."), "Unexpected notice for \(id): \(notice)")
            } else {
                XCTFail("Expected Wikimedia linkOnly for \(id)")
            }
        }
    }
    #endif

    func testRealEntrySourcesDisplayLabelsAndEnglishOnlyGlosses() async throws {
        let cfg = OldNorseConfig.current
        let service = try EngineService.loadFromBundle(config: cfg)

        // 1. húskarl: Zoëga only (must not credit Wiktionary or CC BY-SA 4.0)
        guard case .found(let huskarl) = try await service.entry(EntryRequest(idOrLemma: "non/huskarl-1", language: nil)) else {
            return XCTFail("Expected found EntryDetail for non/huskarl-1")
        }
        let huskarlSources = AppFormatting.entrySourceAttributions(for: huskarl, config: cfg)
        XCTAssertEqual(huskarlSources.count, 1)
        XCTAssertFalse(huskarlSources[0].isWiktionary)
        XCTAssertEqual(huskarlSources[0].displayName, "Zoëga (1910)")
        XCTAssertEqual(huskarlSources[0].lineText, "Source: Zoëga (1910).")
        XCTAssertNil(huskarlSources[0].linkTitle)
        XCTAssertNil(huskarlSources[0].url)

        let huskarlGroups = AppFormatting.groupSensesBySource(huskarl.senses)
        XCTAssertEqual(huskarlGroups.count, 1)
        XCTAssertEqual(huskarlGroups[0].label, "Zoëga (1910)")
        XCTAssertFalse(huskarlGroups[0].glosses.isEmpty)

        // abbadis: Zoëga only
        guard case .found(let abbadis) = try await service.entry(EntryRequest(idOrLemma: "non/abbadis-1", language: nil)) else {
            return XCTFail("Expected found EntryDetail for non/abbadis-1")
        }
        let abbadisSources = AppFormatting.entrySourceAttributions(for: abbadis, config: cfg)
        XCTAssertEqual(abbadisSources.count, 1)
        XCTAssertFalse(abbadisSources[0].isWiktionary)
        XCTAssertEqual(abbadisSources[0].displayName, "Zoëga (1910)")
        let abbadisGroups = AppFormatting.groupSensesBySource(abbadis.senses)
        XCTAssertEqual(abbadisGroups.count, 1)
        XCTAssertEqual(abbadisGroups[0].label, "Zoëga (1910)")

        // 2. konungr: Wiktionary + Zoëga (1910), never raw "zoega-1910"
        guard case .found(let konungr) = try await service.entry(EntryRequest(idOrLemma: "non/konungr-1", language: nil)) else {
            return XCTFail("Expected found EntryDetail for non/konungr-1")
        }
        let konungrSources = AppFormatting.entrySourceAttributions(for: konungr, config: cfg)
        XCTAssertEqual(konungrSources.count, 2)
        XCTAssertTrue(konungrSources[0].isWiktionary)
        XCTAssertTrue(konungrSources[0].lineText.contains("CC BY-SA 4.0"))
        XCTAssertEqual(konungrSources[0].linkTitle, "View on Wiktionary")
        XCTAssertNotNil(konungrSources[0].url)
        XCTAssertFalse(konungrSources[1].isWiktionary)
        XCTAssertEqual(konungrSources[1].displayName, "Zoëga (1910)")
        XCTAssertNil(konungrSources[1].linkTitle)
        XCTAssertNil(konungrSources[1].url)

        let konungrGroups = AppFormatting.groupSensesBySource(konungr.senses)
        XCTAssertEqual(konungrGroups.map(\.label), ["Wiktionary", "Zoëga (1910)"])
        XCTAssertFalse(konungrGroups.contains { $0.label == "zoega-1910" })

        // 3. cunungr (Old Gutnish): Pipping (1905-1907), English-only glosses
        guard case .found(let cunungr) = try await service.entry(EntryRequest(idOrLemma: "gmq-ogt/cunungr-1", language: nil)) else {
            return XCTFail("Expected found EntryDetail for gmq-ogt/cunungr-1")
        }
        let cunungrSources = AppFormatting.entrySourceAttributions(for: cunungr, config: cfg)
        XCTAssertEqual(cunungrSources.count, 1)
        XCTAssertFalse(cunungrSources[0].isWiktionary)
        XCTAssertEqual(cunungrSources[0].displayName, "Pipping (1905-1907)")
        XCTAssertEqual(cunungrSources[0].lineText, "Source: Pipping (1905-1907).")
        XCTAssertNil(cunungrSources[0].linkTitle)
        XCTAssertNil(cunungrSources[0].url)

        let cunungrGroups = AppFormatting.groupSensesBySource(cunungr.senses)
        XCTAssertEqual(cunungrGroups.count, 1)
        XCTAssertEqual(cunungrGroups[0].label, "Pipping (1905-1907)")
        XCTAssertTrue(cunungrGroups[0].glosses.contains("king"))
        XCTAssertFalse(cunungrGroups[0].glosses.contains { $0.lowercased().contains("konung") })

        XCTAssertEqual(AppFormatting.primarySenseGlossText(from: cunungr.senses), "king")
        XCTAssertEqual(AppFormatting.compareMeaning(for: cunungr, fallback: "king; konung"), "king")
    }

    func testRealWordIndexPlacesQAcuteRightAfterQAndBeforeHyphen() async throws {
        let cfg = OldNorseConfig.current
        let service = try EngineService.loadFromBundle(config: cfg)
        let bundle = await service.startupBundle()
        let titles = WordIndexBrowsing.sections(from: bundle.wordIndex.entries, filter: .all, alphabet: cfg.alphabetConfig)
            .map(\.displayTitle)
        let qIndex = try XCTUnwrap(titles.firstIndex(of: "Ǫ"))
        let qAcuteIndex = try XCTUnwrap(titles.firstIndex(of: "Ǫ\u{0301}"))
        let hyphenIndex = try XCTUnwrap(titles.firstIndex(of: "-"))
        XCTAssertEqual(qAcuteIndex, qIndex + 1, "Expected Ǫ́ immediately after Ǫ in \(titles.suffix(5))")
        XCTAssertEqual(hyphenIndex, qAcuteIndex + 1, "Expected - immediately after Ǫ́ in \(titles.suffix(5))")
    }

    #if !os(watchOS)
    @MainActor
    func testBundledMapDataLoadsExactCountsAndSteinnWordJump() async throws {
        let cfg = OldNorseConfig.current
        XCTAssertEqual(cfg.mapSubdirectory, "Map")
        XCTAssertEqual(cfg.mapOutlineCredit, "Map outline: Natural Earth (public domain)")
        XCTAssertTrue(cfg.mapPlacesCredit.contains("Rundata (ODbL 1.0 / DbCL 1.0)"))
        XCTAssertTrue(cfg.mapPlacesCredit.contains("Wikidata (CC0)"))
        XCTAssertTrue(cfg.mapFacetsCredit.contains("RuneS (CC BY-SA 4.0)"))

        let gp = try XCTUnwrap(
            MapDataStore.loadGeometryAndPoints(from: .main, subdirectory: cfg.mapSubdirectory),
            "Expected bundled outline.json and points.json in Map/"
        )
        let facets = try XCTUnwrap(
            MapDataStore.loadFacets(from: .main, subdirectory: cfg.mapSubdirectory),
            "Expected bundled facets.json in Map/"
        )
        XCTAssertEqual(facets.entries.count, 6164)

        let service = try EngineService.loadFromBundle(config: cfg)
        let allIns = try await service.inscriptions().inscriptions
        XCTAssertEqual(allIns.count, 6164)

        let suite = "ond-map-test-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let browser = InscriptionsBrowserState(config: cfg, defaults: defaults)
        browser.configure(
            inscriptions: allIns,
            packGeneration: 0,
            facets: facets,
            photoIDs: [],
            points: gp.points,
            chips: cfg.inscriptionFilterChips
        )

        // Default chip is Viking Age: 3,400 total / 3,247 mapped
        XCTAssertEqual(browser.selectedChipKey, "viking-age")
        XCTAssertEqual(browser.filteredInscriptions.count, 3400)
        XCTAssertEqual(browser.filteredInscriptions.filter { browser.pointsByID[$0.id] != nil }.count, 3247)

        browser.selectChip("medieval")
        XCTAssertEqual(browser.filteredInscriptions.count, 2462)
        XCTAssertEqual(browser.filteredInscriptions.filter { browser.pointsByID[$0.id] != nil }.count, 2387)

        browser.selectChip("gotland-medieval")
        XCTAssertEqual(browser.filteredInscriptions.count, 302)
        XCTAssertEqual(browser.filteredInscriptions.filter { browser.pointsByID[$0.id] != nil }.count, 300)

        // Word jump for steinn must clear the age chip so all ages show, then restore Viking Age when dismissed.
        let steinnAtts = try await service.attestations("non/steinn-1")
        let steinnIDs = Set(steinnAtts.attestations.map(\.inscriptionId))
        XCTAssertGreaterThan(steinnIDs.count, 900)
        let steinnMapped = steinnIDs.filter { browser.pointsByID[$0] != nil }.count
        print("STEINN_MAP_COUNTS mapped=\(steinnMapped) total=\(steinnIDs.count)")

        browser.selectChip("viking-age")
        browser.applyJumpRequest(
            InscriptionsMapJumpRequest(
                wordFilter: InscriptionsWordFilter(
                    entryID: "non/steinn-1",
                    displayLemma: "steinn",
                    inscriptionIDs: steinnIDs
                )
            ),
            config: cfg
        )
        XCTAssertEqual(browser.viewMode, .map)
        XCTAssertNil(browser.selectedChipKey)
        XCTAssertEqual(browser.filteredInscriptions.count, steinnIDs.count)

        browser.clearWordFilter(restoreDefaultChip: true)
        XCTAssertEqual(browser.selectedChipKey, "viking-age")
        XCTAssertEqual(browser.filteredInscriptions.count, 3400)
    }
    #endif
}
