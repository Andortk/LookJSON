import AppKit
import LookJSONCore
import SwiftUI

struct SourceEditorView: View {
    let text: String
    let parseError: JSONParseError?

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        SourceEditorRepresentable(
            text: text,
            parseError: parseError,
            isDark: colorScheme == .dark
        )
        .background(Color(nsColor: .textBackgroundColor))
    }
}

private struct SourceEditorRepresentable: NSViewRepresentable {
    let text: String
    let parseError: JSONParseError?
    let isDark: Bool

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = true
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = false

        let textView = JSONSourceTextView()
        textView.isEditable = false
        textView.isSelectable = true
        textView.isRichText = true
        textView.allowsUndo = false
        textView.font = NSFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        textView.textContainerInset = NSSize(width: 12, height: 12)
        textView.autoresizingMask = [.width]
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.textContainer?.widthTracksTextView = true
        textView.delegate = context.coordinator

        scrollView.documentView = textView
        context.coordinator.textView = textView
        applyContent(to: textView)

        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? JSONSourceTextView else { return }
        context.coordinator.textView = textView
        if context.coordinator.lastRenderedText != text || context.coordinator.lastIsDark != isDark || context.coordinator.lastErrorOffset != parseError?.byteOffset {
            applyContent(to: textView)
            context.coordinator.lastRenderedText = text
            context.coordinator.lastIsDark = isDark
            context.coordinator.lastErrorOffset = parseError?.byteOffset
        }
    }

    private func applyContent(to textView: NSTextView) {
        let colors = isDark ? JSONSyntaxHighlighter.Colors.dark : JSONSyntaxHighlighter.Colors.light
        let attributed = JSONSyntaxHighlighter.makeAttributedString(
            text: text,
            colors: colors,
            errorOffset: parseError?.byteOffset
        )
        textView.textStorage?.setAttributedString(attributed)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var textView: NSTextView?
        var lastRenderedText = ""
        var lastIsDark = false
        var lastErrorOffset: Int?

        func textViewDidChangeSelection(_ notification: Notification) {
            guard let textView else { return }
            JSONSyntaxHighlighter.highlightVisibleRange(in: textView)
        }
    }
}

private final class JSONSourceTextView: NSTextView {
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            JSONSyntaxHighlighter.highlightVisibleRange(in: self)
        }
    }
}