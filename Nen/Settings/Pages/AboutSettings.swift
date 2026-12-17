import SwiftUI

// Updates wait for #31, and the trial and licences for #30. Until then their rows are greyed out
// and say what they are for, never a date, a key or days left that nothing has worked out.

extension Setting {
    static let version = Setting(
        id: "version", page: .about, title: String(localized: "Version"),
        summary: String(localized: "The copy of Nen on this Mac"), keywords: String(localized: "build")
    )
    static let checkForUpdates = Setting(
        id: "checkForUpdates", page: .about, title: String(localized: "Check for updates"),
        summary: String(localized: "See if there is a newer version"), isAvailable: false
    )
    static let updateAutomatically = Setting(
        id: "updateAutomatically", page: .about, title: String(localized: "Update automatically"),
        summary: String(localized: "Install new versions when you quit Nen"), isAvailable: false
    )
    static let updatesIncluded = Setting(
        id: "updatesIncluded", page: .about, title: String(localized: "Updates included"),
        summary: String(localized: "How long new versions are included"), keywords: String(localized: "renew"), isAvailable: false
    )
    static let freeTrial = Setting(
        id: "freeTrial", page: .about, title: String(localized: "Free trial"),
        summary: String(localized: "Try all of Nen before you buy"), keywords: String(localized: "buy"), isAvailable: false
    )
    static let licenceKey = Setting(
        id: "licenceKey", page: .about, title: String(localized: "Licence key"),
        summary: String(localized: "Use Nen after the trial"), keywords: String(localized: "license buy"), isAvailable: false
    )
    static let account = Setting(
        id: "account", page: .about, title: String(localized: "Account"),
        summary: String(localized: "Nen works without one"), isAvailable: false
    )
    static let sendFeedback = Setting(
        id: "sendFeedback", page: .about, title: String(localized: "Send feedback"),
        summary: String(localized: "Tell us what to fix or add"), isAvailable: false
    )
    static let credits = Setting(
        id: "credits", page: .about, title: String(localized: "Credits"),
        summary: String(localized: "The open source work inside Nen"), keywords: String(localized: "licences licenses")
    )

    static let about = [
        version, checkForUpdates, updateAutomatically, updatesIncluded, freeTrial, licenceKey, account, sendFeedback, credits,
    ]
}

struct AboutSettings: View {
    let navigation: SettingsNavigation

    var body: some View {
        SettingsCard { AboutHeader() }
            .id(Setting.version.id)
            // Where search goes for the button in it.
            .background { Color.clear.id(Setting.checkForUpdates.id) }
        SettingsSection(String(localized: "Updates")) {
            SettingRow(.updateAutomatically) { NenSwitch(Setting.updateAutomatically.title, isOn: .constant(false)) }
            SettingRow(.updatesIncluded) { Button("Renew") {}.buttonStyle(.nen()) }
        }
        SettingsSection(String(localized: "Licence")) {
            SettingRow(.freeTrial) { Button("Buy Nen") {}.buttonStyle(.nen()) }
            SettingRow(.licenceKey) { Button("Enter key") {}.buttonStyle(.nen()) }
            SettingRow(.account) { SettingNote(String(localized: "Not needed")) }
        }
        SettingsSection(String(localized: "More")) {
            SettingRow(.sendFeedback) { Button("Write") {}.buttonStyle(.nen()) }
            SettingRow(.credits) {
                Button("Show") { navigation.show(SettingsPage.credits) }
                    .buttonStyle(.nen())
                    .accessibilityLabel("Show credits")
            }
        }
    }
}

/// The version and build of the app that is running, from its own bundle.
struct AppVersion: Equatable {
    let version: String
    let build: String

    init(_ bundle: Bundle = .main) {
        version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""
    }
}

private struct AboutHeader: View {
    private let app = AppVersion()

    var body: some View {
        // In a small window the button goes under the name.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: SettingsMetrics.rowPadding) {
                name
                Spacer(minLength: .zero)
                checkForUpdates
            }
            VStack(alignment: .leading, spacing: NenSpacing.s4) {
                name
                checkForUpdates
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(NenSpacing.s5 + NenSpacing.s1)
    }

    private var name: some View {
        HStack(spacing: SettingsMetrics.rowPadding) {
            Text(verbatim: "Nen")
                .nenText(.display)
                .foregroundStyle(NenColor.brand)
                .frame(height: NenSpacing.s8 + NenSpacing.s2)
                .accessibilityAddTraits(.isHeader)
            SettingWords(title: String(localized: "Version \(app.version)"), summary: String(localized: "Build \(app.build)"))
        }
        .fixedSize()
    }

    private var checkForUpdates: some View {
        Button(Setting.checkForUpdates.title) {}
            .buttonStyle(.nen())
            .fixedSize()
            .environment(\.fadesWhenDisabled, false)
            .opacity(NenOpacity.unavailable)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(Setting.checkForUpdates.title), unavailable")
            .accessibilityAddTraits(.isStaticText)
            .disabled(true)
    }
}
