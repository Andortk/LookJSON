import AppKit
import LookJSONCore

enum JSONSyntaxHighlighter {
    struct Colors {
        let key: NSColor
        let string: NSColor
        let number: NSColor
        let boolean: NSColor
        let null: NSColor
        let punctuation: NSColor
        let error: NSColor

        static let light = Colors(
            key: NSColor(hex: 0x0550AE),
            string: NSColor(hex: 0x0A6F31),
            number: NSColor(hex: 0x953800),
            boolean: NSColor(hex: 0x8250DF),
            null: NSColor(hex: 0x6E7781),
            punctuation: NSColor(hex: 0x57606A),
            error: NSColor(hex: 0xCF222E)
        )

        static let dark = Colors(
            key: NSColor(hex: 0x79C0FF),
            string: NSColor(hex: 0x7EE787),
            number: NSColor(hex: 0xFFA657),
            boolean: NSColor(hex: 0xD2A8FF),
            null: NSColor(hex: 0x8B949E),
            punctuation: NSColor(hex: 0x8B949E),
            error: NSColor(hex: 0xFF7B72)
        )
    }

    static func makeAttributedString(text: String, colors: Colors, errorOffset: Int?) -> NSAttributedString {
        let attributed = NSMutableAttributedString(
            string: text,
            attributes: [
                .font: NSFont.monospacedSystemFont(ofSize: 12, weight: .regular),
                .foregroundColor: NSColor.labelColor,
            ]
        )
        let nsText = text as NSString
        let fullRange = NSRange(location: 0, length: nsText.length)

        applyPattern(#""([^"\\]|\\.)*"(?=\s*:)"#, in: nsText, range: fullRange, to: attributed, color: colors.key)
        applyPattern(#":\s*("([^"\\]|\\.)*")"#, in: nsText, range: fullRange, to: attributed, color: colors.string, group: 1)
        applyPattern(#":\s*(-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?)"#, in: nsText, range: fullRange, to: attributed, color: colors.number, group: 1)
        applyPattern(#":\s*(true|false)"#, in: nsText, range: fullRange, to: attributed, color: colors.boolean, group: 1)
        applyPattern(#":\s*(null)"#, in: nsText, range: fullRange, to: attributed, color: colors.null, group: 1)

        if let errorOffset {
            let (line, column) = JSONParseError(message: "", byteOffset: errorOffset).lineColumn(in: text)
            let lineRange = lineRange(line: line, in: nsText)
            if lineRange.location != NSNotFound {
                let start = lineRange.location + max(0, column - 1)
                let length = min(1, lineRange.length - max(0, column - 1))
                attributed.addAttributes([
                    .underlineStyle: NSUnderlineStyle.single.rawValue,
                    .underlineColor: colors.error,
                    .foregroundColor: colors.error,
                ], range: NSRange(location: start, length: max(length, 1)))
            }
        }

        return attributed
    }

    static func highlightVisibleRange(in textView: NSTextView) {
        // Visible-range highlighting is a no-op for v1 because full-document
        // highlighting is fast enough for preview-sized files.
    }

    private static func applyPattern(
        _ pattern: String,
        in nsText: NSString,
        range: NSRange,
        to attributed: NSMutableAttributedString,
        color: NSColor,
        group: Int = 0
    ) {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return }
        for match in regex.matches(in: nsText as String, range: range) {
            let target = group < match.numberOfRanges ? match.range(at: group) : match.range
            guard target.location != NSNotFound else { continue }
            attributed.addAttribute(.foregroundColor, value: color, range: target)
        }
    }

    private static func lineRange(line: Int, in nsText: NSString) -> NSRange {
        var current = 1
        var location = 0
        let full = NSRange(location: 0, length: nsText.length)
        while location <= nsText.length {
            if current == line {
                var lineRange = full
                lineRange.location = location
                lineRange.length = nsText.length - location
                nsText.getLineStart(nil, end: &lineRange.length, contentsEnd: nil, for: lineRange)
                let end = location + lineRange.length
                return NSRange(location: location, length: end - location)
            }
            let charRange = NSRange(location: location, length: 1)
            if location < nsText.length, nsText.substring(with: charRange) == "\n" {
                current += 1
            }
            location += 1
        }
        return NSRange(location: NSNotFound, length: 0)
    }
}

private extension NSColor {
    convenience init(hex: Int) {
        let r = CGFloat((hex >> 16) & 0xFF) / 255
        let g = CGFloat((hex >> 8) & 0xFF) / 255
        let b = CGFloat(hex & 0xFF) / 255
        self.init(srgbRed: r, green: g, blue: b, alpha: 1)
    }
}