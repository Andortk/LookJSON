import LookJSONCore
import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var viewModel = DocumentViewModel()
    @AppStorage("splitDividerFraction") private var splitDividerFraction = 0.45

    let document: JSONFileDocument
    let fileURL: URL?

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.showLargeFileWarning {
                largeFileBanner
            }
            if let parseError = viewModel.parseError {
                errorBanner(parseError)
            }

            GeometryReader { geometry in
                HSplitView {
                    sourcePane
                        .frame(minWidth: 280, idealWidth: geometry.size.width * splitDividerFraction)
                    treePane
                        .frame(minWidth: 320)
                }
                .onChange(of: geometry.size.width) { _, _ in
                    splitDividerFraction = min(0.75, max(0.25, splitDividerFraction))
                }
            }
        }
        .toolbar {
            GlassToolbar(viewModel: viewModel)
        }
        .navigationTitle(viewModel.fileName)
        .onAppear { loadDocument() }
        .onChange(of: document.displayText) { _, _ in loadDocument() }
        .onReceive(NotificationCenter.default.publisher(for: .copyJSON)) { _ in
            viewModel.copySelectedJSON()
        }
        .alert("Expand all nodes?", isPresented: $viewModel.showExpandAllConfirmation) {
            Button("Expand All", role: .destructive) { viewModel.confirmExpandAll() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This document has more than 10,000 expandable nodes. Expanding all may be slow.")
        }
        .onDrop(of: [.json, .fileURL], isTargeted: nil) { providers in
            handleDrop(providers)
        }
    }

    private var sourcePane: some View {
        SourceEditorView(
            text: viewModel.displayText,
            parseError: viewModel.parseError
        )
        .glassPanel()
    }

    private var treePane: some View {
        TreeBrowserView(viewModel: viewModel)
            .glassPanel()
    }

    private var largeFileBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text("Large file (\(formattedByteCount(viewModel.byteCount))). Expand-all is limited for performance.")
                .font(.callout)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .glassEffect(.regular)
    }

    private func errorBanner(_ error: JSONParseError) -> some View {
        let (line, column) = error.lineColumn(in: viewModel.rawText)
        return HStack(spacing: 8) {
            Image(systemName: "xmark.octagon.fill")
                .foregroundStyle(.red)
            Text("Invalid JSON at line \(line), column \(column)")
                .font(.callout)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .glassEffect(.clear.tint(.red.opacity(0.15)))
    }

    private func loadDocument() {
        let name = fileURL?.lastPathComponent ?? "Untitled.json"
        let payload = JSONFilePayload(
            text: document.payload.text,
            data: document.payload.data,
            byteCount: document.payload.byteCount
        )
        viewModel.load(payload: payload, fileName: name)
        if document.displayMode != .raw {
            viewModel.setDisplayMode(document.displayMode)
        }
    }

    private func formattedByteCount(_ count: Int) -> String {
        ByteCountFormatter.string(fromByteCount: Int64(count), countStyle: .file)
    }

    private func handleDrop(_ providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first(where: { $0.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) }) else {
            return false
        }
        provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
            guard let data = item as? Data,
                  let url = URL(dataRepresentation: data, relativeTo: nil),
                  url.pathExtension.lowercased() == "json",
                  let payload = try? JSONFileLoader.load(from: url)
            else { return }
            Task { @MainActor in
                viewModel.load(payload: payload, fileName: url.lastPathComponent)
            }
        }
        return true
    }
}

private extension View {
    func glassPanel() -> some View {
        self
            .padding(8)
            .background {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(.clear)
                    .glassEffect(.regular, in: .rect(cornerRadius: 12))
            }
            .padding(8)
    }
}