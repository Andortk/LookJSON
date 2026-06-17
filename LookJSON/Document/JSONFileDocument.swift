import LookJSONCore
import SwiftUI
import UniformTypeIdentifiers

struct JSONFileDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }

    var payload: JSONFilePayload
    var displayText: String
    var displayMode: JSONDisplayMode

    init(payload: JSONFilePayload, displayMode: JSONDisplayMode = .raw) {
        self.payload = payload
        self.displayMode = displayMode
        self.displayText = payload.text
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents,
              let payload = JSONFileLoader.load(from: data)
        else {
            throw CocoaError(.fileReadCorruptFile)
        }
        self.payload = payload
        self.displayMode = .raw
        self.displayText = payload.text
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        // Preview-only: persist the currently displayed text if exported later.
        let data = Data(displayText.utf8)
        return .init(regularFileWithContents: data)
    }
}