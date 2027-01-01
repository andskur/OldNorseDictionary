import Darwin
import Foundation
import Wurda
import WurdaDictionaryCore
import XCTest

final class OldNorseWatchTests: XCTestCase {
    private static func physFootprintMB() -> Double {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<integer_t>.size)
        let kr = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }
        guard kr == KERN_SUCCESS else { return -1 }
        return Double(info.phys_footprint) / (1024.0 * 1024.0)
    }

    func testWatchMetadataAndFivePackMemoryAndLaunch() async throws {
        let bundle = Bundle.main
        XCTAssertEqual(bundle.bundleIdentifier, "Andskur.OldNorseDictionary.watchkitapp")
        XCTAssertEqual(bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String, "3.3.0")
        XCTAssertEqual(bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String, "13")
        XCTAssertEqual(bundle.object(forInfoDictionaryKey: "WKCompanionAppBundleIdentifier") as? String, "Andskur.OldNorseDictionary")
        XCTAssertNotNil(bundle.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        XCTAssertNotNil(bundle.url(forResource: "BabelStoneRunicStaveless", withExtension: "ttf", subdirectory: "Fonts"))
        XCTAssertNil(bundle.url(forResource: "photos", withExtension: "json", subdirectory: "Photos"))
        XCTAssertNil(bundle.url(forResource: "outline", withExtension: "json", subdirectory: "Map"))
        XCTAssertNil(bundle.url(forResource: "points", withExtension: "json", subdirectory: "Map"))
        XCTAssertNil(bundle.url(forResource: "facets", withExtension: "json", subdirectory: "Map"))
        if let resURL = bundle.resourceURL {
            XCTAssertFalse(FileManager.default.fileExists(atPath: resURL.appendingPathComponent("Photos").path))
            XCTAssertFalse(FileManager.default.fileExists(atPath: resURL.appendingPathComponent("Map").path))
        }

        let beforeMB = Self.physFootprintMB()
        let start = CFAbsoluteTimeGetCurrent()
        let service = try await Task.detached(priority: .userInitiated) {
            try EngineService.loadFromBundle(config: OldNorseConfig.current)
        }.value
        let loadMs = (CFAbsoluteTimeGetCurrent() - start) * 1000.0
        let afterLoadMB = Self.physFootprintMB()

        let searchStart = CFAbsoluteTimeGetCurrent()
        let king = try await service.search(SearchRequest(query: "king", language: "non", mode: .auto, limit: 25, typos: true))
        let searchMs = (CFAbsoluteTimeGetCurrent() - searchStart) * 1000.0
        let afterSearchMB = Self.physFootprintMB()

        XCTAssertEqual(king.hits.first?.entryId, "non/konungr-1")
        print(String(format: "WATCH_METRICS load=%.1fms search=%.1fms before=%.1fMB afterLoad=%.1fMB afterSearch=%.1fMB", loadMs, searchMs, beforeMB, afterLoadMB, afterSearchMB))

        // Confirm Watch gloss helper keeps only English on Old Gutnish cunungr
        let cunungrRes = try await service.entry(EntryRequest(idOrLemma: "gmq-ogt/cunungr-1", language: nil, withRunes: false))
        guard case .found(let cunungr) = cunungrRes else {
            return XCTFail("Expected found EntryDetail for gmq-ogt/cunungr-1")
        }
        let watchGloss = AppFormatting.primarySenseGlossText(from: cunungr.senses)
        XCTAssertEqual(watchGloss, "king")
        XCTAssertFalse(watchGloss.lowercased().contains("konung"))
    }
}
