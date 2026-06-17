import Foundation

public struct JSONNode: Identifiable, Hashable, Sendable {
    public let id: String
    public let key: String?
    public let keyPath: String
    public let level: Int
    public let value: JSONValue

    public var hasChildren: Bool { value.isContainer && value.childCount > 0 }
    public var isContainer: Bool { value.isContainer }

    public init(key: String?, value: JSONValue, keyPath: String, level: Int) {
        self.key = key
        self.value = value
        self.keyPath = keyPath
        self.level = level
        self.id = keyPath.isEmpty ? "root" : keyPath
    }

    public static func rootNodes(from value: JSONValue) -> [JSONNode] {
        let root = JSONNode(key: nil, value: value, keyPath: "", level: 0)
        if root.hasChildren {
            return lazyChildren(of: root, startLevel: 0)
        }
        return [root]
    }

    public static func lazyChildren(of node: JSONNode, startLevel: Int? = nil) -> [JSONNode] {
        let level = startLevel ?? (node.level + 1)
        switch node.value {
        case .object(let dict):
            return dict.keys.sorted().map { key in
                JSONNode(
                    key: key,
                    value: dict[key]!,
                    keyPath: node.keyPath.isEmpty ? key : "\(node.keyPath).\(key)",
                    level: level
                )
            }
        case .array(let array):
            return array.enumerated().map { index, value in
                JSONNode(
                    key: "\(index)",
                    value: value,
                    keyPath: node.keyPath.isEmpty ? "[\(index)]" : "\(node.keyPath)[\(index)]",
                    level: level
                )
            }
        default:
            return []
        }
    }

    public func typeLabel() -> String {
        switch value {
        case .null: "null"
        case .boolean: "boolean"
        case .integer: "integer"
        case .number: "number"
        case .string: "string"
        case .object: "object"
        case .array: "array"
        }
    }

    public static func parentKeyPath(for keyPath: String) -> String? {
        guard !keyPath.isEmpty else { return nil }
        if let dotIndex = keyPath.lastIndex(of: ".") {
            return String(keyPath[..<dotIndex])
        }
        if keyPath.hasSuffix("]"),
           let bracketRange = keyPath.range(of: #"\[\d+\]$"#, options: .regularExpression) {
            return String(keyPath[..<bracketRange.lowerBound])
        }
        return nil
    }

    public func valueLabel() -> String {
        switch value {
        case .null:
            "null"
        case .boolean(let bool):
            bool ? "true" : "false"
        case .integer(let int):
            "\(int)"
        case .number(let double):
            "\(double)"
        case .string(let string):
            "\"\(string)\""
        case .object(let dict):
            "(\(dict.count) item\(dict.count == 1 ? "" : "s"))"
        case .array(let array):
            "(\(array.count) item\(array.count == 1 ? "" : "s"))"
        }
    }
}