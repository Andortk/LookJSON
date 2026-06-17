import AppKit
import Foundation
import LookJSONCore
import Observation

@MainActor
@Observable
final class DocumentViewModel {
    var rawText: String = ""
    var displayText: String = ""
    var displayMode: JSONDisplayMode = .raw
    var parsedValue: JSONValue?
    var parseError: JSONParseError?
    var isParsing = false
    var byteCount = 0
    var fileName = "Untitled.json"

    var rootNodes: [JSONNode] = []
    var expansion = TreeExpansionController()
    var flattenedNodes: [JSONNode] = []
    var selectedNodeID: String?
    var showLargeFileWarning = false
    var showExpandAllConfirmation = false

    private let parseService = JSONParseService()
    private var parseTask: Task<Void, Never>?

    var hasValidJSON: Bool { parsedValue != nil }

    func load(payload: JSONFilePayload, fileName: String) {
        parseTask?.cancel()
        rawText = payload.text
        displayText = payload.text
        displayMode = .raw
        byteCount = payload.byteCount
        self.fileName = fileName
        showLargeFileWarning = payload.byteCount > JSONFileLoader.largeFileThreshold
        parsedValue = nil
        parseError = nil
        rootNodes = []
        flattenedNodes = []
        expansion = TreeExpansionController()
        isParsing = true

        parseTask = Task {
            let result = await parseService.parse(data: payload.data)
            guard !Task.isCancelled else { return }
            isParsing = false
            switch result {
            case .success(let value):
                parsedValue = value
                parseError = nil
                rootNodes = JSONNode.rootNodes(from: value)
                var state = expansion
                state.expandToDepth(1, from: rootNodes)
                expansion = state
                refreshFlattened()
            case .failure(let error):
                parsedValue = nil
                parseError = error
                rootNodes = []
                flattenedNodes = []
            }
        }
    }

    func setDisplayMode(_ mode: JSONDisplayMode) {
        displayMode = mode
        guard let parsedValue else {
            displayText = JSONFormatter.format(text: rawText, mode: mode)
            return
        }
        displayText = JSONFormatter.format(parsedValue, mode: mode) ?? rawText
    }

    func refreshFlattened() {
        flattenedNodes = expansion.flattenedNodes(from: rootNodes)
    }

    func toggleExpansion(for nodeID: String) {
        mutateExpansion { $0.toggle(nodeID) }
    }

    func expandAll() {
        guard !showLargeFileWarning else {
            mutateExpansion { $0.expandToDepth(1, from: rootNodes) }
            return
        }
        let count = expansion.countExpandableNodes(from: rootNodes)
        if count > 10_000 {
            showExpandAllConfirmation = true
            return
        }
        mutateExpansion { _ = $0.expandAll(from: rootNodes) }
    }

    func confirmExpandAll() {
        showExpandAllConfirmation = false
        mutateExpansion { _ = $0.expandAll(from: rootNodes) }
    }

    func collapseAll() {
        mutateExpansion { $0.collapseAll() }
    }

    func expandToLevel(_ level: Int) {
        mutateExpansion { $0.expandToDepth(level, from: rootNodes) }
    }

    func expandChildrenOfSelection() {
        guard let selectedNodeID,
              let node = flattenedNodes.first(where: { $0.id == selectedNodeID })
        else { return }
        mutateExpansion { $0.expandChildren(of: node) }
    }

    func collapseClosestParentOfSelection() {
        guard let currentSelection = selectedNodeID,
              let node = flattenedNodes.first(where: { $0.id == currentSelection }),
              let target = TreeExpansionController.closestCollapsibleParent(of: node, roots: rootNodes)
        else { return }
        mutateExpansion { $0.collapseChildren(of: target) }
        selectedNodeID = target.id
    }

    private func mutateExpansion(_ update: (inout TreeExpansionController) -> Void) {
        var state = expansion
        update(&state)
        expansion = state
        refreshFlattened()
    }

    func copySelectedJSON() {
        guard let selectedNodeID,
              let node = flattenedNodes.first(where: { $0.id == selectedNodeID }),
              let json = JSONFormatter.format(node.value, mode: .beautified)
        else {
            NSSound.beep()
            return
        }
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.declareTypes([.string], owner: nil)
        pasteboard.setString(json, forType: .string)
    }
}