import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct DefaultAppPromptView: View {
    @Binding var isPresented: Bool
    @Binding var hasPromptedDefaultApp: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 12) {
                Image(systemName: "doc.text.magnifyingglass")
                    .font(.system(size: 36))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.blue)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Set LookJSON as your default JSON viewer?")
                        .font(.title2.weight(.semibold))
                    Text("Double-click any .json file in Finder to preview it instantly.")
                        .foregroundStyle(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Label("Fast, offline preview", systemImage: "bolt.fill")
                Label("Side-by-side source and tree view", systemImage: "sidebar.left")
                Label("Private — no network or tracking", systemImage: "hand.raised.fill")
            }
            .font(.callout)

            HStack {
                Button("Not Now") {
                    hasPromptedDefaultApp = true
                    isPresented = false
                }
                .keyboardShortcut(.cancelAction)

                Spacer()

                Button("Open Settings") {
                    openDefaultAppSettings()
                    hasPromptedDefaultApp = true
                    isPresented = false
                }
                .keyboardShortcut(.defaultAction)

                Button("Set as Default") {
                    registerAsDefaultJSONViewer()
                    hasPromptedDefaultApp = true
                    isPresented = false
                }
            }
        }
        .padding(28)
        .frame(width: 520)
        .glassEffect(.regular, in: .rect(cornerRadius: 20))
        .padding()
    }

    private func registerAsDefaultJSONViewer() {
        guard let bundleURL = Bundle.main.bundleURL as URL? else { return }
        NSWorkspace.shared.setDefaultApplication(at: bundleURL, toOpen: UTType.json) { error in
            if error != nil {
                openDefaultAppSettings()
            }
        }
    }

    private func openDefaultAppSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.extensions?JSON") {
            NSWorkspace.shared.open(url)
        } else if let url = URL(string: "x-apple.systempreferences:com.apple.Desktop-Settings.extension") {
            NSWorkspace.shared.open(url)
        }
    }
}