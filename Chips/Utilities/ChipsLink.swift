import Foundation
import Combine

/// `chips://list/<path>` opens one list.
///
/// `<path>` is the list's Markdown file path, as Chips stores it in `ChipSource.iCloudPath`, or any
/// tail of it that names one list (`Workouts/treadmill.md` finds `/…/Chips/Workouts/treadmill.md`).
/// Other apps (Glue, a note, Shortcuts) use it to open a list without knowing where iCloud keeps it.
enum ChipsLink {
    static let scheme = "chips"

    enum Target: Equatable {
        case list(path: String)
    }

    /// Reads a `chips://` link. Returns nil for any other scheme, an unknown kind, or an empty path.
    static func parse(_ url: URL) -> Target? {
        guard url.scheme?.lowercased() == scheme else { return nil }
        guard url.host?.lowercased() == "list" else { return nil }
        // url.path is already percent-decoded; drop the leading "/".
        let path = String(url.path.drop(while: { $0 == "/" }))
        guard !path.isEmpty else { return nil }
        return .list(path: path)
    }

    /// The link for a list, for Copy link and for Glue.
    static func link(forListPath path: String) -> URL? {
        var parts = URLComponents()
        parts.scheme = scheme
        parts.host = "list"
        parts.path = "/" + path.drop(while: { $0 == "/" })
        return parts.url
    }

    /// Picks the one stored path the link names: an exact match first, then the only path that ends
    /// with "/<path>". Two or more tails match: nil, so a link never opens the wrong list.
    static func match(_ path: String, in stored: [String]) -> String? {
        let wanted = String(path.drop(while: { $0 == "/" }))
        if let exact = stored.first(where: { $0.drop(while: { $0 == "/" }) == wanted }) {
            return exact
        }
        let tails = stored.filter { $0.hasSuffix("/" + wanted) }
        return tails.count == 1 ? tails[0] : nil
    }
}

/// Hands a list link from the app's entry point to the Chips tab, which selects the list.
@MainActor
final class ChipsLinkRouter: ObservableObject {
    static let shared = ChipsLinkRouter()

    /// The list path the last link asked for; the Chips tab clears it once the list is shown.
    @Published var pendingListPath: String?
    /// Bumped on every link, so the app switches to the Chips tab even for the same list twice.
    @Published var openCount = 0

    func open(_ url: URL) {
        guard case .list(let path) = ChipsLink.parse(url) else {
            print("ev=chips_link state=ignored url_scheme=\(url.scheme ?? "")")
            return
        }
        pendingListPath = path
        openCount += 1
        print("ev=chips_link state=open path=\(path)")
    }
}
