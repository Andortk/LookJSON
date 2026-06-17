import Foundation

enum TreeValueDisplayMode: String, CaseIterable, Identifiable {
    case truncated
    case truncatedClickToView
    case full

    var id: String { rawValue }

    var label: String {
        switch self {
        case .truncated: "Truncated"
        case .truncatedClickToView: "Truncated, Click to View"
        case .full: "Full Value"
        }
    }

    var toolbarLabel: String {
        switch self {
        case .truncated: "Truncated"
        case .truncatedClickToView: "Click to View"
        case .full: "Full Value"
        }
    }

    var toolbarIcon: String {
        switch self {
        case .truncated: "line.3.horizontal.decrease"
        case .truncatedClickToView: "hand.tap"
        case .full: "text.word.spacing"
        }
    }

    func next() -> TreeValueDisplayMode {
        switch self {
        case .truncated: .truncatedClickToView
        case .truncatedClickToView: .full
        case .full: .truncated
        }
    }
}

enum TreeBrowserPreferences {
    static let valueDisplayModeKey = "treeValueDisplayMode"
    static let showTypeColumnKey = "treeShowTypeColumn"

    static let defaultValueDisplayMode = TreeValueDisplayMode.truncated
    static let defaultShowTypeColumn = false
}