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
        XCTAssertTrue(cfg.checkInscriptionRuneCompleteness)
        XCTAssertEqual(cfg.iosTabs, [.words, .runes, .inscriptions, .saved, .more])
        XCTAssertEqual(cfg.customRunicFontByScriptId["younger-futhark.staveless"], "BabelStoneRunicStaveless")
        XCTAssertEqual(cfg.carvedInRunes.count, 6)
        if case .fixedList(let items) = cfg.wordOfTheDayStrategy {
            XCTAssertEqual(items.count, 46)
        } else {
            XCTFail("Expected fixedList wordOfTheDayStrategy")
        }
        XCTAssertEqual(cfg.fontCredits.count, 5)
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

    func testDR42CompleteRunesAndIR1IncompleteFallback() async throws {
        let service = try EngineService.loadFromBundle(config: OldNorseConfig.current)
        let allIns = try await service.inscriptions().inscriptions
        XCTAssertEqual(allIns.count, 6164)

        let dr42 = try XCTUnwrap(allIns.first { $0.signum == "DR 42" })
        let dr42Runes = try XCTUnwrap(dr42.runes)
        XCTAssertTrue(
            InscriptionRuneCompleteness.isComplete(transliteration: dr42.transliteration, runes: dr42Runes),
            "DR 42 should be complete"
        )

        let ir1 = try XCTUnwrap(allIns.first { $0.signum == "IR 1" })
        XCTAssertFalse(
            InscriptionRuneCompleteness.isComplete(transliteration: ir1.transliteration, runes: ir1.runes),
            "IR 1 should be flagged incomplete"
        )
        XCTAssertEqual(
            InscriptionRuneCompleteness.incompleteNotice,
            "Some runes of this inscription can't be shown yet."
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
        XCTAssertEqual(summary.photoCount, 1731)
        XCTAssertEqual(summary.inscriptionsWithPhotosCount, 1731)
        XCTAssertEqual(summary.linksOnlyCount, 1648)

        for id in ["dr-42", "u-316"] {
            if case .photos(let list) = await store.content(for: id) {
                XCTAssertEqual(list.count, 1, "Expected 1 photo for \(id)")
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
        } else {
            XCTFail("Expected linkOnly for og-136")
        }

        if case .linkOnly(let u933) = await store.content(for: "u-933") {
            XCTAssertEqual(u933.label, "Wikimedia Commons")
            XCTAssertEqual(u933.url.host, "commons.wikimedia.org")
        } else {
            XCTFail("Expected Wikimedia linkOnly for u-933")
        }

        let gotlandContent = await store.content(for: "g-1")
        XCTAssertEqual(gotlandContent, .none)

        let service = try EngineService.loadFromBundle(config: OldNorseConfig.current)
        let allIns = try await service.inscriptions().inscriptions
        let medievalIns = try XCTUnwrap(allIns.first { $0.corpus == "medieval" })
        let medievalContent = await store.content(for: medievalIns.id)
        XCTAssertEqual(medievalContent, .none)
    }
    #endif
}
