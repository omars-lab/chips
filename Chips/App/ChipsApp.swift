import SwiftUI

@main
struct ChipsApp: App {
    let persistenceController = PersistenceController.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .onOpenURL { ChipsLinkRouter.shared.open($0) }
                // An open window takes a link, so a link never opens a second window.
                .handlesExternalEvents(preferring: ["*"], allowing: ["*"])
        }
        // Lists are files other apps edit too (Glue adds links to them). Read every list again each
        // time Chips comes to the front, and watch the files while it runs; a reparse keeps each
        // chip whose line is unchanged, so its history stays.
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { @MainActor in
                let manager = MarkdownSourceManager.shared
                await manager.refreshAllSources(context: persistenceController.container.viewContext)
                manager.startMonitoring()
                print("ev=lists_reread")
            }
        }
        #if os(macOS)
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
        #endif
    }
}
