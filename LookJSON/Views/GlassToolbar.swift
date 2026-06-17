import SwiftUI

struct GlassToolbar: ToolbarContent {
    @Bindable var viewModel: DocumentViewModel

    @AppStorage(TreeBrowserPreferences.valueDisplayModeKey)
    private var valueDisplayModeRaw = TreeBrowserPreferences.defaultValueDisplayMode.rawValue

    @AppStorage(TreeBrowserPreferences.showTypeColumnKey)
    private var showTypeColumn = TreeBrowserPreferences.defaultShowTypeColumn

    private var valueDisplayMode: TreeValueDisplayMode {
        TreeValueDisplayMode(rawValue: valueDisplayModeRaw) ?? .truncated
    }

    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            Button {
                viewModel.setDisplayMode(.beautified)
            } label: {
                Label("Beautify", systemImage: "text.alignleft")
            }
            .help("Prettify JSON display")

            Button {
                viewModel.setDisplayMode(.minified)
            } label: {
                Label("Minify", systemImage: "text.justify")
            }
            .help("Minify JSON display")

            ControlGroup {
                Button {
                    viewModel.expandChildrenOfSelection()
                } label: {
                    Label("Expand", systemImage: "arrow.up.left.and.arrow.down.right")
                }
                .help("Expand one level of children for selection")

                Menu {
                    Button("Expand All") { viewModel.expandAll() }
                    Button("Expand to Level 1") { viewModel.expandToLevel(1) }
                    Button("Expand to Level 2") { viewModel.expandToLevel(2) }
                    Button("Expand to Level 3") { viewModel.expandToLevel(3) }
                } label: {
                    Image(systemName: "chevron.down")
                }
                .help("More expand options")
            }

            Button {
                viewModel.collapseClosestParentOfSelection()
            } label: {
                Label("Collapse", systemImage: "arrow.down.right.and.arrow.up.left")
            }
            .help("Collapse closest parent of selection")

            Button {
                viewModel.collapseAll()
            } label: {
                Label("Collapse All", systemImage: "rectangle.compress.vertical")
            }
            .help("Collapse all nodes")

            Button {
                showTypeColumn.toggle()
            } label: {
                Label("Type Column", systemImage: showTypeColumn ? "tablecells.fill" : "tablecells")
            }
            .help(showTypeColumn ? "Hide Type column" : "Show Type column")

            Button {
                valueDisplayModeRaw = valueDisplayMode.next().rawValue
            } label: {
                Label("Value: \(valueDisplayMode.toolbarLabel)", systemImage: valueDisplayMode.toolbarIcon)
            }
            .help("Cycle value display: \(valueDisplayMode.label)")

            Button {
                viewModel.copySelectedJSON()
            } label: {
                Label("Copy", systemImage: "doc.on.doc")
            }
            .help("Copy selected node as JSON")
            .disabled(viewModel.selectedNodeID == nil)
        }
    }
}