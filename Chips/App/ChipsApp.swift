import SwiftUI

@main
struct ChipsApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .onOpenURL { ChipsLinkRouter.shared.open($0) }
        }
        #if os(macOS)
        // A link reuses the open window rather than opening a second one.
        .handlesExternalEvents(matching: [ChipsLink.scheme])
        #endif
        #if os(macOS)
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
        #endif
    }
}
