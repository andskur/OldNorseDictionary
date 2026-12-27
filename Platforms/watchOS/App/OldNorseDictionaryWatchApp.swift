import SwiftUI
import WurdaDesign
import WurdaDictionaryCore
import WurdaDictionaryWatch

@main
struct OldNorseDictionaryWatchApp: App {
    @State private var appState = AppState(config: OldNorseConfig.current)

    init() {
        OldNorseFonts.registerIfNeeded()
    }

    var body: some Scene {
        WindowGroup {
            WurdaDictionaryWatchRootView(appState: appState)
        }
    }
}
