import SwiftUI
import UIKit
import WurdaDesign
import WurdaDesignUI
import WurdaDictionaryCore
import WurdaDictionaryIOS

@main
struct OldNorseDictionaryApp: App {
    @State private var appState = AppState(config: OldNorseConfig.current)

    init() {
        OldNorseFonts.registerIfNeeded()
        WurdaNavigationAppearance.apply()
        Self.applyAccentAppearance(accent: OldNorseConfig.current.accent)
        PadAppearance.applyIfNeeded(accent: OldNorseConfig.current.accent)
    }

    private static func applyAccentAppearance(accent: WurdaAccent) {
        let accentColor = accent.accentUIColor
        let tab = UITabBar.appearance().standardAppearance.copy()
        tab.stackedLayoutAppearance.selected.iconColor = accentColor
        tab.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: accentColor]
        tab.inlineLayoutAppearance.selected.iconColor = accentColor
        tab.inlineLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: accentColor]
        tab.compactInlineLayoutAppearance.selected.iconColor = accentColor
        tab.compactInlineLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: accentColor]
        UITabBar.appearance().standardAppearance = tab
        UITabBar.appearance().scrollEdgeAppearance = tab
        UITabBar.appearance().tintColor = accentColor
        UINavigationBar.appearance().tintColor = accentColor
    }

    var body: some Scene {
        WindowGroup {
            WurdaDictionaryIOSRootView(appState: appState)
        }
    }
}
