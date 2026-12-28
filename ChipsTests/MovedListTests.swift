import XCTest
@testable import Chips

/// A list whose file moved: its bookmark finds the new place, and the stored bookmark moves to the
/// new path so the next refresh still finds it. Temporary files only; no app settings are touched.
final class MovedListTests: XCTestCase {

    func testABookmarkFollowsItsMovedFile() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder.appendingPathComponent("Gym"), withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let old = folder.appendingPathComponent("Treadmill.md")
        try "- [Made-up run](https://example.com/run)\\n".write(to: old, atomically: true, encoding: .utf8)
        let data = try old.bookmarkData(options: .minimalBookmark, includingResourceValuesForKeys: nil, relativeTo: nil)

        let new = folder.appendingPathComponent("Gym/Treadmill.md")
        try FileManager.default.moveItem(at: old, to: new)

        var stale = false
        let found = try URL(resolvingBookmarkData: data, options: [], relativeTo: nil, bookmarkDataIsStale: &stale)
        XCTAssertEqual(found.resolvingSymlinksInPath().path, new.resolvingSymlinksInPath().path)
    }

    func testTheStoredBookmarkMovesToTheNewPath() {
        let a = Data([1]), b = Data([2])
        let moved = MarkdownSourceManager.rekeyed(["/x/Treadmill.md": a, "/x/Soups.md": b],
                                                  from: "/x/Treadmill.md", to: "/x/Gym/Treadmill.md")
        XCTAssertEqual(moved, ["/x/Gym/Treadmill.md": a, "/x/Soups.md": b])
        XCTAssertEqual(MarkdownSourceManager.rekeyed(["/x/a.md": a], from: "/x/missing.md", to: "/x/b.md"), ["/x/a.md": a])
    }
}
