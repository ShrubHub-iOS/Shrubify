import SwiftUI
import UIKit

struct ShrubifyDiagnosticsView: View {
    @State private var stabilityMode = UserDefaults.standard.bool(forKey: LaunchRecoveryPolicy.manualKey)
    @State private var showRestartNotice = false
    @State private var panelGesture = UserDefaults.standard.object(forKey: "ShrubifyPanelLongPress3") as? Bool ?? true

    var body: some View {
        List {
            Section(header: Text("Compatibility"), footer: Text("Stability Mode disables experimental interface hooks, automatic player decorations, remote flag overrides, and other optional hooks the next time Spotify starts. It cannot prevent every crash.")) {
                Toggle(isOn: $stabilityMode) {
                    SettingsLabel(title: "Stability Mode", subtitle: "Prefer compatibility over extra effects", icon: "shield.lefthalf.filled", color: .blue)
                }
                .onChange(of: stabilityMode) { newValue in
                    UserDefaults.standard.set(newValue, forKey: LaunchRecoveryPolicy.manualKey)
                    showRestartNotice = true
                }
                if showRestartNotice {
                    Text("Restart Shrubify to apply this change.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            Section(header: Text("ShrubPanel shortcut"), footer: Text("Long-pressing the mini-player opens ShrubPanel where the player observer is available. Turn this off to leave the mini-player’s long-press gesture unchanged.")) {
                Toggle("Long-press for ShrubPanel", isOn: $panelGesture)
                    .onChange(of: panelGesture) { UserDefaults.standard.set($0, forKey: "ShrubifyPanelLongPress3") }
            }
            Section(header: Text("Installation")) {
                info("App", Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? "Shrubify")
                info("Bundle ID", Bundle.main.bundleIdentifier ?? "Unknown")
                info("Spotify", EeveeSpotify.spotifyVersion)
                info("Shrubify", EeveeSpotify.version)
                info("iOS", UIDevice.current.systemVersion)
            }
            Section(header: Text("Help & source")) {
                Link(destination: URL(string: "https://github.com/zoinkdoggie94/Shrubify/issues")!) {
                    SettingsLabel(title: "Report a crash", subtitle: "Include your iOS and Spotify versions", icon: "ladybug.fill", color: .orange, chevron: true)
                }
                Link(destination: URL(string: "https://github.com/zoinkdoggie94/Shrubify")!) {
                    SettingsLabel(title: "Shrubify on GitHub", icon: "chevron.left.forwardslash.chevron.right", color: .gray, chevron: true)
                }
            }
        }
        .eeveeSettingsStyle()
    }

    private func info(_ name: String, _ value: String) -> some View {
        HStack {
            Text(name)
            Spacer()
            Text(value).foregroundColor(.secondary).lineLimit(1).minimumScaleFactor(0.75)
        }
    }
}
