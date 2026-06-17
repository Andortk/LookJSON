import Foundation

public enum JSONValue: Equatable, Hashable, Sendable {
    case null
    case boolean(Bool)
    case integer(Int64)
    case number(Double)
    case string(String)
    case object([String: JSONValue])
    case array([JSONValue])

    public var isContainer: Bool {
        switch self {
        case .object, .array: true
        default: false
        }
    }

    public var childCount: Int {
        switch self {
        case .object(let dict): dict.count
        case .array(let array): array.count
        default: 0
        }
    }
}