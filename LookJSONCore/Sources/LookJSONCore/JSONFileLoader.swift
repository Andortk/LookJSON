import Foundation

public struct JSONFilePayload: Sendable {
    public let text: String
    public let data: Data
    public let byteCount: Int

    public init(text: String, data: Data, byteCount: Int) {
        self.text = text
        self.data = data
        self.byteCount = byteCount
    }
}

public enum JSONFileLoader {
    public static let largeFileThreshold = 100 * 1024 * 1024

    public static func load(from url: URL) throws -> JSONFilePayload {
        let data = try Data(contentsOf: url, options: [.mappedIfSafe, .uncached])
        guard let text = String(data: data, encoding: .utf8) else {
            throw CocoaError(.fileReadInapplicableStringEncoding)
        }
        return JSONFilePayload(text: text, data: data, byteCount: data.count)
    }

    public static func load(from data: Data) -> JSONFilePayload? {
        guard let text = String(data: data, encoding: .utf8) else { return nil }
        return JSONFilePayload(text: text, data: data, byteCount: data.count)
    }
}

public actor JSONParseService {
    public init() {}

    public func parse(data: Data) -> Result<JSONValue, JSONParseError> {
        JSONParser.parse(data)
    }

    public func parse(text: String) -> Result<JSONValue, JSONParseError> {
        JSONParser.parse(text)
    }
}