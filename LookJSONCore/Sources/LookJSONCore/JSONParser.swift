import Foundation

public struct JSONParseError: Error, Equatable, Sendable {
    public let message: String
    public let byteOffset: Int

    public init(message: String, byteOffset: Int) {
        self.message = message
        self.byteOffset = byteOffset
    }

    public func lineColumn(in text: String) -> (line: Int, column: Int) {
        var line = 1
        var column = 1
        var index = 0
        let limit = min(byteOffset, text.utf8.count)

        for char in text {
            if index >= limit { break }
            if char == "\n" {
                line += 1
                column = 1
            } else {
                column += 1
            }
            index += char.utf8.count
        }
        return (line, column)
    }
}

public enum JSONParser {
    public static func parse(_ data: Data) -> Result<JSONValue, JSONParseError> {
        do {
            let object = try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
            return .success(convert(object))
        } catch let error as NSError {
            let offset = error.userInfo["NSJSONSerializationErrorIndex"] as? Int ?? 0
            return .failure(JSONParseError(message: error.localizedDescription, byteOffset: offset))
        }
    }

    public static func parse(_ text: String) -> Result<JSONValue, JSONParseError> {
        guard let data = text.data(using: .utf8) else {
            return .failure(JSONParseError(message: "Invalid UTF-8", byteOffset: 0))
        }
        return parse(data)
    }

    private static func convert(_ object: Any) -> JSONValue {
        switch object {
        case is NSNull:
            return .null
        case let number as NSNumber:
            if CFGetTypeID(number) == CFBooleanGetTypeID() {
                return .boolean(number.boolValue)
            }
            let doubleValue = number.doubleValue
            let intValue = number.int64Value
            if Double(intValue) == doubleValue {
                return .integer(intValue)
            }
            return .number(doubleValue)
        case let string as String:
            return .string(string)
        case let array as [Any]:
            return .array(array.map(convert))
        case let dictionary as [String: Any]:
            return .object(dictionary.mapValues(convert))
        default:
            return .null
        }
    }
}