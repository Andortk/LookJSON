import Foundation

public enum JSONDisplayMode: Sendable {
    case raw
    case beautified
    case minified
}

public enum JSONFormatter {
    public static func format(_ value: JSONValue, mode: JSONDisplayMode) -> String? {
        guard let data = encode(value, mode: mode) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    public static func format(text: String, mode: JSONDisplayMode) -> String {
        switch JSONParser.parse(text) {
        case .success(let value):
            return format(value, mode: mode) ?? text
        case .failure:
            return text
        }
    }

    public static func encode(_ value: JSONValue, mode: JSONDisplayMode) -> Data? {
        switch value {
        case .object, .array:
            let object = toFoundationObject(value)
            return try? JSONSerialization.data(withJSONObject: object, options: options(for: mode))
        case .null, .boolean, .integer, .number, .string:
            guard let text = formatFragment(value) else { return nil }
            return text.data(using: .utf8)
        }
    }

    private static func formatFragment(_ value: JSONValue) -> String? {
        switch value {
        case .null:
            "null"
        case .boolean(let bool):
            bool ? "true" : "false"
        case .integer(let int):
            "\(int)"
        case .number(let double):
            formatNumber(double)
        case .string(let string):
            encodeJSONString(string)
        case .object, .array:
            nil
        }
    }

    private static func formatNumber(_ double: Double) -> String {
        if double.rounded(.towardZero) == double {
            return String(format: "%.0f", double)
        }
        return "\(double)"
    }

    private static func encodeJSONString(_ string: String) -> String {
        var result = "\""
        for char in string {
            switch char {
            case "\\": result += "\\\\"
            case "\"": result += "\\\""
            case "\n": result += "\\n"
            case "\r": result += "\\r"
            case "\t": result += "\\t"
            default: result.append(char)
            }
        }
        result += "\""
        return result
    }

    private static func options(for mode: JSONDisplayMode) -> JSONSerialization.WritingOptions {
        switch mode {
        case .raw, .beautified:
            [.prettyPrinted, .sortedKeys]
        case .minified:
            [.sortedKeys]
        }
    }

    private static func toFoundationObject(_ value: JSONValue) -> Any {
        switch value {
        case .null:
            NSNull()
        case .boolean(let bool):
            bool
        case .integer(let int):
            int
        case .number(let double):
            double
        case .string(let string):
            string
        case .object(let dict):
            dict.mapValues(toFoundationObject)
        case .array(let array):
            array.map(toFoundationObject)
        }
    }
}