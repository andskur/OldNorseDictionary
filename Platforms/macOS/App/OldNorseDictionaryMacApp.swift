import SwiftUI
import WurdaDesign
import WurdaDictionaryCore
import WurdaDictionaryMac

@main
struct OldNorseDictionaryMacApp: App {
    @Environment(\.openWindow) private var openWindow
    @State private var appState = AppState(config: OldNorseConfig.current)
    @State private var macModel = MacAppModel(config: OldNorseConfig.current)

    init() {
        OldNorseFonts.registerIfNeeded()
    }

    private var loadedMetadata: LoadedPackMetadata? {
        if case .ready(let metadata) = appState.phase {
            return metadata
        }
        return nil
    }

    var body: some Scene {
        Window(OldNorseConfig.current.appDisplayName, id: "main") {
            WurdaDictionaryMacRootView(appState: appState, macModel: macModel)
        }
        .defaultSize(
            width: WurdaDictionaryMacRootView.defaultWindowSize.width,
            height: WurdaDictionaryMacRootView.defaultWindowSize.height
        )
        .commands {
            WurdaDictionaryMacCommands(
                appState: appState,
                macModel: macModel,
                openAbout: { openWindow(id: "about") },
                openLabelsGuide: { openWindow(id: "labels-guide") },
                openDataLicences: { openWindow(id: "data-licences") }
            )
        }

        Window("About \(OldNorseConfig.current.appDisplayName)", id: "about") {
            MacAboutWindowView(
                config: OldNorseConfig.current,
                metadata: loadedMetadata,
                photoSummary: appState.photoSummary
            )
        }
        .windowResizability(.contentSize)

        Window("How to read the labels", id: "labels-guide") {
            MacLabelsGuideWindowView(config: OldNorseConfig.current)
        }
        .defaultSize(width: 680, height: 640)

        Window("Sources and licences", id: "data-licences") {
            MacDataLicencesWindowView(
                config: OldNorseConfig.current,
                metadata: loadedMetadata,
                photoSummary: appState.photoSummary
            )
        }
        .defaultSize(width: 680, height: 660)
    }
}
