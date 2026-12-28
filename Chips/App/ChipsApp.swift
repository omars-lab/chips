import SwiftUI

@main
struct ChipsApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .onOpenURL { ChipsLinkRouter.shared.open($0) }
                // An open window takes a link, so a link never opens a second window.
                .handlesExternalEvents(preferring: ["*"], allowing: ["*"])
        }
        #if os(macOS)
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
        #endif
    }
}
