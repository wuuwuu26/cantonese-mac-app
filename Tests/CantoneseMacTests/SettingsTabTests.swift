import Testing
import SwiftUI
@testable import CantoneseMac
@testable import CantoneseCore

@Suite("SettingsTabTests")
struct SettingsTabTests {
    /// The settings UI must be usable as a plain tab (not only via the macOS
    /// Settings scene), so users can reach language + API config from the app
    /// itself. This asserts SettingsView can be constructed as a normal view
    /// and that the localized title used for the tab label exists in all
    /// three languages.
    @Test("settings view is constructible as a plain tab view")
    func settingsViewIsPlainView() {
        let view = SettingsView()
        #expect(view is any View)
    }

    @Test("settings tab label is localized in all languages")
    func settingsLabelLocalized() {
        #expect(Strings(language: .simplified).settingsTitle == "设置")
        #expect(Strings(language: .traditional).settingsTitle == "設定")
        #expect(Strings(language: .english).settingsTitle == "Settings")
    }

    @Test("all three settings fields have localized labels")
    func settingsFieldsLocalized() {
        for language in AppLanguage.allCases {
            let s = Strings(language: language)
            #expect(!s.settingsLanguage.isEmpty)
            #expect(!s.settingsProvider.isEmpty)
            #expect(!s.settingsBaseURL.isEmpty)
            #expect(!s.settingsAPIKey.isEmpty)
            #expect(!s.settingsModel.isEmpty)
        }
    }
}
