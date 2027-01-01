import Foundation
import WurdaDictionaryCore
import WurdaDictionaryMac
import XCTest

final class OldNorseMacTests: XCTestCase {
    func testMacBundleMetadataAndStavelessFont() {
        let bundle = Bundle.main
        XCTAssertEqual(bundle.bundleIdentifier, "Andskur.OldNorseDictionary")
        XCTAssertEqual(bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String, "Old Norse Dictionary")
        XCTAssertEqual(bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String, "3.3.0")
        XCTAssertEqual(bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String, "13")
        XCTAssertNotNil(bundle.url(forResource: "BabelStoneRunicStaveless", withExtension: "ttf", subdirectory: "Fonts"))
        XCTAssertNotNil(bundle.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        XCTAssertNotNil(bundle.url(forResource: "outline", withExtension: "json", subdirectory: "Map"))
        XCTAssertNotNil(bundle.url(forResource: "points", withExtension: "json", subdirectory: "Map"))
        XCTAssertNotNil(bundle.url(forResource: "facets", withExtension: "json", subdirectory: "Map"))
    }

    @MainActor
    func testMacSidebarHasEightItemsWithoutNames() {
        let suiteName = "on-mac-test-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let model = MacAppModel(config: OldNorseConfig.current, defaults: defaults)
        XCTAssertEqual(model.availableItems.count, 8)
        XCTAssertFalse(model.availableItems.contains(.names))
        XCTAssertTrue(model.availableItems.contains(.inscriptions))
        XCTAssertEqual(OldNorseConfig.current.macSidebarGroups.map(\.title), ["Dictionary", "Tools", "Library"])
        XCTAssertEqual(OldNorseConfig.current.macWindowAutosaveName, "OldNorseDictionaryMainWindow")
    }
}
