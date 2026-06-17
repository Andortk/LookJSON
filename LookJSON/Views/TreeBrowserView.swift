import LookJSONCore
import SwiftUI

struct TreeBrowserView: View {
    @Bindable var viewModel: DocumentViewModel

    @AppStorage(TreeBrowserPreferences.valueDisplayModeKey)
    private var valueDisplayModeRaw = TreeBrowserPreferences.defaultValueDisplayMode.rawValue

    @AppStorage(TreeBrowserPreferences.showTypeColumnKey)
    private var showTypeColumn = TreeBrowserPreferences.defaultShowTypeColumn

    @State private var valuePopoverNodeID: String?

    private var valueDisplayMode: TreeValueDisplayMode {
        TreeValueDisplayMode(rawValue: valueDisplayModeRaw) ?? .truncated
    }

    var body: some View {
        Group {
            if viewModel.isParsing {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("Parsing JSON…")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if viewModel.hasValidJSON {
                VStack(spacing: 0) {
                    treeHeader
                    Divider()
                    treeList
                }
            } else {
                ContentUnavailableView(
                    "Invalid JSON",
                    systemImage: "exclamationmark.triangle",
                    description: Text("Fix syntax errors in the source pane to browse the tree.")
                )
            }
        }
    }

    private var treeHeader: some View {
        HStack(spacing: 8) {
            Text("Key")
                .frame(minWidth: 180, maxWidth: .infinity, alignment: .leading)

            if showTypeColumn {
                Text("Type")
                    .frame(width: 72, alignment: .leading)
            }

            Text("Value")
                .frame(minWidth: 200, maxWidth: .infinity, alignment: .leading)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(.secondary)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.quaternary.opacity(0.35))
    }

    private var treeList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(viewModel.flattenedNodes) { node in
                    treeRow(node)
                    Divider().padding(.leading, CGFloat(node.level) * 16 + 12)
                }
            }
            .padding(.vertical, 4)
        }
        .contextMenu {
            Button("Expand All") { viewModel.expandAll() }
            Button("Collapse All") { viewModel.collapseAll() }
            Divider()
            Button("Copy JSON") { viewModel.copySelectedJSON() }
        }
    }

    private func treeRow(_ node: JSONNode) -> some View {
        let isSelected = viewModel.selectedNodeID == node.id

        return HStack(alignment: .top, spacing: 8) {
            keyCell(node)
                .frame(minWidth: 180, maxWidth: .infinity, alignment: .leading)

            if showTypeColumn {
                Text(node.typeLabel())
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .frame(width: 72, alignment: .leading)
            }

            valueCell(node)
                .frame(minWidth: 200, maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, rowVerticalPadding(for: node))
        .background(isSelected ? Color.accentColor.opacity(0.15) : Color.clear)
        .contentShape(Rectangle())
        .onTapGesture {
            handleRowTap(node)
        }
    }

    private func handleRowTap(_ node: JSONNode) {
        if viewModel.selectedNodeID == node.id {
            if node.hasChildren {
                viewModel.toggleExpansion(for: node.id)
            }
        } else {
            viewModel.selectedNodeID = node.id
        }
    }

    private func rowVerticalPadding(for node: JSONNode) -> CGFloat {
        if valueDisplayMode == .full, !node.isContainer {
            return 6
        }
        return 3
    }

    @ViewBuilder
    private func valueCell(_ node: JSONNode) -> some View {
        let label = displayValue(for: node)
        let isContainer = node.isContainer
        let showPopover = valuePopoverNodeID == node.id

        Group {
            switch valueDisplayMode {
            case .truncated:
                truncatedValueText(label, isContainer: isContainer)

            case .truncatedClickToView:
                if isContainer {
                    truncatedValueText(label, isContainer: true)
                } else {
                    truncatedValueText(label, isContainer: false)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if viewModel.selectedNodeID != node.id {
                                viewModel.selectedNodeID = node.id
                            } else {
                                valuePopoverNodeID = node.id
                            }
                        }
                        .popover(isPresented: Binding(
                            get: { showPopover },
                            set: { if !$0 { valuePopoverNodeID = nil } }
                        ), arrowEdge: .leading) {
                            ValueDetailPopover(node: node)
                        }
                        .help("Click to view full value")
                }

            case .full:
                Text(label)
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(isContainer ? .secondary : .primary)
                    .textSelection(.enabled)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func displayValue(for node: JSONNode) -> String {
        if node.isContainer {
            return node.valueLabel()
        }
        return node.valueLabel()
    }

    @ViewBuilder
    private func truncatedValueText(_ label: String, isContainer: Bool) -> some View {
        Text(label)
            .font(.system(.body, design: .monospaced))
            .foregroundStyle(isContainer ? .secondary : .primary)
            .lineLimit(1)
            .truncationMode(.tail)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func keyCell(_ node: JSONNode) -> some View {
        HStack(spacing: 4) {
            if node.level > 0 {
                Color.clear.frame(width: CGFloat(node.level) * 16)
            }

            if node.hasChildren {
                expandToggleButton(for: node)
            } else {
                Color.clear.frame(width: 18, height: 18)
            }

            Text(node.key ?? "root")
                .font(.system(.body, design: .monospaced))
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
    }

    private func expandToggleButton(for node: JSONNode) -> some View {
        Button {
            viewModel.toggleExpansion(for: node.id)
        } label: {
            Image(systemName: viewModel.expansion.expandedNodes.contains(node.id) ? "chevron.down" : "chevron.right")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.secondary)
                .frame(width: 18, height: 18)
        }
        .buttonStyle(.plain)
        .padding(10)
        .contentShape(Rectangle())
        .padding(-10)
    }
}

private struct ValueDetailPopover: View {
    let node: JSONNode

    var body: some View {
        ScrollView {
            Text(node.valueLabel())
                .font(.system(.body, design: .monospaced))
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
        }
        .frame(minWidth: 280, idealWidth: 380, maxWidth: 520, minHeight: 80, idealHeight: 160, maxHeight: 360)
    }
}