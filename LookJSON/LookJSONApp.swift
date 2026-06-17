import SwiftUI

@main
struct LookJSONApp: App {
    @AppStorage("hasPromptedDefaultApp") private var hasPromptedDefaultApp = false
    @State private var showDefaultAppPrompt = false

    var body: some Scene {
        DocumentGroup(viewing: JSONFileDocument.self) { configuration in
            ContentView(document: configuration.document, fileURL: configuration.fileURL)
                .onAppear {
                    if !hasPromptedDefaultApp {
                        showDefaultAppPrompt = true
                    }
                }
                .sheet(isPresented: $showDefaultAppPrompt) {
                    DefaultAppPromptView(
                        isPresented: $showDefaultAppPrompt,
                        hasPromptedDefaultApp: $hasPromptedDefaultApp
                    )
                }
        }
        .commands {
            CommandGroup(replacing: .saveItem) {}
            CommandGroup(after: .pasteboard) {
                Button("Copy JSON") {
                    NotificationCenter.default.post(name: .copyJSON, object: nil)
                }
                .keyboardShortcut("c", modifiers: [.command, .shift])
            }
        }
    }
}

extension Notification.Name {
    static let copyJSON = Notification.Name("LookJSONCopyJSON")
}