import SwiftUI
import CoreData

/// Router view that delegates to platform-specific implementations
struct ChipsTabView: View {
    @StateObject private var viewModel = ChipsTabViewModel()
    @ObservedObject private var linkRouter = ChipsLinkRouter.shared

    @FetchRequest(sortDescriptors: [], animation: .default)
    private var sources: FetchedResults<ChipSource>

    var body: some View {
        platformView
            .onReceive(linkRouter.$pendingListPath) { _ in showLinkedList() }
            .onChange(of: sources.count) { _, _ in showLinkedList() }
    }

    @ViewBuilder
    private var platformView: some View {
        #if os(iOS)
        if UIDevice.current.userInterfaceIdiom == .pad {
            ChipsTabView_iPad(viewModel: viewModel)
        } else {
            ChipsTabView_iOS(viewModel: viewModel)
        }
        #elseif os(macOS)
        ChipsTabView_macOS(viewModel: viewModel)
        #endif
    }

    /// Selects the list a `chips://list/<path>` link asked for. Waits while the lists are still
    /// loading; says so in the log when no list, or more than one, matches.
    private func showLinkedList() {
        guard let path = linkRouter.pendingListPath, !sources.isEmpty else { return }
        let stored = sources.compactMap(\.iCloudPath)
        guard let match = ChipsLink.match(path, in: stored),
              let source = sources.first(where: { $0.iCloudPath == match }) else {
            print("ev=chips_link state=no_match path=\(path) lists=\(stored.count)")
            linkRouter.pendingListPath = nil
            return
        }
        viewModel.selectedSource = source
        linkRouter.pendingListPath = nil
        print("ev=chips_link state=shown list=\(source.unwrappedName)")
    }
}

#Preview {
    ChipsTabView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
